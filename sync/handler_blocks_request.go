package sync

import (
	"context"
	"errors"
	"fmt"
	gosync "sync"

	"github.com/pactus-project/pactus/network"
	"github.com/pactus-project/pactus/sync/bundle"
	"github.com/pactus-project/pactus/sync/bundle/message"
	"github.com/pactus-project/pactus/sync/peerset/peer"
	"github.com/pactus-project/pactus/types"
	"github.com/pactus-project/pactus/util"
)

type blocksRequestHandler struct {
	*synchronizer

	lk      gosync.Mutex
	stopped bool
	wg      gosync.WaitGroup
}

type blocksResponseState struct {
	pid       peer.ID
	sessionID int
	to        types.Height
	ourHeight types.Height
	height    types.Height
	count     uint32
}

func newBlocksRequestHandler(sync *synchronizer) *blocksRequestHandler {
	return &blocksRequestHandler{
		synchronizer: sync,
	}
}

func (handler *blocksRequestHandler) ParseMessage(m message.Message, pid peer.ID) {
	msg := m.(*message.BlocksRequestMessage)
	handler.logger.Trace("parsing BlocksRequest message", "msg", msg)

	peer := handler.peerSet.GetPeer(pid)
	if peer == nil {
		response := message.NewBlocksResponseMessage(message.ResponseCodeRejected,
			fmt.Sprintf("unknown peer (%s)", pid.String()), msg.SessionID, 0, nil, nil)

		handler.respond(response, pid)

		return
	}

	if !peer.Status.IsKnown() {
		response := message.NewBlocksResponseMessage(message.ResponseCodeRejected,
			fmt.Sprintf("not handshaked (%s)", peer.Status.String()), msg.SessionID, 0, nil, nil)

		handler.respond(response, pid)

		return
	}

	if !handler.blocksRequestLimit.AllowRequest(pid) {
		response := message.NewBlocksResponseMessage(message.ResponseCodeRejected,
			"too many blocks requests", msg.SessionID, 0, nil, nil)

		handler.respond(response, pid)

		return
	}

	ourHeight := handler.state.LastBlockHeight()
	if msg.From > ourHeight {
		response := message.NewBlocksResponseMessage(message.ResponseCodeRejected,
			fmt.Sprintf("requested blocks from %v exceed current height %v",
				msg.From, ourHeight), msg.SessionID, 0, nil, nil)

		handler.respond(response, pid)

		return
	}

	if msg.Count > handler.config.BlockPerSession {
		response := message.NewBlocksResponseMessage(message.ResponseCodeRejected,
			fmt.Sprintf("requested block range %v-%v exceeds the allowed %v blocks per session",
				msg.From, msg.To(), handler.config.BlockPerSession), msg.SessionID, 0, nil, nil)

		handler.respond(response, pid)

		return
	}

	// Help this peer to sync up.
	handler.sendBlocksResponse(blocksResponseState{
		pid:       pid,
		sessionID: msg.SessionID,
		to:        msg.To(),
		ourHeight: ourHeight,
		height:    msg.From,
		count:     msg.Count,
	})
}

func (*blocksRequestHandler) PrepareBundle(m message.Message) *bundle.Bundle {
	return bundle.NewBundle(m)
}

func (handler *blocksRequestHandler) stop() {
	handler.lk.Lock()
	handler.stopped = true
	handler.lk.Unlock()

	handler.wg.Wait()
}

func (handler *blocksRequestHandler) startAsync(task func(context.Context)) {
	handler.lk.Lock()
	if handler.stopped || handler.ctx.Err() != nil {
		handler.lk.Unlock()

		return
	}
	handler.wg.Add(1)
	handler.lk.Unlock()

	go func() {
		defer handler.wg.Done()
		// A stalled peer must not retain a worker beyond the session timeout.
		ctx, cancel := context.WithTimeout(handler.ctx, handler.config.SessionTimeout())
		defer cancel()
		task(ctx)
	}()
}

func (handler *blocksRequestHandler) sendBlocksResponse(resp blocksResponseState) {
	if handler.ctx.Err() != nil {
		return
	}

	for resp.count > 0 {
		response, err := handler.nextBlocksResponse(resp)
		if err != nil {
			rej := message.NewBlocksResponseMessage(message.ResponseCodeRejected,
				err.Error(), resp.sessionID, 0, nil, nil)
			handler.sendTerminalResponse(rej, resp.pid)

			return
		}
		if response.Count() == 0 {
			break
		}

		bdl, data, err := handler.encodeBundle(response, resp.pid)
		if err != nil {
			return
		}

		err = handler.trySendResponse(response, bdl, data, resp.pid)
		if err != nil {
			if errors.Is(err, network.ErrSendQueueFull) {
				handler.startAsync(func(ctx context.Context) {
					handler.runBlocksResponse(ctx, resp, response, bdl, data)
				})
			}

			return
		}

		resp.height += types.Height(response.Count())
		resp.count -= response.Count()
	}

	if handler.ctx.Err() != nil {
		return
	}

	handler.sendTerminalResponse(handler.completionResponse(resp), resp.pid)
}

