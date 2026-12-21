package sync

import (
	"bytes"
	"context"
	"fmt"
	"sync/atomic"
	"testing"
	"time"

	lp2pcore "github.com/libp2p/go-libp2p/core"
	"github.com/pactus-project/pactus/network"
	"github.com/pactus-project/pactus/sync/bundle"
	"github.com/pactus-project/pactus/sync/bundle/message"
	"github.com/pactus-project/pactus/sync/peerset/peer/service"
	"github.com/pactus-project/pactus/sync/peerset/peer/status"
	"github.com/pactus-project/pactus/types"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestHandlerBlocksRequestParsingMessages(t *testing.T) {
	t.Run("NetworkLimited service is enabled", func(t *testing.T) {
		config := testConfig()
		config.Services = service.Services(service.PrunedNode)
		config.MaxSessions = 32 // The sub-tests send many requests from the same peer.

		td := setup(t, config)
		sid := td.RandIntMax(100)

		curHeight := td.state.LastBlockHeight()

		t.Run("Reject request from unknown peers", func(t *testing.T) {
			pid := td.RandPeerID()
			msg := message.NewBlocksRequestMessage(sid, curHeight-1, 1)
			td.receivingNewMessage(td.sync, msg, pid)

			bdl := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
			res := bdl.Message.(*message.BlocksResponseMessage)
			assert.Equal(t, message.ResponseCodeRejected, res.ResponseCode)
			assert.Contains(t, res.Reason, "unknown peer")
			assert.Zero(t, res.From)
			assert.Equal(t, sid, res.SessionID)
		})

		t.Run("Reject request from peers without handshaking", func(t *testing.T) {
			pid := td.addPeer(t, status.StatusConnected, service.New(service.None))
			msg := message.NewBlocksRequestMessage(sid, curHeight-1, 1)
			td.receivingNewMessage(td.sync, msg, pid)

			bdl := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
			res := bdl.Message.(*message.BlocksResponseMessage)
			assert.Equal(t, message.ResponseCodeRejected, res.ResponseCode)
			assert.Contains(t, res.Reason, "not handshaked")
		})

		pid := td.addPeer(t, status.StatusKnown, service.New(service.None))

		t.Run("Peer requested block zero", func(t *testing.T) {
			msg := message.NewBlocksRequestMessage(sid, 0, 1)
			td.receivingNewMessage(td.sync, msg, pid)

			bdl := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
			res := bdl.Message.(*message.BlocksResponseMessage)
			assert.Equal(t, message.ResponseCodeNoMoreBlocks, res.ResponseCode)
			assert.Contains(t, res.Reason, "no-more-blocks")
		})

		t.Run("Peer requested blocks that we don't have", func(t *testing.T) {
			msg := message.NewBlocksRequestMessage(sid, curHeight+1, 1)
			td.receivingNewMessage(td.sync, msg, pid)

			bdl := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
			res := bdl.Message.(*message.BlocksResponseMessage)
			assert.Equal(t, message.ResponseCodeRejected, res.ResponseCode)
			assert.Contains(t, res.Reason,
				fmt.Sprintf("requested blocks from %v exceed current height %v", curHeight+1, curHeight))
		})

		t.Run("Request blocks more than `BlockPerSession`", func(t *testing.T) {
			msg := message.NewBlocksRequestMessage(sid, 10, config.BlockPerSession+1)
			td.receivingNewMessage(td.sync, msg, pid)

			bdl := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
			res := bdl.Message.(*message.BlocksResponseMessage)
			assert.Equal(t, message.ResponseCodeRejected, res.ResponseCode)
			assert.Contains(t, res.Reason, "requested block range 10-37 exceeds the allowed 27 blocks per session")
		})

		t.Run("Accept request within `BlockPerSession`", func(t *testing.T) {
			t.Run("Peer needs more block", func(t *testing.T) {
				msg := message.NewBlocksRequestMessage(sid, curHeight.SafeDecrease(config.BlockPerMessage), config.BlockPerMessage)
				td.receivingNewMessage(td.sync, msg, pid)

				bdl1 := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
				res1 := bdl1.Message.(*message.BlocksResponseMessage)
				assert.Equal(t, message.ResponseCodeMoreBlocks, res1.ResponseCode)
				assert.Equal(t, curHeight-types.Height(config.BlockPerMessage), res1.From)
				assert.Equal(t, curHeight-1, res1.To())
				assert.Equal(t, config.BlockPerMessage, res1.Count())

				bdl2 := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
				res2 := bdl2.Message.(*message.BlocksResponseMessage)
				assert.Equal(t, message.ResponseCodeNoMoreBlocks, res2.ResponseCode)
				assert.Zero(t, res2.From)
				assert.Zero(t, res2.To())
				assert.Zero(t, res2.Count())
			})

			t.Run("Peer synced", func(t *testing.T) {
				msg := message.NewBlocksRequestMessage(sid,
					curHeight.SafeDecrease(config.BlockPerMessage-1), config.BlockPerMessage)
				td.receivingNewMessage(td.sync, msg, pid)

				bdl1 := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
				res1 := bdl1.Message.(*message.BlocksResponseMessage)
				assert.Equal(t, message.ResponseCodeMoreBlocks, res1.ResponseCode)
				assert.Equal(t, curHeight.SafeDecrease(config.BlockPerMessage-1), res1.From)
				assert.Equal(t, curHeight, res1.To())
				assert.Equal(t, config.BlockPerMessage, res1.Count())

				bdl2 := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
				res2 := bdl2.Message.(*message.BlocksResponseMessage)
				assert.Equal(t, message.ResponseCodeSynced, res2.ResponseCode)
				assert.Equal(t, curHeight, res2.From)
				assert.Zero(t, res2.To())
				assert.Zero(t, res2.Count())
			})
		})
	})

	t.Run("Network service is enabled", func(t *testing.T) {
		config := testConfig()
		config.Services = service.New(service.FullNode)

		td := setup(t, config)
		sid := td.RandIntMax(100)

		pid := td.addPeer(t, status.StatusKnown, service.New(service.None))

		t.Run("Requesting one block", func(t *testing.T) {
			msg := message.NewBlocksRequestMessage(sid, 1, 2)
			td.receivingNewMessage(td.sync, msg, pid)

			msg1 := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
			assert.Equal(t, message.ResponseCodeMoreBlocks, msg1.Message.(*message.BlocksResponseMessage).ResponseCode)

			msg2 := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
			assert.Equal(t, message.ResponseCodeNoMoreBlocks, msg2.Message.(*message.BlocksResponseMessage).ResponseCode)
		})
	})
}

func TestHandlerBlocksRequestBasicNetwork(t *testing.T) {
	td := setup(t, nil)
	pid := td.addPeer(t, status.StatusKnown, service.New(service.None))
	// Hide the optional queue and size methods behind the original interface.
	td.sync.network = struct{ network.Network }{td.network}
	td.receivingNewMessage(td.sync, message.NewBlocksRequestMessage(42, 1, 1), pid)

	for _, code := range []message.ResponseCode{message.ResponseCodeMoreBlocks, message.ResponseCodeNoMoreBlocks} {
		bdl := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
		require.Equal(t, code, bdl.Message.(*message.BlocksResponseMessage).ResponseCode)
	}
}

func TestHandlerBlocksRequestStreamLimit(t *testing.T) {
	td := setup(t, nil)
	pid := td.addPeer(t, status.StatusKnown, service.New(service.None))
	first, err := td.state.CommittedBlock(1)
	require.NoError(t, err)
	second, err := td.state.CommittedBlock(2)
	require.NoError(t, err)

	// The raw blocks fit together, but their encoded response does not.
	td.network.StreamSizeLimit = len(first.Data) + len(second.Data)
	td.receivingNewMessage(td.sync, message.NewBlocksRequestMessage(42, 1, 2), pid)
	for i, want := range [][]byte{first.Data, second.Data} {
		require.NotEmpty(t, td.network.PublishCh)
		data := <-td.network.PublishCh
		require.LessOrEqual(t, len(data.Data), td.network.StreamSizeLimit)
		bdl := new(bundle.Bundle)
		_, err := bdl.Decode(bytes.NewReader(data.Data))
		require.NoError(t, err)
		res := bdl.Message.(*message.BlocksResponseMessage)
		require.Equal(t, message.ResponseCodeMoreBlocks, res.ResponseCode)
		assert.Equal(t, 42, res.SessionID)
		assert.Equal(t, types.Height(i+1), res.From)
		assert.Equal(t, [][]byte{want}, res.BlocksData)
	}
	bdl := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
	assert.Equal(t, message.ResponseCodeNoMoreBlocks, bdl.Message.(*message.BlocksResponseMessage).ResponseCode)

	// The last block fits exactly at the limit.
	height := td.state.LastBlockHeight()
	last, err := td.state.CommittedBlock(height)
	require.NoError(t, err)
	response := message.NewBlocksResponseMessage(message.ResponseCodeMoreBlocks,
		message.ResponseCodeMoreBlocks.String(), 43, height, [][]byte{last.Data}, nil)
	encoded, err := td.sync.prepareBundle(response).Encode()
	require.NoError(t, err)
	td.network.StreamSizeLimit = len(encoded)
	req := message.NewBlocksRequestMessage(43, height, 1)
	td.receivingNewMessage(td.sync, req, pid)
	bdl = td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
	assert.Equal(t, response, bdl.Message)
	bdl = td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
	assert.Equal(t, message.ResponseCodeSynced, bdl.Message.(*message.BlocksResponseMessage).ResponseCode)

	// One byte less must reject the request without claiming the peer is synced.
	td.network.StreamSizeLimit--
	td.receivingNewMessage(td.sync, req, pid)
	bdl = td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
	assert.Equal(t, message.ResponseCodeRejected, bdl.Message.(*message.BlocksResponseMessage).ResponseCode)
	td.shouldNotPublishAnyMessage(t)
}

func TestHandlerBlocksRequestRateLimit(t *testing.T) {
	config := testConfig()
	config.MaxSessions = 3

	td := setup(t, config)
	curHeight := td.state.LastBlockHeight()
	pid := td.addPeer(t, status.StatusKnown, service.New(service.None))

	for range config.MaxSessions {
		msg := message.NewBlocksRequestMessage(td.RandIntMax(100), curHeight, 1)
		td.receivingNewMessage(td.sync, msg, pid)

		bdl := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
		assert.NotEqual(t, message.ResponseCodeRejected, bdl.Message.(*message.BlocksResponseMessage).ResponseCode)
		td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse) // synced
	}

	msg := message.NewBlocksRequestMessage(td.RandIntMax(100), curHeight, 1)
	td.receivingNewMessage(td.sync, msg, pid)

	bdl := td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
	res := bdl.Message.(*message.BlocksResponseMessage)
	assert.Equal(t, message.ResponseCodeRejected, res.ResponseCode)
	assert.Contains(t, res.Reason, "too many blocks requests")

	// Another peer isn't affected.
	other := td.addPeer(t, status.StatusKnown, service.New(service.None))
	td.receivingNewMessage(td.sync, msg, other)
	bdl = td.shouldPublishMessageWithThisType(t, message.TypeBlocksResponse)
	assert.NotEqual(t, message.ResponseCodeRejected, bdl.Message.(*message.BlocksResponseMessage).ResponseCode)
}

