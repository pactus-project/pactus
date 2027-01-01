package grpc

import (
	"context"
	"encoding/hex"
	"errors"

	consmgr "github.com/pactus-project/pactus/consensus/manager"
	"github.com/pactus-project/pactus/crypto"
	"github.com/pactus-project/pactus/crypto/hash"
	"github.com/pactus-project/pactus/store"
	"github.com/pactus-project/pactus/types"
	"github.com/pactus-project/pactus/types/account"
	"github.com/pactus-project/pactus/types/tx/payload"
	"github.com/pactus-project/pactus/types/validator"
	"github.com/pactus-project/pactus/types/vote"
	pactus "github.com/pactus-project/pactus/www/grpc/gen/go"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

type blockchainServer struct {
	*Server
}

func newBlockchainServer(server *Server) *blockchainServer {
	return &blockchainServer{
		Server: server,
	}
}

func (s *blockchainServer) GetBlockchainInfo(_ context.Context,
	_ *pactus.GetBlockchainInfoRequest,
) (*pactus.GetBlockchainInfoResponse, error) {
	chainInfo := s.state.ChainInfo()

	inCommittee := false
	committeeVals := s.state.CommitteeValidators()
	for _, cons := range s.consMgr.Instances() {
		for _, val := range committeeVals {
			if cons.ConsensusKey().EqualsTo(val.PublicKey()) {
				inCommittee = true

				break
			}
		}
	}

	return &pactus.GetBlockchainInfoResponse{
		LastBlockHeight:  uint32(chainInfo.LastBlockHeight),
		LastBlockHash:    chainInfo.LastBlockHash.String(),
		LastBlockTime:    chainInfo.LastBlockTime.Unix(),
		TotalAccounts:    chainInfo.TotalAccounts,
		TotalValidators:  chainInfo.TotalValidators,
		ActiveValidators: chainInfo.ActiveValidators,
		AverageScore:     chainInfo.AverageScore,
		TotalPower:       chainInfo.TotalPower,
		CommitteePower:   chainInfo.CommitteePower,
		CommitteeSize:    int32(chainInfo.CommitteeSize),
		IsPruned:         chainInfo.IsPruned,
		PruningHeight:    uint32(chainInfo.PruningHeight),
		InCommittee:      inCommittee,
		ChainType:        pactus.ChainType(chainInfo.ChainType),
		SyncProgress:     chainInfo.SyncProgress,
		BlocksLeft:       chainInfo.BlocksLeft,
	}, nil
}

func (s *blockchainServer) GetCommitteeInfo(_ context.Context,
	_ *pactus.GetCommitteeInfoRequest,
) (*pactus.GetCommitteeInfoResponse, error) {
	info := s.state.CommitteeInfo()
	valInfos := make([]*pactus.ValidatorInfo, 0, len(info.Validators))
	for _, val := range info.Validators {
		valInfos = append(valInfos, s.validatorToProto(val))
	}
	protocolVersions := make(map[int32]float64)
	for k, v := range info.ProtocolVersions {
		protocolVersions[int32(k)] = v
	}

	return &pactus.GetCommitteeInfoResponse{
		Validators:       valInfos,
		ProtocolVersions: protocolVersions,
		CommitteePower:   info.CommitteePower,
		CommitteeSize:    int32(len(info.Validators)),
		TotalPower:       info.TotalPower,
	}, nil
}

func (s *blockchainServer) GetConsensusInfo(_ context.Context,
	_ *pactus.GetConsensusInfoRequest,
) (*pactus.GetConsensusInfoResponse, error) {
	consInstances := s.consMgr.Instances()
	instances := make([]*pactus.ConsensusInfo, 0, len(consInstances))

	for _, cons := range consInstances {
		height, round := cons.HeightRound()
		votes := cons.AllVotes()
		voteInfos := make([]*pactus.VoteInfo, 0, len(votes))
		for _, v := range votes {
			voteInfos = append(voteInfos, s.voteToProto(v))
		}

		instances = append(instances,
			&pactus.ConsensusInfo{
				Address: cons.ConsensusKey().ValidatorAddress().String(),
				Active:  cons.IsActive(),
				Height:  uint32(height),
				Round:   int32(round),
				Votes:   voteInfos,
			})
	}

	var proposalInfo *pactus.ProposalInfo
	prop := s.consMgr.Proposal()
	if prop != nil {
		var blockData string
		data, err := prop.Block().Bytes()
		if err != nil {
			return nil, status.Error(codes.Internal, err.Error())
		}
		blockData = hex.EncodeToString(data)

		proposalInfo = &pactus.ProposalInfo{
			Height:    uint32(prop.Height()),
			Round:     int32(prop.Round()),
			BlockData: blockData,
			Signature: prop.Signature().String(),
		}
	}

	return &pactus.GetConsensusInfoResponse{
		Instances: instances,
		Proposal:  proposalInfo,
		Observed:  observedToProto(s.consMgr.Observation()),
	}, nil
}

func (s *blockchainServer) GetBlockHash(_ context.Context,
	req *pactus.GetBlockHashRequest,
) (*pactus.GetBlockHashResponse, error) {
	height := req.GetHeight()
	h := s.state.BlockHash(types.Height(height))
	if h.IsUndef() {
		return nil, status.Errorf(codes.NotFound, "block not found with this height")
	}

	return &pactus.GetBlockHashResponse{
		Hash: h.String(),
	}, nil
}

func (s *blockchainServer) GetBlockHeight(_ context.Context,
	req *pactus.GetBlockHeightRequest,
) (*pactus.GetBlockHeightResponse, error) {
	h, err := hash.FromString(req.GetHash())
	if err != nil {
		return nil, status.Errorf(codes.InvalidArgument, "invalid hash: %v", err)
	}
	height, err := s.state.BlockHeight(h)
	if err != nil {
		if errors.Is(err, store.ErrNotFound) {
			return nil, status.Errorf(codes.NotFound, "block not found with this hash")
		}

		return nil, status.Errorf(codes.Internal, "unable to read the block height: %v", err)
	}

	return &pactus.GetBlockHeightResponse{
		Height: uint32(height),
	}, nil
}

func (s *blockchainServer) GetBlock(_ context.Context,
	req *pactus.GetBlockRequest,
) (*pactus.GetBlockResponse, error) {
	height := req.GetHeight()
	cBlk, err := s.state.CommittedBlock(types.Height(height))
	if err != nil {
		return nil, status.Errorf(codes.NotFound, "block not found")
	}
	res := &pactus.GetBlockResponse{
		Height: uint32(cBlk.Height),
		Hash:   cBlk.BlockHash.String(),
	}

	switch req.Verbosity {
	case pactus.BlockVerbosity_BLOCK_VERBOSITY_DATA:
		res.Data = hex.EncodeToString(cBlk.Data)

	case pactus.BlockVerbosity_BLOCK_VERBOSITY_INFO,
		pactus.BlockVerbosity_BLOCK_VERBOSITY_TRANSACTIONS:
		block, err := cBlk.ToBlock()
		if err != nil {
			return nil, status.Error(codes.Internal, err.Error())
		}
		blockTime := block.Header().UnixTime()
		seed := block.Header().SortitionSeed()
		cert := block.PrevCertificate()
		var prevCert *pactus.CertificateInfo

		if cert != nil {
			committers := make([]int32, len(cert.Committers()))
			for i, n := range cert.Committers() {
				committers[i] = n
			}
			absentees := make([]int32, len(cert.Absentees()))
			for i, n := range cert.Absentees() {
				absentees[i] = n
			}
			prevCert = &pactus.CertificateInfo{
				Hash:       cert.Hash().String(),
				Round:      int32(cert.Round()),
				Committers: committers,
				Absentees:  absentees,
				Signature:  cert.Signature().String(),
			}
		}
		header := &pactus.BlockHeaderInfo{
			Version:         int32(block.Header().Version()),
			PrevBlockHash:   block.Header().PrevBlockHash().String(),
			StateRoot:       block.Header().StateRoot().String(),
			SortitionSeed:   hex.EncodeToString(seed[:]),
			ProposerAddress: block.Header().ProposerAddress().String(),
		}

		lastBlockHeight := s.state.LastBlockHeight()
		confirmations := confirmationsOf(lastBlockHeight, cBlk.Height)
		trxs := make([]*pactus.TransactionInfo, 0, block.Transactions().Len())
		for _, trx := range block.Transactions() {
			if req.Verbosity == pactus.BlockVerbosity_BLOCK_VERBOSITY_INFO {
				data, _ := trx.Bytes()
				trxs = append(trxs, &pactus.TransactionInfo{
					Id:   trx.ID().String(),
					Data: hex.EncodeToString(data),
				})
			} else {
				trxs = append(trxs, transactionToProto(trx, cBlk.Height, confirmations))
			}
		}

		res.BlockTime = blockTime
		res.Header = header
		res.Txs = trxs
		res.PrevCert = prevCert
	}

	return res, nil
}

func (s *blockchainServer) GetAccount(_ context.Context,
	req *pactus.GetAccountRequest,
) (*pactus.GetAccountResponse, error) {
	addr, err := crypto.AddressFromString(req.Address)
	if err != nil {
		return nil, status.Errorf(codes.InvalidArgument, "invalid address: %v", err)
	}
	acc, err := s.state.AccountByAddress(addr)
	if err != nil {
		if errors.Is(err, store.ErrNotFound) {
			return nil, status.Errorf(codes.NotFound, "account not found")
		}

		return nil, status.Errorf(codes.Internal, "unable to read account: %v", err)
	}
	res := &pactus.GetAccountResponse{
		Account: s.accountToProto(addr, acc),
	}

	return res, nil
}

func (s *blockchainServer) GetAnchor(_ context.Context,
	req *pactus.GetAnchorRequest,
) (*pactus.GetAnchorResponse, error) {
	addr, err := crypto.AddressFromString(req.Address)
	if err != nil {
		return nil, status.Errorf(codes.InvalidArgument, "invalid address: %v", err)
	}

	// PIP-50: an anchor is found iff the account exists and holds one. Validators
	// and the treasury can never hold one, so they are simply not found.
	if !payload.IsAnchorOwner(addr) {
		return &pactus.GetAnchorResponse{
			Found:   false,
			Address: addr.String(),
		}, nil
	}

	acc, err := s.state.AccountByAddress(addr)
	if err != nil && !errors.Is(err, store.ErrNotFound) {
		return nil, status.Errorf(codes.Internal, "unable to read account: %v", err)
	}
	if acc == nil || !acc.HasAnchor() {
		return &pactus.GetAnchorResponse{
			Found:   false,
			Address: addr.String(),
		}, nil
	}

	return &pactus.GetAnchorResponse{
		Found:   true,
		Address: addr.String(),
		Anchor:  anchorToProto(acc),
	}, nil
}

func (s *blockchainServer) ListAnchors(_ context.Context,
	req *pactus.ListAnchorsRequest,
) (*pactus.ListAnchorsResponse, error) {
	const (
		defaultPage uint32 = 20
		maxPage     uint32 = 100
	)
	if req.Count > maxPage {
		return nil, status.Errorf(codes.InvalidArgument, "count must be at most %d", maxPage)
	}

	count := req.Count
	if count == 0 {
		count = defaultPage
	}

	listed, total := s.state.ListAnchors(req.Skip, count)
	items := make([]*pactus.AnchorListItem, 0, len(listed))
	for _, item := range listed {
		items = append(items, &pactus.AnchorListItem{
			Address: item.Address.String(),
			Anchor:  anchorToProto(item.Account),
		})
	}

	return &pactus.ListAnchorsResponse{
		Items: items,
		Total: total,
	}, nil
}

func (s *blockchainServer) GetValidatorByNumber(_ context.Context,
	req *pactus.GetValidatorByNumberRequest,
) (*pactus.GetValidatorResponse, error) {
	val, err := s.state.ValidatorByNumber(req.Number)
	if err != nil {
		return nil, status.Errorf(codes.NotFound, "validator not found")
	}

	return &pactus.GetValidatorResponse{
		Validator: s.validatorToProto(val),
	}, nil
}

func (s *blockchainServer) GetValidator(_ context.Context,
	req *pactus.GetValidatorRequest,
) (*pactus.GetValidatorResponse, error) {
	addr, err := crypto.AddressFromString(req.Address)
	if err != nil {
		return nil, status.Errorf(codes.InvalidArgument, "invalid validator address: %v", err.Error())
	}
	val, err := s.state.ValidatorByAddress(addr)
	if err != nil {
		return nil, status.Errorf(codes.NotFound, "validator not found")
	}

	return &pactus.GetValidatorResponse{
		Validator: s.validatorToProto(val),
	}, nil
}

func (s *blockchainServer) GetValidatorAddresses(_ context.Context,
	_ *pactus.GetValidatorAddressesRequest,
) (*pactus.GetValidatorAddressesResponse, error) {
	addresses := s.state.ValidatorAddresses()
	addressesPB := make([]string, 0, len(addresses))
	for _, address := range addresses {
		addressesPB = append(addressesPB, address.String())
	}

	return &pactus.GetValidatorAddressesResponse{Addresses: addressesPB}, nil
}

func (s *blockchainServer) GetPublicKey(_ context.Context,
	req *pactus.GetPublicKeyRequest,
) (*pactus.GetPublicKeyResponse, error) {
	addr, err := crypto.AddressFromString(req.Address)
	if err != nil {
		return nil, status.Errorf(codes.InvalidArgument, "invalid account address: %v", err.Error())
	}

	publicKey, err := s.state.PublicKey(addr)
	if err != nil {
		return nil, status.Errorf(codes.NotFound, "public key not found")
	}

	return &pactus.GetPublicKeyResponse{PublicKey: publicKey.String()}, nil
}

func (s *blockchainServer) GetTxPoolContent(_ context.Context,
	req *pactus.GetTxPoolContentRequest,
) (*pactus.GetTxPoolContentResponse, error) {
	result := make([]*pactus.TransactionInfo, 0)

	for _, t := range s.state.AllPendingTxs() {
		if req.PayloadType == pactus.PayloadType_PAYLOAD_TYPE_UNSPECIFIED ||
			req.PayloadType == pactus.PayloadType(t.Payload().Type()) {
			result = append(result, transactionToProto(t, 0, 0))
		}
	}

	return &pactus.GetTxPoolContentResponse{
		Txs: result,
	}, nil
}

func (s *blockchainServer) validatorToProto(val *validator.Validator) *pactus.ValidatorInfo {
	data, _ := val.Bytes()

	isDelegated := val.IsDelegated()
	var delegateOwner string
	var delegateShare int64
	var delegateExpiry uint32
	if isDelegated {
		// For non-delegated validators these fields are left empty/zero.
		// This makes the response consistent with the intent of PIP-49 delegation.
		delegateOwner = val.DelegateOwner().String()
		delegateShare = val.DelegateShare().ToNanoPAC()
		delegateExpiry = uint32(val.DelegateExpiry())
	}

	return &pactus.ValidatorInfo{
		Hash:                val.Hash().String(),
		Data:                hex.EncodeToString(data),
		PublicKey:           val.PublicKey().String(),
		Address:             val.Address().String(),
		Number:              val.Number(),
		Stake:               val.Stake().ToNanoPAC(),
		LastBondingHeight:   uint32(val.LastBondingHeight()),
		LastSortitionHeight: uint32(val.LastSortitionHeight()),
		UnbondingHeight:     uint32(val.UnbondingHeight()),
		AvailabilityScore:   s.state.AvailabilityScore(val.Number()),
		ProtocolVersion:     int32(val.ProtocolVersion()),
		IsDelegated:         isDelegated,
		DelegateOwner:       delegateOwner,
		DelegateShare:       delegateShare,
		DelegateExpiry:      delegateExpiry,
	}
}

func (*blockchainServer) accountToProto(addr crypto.Address, acc *account.Account) *pactus.AccountInfo {
	data, _ := acc.Bytes()

	return &pactus.AccountInfo{
		Hash:    acc.Hash().String(),
		Data:    hex.EncodeToString(data),
		Number:  acc.Number(),
		Balance: acc.Balance().ToNanoPAC(),
		Address: addr.String(),
		Anchor:  anchorToProto(acc),
	}
}

func anchorToProto(acc *account.Account) *pactus.AnchorInfo {
	if !acc.HasAnchor() {
		return nil
	}

	return &pactus.AnchorInfo{
		RootHash:        acc.RootHash(),
		ManifestUri:     acc.ManifestURI(),
		AnchorType:      uint32(acc.AnchorType()),
		LockedDeposit:   acc.LockedDeposit().ToNanoPAC(),
		CreatedAtHeight: uint32(acc.CreatedAtHeight()),
		CreatedAtTime:   acc.CreatedAtTime(),
		UpdatedAtHeight: uint32(acc.UpdatedAtHeight()),
		UpdatedAtTime:   acc.UpdatedAtTime(),
	}
}

// observedToProto converts what the consensus observer saw, or returns nil when
// the observer is off or a local validator is in the committee.
func observedToProto(obs *consmgr.Observation) *pactus.ObservedConsensusInfo {
	if obs == nil {
		return nil
	}

	votes := make([]*pactus.VoteInfo, 0, len(obs.Votes))
	for _, vte := range obs.Votes {
		votes = append(votes, &pactus.VoteInfo{
			Type:      pactus.VoteType(vte.Type),
			Voter:     vte.Signer.String(),
			BlockHash: vte.BlockHash.String(),
			Round:     int32(vte.Round),
			CpRound:   int32(vte.CPRound),
			CpValue:   int32(vte.CPValue),
		})
	}

	tallies := make([]*pactus.VoteTally, 0, len(obs.Tallies))
	for _, tally := range obs.Tallies {
		tallies = append(tallies, &pactus.VoteTally{
			Type:      pactus.VoteType(tally.Type),
			Round:     int32(tally.Round),
			CpRound:   int32(tally.CPRound),
			CpValue:   int32(tally.CPValue),
			BlockHash: tally.BlockHash.String(),
			Votes:     int32(tally.Votes),
			Power:     tally.Power,
		})
	}

	proposals := make([]*pactus.ObservedProposalInfo, 0, len(obs.Proposals))
	for _, prop := range obs.Proposals {
		proposals = append(proposals, &pactus.ObservedProposalInfo{
			Round:     int32(prop.Round),
			BlockHash: prop.BlockHash.String(),
			Proposer:  prop.Proposer.String(),
		})
	}

	return &pactus.ObservedConsensusInfo{
		Height:     uint32(obs.Height),
		TotalPower: obs.TotalPower,
		Votes:      votes,
		Tallies:    tallies,
		Proposals:  proposals,
		Dropped:    obs.Dropped,
	}
}

func (*blockchainServer) voteToProto(vte *vote.Vote) *pactus.VoteInfo {
	cpRound := int32(0)
	cpValue := int32(0)
	if vte.IsCPVote() {
		cpRound = int32(vte.CPRound())
		cpValue = int32(vte.CPValue())
	}

	return &pactus.VoteInfo{
		Type:      pactus.VoteType(vte.Type()),
		Voter:     vte.Signer().String(),
		BlockHash: vte.BlockHash().String(),
		Round:     int32(vte.Round()),
		CpRound:   cpRound,
		CpValue:   cpValue,
	}
}