func (handler *blocksRequestHandler) runBlocksResponse(
	ctx context.Context,
	resp blocksResponseState,
	pending *message.BlocksResponseMessage,
	bdl *bundle.Bundle,
	data []byte,
) {
	if err := handler.sendResponseContext(ctx, pending, bdl, data, resp.pid); err != nil {
		return
	}

	resp.height += types.Height(pending.Count())
	resp.count -= pending.Count()

	for resp.count > 0 {
		if ctx.Err() != nil {
			return
		}

		response, err := handler.nextBlocksResponse(resp)
		if err != nil {
			rej := message.NewBlocksResponseMessage(message.ResponseCodeRejected,
				err.Error(), resp.sessionID, 0, nil, nil)
			if rejBdl, rejData, encErr := handler.encodeBundle(rej, resp.pid); encErr == nil {
				_ = handler.sendResponseContext(ctx, rej, rejBdl, rejData, resp.pid)
			}

			return
		}
		if response.Count() == 0 {
			break
		}

		nextBdl, nextData, err := handler.encodeBundle(response, resp.pid)
		if err != nil {
			return
		}

		if err := handler.sendResponseContext(ctx, response, nextBdl, nextData, resp.pid); err != nil {
			return
		}

		resp.height += types.Height(response.Count())
		resp.count -= response.Count()
	}

	if ctx.Err() != nil {
		return
	}

	completion := handler.completionResponse(resp)
	compBdl, compData, err := handler.encodeBundle(completion, resp.pid)
	if err != nil {
		return
	}

	_ = handler.sendResponseContext(ctx, completion, compBdl, compData, resp.pid)
}

func (handler *blocksRequestHandler) nextBlocksResponse(
	resp blocksResponseState,
) (*message.BlocksResponseMessage, error) {
	blockCount := util.Min(handler.config.BlockPerMessage, resp.count)
	response := message.NewBlocksResponseMessage(message.ResponseCodeMoreBlocks,
		message.ResponseCodeMoreBlocks.String(), resp.sessionID, resp.height, nil, nil)
	if err := handler.prepareBlocks(response, blockCount); err != nil {
		return nil, err
	}

	return response, nil
}

func (handler *blocksRequestHandler) completionResponse(resp blocksResponseState) *message.BlocksResponseMessage {
	if resp.to >= resp.ourHeight {
		lastCert := handler.state.LastCertificate()

		return message.NewBlocksResponseMessage(message.ResponseCodeSynced,
			message.ResponseCodeSynced.String(), resp.sessionID, lastCert.Height(), nil, lastCert)
	}

	return message.NewBlocksResponseMessage(message.ResponseCodeNoMoreBlocks,
		message.ResponseCodeNoMoreBlocks.String(), resp.sessionID, 0, nil, nil)
}

func (handler *blocksRequestHandler) sendTerminalResponse(msg *message.BlocksResponseMessage, pid peer.ID) {
	bdl, data, err := handler.encodeBundle(msg, pid)
	if err != nil {
		return
	}

	err = handler.trySendResponse(msg, bdl, data, pid)
	if errors.Is(err, network.ErrSendQueueFull) {
		handler.startAsync(func(ctx context.Context) {
			_ = handler.sendResponseContext(ctx, msg, bdl, data, pid)
		})
	}
}

func (handler *blocksRequestHandler) trySendResponse(
	msg *message.BlocksResponseMessage, bdl *bundle.Bundle, data []byte, pid peer.ID,
) error {
	if err := handler.trySendBundle(bdl, data, pid); err != nil {
		return err
	}

	handler.logResponse(msg, pid)

	return nil
}

func (handler *blocksRequestHandler) sendResponseContext(
	ctx context.Context, msg *message.BlocksResponseMessage, bdl *bundle.Bundle, data []byte, pid peer.ID,
) error {
	if err := handler.sendBundleContext(ctx, bdl, data, pid); err != nil {
		return err
	}

	handler.logResponse(msg, pid)

	return nil
}

func (handler *blocksRequestHandler) logResponse(msg *message.BlocksResponseMessage, pid peer.ID) {
	if msg.ResponseCode == message.ResponseCodeRejected {
		handler.logger.Debug("rejecting block request message", "msg", msg,
			"pid", pid, "reason", msg.Reason)
	} else {
		handler.logger.Info("responding block request message", "msg", msg, "pid", pid)
	}
}

func (handler *blocksRequestHandler) respond(msg *message.BlocksResponseMessage, pid peer.ID) {
	handler.logResponse(msg, pid)
	handler.sendTo(msg, pid)
}
