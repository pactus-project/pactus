package sync

import (
	"bytes"
	"fmt"
	"testing"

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