// boundedNetwork is a local fake network with a small bounded send queue and
// no real network activity.
type boundedNetwork struct {
	*network.FakeNetwork

	queue       chan network.PublishData
	waiting     chan struct{}
	dropped     atomic.Int64
	sendToCalls atomic.Int64
}

func newBoundedNetwork(mock *network.FakeNetwork, capacity int) *boundedNetwork {
	return &boundedNetwork{
		FakeNetwork: mock,
		queue:       make(chan network.PublishData, capacity),
		waiting:     make(chan struct{}, 16),
	}
}

func (n *boundedNetwork) SendTo(data []byte, pid lp2pcore.PeerID) {
	n.sendToCalls.Add(1)

	select {
	case n.queue <- network.PublishData{Data: data, Target: &pid}:
	default:
		n.dropped.Add(1)
	}
}

func (n *boundedNetwork) TrySendTo(data []byte, pid lp2pcore.PeerID) error {
	select {
	case n.queue <- network.PublishData{Data: data, Target: &pid}:
		return nil
	default:
		return network.ErrSendQueueFull
	}
}

func (n *boundedNetwork) SendToContext(ctx context.Context, data []byte, pid lp2pcore.PeerID) error {
	if err := ctx.Err(); err != nil {
		return err
	}

	select {
	case n.queue <- network.PublishData{Data: data, Target: &pid}:
		return nil
	default:
	}

	select {
	case n.waiting <- struct{}{}:
	default:
	}

	select {
	case <-ctx.Done():
		return ctx.Err()
	case n.queue <- network.PublishData{Data: data, Target: &pid}:
		return nil
	}
}

