package sync

import (
	"time"

	"github.com/pactus-project/pactus/crypto/bls"
	"github.com/pactus-project/pactus/sync/peerset"
	"github.com/pactus-project/pactus/sync/peerset/peer"
	"github.com/pactus-project/pactus/sync/peerset/peer/service"
	"github.com/pactus-project/pactus/util/testsuite"
	"github.com/pactus-project/pactus/version"
)

type FakeSync struct {
	*MockSynchronizer

	FakeID       peer.ID
	FakePeerSet  *peerset.PeerSet
	FakeServices service.Services
}

func NewFakeSync(ts *testsuite.TestSuite) *FakeSync {
	peerSet := peerset.NewPeerSet(1 * time.Second)
	pub1, _ := ts.RandBLSKeyPair()
	pub2, _ := ts.RandBLSKeyPair()
	pid1 := ts.RandPeerID()
	pid2 := ts.RandPeerID()
	peerSet.UpdateInfo(
		pid1,
		"test-peer-1",
		version.NodeAgent.String(),
		[]*bls.PublicKey{pub1},
		service.New(service.FullNode),
	)
	peerSet.UpdateHeight(pid1, ts.RandHeight(), ts.RandHash())

	peerSet.UpdateInfo(
		pid2,
		"test-peer-2",
		version.NodeAgent.String(),
		[]*bls.PublicKey{pub2},
		service.New(service.None),
	)
	peerSet.UpdateHeight(pid1, ts.RandHeight(), ts.RandHash())

	fake := &FakeSync{
		MockSynchronizer: NewMockSynchronizer(ts.MockController()),
		FakeID:           ts.RandPeerID(),
		FakePeerSet:      peerSet,
		FakeServices:     service.New(),
	}

	fake.EXPECT().Start().Return(nil).AnyTimes()
	fake.EXPECT().Stop().AnyTimes()
	fake.EXPECT().SelfID().DoAndReturn(func() peer.ID {
		return fake.FakeID
	}).AnyTimes()
	fake.EXPECT().Moniker().Return("test-moniker").AnyTimes()
	fake.EXPECT().PeerSet().DoAndReturn(func() *peerset.PeerSet {
		return fake.FakePeerSet
	}).AnyTimes()
	fake.EXPECT().Services().DoAndReturn(func() service.Services {
		return fake.FakeServices
	}).AnyTimes()
	fake.EXPECT().ClockOffset().Return(1*time.Second, nil).AnyTimes()
	fake.EXPECT().IsClockOutOfSync().Return(false).AnyTimes()

	return fake
}
