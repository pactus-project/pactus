package grpc

import (
	"errors"
	"testing"

	"github.com/pactus-project/pactus/state"
	"github.com/pactus-project/pactus/store"
	"github.com/pactus-project/pactus/util/testsuite"
	pactus "github.com/pactus-project/pactus/www/grpc/gen/go"
	"github.com/stretchr/testify/require"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// GetAccount reports "not found" only for store.ErrNotFound.
// A remote wallet counts a missing account as zero, so any other store error
// must not look like one.
func TestGetAccountStoreErrors(t *testing.T) {
	ts := testsuite.NewTestSuite(t)
	mockState := state.NewMockState(ts.MockController())
	server := newBlockchainServer(&Server{state: mockState})
	addr := ts.RandAccAddress()
	req := &pactus.GetAccountRequest{Address: addr.String()}

	mockState.EXPECT().AccountByAddress(addr).Return(nil, errors.New("disk failure"))
	_, err := server.GetAccount(t.Context(), req)
	require.Equal(t, codes.Internal, status.Code(err))

	mockState.EXPECT().AccountByAddress(addr).Return(nil, store.ErrNotFound)
	_, err = server.GetAccount(t.Context(), req)
	require.Equal(t, codes.NotFound, status.Code(err))
}
