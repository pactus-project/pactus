package network

import (
	"bytes"
	"context"
	"io"
	"sync"

	lp2pcore "github.com/libp2p/go-libp2p/core"
	lp2pnetwork "github.com/libp2p/go-libp2p/core/network"
	lp2ppeer "github.com/libp2p/go-libp2p/core/peer"
	"github.com/pactus-project/gopkg/pipeline"
	"github.com/pactus-project/pactus/util/testsuite"
	"go.uber.org/mock/gomock"
)

type PublishData struct {
	Data   []byte
	Target *lp2pcore.PeerID
}

// FakeNetwork is an in-memory Network for testing, backed by a gomock MockNetwork.
type FakeNetwork struct {
	*MockNetwork
	*testsuite.TestSuite

	lk              sync.RWMutex
	ID              lp2ppeer.ID
	PublishCh       chan PublishData
	EventPipe       pipeline.Pipeline[Event]
	OtherNets       map[lp2ppeer.ID]*FakeNetwork
	StreamSizeLimit int
}

func NewFakeNetwork(ts *testsuite.TestSuite, pid lp2ppeer.ID) *FakeNetwork {
	fake := &FakeNetwork{
		MockNetwork:     NewMockNetwork(ts.MockController()),
		TestSuite:       ts,
		PublishCh:       make(chan PublishData, 100),
		EventPipe:       pipeline.New[Event](context.Background()),
		OtherNets:       make(map[lp2ppeer.ID]*FakeNetwork),
		ID:              pid,
		StreamSizeLimit: DefaultConfig().MaxStreamMessageSize,
	}

	fake.EXPECT().Start().Return(nil).AnyTimes()
	fake.EXPECT().Stop().AnyTimes()
	fake.EXPECT().Protect(gomock.Any(), gomock.Any()).AnyTimes()
	fake.EXPECT().JoinTopic(gomock.Any(), gomock.Any()).Return(nil).AnyTimes()
	fake.EXPECT().SelfID().DoAndReturn(func() lp2ppeer.ID {
		return fake.ID
	}).AnyTimes()
	fake.EXPECT().SendTo(gomock.Any(), gomock.Any()).Do(fake.sendTo).AnyTimes()
	fake.EXPECT().MaxStreamMessageSize().DoAndReturn(func() int {
		return fake.StreamSizeLimit
	}).AnyTimes()
	fake.EXPECT().TrySendTo(gomock.Any(), gomock.Any()).DoAndReturn(fake.trySendTo).AnyTimes()
	fake.EXPECT().SendToContext(gomock.Any(), gomock.Any(), gomock.Any()).DoAndReturn(fake.sendToContext).AnyTimes()
	fake.EXPECT().Broadcast(gomock.Any(), gomock.Any()).Do(fake.broadcast).AnyTimes()
	fake.EXPECT().CloseConnection(gomock.Any()).Do(fake.closeConnection).AnyTimes()
	fake.EXPECT().NumConnectedPeers().DoAndReturn(fake.numOtherNets).AnyTimes()
	fake.EXPECT().NumInbound().DoAndReturn(fake.numOtherNets).AnyTimes()
	fake.EXPECT().NumOutbound().DoAndReturn(fake.numOtherNets).AnyTimes()
	fake.EXPECT().ReachabilityStatus().Return("Unknown").AnyTimes()
	fake.EXPECT().HostAddrs().Return([]string{"localhost"}).AnyTimes()
	fake.EXPECT().Name().Return("pactus").AnyTimes()
	fake.EXPECT().Protocols().Return([]string{"gossip"}).AnyTimes()

	return fake
}

func (fake *FakeNetwork) sendTo(data []byte, pid lp2pcore.PeerID) {
	fake.deliverDirect(data, pid)
	fake.PublishCh <- PublishData{Data: data, Target: &pid}
}

func (fake *FakeNetwork) deliverDirect(data []byte, pid lp2pcore.PeerID) {
	fake.lk.RLock()
	net, exists := fake.OtherNets[pid]
	fake.lk.RUnlock()

	if exists {
		event := &StreamMessage{
			From:   fake.ID,
			Reader: io.NopCloser(bytes.NewReader(data)),
		}

		net.EventPipe.Send(event)
	}
}

func (fake *FakeNetwork) trySendTo(data []byte, pid lp2pcore.PeerID) error {
	select {
	case fake.PublishCh <- PublishData{
		Data:   data,
		Target: &pid,
	}:
	default:
		return ErrSendQueueFull
	}

	fake.deliverDirect(data, pid)

	return nil
}

func (fake *FakeNetwork) sendToContext(ctx context.Context, data []byte, pid lp2pcore.PeerID) error {
	if err := ctx.Err(); err != nil {
		return err
	}

	select {
	case <-ctx.Done():
		return ctx.Err()
	case fake.PublishCh <- PublishData{
		Data:   data,
		Target: &pid,
	}:
	}

	fake.deliverDirect(data, pid)

	return nil
}

func (fake *FakeNetwork) broadcast(data []byte, _ TopicID) {
	fake.lk.RLock()
	defer fake.lk.RUnlock()

	for _, net := range fake.OtherNets {
		if net.ID == fake.ID {
			continue
		}

		// Broadcast message
		event := &GossipMessage{
			From: fake.ID,
			Data: data,
		}
		net.EventPipe.Send(event)
	}

	fake.PublishCh <- PublishData{
		Data:   data,
		Target: nil, // Send to all
	}
}

func (fake *FakeNetwork) closeConnection(pid lp2ppeer.ID) {
	fake.lk.Lock()
	defer fake.lk.Unlock()

	delete(fake.OtherNets, pid)
}

func (fake *FakeNetwork) numOtherNets() int {
	fake.lk.RLock()
	defer fake.lk.RUnlock()

	return len(fake.OtherNets)
}

func (fake *FakeNetwork) IsClosed(pid lp2ppeer.ID) bool {
	fake.lk.RLock()
	defer fake.lk.RUnlock()

	_, exists := fake.OtherNets[pid]

	return !exists
}

func (fake *FakeNetwork) AddAnotherNetwork(otherNet *FakeNetwork, direction lp2pnetwork.Direction) {
	fake.lk.Lock()
	defer fake.lk.Unlock()

	fake.OtherNets[otherNet.ID] = otherNet

	fake.EventPipe.Send(&ConnectEvent{
		PeerID:        otherNet.ID,
		RemoteAddress: fake.RandMultiAddress(),
		Direction:     direction,
	})

	fake.EventPipe.Send(&ProtocolsEvents{
		PeerID:    otherNet.ID,
		Protocols: []string{"protocol-1", "protocol-2"},
	})
}