func (n *boundedNetwork) waitBlocked(t *testing.T) {
	t.Helper()

	select {
	case <-n.waiting:
	case <-time.After(3 * time.Second):
		require.FailNow(t, "timed out waiting for backpressure")
	}
}

func (n *boundedNetwork) popResponse(t *testing.T) *message.BlocksResponseMessage {
	t.Helper()

	select {
	case item := <-n.queue:
		require.LessOrEqual(t, len(item.Data), n.StreamSizeLimit)
		bdl := new(bundle.Bundle)
		_, err := bdl.Decode(bytes.NewReader(item.Data))
		require.NoError(t, err)
		require.Equal(t, message.TypeBlocksResponse, bdl.Message.Type())

		return bdl.Message.(*message.BlocksResponseMessage)

	case <-time.After(3 * time.Second):
		require.FailNow(t, "timed out waiting for queued response")

		return nil
	}
}

func singleBlockStreamLimit(t *testing.T, td *testData, sid int, from types.Height, count uint32) (int, [][]byte) {
	t.Helper()

	blocks := make([][]byte, 0, count)
	maxSingle := 0
	for offset := range count {
		height := from + types.Height(offset)
		committed, err := td.state.CommittedBlock(height)
		require.NoError(t, err)
		blocks = append(blocks, committed.Data)

		response := message.NewBlocksResponseMessage(message.ResponseCodeMoreBlocks,
			message.ResponseCodeMoreBlocks.String(), sid, height, [][]byte{committed.Data}, nil)
		encoded, err := td.sync.prepareBundle(response).Encode()
		require.NoError(t, err)
		if len(encoded) > maxSingle {
			maxSingle = len(encoded)
		}
	}

	for idx := range len(blocks) - 1 {
		require.Greater(t, len(blocks[idx])+len(blocks[idx+1]), maxSingle,
			"test requires each response message to fit only a single block")
	}

	return maxSingle, blocks
}

