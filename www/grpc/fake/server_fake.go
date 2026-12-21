package fake

import (
	"testing"

	"github.com/pactus-project/pactus/consensus"
	consmgr "github.com/pactus-project/pactus/consensus/manager"
	"github.com/pactus-project/pactus/network"
	"github.com/pactus-project/pactus/state"
	"github.com/pactus-project/pactus/sync"
	"github.com/pactus-project/pactus/types/validator"
	"github.com/pactus-project/pactus/util"
	"github.com/pactus-project/pactus/util/testsuite"
	wltmgr "github.com/pactus-project/pactus/wallet/manager"
	"github.com/pactus-project/pactus/www/grpc"
	"github.com/pactus-project/pactus/www/zmq"
)

type FakeGRPCServer struct {
	FakeState     *state.FakeState
	FakeSync      *sync.FakeSync
	FakeCons      *consensus.FakeConsensus
	FakeConsMgr   *consmgr.FakeConsensusManager
	FakeWalletMgr *wltmgr.FakeWalletManager
	Server        *grpc.Server

	consInstances []consensus.ConsensusReader
}

// SetConsensusInstances overrides the consensus instances that the fake
// consensus manager reports. By default, only a single instance is registered.
func (s *FakeGRPCServer) SetConsensusInstances(instances []consensus.ConsensusReader) {
	s.consInstances = instances
}

func NewFakeGRPCServer(t *testing.T, ts *testsuite.TestSuite, conf *grpc.Config) *FakeGRPCServer {
	t.Helper()

	// for saving test wallets in temp directory
	t.Chdir(util.TempDirPath())

	fakeState := state.NewFakeState(ts)
	fakeNetwork := network.NewFakeNetwork(ts, ts.RandPeerID())
	fakeSync := sync.NewFakeSync(ts)
	fakeConsMgr := consmgr.NewFakeConsensusManager(ts)
	fakeCons := consensus.NewFakeConsensus(ts)
	fakeWalletMgr := wltmgr.NewFakeWalletManager(ts)

	fakeState.FakeCommittee.FakeValidators = []*validator.Validator{
		ts.GenerateTestValidator(),
		ts.GenerateTestValidator(),
		ts.GenerateTestValidator(),
		ts.GenerateTestValidator(),
	}

	pub, _ := ts.RandBLSKeyPair()
	fakeCons.EXPECT().ConsensusKey().Return(pub).AnyTimes()

	fakeGRPCServer := &FakeGRPCServer{
		FakeState:     fakeState,
		FakeSync:      fakeSync,
		FakeCons:      fakeCons,
		FakeConsMgr:   fakeConsMgr,
		FakeWalletMgr: fakeWalletMgr,
	}
	fakeGRPCServer.consInstances = []consensus.ConsensusReader{fakeCons}

	fakeConsMgr.EXPECT().Instances().DoAndReturn(
		func() []consensus.ConsensusReader {
			return fakeGRPCServer.consInstances
		},
	).AnyTimes()

	zmqPublishers := []zmq.Publisher{
		zmq.MockingPublisher("zmq_address", "zmq_topic", 100),
	}

	server := grpc.NewServer(
		t.Context(), conf,
		fakeState, fakeSync, fakeNetwork, fakeConsMgr,
		fakeWalletMgr, zmqPublishers,
	)

	t.Cleanup(func() {
		server.StopServer()
	})

	fakeGRPCServer.Server = server

	return fakeGRPCServer
}
