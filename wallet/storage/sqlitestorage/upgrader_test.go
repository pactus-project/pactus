package sqlitestorage

import (
	"strconv"
	"testing"

	"github.com/pactus-project/pactus/genesis"
	"github.com/pactus-project/pactus/util"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func openTestStorage(t *testing.T, dir string) (*Storage, error) {
	t.Helper()

	tempPath := util.TempDirPath()
	err := util.CopyDirectory(dir, tempPath)
	require.NoError(t, err)

	return Open(t.Context(), tempPath)
}

func TestUnsupportedWallet(t *testing.T) {
	td := setup(t)
	futureVersion := VersionLatest + 1
	require.NoError(t, td.storage.updateWalletEntry(keyVersion, strconv.Itoa(futureVersion)))
	require.NoError(t, td.storage.Close())

	_, err := Open(t.Context(), td.storage.path)
	require.ErrorIs(t, err, UnsupportedVersionError{
		WalletVersion:    futureVersion,
		SupportedVersion: VersionLatest,
	})
}

// TestUpgrade ensures that old JSON wallets can be safely upgraded to the latest version.
// Encryption parameters are intentionally reduced to speed up the test.
func TestUpgrade(t *testing.T) {
	t.Run("Upgrade Wallet From Version 1", func(t *testing.T) {
		// This test ensures that wallet supports Secp256k1.
		strg, err := openTestStorage(t, "./testdata/wallet_version_1")
		require.NoError(t, err)

		assert.Equal(t, VersionLatest, strg.WalletInfo().Version)

		infos := strg.AllAddresses()
		for _, info := range infos {
			assert.NotEmpty(t, info.PublicKey)
		}
	})

	t.Run("Upgrade Wallet From Version 2", func(t *testing.T) {
		strg, err := openTestStorage(t, "./testdata/wallet_version_2")
		require.NoError(t, err)
		t.Cleanup(func() { _ = strg.Close() })

		assert.Equal(t, VersionLatest, strg.WalletInfo().Version)
		rows, err := strg.db.QueryContext(t.Context(), "SELECT block_time FROM transactions")
		require.NoError(t, err)
		require.NoError(t, rows.Close())
	})
}

func TestUpgradeTestnet(t *testing.T) {
	strg, err := openTestStorage(t, "./testdata/testnet_wallet")
	require.NoError(t, err)

	assert.Equal(t, VersionLatest, strg.WalletInfo().Version)
	assert.Equal(t, genesis.Testnet, strg.WalletInfo().Network)
}