func TestHandlerBlocksRequestBackpressure(t *testing.T) {
	t.Run("Delivers all blocks and no-more-blocks completion", func(t *testing.T) {
		td := setup(t, nil)
		bounded := newBoundedNetwork(td.network, 2)
		td.sync.network = bounded

		pid := td.addPeer(t, status.StatusKnown, service.New(service.None))
		const (
			sid        = 42
			blockCount = uint32(6)
		)
		limit, wantBlocks := singleBlockStreamLimit(t, td, sid, 1, blockCount)
		bounded.StreamSizeLimit = limit

		td.receivingNewMessage(td.sync, message.NewBlocksRequestMessage(sid, 1, blockCount), pid)

		// The handler returns promptly and waits on backpressure for block 3.
		bounded.waitBlocked(t)
		assert.Len(t, bounded.queue, 2)
		assert.Zero(t, bounded.dropped.Load())
		assert.Equal(t, int64(2), td.sync.peerSet.GetPeer(pid).Metric.TotalSent.Bundles)

		// Drain block 1: block 3 (not skipped) must be the next accepted message.
		first := bounded.popResponse(t)
		assert.Equal(t, message.ResponseCodeMoreBlocks, first.ResponseCode)
		assert.Equal(t, sid, first.SessionID)
		assert.Equal(t, types.Height(1), first.From)
		assert.Equal(t, [][]byte{wantBlocks[0]}, first.BlocksData)

		// Wait until block 3 has entered the queue and block 4 hits backpressure.
		bounded.waitBlocked(t)
		assert.Equal(t, int64(3), td.sync.peerSet.GetPeer(pid).Metric.TotalSent.Bundles)

		// Drain remaining block responses in order.
		for idx := uint32(1); idx < blockCount; idx++ {
			res := bounded.popResponse(t)
			assert.Equal(t, message.ResponseCodeMoreBlocks, res.ResponseCode)
			assert.Equal(t, sid, res.SessionID)
			assert.Equal(t, types.Height(idx+1), res.From)
			assert.Equal(t, [][]byte{wantBlocks[idx]}, res.BlocksData)
		}

		// Completion must be preserved after all block messages.
		comp := bounded.popResponse(t)
		assert.Equal(t, message.ResponseCodeNoMoreBlocks, comp.ResponseCode)
		assert.Equal(t, sid, comp.SessionID)

		td.sync.Stop()
		assert.Empty(t, bounded.queue)
		assert.Zero(t, bounded.dropped.Load())
		assert.Equal(t, int64(blockCount+1), td.sync.peerSet.GetPeer(pid).Metric.TotalSent.Bundles)
	})

	t.Run("Delivers synced completion when queue fills on last block message", func(t *testing.T) {
		td := setup(t, nil)
		bounded := newBoundedNetwork(td.network, 2)
		td.sync.network = bounded

		pid := td.addPeer(t, status.StatusKnown, service.New(service.None))
		curHeight := td.state.LastBlockHeight()
		const (
			sid        = 77
			blockCount = uint32(2)
		)
		from := curHeight.SafeDecrease(blockCount - 1)
		limit, wantBlocks := singleBlockStreamLimit(t, td, sid, from, blockCount)
		bounded.StreamSizeLimit = limit

		td.receivingNewMessage(td.sync, message.NewBlocksRequestMessage(sid, from, blockCount), pid)

		// Both MoreBlocks messages fill the queue; ResponseCodeSynced waits on backpressure.
		bounded.waitBlocked(t)
		assert.Len(t, bounded.queue, 2)
		assert.Equal(t, int64(2), td.sync.peerSet.GetPeer(pid).Metric.TotalSent.Bundles)

		for idx := range blockCount {
			res := bounded.popResponse(t)
			assert.Equal(t, message.ResponseCodeMoreBlocks, res.ResponseCode)
			assert.Equal(t, sid, res.SessionID)
			assert.Equal(t, from+types.Height(idx), res.From)
			assert.Equal(t, [][]byte{wantBlocks[idx]}, res.BlocksData)
		}

		comp := bounded.popResponse(t)
		assert.Equal(t, message.ResponseCodeSynced, comp.ResponseCode)
		assert.Equal(t, sid, comp.SessionID)
		assert.Equal(t, curHeight, comp.From)
		assert.NotNil(t, comp.LastCertificate)

		td.sync.Stop()
		assert.Empty(t, bounded.queue)
		assert.Zero(t, bounded.dropped.Load())
		assert.Equal(t, int64(blockCount+1), td.sync.peerSet.GetPeer(pid).Metric.TotalSent.Bundles)
	})

	t.Run("Cancels blocked response without advancing or sending completion", func(t *testing.T) {
		td := setup(t, nil)
		bounded := newBoundedNetwork(td.network, 2)
		td.sync.network = bounded

		pid := td.addPeer(t, status.StatusKnown, service.New(service.None))
		const (
			sid        = 88
			blockCount = uint32(6)
		)
		limit, wantBlocks := singleBlockStreamLimit(t, td, sid, 1, blockCount)
		bounded.StreamSizeLimit = limit

		td.receivingNewMessage(td.sync, message.NewBlocksRequestMessage(sid, 1, blockCount), pid)
		bounded.waitBlocked(t)
		assert.Equal(t, int64(2), td.sync.peerSet.GetPeer(pid).Metric.TotalSent.Bundles)

		// Cancel via Stop; it must unblock and wait for the worker to exit promptly.
		stopped := make(chan struct{})
		go func() {
			td.sync.Stop()
			close(stopped)
		}()

		select {
		case <-stopped:
		case <-time.After(3 * time.Second):
			require.FailNow(t, "timed out waiting for Stop to cancel blocked response")
		}

		// Only the two messages accepted before cancellation may be present;
		// no later blocks and no completion message may be sent.
		for idx := range uint32(2) {
			res := bounded.popResponse(t)
			assert.Equal(t, message.ResponseCodeMoreBlocks, res.ResponseCode)
			assert.Equal(t, sid, res.SessionID)
			assert.Equal(t, types.Height(idx+1), res.From)
			assert.Equal(t, [][]byte{wantBlocks[idx]}, res.BlocksData)
		}
		assert.Empty(t, bounded.queue)
		assert.Equal(t, int64(2), td.sync.peerSet.GetPeer(pid).Metric.TotalSent.Bundles)
	})

	t.Run("Session timeout releases a stalled worker while sync stays active", func(t *testing.T) {
		td := setup(t, nil)
		defer td.sync.Stop()
		td.sync.config.SessionTimeoutStr = "200ms"
		bounded := newBoundedNetwork(td.network, 1)
		td.sync.network = bounded
		pid := td.addPeer(t, status.StatusKnown, service.New(service.None))
		limit, _ := singleBlockStreamLimit(t, td, 92, 1, 4)
		bounded.StreamSizeLimit = limit
		td.receivingNewMessage(td.sync, message.NewBlocksRequestMessage(92, 1, 4), pid)
		bounded.waitBlocked(t)
		done := make(chan struct{})
		go func() {
			td.sync.blocksReqHandler.wg.Wait()
			close(done)
		}()
		select {
		case <-done:
		case <-time.After(3 * time.Second):
			require.FailNow(t, "blocked worker outlived its session")
		}
		require.NoError(t, td.sync.ctx.Err())
		assert.Equal(t, message.ResponseCodeMoreBlocks, bounded.popResponse(t).ResponseCode)
		assert.Empty(t, bounded.queue)
		assert.Equal(t, int64(1), td.sync.peerSet.GetPeer(pid).Metric.TotalSent.Bundles)
	})

	t.Run("Cancels blocked response via context without calling Stop", func(t *testing.T) {
		td := setup(t, nil)
		bounded := newBoundedNetwork(td.network, 1)
		td.sync.network = bounded

		pid := td.addPeer(t, status.StatusKnown, service.New(service.None))
		const (
			sid        = 91
			blockCount = uint32(4)
		)
		limit, wantBlocks := singleBlockStreamLimit(t, td, sid, 1, blockCount)
		bounded.StreamSizeLimit = limit

		td.receivingNewMessage(td.sync, message.NewBlocksRequestMessage(sid, 1, blockCount), pid)
		bounded.waitBlocked(t)
		assert.Equal(t, int64(1), td.sync.peerSet.GetPeer(pid).Metric.TotalSent.Bundles)

		// Cancelling the synchronizer context unblocks the response worker immediately.
		td.sync.cancel()
		done := make(chan struct{})
		go func() {
			td.sync.blocksReqHandler.wg.Wait()
			close(done)
		}()

		select {
		case <-done:
		case <-time.After(3 * time.Second):
			require.FailNow(t, "timed out waiting for cancelled response worker to exit")
		}

		res := bounded.popResponse(t)
		assert.Equal(t, message.ResponseCodeMoreBlocks, res.ResponseCode)
		assert.Equal(t, sid, res.SessionID)
		assert.Equal(t, types.Height(1), res.From)
		assert.Equal(t, [][]byte{wantBlocks[0]}, res.BlocksData)
		assert.Empty(t, bounded.queue)
		assert.Equal(t, int64(1), td.sync.peerSet.GetPeer(pid).Metric.TotalSent.Bundles)
	})

	t.Run("Unrelated sending paths remain non-blocking when queue is full", func(t *testing.T) {
		td := setup(t, nil)
		bounded := newBoundedNetwork(td.network, 2)
		td.sync.network = bounded

		// Fill the bounded queue completely.
		fillerPeer := td.RandPeerID()
		bounded.SendTo([]byte("fill-1"), fillerPeer)
		bounded.SendTo([]byte("fill-2"), fillerPeer)
		require.Len(t, bounded.queue, 2)
		beforeSendTo := bounded.sendToCalls.Load()

		// Rejected blocks request (unknown peer) uses the unchanged non-blocking SendTo path.
		unknownPeer := td.RandPeerID()
		td.receivingNewMessage(td.sync, message.NewBlocksRequestMessage(99, 1, 1), unknownPeer)

		// Hello uses the unchanged non-blocking SendTo path.
		connectedPeer := td.addPeer(t, status.StatusConnected, service.New(service.None))
		td.sync.sayHello(connectedPeer)

		assert.Equal(t, beforeSendTo+2, bounded.sendToCalls.Load())
		assert.Equal(t, int64(2), bounded.dropped.Load())
		assert.Len(t, bounded.queue, 2)
	})
}
