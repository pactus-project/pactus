package jsonrpc_test

import (
	"bytes"
	"encoding/json"
	"fmt"
	"net/http"
	"testing"

	"github.com/pactus-project/pactus/util/testsuite"
	"github.com/pactus-project/pactus/www/grpc"
	"github.com/pactus-project/pactus/www/grpc/fake"
	"github.com/pactus-project/pactus/www/guard"
	"github.com/pactus-project/pactus/www/jsonrpc"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

type testData struct {
	*testsuite.TestSuite

	gRPCServer    *fake.FakeGRPCServer
	jsonrpcServer *jsonrpc.Server
}

func setup(t *testing.T) *testData {
	t.Helper()

	return setupWithAccess(t, "", nil)
}

func setupWithAccess(t *testing.T, basicAuth string, origins []string) *testData {
	t.Helper()

	ts := testsuite.NewTestSuite(t)

	// Resetting http handlers in golang for unit testing:
	// https://stackoverflow.com/questions/40786526/resetting-http-handlers-in-golang-for-unit-testing
	//
	http.DefaultServeMux = new(http.ServeMux)

	grpcConf := &grpc.Config{
		BasicAuth: basicAuth,
		Enable:    true,
		Listen:    "[::]:0",
	}
	httpConf := &jsonrpc.Config{
		Origins: origins,
		Enable:  true,
		Listen:  "[::]:0",
	}
	gRPCServer := fake.NewFakeGRPCServer(t, ts, grpcConf)
	require.NoError(t, gRPCServer.Server.StartServer())

	jsonrpcServer := jsonrpc.NewServer(t.Context(), httpConf)
	require.NoError(t, jsonrpcServer.StartServer(gRPCServer.Server.Address()))

	t.Cleanup(func() {
		jsonrpcServer.StopServer()
	})

	return &testData{
		TestSuite: ts,

		gRPCServer:    gRPCServer,
		jsonrpcServer: jsonrpcServer,
	}
}

func TestBlockchainInfo(t *testing.T) {
	td := setup(t)

	requestBody, err := json.Marshal(map[string]any{
		"jsonrpc": "2.0",
		"id":      "1",
		"method":  "pactus.blockchain.get_blockchain_info",
		"params":  map[string]any{},
	})
	require.NoError(t, err)

	req, err := http.NewRequestWithContext(
		t.Context(), http.MethodPost,
		"http://"+td.jsonrpcServer.Address(),
		bytes.NewBuffer(requestBody),
	)
	require.NoError(t, err)
	req.Header.Set("Content-Type", "application/json")

	resp, err := http.DefaultClient.Do(req)
	require.NoError(t, err)
	defer func() {
		_ = resp.Body.Close()
	}()

	var response map[string]any
	err = json.NewDecoder(resp.Body).Decode(&response)
	require.NoError(t, err)

	result, ok := response["result"].(map[string]any)
	require.True(t, ok)

	fmt.Println(result)

	fakeState := td.gRPCServer.FakeState

	// Zero-value fields are omitted from the JSON response due to omitempty.
	_, hasLastBlockHeight := result["last_block_height"]
	assert.False(t, hasLastBlockHeight, "last_block_height should be omitted (value is 0)")

	assert.Equal(t, fakeState.LastBlockHash().String(), result["last_block_hash"])
	assert.InEpsilon(t, float64(fakeState.LastBlockTime().Unix()), result["last_block_time"], 0)

	_, hasPruningHeight := result["pruning_height"]
	assert.False(t, hasPruningHeight, "pruning_height should be omitted (value is 0)")

	_, hasIsPruned := result["is_pruned"]
	assert.False(t, hasIsPruned, "is_pruned should be omitted (value is false)")
}

// The front server checks the requests before the JSON-RPC library sees them.
func TestRequestGuard(t *testing.T) {
	td := setup(t)

	body := []byte(`{"jsonrpc":"2.0","id":"1","method":"pactus.blockchain.get_blockchain_info","params":{}}`)
	post := func(contentType string, data []byte) int {
		req, err := http.NewRequestWithContext(t.Context(), http.MethodPost,
			"http://"+td.jsonrpcServer.Address(), bytes.NewReader(data))
		require.NoError(t, err)
		req.Header.Set("Content-Type", contentType)

		res, err := http.DefaultClient.Do(req)
		require.NoError(t, err)
		defer func() { _ = res.Body.Close() }()

		return res.StatusCode
	}

	// A web page can send a text/plain request without a CORS preflight.
	assert.Equal(t, http.StatusUnsupportedMediaType, post("text/plain", body))

	// A body larger than what the gRPC server accepts is not read in full.
	assert.Equal(t, http.StatusRequestEntityTooLarge,
		post("application/json", bytes.Repeat([]byte(" "), guard.MaxRequestBodySize+1)))
}

func TestBasicAuthAndCORS(t *testing.T) {
	type rpcError struct {
		Code    int    `json:"code"`
		Message string `json:"message"`
	}

	const (
		missingAuth = "failed to extract basic auth from header"
		invalidAuth = "username or password is invalid"
		auth        = "user:$2y$10$5Kjd955BDWLouqckHzBjKuCF6hFOUD61lhm8QpjDVHTUwMIrYUdq2"
		allowed     = "https://allowed.example"
		denied      = "https://denied.example"
		body        = `{"jsonrpc":"2.0","id":"1","method":"pactus.blockchain.get_blockchain_info","params":{}}`
	)
	origins := []string{allowed}
	tests := []struct {
		name          string
		basicAuth     string
		origins       []string
		password      string
		origin        string
		wantAuthError string
	}{
		// With auth disabled, the server ignores credentials even when supplied.
		{"NoAuth/NoCORS/Missing", "", nil, "", "", ""},
		{"NoAuth/NoCORS/Supplied", "", nil, "password", "", ""},
		{"Auth/NoCORS/Missing", auth, nil, "", "", missingAuth},
		{"Auth/NoCORS/Valid", auth, nil, "password", "", ""},
		{"Auth/NoCORS/Invalid", auth, nil, "wrong", "", invalidAuth},
		{"NoAuth/Disallowed/Missing", "", origins, "", denied, ""},
		{"NoAuth/Allowed/Missing", "", origins, "", allowed, ""},
		{"Auth/Allowed/Missing", auth, origins, "", allowed, missingAuth},
		{"Auth/Allowed/Valid", auth, origins, "password", allowed, ""},
		{"Auth/Disallowed/Valid", auth, origins, "password", denied, ""},
		{"Auth/Allowed/Invalid", auth, origins, "wrong", allowed, invalidAuth},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			td := setupWithAccess(t, tt.basicAuth, tt.origins)
			req, err := http.NewRequestWithContext(t.Context(), http.MethodPost,
				"http://"+td.jsonrpcServer.Address(), bytes.NewBufferString(body))
			require.NoError(t, err)
			req.Header.Set("Content-Type", "application/json")
			if tt.password != "" {
				req.SetBasicAuth("user", tt.password)
			}
			if tt.origin != "" {
				req.Header.Set("Origin", tt.origin)
			}

			resp, err := http.DefaultClient.Do(req)
			require.NoError(t, err)
			defer func() { _ = resp.Body.Close() }()

			// The gateway still handles disallowed POSTs. Browsers block access
			// to the response when the allow-origin header is absent.
			if tt.origin == allowed {
				assert.Equal(t, allowed, resp.Header.Get("Access-Control-Allow-Origin"))
			} else {
				assert.Empty(t, resp.Header.Values("Access-Control-Allow-Origin"))
			}

			var response struct {
				Result map[string]any `json:"result"`
				Error  *rpcError      `json:"error"`
			}
			require.NoError(t, json.NewDecoder(resp.Body).Decode(&response))
			if tt.wantAuthError != "" {
				require.NotNil(t, response.Error)
				assert.Equal(t, -32098, response.Error.Code)
				assert.Equal(t, "rpc error: code = Unauthenticated desc = "+tt.wantAuthError, response.Error.Message)
				assert.Nil(t, response.Result)

				return
			}

			require.Nil(t, response.Error)
			assert.Equal(t, td.gRPCServer.FakeState.LastBlockHash().String(), response.Result["last_block_hash"])
		})
	}
}
