package wallet

import (
	"context"
	"errors"
	"fmt"
	"path/filepath"
	"strings"
	"sync"
	"testing"

	"github.com/pactus-project/pactus/crypto"
	"github.com/pactus-project/pactus/crypto/bls"
	"github.com/pactus-project/pactus/genesis"
	"github.com/pactus-project/pactus/store"
	"github.com/pactus-project/pactus/types"
	"github.com/pactus-project/pactus/types/account"
	"github.com/pactus-project/pactus/types/amount"
	"github.com/pactus-project/pactus/types/tx"
	"github.com/pactus-project/pactus/types/tx/payload"
	"github.com/pactus-project/pactus/util"
	"github.com/pactus-project/pactus/util/testsuite"
	"github.com/pactus-project/pactus/wallet/addresspath"
	"github.com/pactus-project/pactus/wallet/encrypter"
	"github.com/pactus-project/pactus/wallet/provider"
	"github.com/pactus-project/pactus/wallet/provider/offline"
	"github.com/pactus-project/pactus/wallet/storage"
	"github.com/pactus-project/pactus/wallet/storage/jsonstorage"
	wtypes "github.com/pactus-project/pactus/wallet/types"
	"github.com/pactus-project/pactus/wallet/vault"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"go.uber.org/mock/gomock"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

type testData struct {
	*testsuite.TestSuite

	wallet       *Wallet
	password     string
	testVault    *vault.Vault
	mockStorage  *storage.MockWalletStorage
	mockProvider *provider.MockWalletProvider
}

func setup(t *testing.T) *testData {
	t.Helper()

	ts := testsuite.NewTestSuite(t)

	mockStorage := storage.NewMockWalletStorage(ts.MockController())
	mockProvider := provider.NewMockWalletProvider(ts.MockController())

	mnemonic1, _ := GenerateMnemonic(128)
	password := ts.RandString(32)

	opts := []encrypter.Option{
		encrypter.OptionIteration(1),
		encrypter.OptionMemory(8),
		encrypter.OptionParallelism(1),
	}

	testVault, _ := vault.CreateVaultFromMnemonic(mnemonic1, addresspath.CoinTypePactusMainnet, password, opts...)
	mockStorage.EXPECT().Vault().Return(testVault).AnyTimes()

	var wlt *Wallet

	t.Cleanup(func() {
		mockProvider.EXPECT().Close().Times(1)
		mockStorage.EXPECT().Close().Times(1)
		if wlt != nil {
			wlt.Close()
		}
	})

	wlt, err := New(t.Context(), mockStorage, WithBlockchainProvider(mockProvider))
	require.NoError(t, err)

	return &testData{
		TestSuite:    ts,
		testVault:    testVault,
		mockStorage:  mockStorage,
		mockProvider: mockProvider,
		wallet:       wlt,
		password:     password,
	}
}

func (td *testData) RandMemo() string {
	return td.RandString(32)
}

func TestCheckMnemonic(t *testing.T) {
	for _, entropy := range []int{128, 160, 192, 224, 256} {
		mnemonic, _ := GenerateMnemonic(entropy)
		require.NoError(t, CheckMnemonic(mnemonic))
	}
}

func TestOpenWallet(t *testing.T) {
	t.Run("Invalid wallet path", func(t *testing.T) {
		_, err := Open(t.Context(), util.TempFilePath())
		require.Error(t, err)
	})

	t.Run("Invalid data", func(t *testing.T) {
		path := util.TempFilePath()
		require.NoError(t, util.WriteFile(path, []byte("invalid_data")))

		_, err := Open(t.Context(), path)
		require.Error(t, err)
	})
}

func TestCreateWallet(t *testing.T) {
	mnemonic, _ := GenerateMnemonic(256)
	password := "password"
	t.Run("Wallet exists", func(t *testing.T) {
		path := util.TempFilePath()
		err := util.WriteFile(path, []byte("something-here"))
		require.NoError(t, err)

		_, err = Create(t.Context(), path, mnemonic, password, genesis.Mainnet)
		require.Error(t, err, "%+v", ExitsError{Path: path})
	})

	t.Run("Invalid mnemonic", func(t *testing.T) {
		_, err := Create(t.Context(), util.TempFilePath(), "invalid mnemonic", password, genesis.Mainnet)
		require.Error(t, err)
	})

	t.Run("Empty password", func(t *testing.T) {
		_, err := Create(t.Context(), util.TempFilePath(), mnemonic, "", genesis.Mainnet)
		require.ErrorIs(t, err, vault.ErrEmptyPassword)
	})

	t.Run("Invalid path", func(t *testing.T) {
		_, err := Create(t.Context(), "\x00", mnemonic, password, genesis.Mainnet)
		require.Error(t, err)
	})

	t.Run("Ok", func(t *testing.T) {
		walletPath := util.TempFilePath()
		_, err := Create(t.Context(), walletPath, mnemonic, password, genesis.Mainnet)
		require.NoError(t, err)
	})
}

func TestSetDefaultFee(t *testing.T) {
	td := setup(t)

	fee := td.RandFee()
	td.mockStorage.EXPECT().SetDefaultFee(fee).Return(nil)

	err := td.wallet.SetDefaultFee(fee)
	require.NoError(t, err)
}

func TestMnemonic(t *testing.T) {
	td := setup(t)

	mnemonic1, err := td.testVault.Mnemonic(td.password)
	require.NoError(t, err)

	mnemonic2, err := td.wallet.Mnemonic(td.password)
	require.NoError(t, err)
	assert.Equal(t, mnemonic1, mnemonic2)
}

func TestSignMessage(t *testing.T) {
	td := setup(t)

	msg := "pactus"
	pub, prv := td.RandBLSKeyPair()
	addr := pub.AccountAddress().String()
	expectedSig := prv.Sign([]byte(msg)).String()

	info, err := td.testVault.ImportPrivateKey(td.password, prv)
	require.NoError(t, err)

	t.Run("Unexpected Error", func(t *testing.T) {
		td.mockStorage.EXPECT().AddressInfo(info.Address).Return(nil, errors.New("unexpected error"))

		_, err := td.wallet.SignMessage(td.password, addr, msg)
		require.Error(t, err)
	})

	t.Run("Ok", func(t *testing.T) {
		td.mockStorage.EXPECT().AddressInfo(info.Address).Return(info, nil)

		sig, err := td.wallet.SignMessage(td.password, addr, msg)
		require.NoError(t, err)
		assert.Equal(t, expectedSig, sig)
	})
}

func TestBalance(t *testing.T) {
	td := setup(t)

	t.Run("existing account", func(t *testing.T) {
		addr, acc := td.GenerateTestAccount()
		td.mockProvider.EXPECT().GetAccount(addr.String()).Return(acc, nil)

		amt, err := td.wallet.Balance(addr.String())
		require.NoError(t, err)
		assert.Equal(t, amt, acc.Balance())
	})

	t.Run("non-existing account", func(t *testing.T) {
		addr := td.RandAccAddress()
		td.mockProvider.EXPECT().GetAccount(addr.String()).Return(nil, errors.New("account not found"))

		amt, err := td.wallet.Balance(addr.String())
		require.Error(t, err)
		assert.Zero(t, amt)
	})
}

func TestStake(t *testing.T) {
	td := setup(t)

	t.Run("existing validator", func(t *testing.T) {
		val := td.GenerateTestValidator()
		td.mockProvider.EXPECT().GetValidator(val.Address().String()).Return(val, nil)

		amt, err := td.wallet.Stake(val.Address().String())
		require.NoError(t, err)
		assert.Equal(t, amt, val.Stake())
	})

	t.Run("non-existing validator", func(t *testing.T) {
		addr := td.RandValAddress()
		td.mockProvider.EXPECT().GetValidator(addr.String()).Return(nil, errors.New("validator not found"))

		amt, err := td.wallet.Stake(addr.String())
		require.Error(t, err)
		assert.Zero(t, amt)
	})
}

func TestSigningTxWithBLS(t *testing.T) {
	td := setup(t)

	senderInfo, err := td.testVault.NewBLSAccountAddress("test")
	require.NoError(t, err)
	receiver := td.RandAccAddress()
	amt := td.RandAmount()
	fee := td.RandFee()
	lockTime := td.RandHeight()
	memo := td.RandMemo()

	opts := []TxOption{
		OptionFee(fee.String()),
		OptionLockTime(lockTime),
		OptionMemo(memo),
	}

	td.mockStorage.EXPECT().WalletInfo().Return(&wtypes.WalletInfo{DefaultFee: td.RandFee()})
	td.mockStorage.EXPECT().AddressInfo(senderInfo.Address).Return(senderInfo, nil)

	trx, err := td.wallet.MakeTransferTx(senderInfo.Address, receiver.String(), amt, opts...)
	require.NoError(t, err)
	err = td.wallet.SignTransaction(td.password, trx)
	require.NoError(t, err)
	assert.NotNil(t, trx.Signature())
	require.NoError(t, trx.BasicCheck())

	td.mockProvider.EXPECT().SendTx(trx).Return(trx.ID().String(), nil)
	td.mockStorage.EXPECT().InsertTransaction(gomock.Any()).Return(nil)

	id, err := td.wallet.BroadcastTransaction(trx)
	require.NoError(t, err)
	assert.Equal(t, trx.ID().String(), id)
	assert.Equal(t, fee, trx.Fee())
	assert.Equal(t, lockTime, trx.LockTime())
	assert.Equal(t, memo, trx.Memo())
}

func TestSigningTxWithEd25519(t *testing.T) {
	td := setup(t)

	senderInfo, err := td.testVault.NewEd25519AccountAddress("testing addr", td.password)
	require.NoError(t, err)
	receiver := td.RandAccAddress()
	amt := td.RandAmount()
	fee := td.RandFee()
	lockTime := td.RandHeight()
	memo := td.RandMemo()

	opts := []TxOption{
		OptionFee(fee.String()),
		OptionLockTime(lockTime),
		OptionMemo(memo),
	}

	td.mockStorage.EXPECT().WalletInfo().Return(&wtypes.WalletInfo{DefaultFee: td.RandFee()})
	td.mockStorage.EXPECT().AddressInfo(senderInfo.Address).Return(senderInfo, nil)
	trx, err := td.wallet.MakeTransferTx(senderInfo.Address, receiver.String(), amt, opts...)
	require.NoError(t, err)

	err = td.wallet.SignTransaction(td.password, trx)
	require.NoError(t, err)
	assert.NotNil(t, trx.Signature())
	require.NoError(t, trx.BasicCheck())

	td.mockProvider.EXPECT().SendTx(trx).Return(trx.ID().String(), nil)
	td.mockStorage.EXPECT().InsertTransaction(gomock.Any()).Return(nil)

	id, err := td.wallet.BroadcastTransaction(trx)
	require.NoError(t, err)
	assert.Equal(t, trx.ID().String(), id)
	assert.Equal(t, fee, trx.Fee())
	assert.Equal(t, lockTime, trx.LockTime())
	assert.Equal(t, memo, trx.Memo())
}

func TestSigningTxWithSecp256k1(t *testing.T) {
	td := setup(t)

	senderInfo, err := td.testVault.NewSecp256k1AccountAddress("testing addr", td.password)
	require.NoError(t, err)
	receiver := td.RandAccAddress()
	amt := td.RandAmount()
	fee := td.RandFee()
	lockTime := td.RandHeight()
	memo := td.RandMemo()

	opts := []TxOption{
		OptionFee(fee.String()),
		OptionLockTime(lockTime),
		OptionMemo(memo),
	}

	td.mockStorage.EXPECT().WalletInfo().Return(&wtypes.WalletInfo{DefaultFee: td.RandFee()})
	td.mockStorage.EXPECT().AddressInfo(senderInfo.Address).Return(senderInfo, nil)
	trx, err := td.wallet.MakeTransferTx(senderInfo.Address, receiver.String(), amt, opts...)
	require.NoError(t, err)

	err = td.wallet.SignTransaction(td.password, trx)
	require.NoError(t, err)
	assert.NotNil(t, trx.Signature())
	require.NoError(t, trx.BasicCheck())

	td.mockProvider.EXPECT().SendTx(trx).Return(trx.ID().String(), nil)
	td.mockStorage.EXPECT().InsertTransaction(gomock.Any()).Return(nil)

	id, err := td.wallet.BroadcastTransaction(trx)
	require.NoError(t, err)
	assert.Equal(t, trx.ID().String(), id)
	assert.Equal(t, fee, trx.Fee())
	assert.Equal(t, lockTime, trx.LockTime())
	assert.Equal(t, memo, trx.Memo())
}

func TestMakeTransferTx(t *testing.T) {
	td := setup(t)

	sender := td.RandAccAddress()
	receiver := td.RandAccAddress()
	amt := td.RandAmount()

	td.mockStorage.EXPECT().WalletInfo().Return(&wtypes.WalletInfo{DefaultFee: td.RandFee()}).AnyTimes()

	t.Run("set parameters manually", func(t *testing.T) {
		fee := td.RandFee()
		lockTime := td.RandHeight()
		memo := td.RandMemo()
		opts := []TxOption{
			OptionFee(fee.String()),
			OptionLockTime(lockTime),
			OptionMemo(memo),
		}

		trx, err := td.wallet.MakeTransferTx(sender.String(), receiver.String(), amt, opts...)
		require.NoError(t, err)
		assert.Equal(t, fee, trx.Fee())
		assert.Equal(t, lockTime, trx.LockTime())
		assert.Equal(t, memo, trx.Memo())
	})

	t.Run("query parameters from the node", func(t *testing.T) {
		testHeight := td.RandHeight()
		td.mockProvider.EXPECT().LastBlockHeight().Return(testHeight, nil)

		trx, err := td.wallet.MakeTransferTx(sender.String(), receiver.String(), amt)
		require.NoError(t, err)
		assert.Equal(t, testHeight+1, trx.LockTime())
		assert.Equal(t, amt, trx.Payload().Value())
	})

	t.Run("invalid sender address", func(t *testing.T) {
		_, err := td.wallet.MakeTransferTx("invalid_addr_string", receiver.String(), amt)
		require.Error(t, err)
	})

	t.Run("invalid receiver address", func(t *testing.T) {
		_, err := td.wallet.MakeTransferTx(sender.String(), "invalid_addr_string", amt)
		require.Error(t, err)
	})

	t.Run("unable to get the blockchain info", func(t *testing.T) {
		td.mockProvider.EXPECT().LastBlockHeight().Return(types.Height(0), errors.New("not found"))

		_, err := td.wallet.MakeTransferTx(td.RandAccAddress().String(), receiver.String(), amt)
		require.Error(t, err)
	})
}

func TestMakeBondTx(t *testing.T) {
	td := setup(t)

	td.mockStorage.EXPECT().WalletInfo().Return(&wtypes.WalletInfo{DefaultFee: td.RandFee()}).AnyTimes()

	sender := td.RandAccAddress()
	amt := td.RandAmount()

	t.Run("set parameters manually", func(t *testing.T) {
		receiver := td.RandValKey()

		lockTime := td.RandHeight()
		fee := td.RandFee()
		memo := td.RandMemo()
		opts := []TxOption{
			OptionFee(fee.String()),
			OptionLockTime(lockTime),
			OptionMemo(memo),
		}
		td.mockProvider.EXPECT().GetValidator(receiver.Address().String()).Return(nil, nil)

		trx, err := td.wallet.MakeBondTx(sender.String(), receiver.Address().String(),
			receiver.PublicKey().String(), amt, opts...)
		require.NoError(t, err)
		assert.Equal(t, fee, trx.Fee())
		assert.Equal(t, lockTime, trx.LockTime())
		assert.Equal(t, memo, trx.Memo())
	})

	t.Run("query parameters from the node", func(t *testing.T) {
		receiver := td.RandValKey()

		testHeight := td.RandHeight()
		td.mockProvider.EXPECT().LastBlockHeight().Return(testHeight, nil)
		td.mockProvider.EXPECT().GetValidator(receiver.Address().String()).Return(nil, nil)

		trx, err := td.wallet.MakeBondTx(sender.String(), receiver.Address().String(), receiver.PublicKey().String(), amt)
		require.NoError(t, err)
		assert.Equal(t, testHeight+1, trx.LockTime())
		assert.Equal(t, amt, trx.Payload().Value())
	})

	t.Run("validator address is not stored in wallet", func(t *testing.T) {
		receiver := td.RandValKey()
		td.mockProvider.EXPECT().LastBlockHeight().Return(td.RandHeight(), nil).Times(4)
		td.mockStorage.EXPECT().AddressInfo(receiver.Address().String()).Return(nil, storage.ErrNotFound).AnyTimes()

		t.Run("validator doesn't exist and public key not set", func(t *testing.T) {
			td.mockProvider.EXPECT().GetValidator(receiver.Address().String()).Return(nil, errors.New("not exist"))

			trx, err := td.wallet.MakeBondTx(sender.String(), receiver.Address().String(), "", amt)
			require.NoError(t, err)
			assert.Nil(t, trx.Payload().(*payload.BondPayload).PublicKey)
		})

		t.Run("validator doesn't exist and public key set", func(t *testing.T) {
			td.mockProvider.EXPECT().GetValidator(receiver.Address().String()).Return(nil, errors.New("not exist"))

			trx, err := td.wallet.MakeBondTx(sender.String(), receiver.Address().String(), receiver.PublicKey().String(), amt)
			require.NoError(t, err)
			assert.Equal(t, receiver.PublicKey().String(), trx.Payload().(*payload.BondPayload).PublicKey.String())
		})

		t.Run("validator exists and public key not set", func(t *testing.T) {
			td.mockProvider.EXPECT().GetValidator(receiver.Address().String()).Return(td.GenerateTestValidator(), nil)

			trx, err := td.wallet.MakeBondTx(sender.String(), receiver.Address().String(), "", amt)
			require.NoError(t, err)
			assert.Nil(t, trx.Payload().(*payload.BondPayload).PublicKey)
		})

		t.Run("validator exists and public key set", func(t *testing.T) {
			td.mockProvider.EXPECT().GetValidator(receiver.Address().String()).Return(td.GenerateTestValidator(), nil)

			trx, err := td.wallet.MakeBondTx(sender.String(),
				receiver.Address().String(), receiver.PublicKey().String(), amt)
			require.NoError(t, err)
			assert.Nil(t, trx.Payload().(*payload.BondPayload).PublicKey)
		})
	})

	t.Run("validator address stored in wallet", func(t *testing.T) {
		td.mockStorage.EXPECT().InsertAddress(gomock.Any()).Return(nil)
		td.mockStorage.EXPECT().UpdateVault(td.testVault).Return(nil)
		receiverInfo, err := td.wallet.NewValidatorAddress("validator-address")
		require.NoError(t, err)

		td.mockStorage.EXPECT().AddressInfo(receiverInfo.Address).Return(receiverInfo, nil).AnyTimes()
		td.mockProvider.EXPECT().LastBlockHeight().Return(td.RandHeight(), nil).Times(4)

		t.Run("validator doesn't exist and public key not set", func(t *testing.T) {
			td.mockProvider.EXPECT().GetValidator(receiverInfo.Address).Return(nil, errors.New("not exist"))

			trx, err := td.wallet.MakeBondTx(sender.String(), receiverInfo.Address, "", amt)
			require.NoError(t, err)
			assert.Equal(t, receiverInfo.PublicKey, trx.Payload().(*payload.BondPayload).PublicKey.String())
		})

		t.Run("validator doesn't exist and public key set", func(t *testing.T) {
			td.mockProvider.EXPECT().GetValidator(receiverInfo.Address).Return(nil, errors.New("not exist"))

			trx, err := td.wallet.MakeBondTx(sender.String(), receiverInfo.Address, receiverInfo.PublicKey, amt)
			require.NoError(t, err)
			assert.Equal(t, receiverInfo.PublicKey, trx.Payload().(*payload.BondPayload).PublicKey.String())
		})

		t.Run("validator exists and public key not set", func(t *testing.T) {
			td.mockProvider.EXPECT().GetValidator(receiverInfo.Address).Return(td.GenerateTestValidator(), nil)

			trx, err := td.wallet.MakeBondTx(sender.String(),
				receiverInfo.Address, "", amt)
			require.NoError(t, err)
			assert.Nil(t, trx.Payload().(*payload.BondPayload).PublicKey)
		})

		t.Run("validator exists and public key set", func(t *testing.T) {
			td.mockProvider.EXPECT().GetValidator(receiverInfo.Address).Return(td.GenerateTestValidator(), nil)

			trx, err := td.wallet.MakeBondTx(sender.String(),
				receiverInfo.Address, receiverInfo.PublicKey, amt)
			require.NoError(t, err)
			assert.Nil(t, trx.Payload().(*payload.BondPayload).PublicKey)
		})
	})

	t.Run("invalid sender address", func(t *testing.T) {
		_, err := td.wallet.MakeBondTx("invalid_addr_string", td.RandValAddress().String(), "", amt)
		require.Error(t, err)
	})

	t.Run("invalid receiver address", func(t *testing.T) {
		_, err := td.wallet.MakeBondTx(sender.String(), "invalid_addr_string", "", amt)
		require.Error(t, err)
	})

	t.Run("invalid public key", func(t *testing.T) {
		_, err := td.wallet.MakeBondTx(sender.String(), td.RandValAddress().String(), "invalid-pub-key", amt)
		require.Error(t, err)
	})

	t.Run("unable to get the blockchain info", func(t *testing.T) {
		td.mockStorage.EXPECT().AddressInfo(gomock.Any()).Return(nil, storage.ErrNotFound)
		td.mockProvider.EXPECT().LastBlockHeight().Return(types.Height(0), errors.New("unable to get height"))
		td.mockProvider.EXPECT().GetValidator(gomock.Any()).Return(nil, errors.New("unable to get validator info")).AnyTimes()

		_, err := td.wallet.MakeBondTx(td.RandAccAddress().String(), td.RandValAddress().String(), "", amt)
		require.Error(t, err)
	})
}

func TestMakeUnbondTx(t *testing.T) {
	td := setup(t)

	td.mockStorage.EXPECT().WalletInfo().Return(&wtypes.WalletInfo{DefaultFee: td.RandFee()}).AnyTimes()

	sender := td.RandValAddress()

	t.Run("set parameters manually", func(t *testing.T) {
		lockTime := td.RandHeight()
		opts := []TxOption{
			OptionLockTime(lockTime),
			OptionMemo("test"),
		}

		trx, err := td.wallet.MakeUnbondTx(sender.String(), opts...)
		require.NoError(t, err)
		assert.Zero(t, trx.Fee())
		assert.Equal(t, lockTime, trx.LockTime())
		assert.Equal(t, "test", trx.Memo())
	})

	t.Run("query parameters from the node", func(t *testing.T) {
		testHeight := td.RandHeight()
		td.mockProvider.EXPECT().LastBlockHeight().Return(testHeight, nil)

		trx, err := td.wallet.MakeUnbondTx(sender.String())
		require.NoError(t, err)
		assert.Equal(t, testHeight+1, trx.LockTime())
		assert.Zero(t, trx.Payload().Value())
		assert.Zero(t, trx.Fee())
	})

	t.Run("invalid sender address", func(t *testing.T) {
		_, err := td.wallet.MakeUnbondTx("invalid_addr_string")
		require.Error(t, err)
	})

	t.Run("unable to get the blockchain info", func(t *testing.T) {
		td.mockProvider.EXPECT().LastBlockHeight().Return(types.Height(0), errors.New("unable to get height"))

		_, err := td.wallet.MakeUnbondTx(td.RandAccAddress().String())
		require.Error(t, err)
	})
}

func TestMakeWithdrawTx(t *testing.T) {
	td := setup(t)

	td.mockStorage.EXPECT().WalletInfo().Return(&wtypes.WalletInfo{DefaultFee: td.RandFee()}).AnyTimes()

	sender := td.RandValAddress()
	receiver := td.RandAccAddress()

	amt := td.RandAmount()

	t.Run("set parameters manually", func(t *testing.T) {
		lockTime := td.RandHeight()
		fee := td.RandFee()
		opts := []TxOption{
			OptionFee(fee.String()),
			OptionLockTime(lockTime),
			OptionMemo("test"),
		}

		trx, err := td.wallet.MakeWithdrawTx(sender.String(), receiver.String(), amt, opts...)
		require.NoError(t, err)
		assert.Equal(t, fee, trx.Fee())
		assert.Equal(t, lockTime, trx.LockTime())
		assert.Equal(t, "test", trx.Memo())
	})

	t.Run("query parameters from the node", func(t *testing.T) {
		testHeight := td.RandHeight()
		td.mockProvider.EXPECT().LastBlockHeight().Return(testHeight, nil)

		trx, err := td.wallet.MakeWithdrawTx(sender.String(), receiver.String(), amt)
		require.NoError(t, err)
		assert.Equal(t, testHeight+1, trx.LockTime())
		assert.Equal(t, amt, trx.Payload().Value())
	})

	t.Run("invalid sender address", func(t *testing.T) {
		_, err := td.wallet.MakeWithdrawTx("invalid_addr_string", receiver.String(), amt)
		require.Error(t, err)
	})

	t.Run("unable to get the blockchain info", func(t *testing.T) {
		td.mockProvider.EXPECT().LastBlockHeight().Return(types.Height(0), errors.New("unable to get height"))

		_, err := td.wallet.MakeWithdrawTx(td.RandAccAddress().String(), receiver.String(), amt)
		require.Error(t, err)
	})
}

func TestTotalBalance(t *testing.T) {
	td := setup(t)

	accInfo1, _ := td.testVault.NewBLSAccountAddress("account-1")
	accInfo2, _ := td.testVault.NewBLSAccountAddress("account-2")
	accInfo3, _ := td.testVault.NewBLSAccountAddress("account-3")

	addr1, err := crypto.AddressFromString(accInfo1.Address)
	require.NoError(t, err)
	addr2, err := crypto.AddressFromString(accInfo2.Address)
	require.NoError(t, err)

	_, acc1 := td.GenerateTestAccount(testsuite.AccountWithAddress(addr1))
	_, acc2 := td.GenerateTestAccount(testsuite.AccountWithAddress(addr2))

	td.mockStorage.EXPECT().AllAddresses().Return([]*wtypes.AddressInfo{accInfo1, accInfo2})
	td.mockProvider.EXPECT().GetAccount(accInfo1.Address).Return(acc1, nil)
	td.mockProvider.EXPECT().GetAccount(accInfo2.Address).Return(nil, context.DeadlineExceeded)

	total, err := td.wallet.TotalBalance()
	require.ErrorIs(t, err, context.DeadlineExceeded)
	require.Zero(t, total)

	for _, missing := range []error{
		fmt.Errorf("lookup: %w", store.ErrNotFound),
		status.Error(codes.NotFound, "missing"),
	} {
		td.mockStorage.EXPECT().AllAddresses().Return([]*wtypes.AddressInfo{accInfo1, accInfo2, accInfo3})
		td.mockProvider.EXPECT().GetAccount(accInfo1.Address).Return(acc1, nil)
		td.mockProvider.EXPECT().GetAccount(accInfo2.Address).Return(acc2, nil)
		td.mockProvider.EXPECT().GetAccount(accInfo3.Address).Return(nil, missing)

		total, err = td.wallet.TotalBalance()
		require.NoError(t, err)
		require.Equal(t, acc1.Balance()+acc2.Balance(), total)
	}
}

func TestTotalStake(t *testing.T) {
	td := setup(t)

	valInfo1, _ := td.testVault.NewValidatorAddress("val-1")
	valInfo2, _ := td.testVault.NewValidatorAddress("val-2")
	valInfo3, _ := td.testVault.NewValidatorAddress("val-3")

	pub1, err := bls.PublicKeyFromString(valInfo1.PublicKey)
	require.NoError(t, err)
	pub2, err := bls.PublicKeyFromString(valInfo2.PublicKey)
	require.NoError(t, err)

	val1 := td.GenerateTestValidator(testsuite.ValidatorWithPublicKey(pub1))
	val2 := td.GenerateTestValidator(testsuite.ValidatorWithPublicKey(pub2))

	td.mockStorage.EXPECT().AllAddresses().Return([]*wtypes.AddressInfo{valInfo1, valInfo2})
	td.mockProvider.EXPECT().GetValidator(valInfo1.Address).Return(val1, nil)
	td.mockProvider.EXPECT().GetValidator(valInfo2.Address).Return(nil, context.DeadlineExceeded)

	total, err := td.wallet.TotalStake()
	require.ErrorIs(t, err, context.DeadlineExceeded)
	require.Zero(t, total)

	for _, missing := range []error{
		fmt.Errorf("lookup: %w", store.ErrNotFound),
		status.Error(codes.NotFound, "missing"),
	} {
		td.mockStorage.EXPECT().AllAddresses().Return([]*wtypes.AddressInfo{valInfo1, valInfo2, valInfo3})
		td.mockProvider.EXPECT().GetValidator(valInfo1.Address).Return(val1, nil)
		td.mockProvider.EXPECT().GetValidator(valInfo2.Address).Return(val2, nil)
		td.mockProvider.EXPECT().GetValidator(valInfo3.Address).Return(nil, missing)

		total, err = td.wallet.TotalStake()
		require.NoError(t, err)
		require.Equal(t, val1.Stake()+val2.Stake(), total)
	}
}

func TestNeuter(t *testing.T) {
	td := setup(t)

	path := util.TempFilePath()
	clonedStorage := storage.NewMockWalletStorage(td.MockController())

	td.mockStorage.EXPECT().Clone(path).Return(clonedStorage, nil)
	clonedStorage.EXPECT().Vault().Return(td.testVault)
	clonedStorage.EXPECT().UpdateVault(gomock.Any()).DoAndReturn(func(vlt *vault.Vault) error {
		assert.True(t, vlt.IsNeutered())
		assert.False(t, vlt.IsEncrypted())

		return nil
	})
	clonedStorage.EXPECT().Close().Return(nil)

	err := td.wallet.Neuter(path)
	require.NoError(t, err)
}

func TestTestnetWallet(t *testing.T) {
	walletPath := util.TempFilePath()
	password := "password"

	t.Run("Create Testnet wallet", func(t *testing.T) {
		mnemonic, _ := GenerateMnemonic(128)
		wlt, err := Create(t.Context(), walletPath, mnemonic, password, genesis.Testnet)
		require.NoError(t, err)

		assert.Equal(t, genesis.Testnet, wlt.Info().Network)

		info, err := wlt.NewBLSAccountAddress("testnet-addr-1")
		require.NoError(t, err)
		assert.Equal(t, "m/12381'/21777'/2'/0", info.Path)
		assert.True(t, strings.HasPrefix(info.Address, "tpc1"))

		wlt.Close()
	})

	t.Run("Open Testnet wallet", func(t *testing.T) {
		wlt, err := Open(t.Context(), walletPath)
		require.NoError(t, err)

		assert.Equal(t, genesis.Testnet, wlt.Info().Network)

		info, err := wlt.NewBLSAccountAddress("testnet-addr-2")
		require.NoError(t, err)
		assert.Equal(t, "m/12381'/21777'/2'/1", info.Path)
		assert.True(t, strings.HasPrefix(info.Address, "tpc1"))

		wlt.Close()
	})
}

func TestOfflineWallet(t *testing.T) {
	td := setup(t)

	strg := storage.NewMockWalletStorage(td.MockController())
	strg.EXPECT().Vault().Return(td.testVault).Times(1)
	strg.EXPECT().Close().Return(nil).Times(1)

	wlt, err := New(t.Context(), strg, WithOfflineProvider())
	require.NoError(t, err)

	_, err = wlt.Balance(td.RandAccAddress().String())
	require.ErrorIs(t, err, offline.ErrOffline)

	wlt.Close()
}

func TestUpdatePassword(t *testing.T) {
	td := setup(t)

	t.Run("Empty new password", func(t *testing.T) {
		err := td.wallet.UpdatePassword(td.password, "")
		require.ErrorIs(t, err, vault.ErrEmptyPassword)
	})

	t.Run("Valid password update", func(t *testing.T) {
		td.mockStorage.EXPECT().UpdateVault(td.testVault).Return(nil).Times(1)

		opts := []encrypter.Option{
			encrypter.OptionIteration(1),
			encrypter.OptionMemory(8),
			encrypter.OptionParallelism(1),
		}
		err := td.wallet.UpdatePassword(td.password, "new-password", opts...)
		require.NoError(t, err)
		assert.True(t, td.testVault.IsEncrypted())
	})
}

func TestMigrate(t *testing.T) {
	t.Run("Migrate legacy JSON wallet in place", func(t *testing.T) {
		td := setup(t)

		jsonPath := util.TempFilePath()
		_, err := jsonstorage.Create(jsonPath, genesis.Mainnet, td.testVault)
		require.NoError(t, err)

		err = Migrate(t.Context(), jsonPath)
		require.NoError(t, err)
	})

	t.Run("Failed migration restores the original wallet", func(t *testing.T) {
		td := setup(t)

		jsonPath := util.TempFilePath()
		_, err := jsonstorage.Create(jsonPath, genesis.Mainnet, td.testVault)
		require.NoError(t, err)

		ctx, cancel := context.WithCancel(t.Context())
		cancel()

		err = Migrate(ctx, jsonPath)
		require.Error(t, err)

		_, err = jsonstorage.Open(jsonPath)
		require.NoError(t, err)
	})

	t.Run("Invalid JSON data", func(t *testing.T) {
		jsonPath := util.TempFilePath()
		require.NoError(t, util.WriteFile(jsonPath, []byte("invalid_data")))

		err := Migrate(t.Context(), jsonPath)
		require.Error(t, err)
	})

	t.Run("Non-existent source path", func(t *testing.T) {
		err := Migrate(t.Context(),
			filepath.Join(util.TempDirPath(), "no-such-wallet.json"))
		require.Error(t, err)
	})
}

func TestSignAnchorTransaction(t *testing.T) {
	td := setup(t)

	senderInfo, err := td.testVault.NewBLSAccountAddress("anchor")
	require.NoError(t, err)
	from, err := crypto.AddressFromString(senderInfo.Address)
	require.NoError(t, err)

	root := bytesOf(0x41, 32)
	td.mockStorage.EXPECT().WalletInfo().Return(&wtypes.WalletInfo{DefaultFee: td.RandFee()}).AnyTimes()
	trx, err := td.wallet.MakeAnchorSetTx(senderInfo.Address, root, "uri", 0, 3,
		OptionLockTime(4), OptionFee(amount.Amount(4).String()), OptionMemo("note"))
	require.NoError(t, err)
	require.Equal(t, from, trx.Payload().Signer())
	raw, err := trx.Bytes()
	require.NoError(t, err)
	unsigned, err := tx.FromBytes(raw)
	require.NoError(t, err)
	require.Nil(t, unsigned.PublicKey())
	require.Nil(t, unsigned.Signature())

	td.mockStorage.EXPECT().AddressInfo(senderInfo.Address).Return(senderInfo, nil).Times(2)
	require.NoError(t, td.wallet.SignTransaction(td.password, trx))
	require.NoError(t, trx.BasicCheck())
	require.NotNil(t, trx.PublicKey())
	require.NotNil(t, trx.Signature())
	pld := trx.Payload().(*payload.AnchorPayload)
	require.Equal(t, root, pld.RootHash)
	require.Equal(t, amount.Amount(3), pld.Deposit)
	require.Equal(t, amount.Amount(4), trx.Fee())

	again, err := tx.FromBytes(raw)
	require.NoError(t, err)
	require.NoError(t, td.wallet.SignTransaction(td.password, again))
	require.Equal(t, trx.Signature().Bytes(), again.Signature().Bytes())

	signed, err := trx.Bytes()
	require.NoError(t, err)
	signed[20] ^= 0x01
	broken, err := tx.FromBytes(signed)
	if err == nil {
		require.Error(t, broken.BasicCheck())
	}

	_, other := td.RandBLSKeyPair()
	wrong, err := tx.FromBytes(raw)
	require.NoError(t, err)
	wrong.SetSignature(other.Sign(wrong.SignBytes()))
	wrong.SetPublicKey(other.PublicKey())
	require.Error(t, wrong.BasicCheck())
}

// anchorDeposit is the PIP-50 minimum anchor deposit (1 PAC).
const anchorDeposit = amount.Amount(1e9)

func TestMakeAnchorTx(t *testing.T) {
	td := setup(t)

	sender := td.RandAccAddress()
	root := bytesOf(0x51, 32)
	defaultFee := td.RandFee()
	td.mockStorage.EXPECT().WalletInfo().Return(&wtypes.WalletInfo{DefaultFee: defaultFee}).AnyTimes()

	t.Run("set", func(t *testing.T) {
		trx, err := td.wallet.MakeAnchorSetTx(sender.String(), root, "ipfs://manifest", 0x02,
			anchorDeposit, OptionLockTime(7), OptionMemo("stamp"))
		require.NoError(t, err)
		require.NoError(t, trx.Payload().BasicCheck())

		pld := trx.Payload().(*payload.AnchorPayload)
		assert.Equal(t, sender, pld.From)
		assert.Equal(t, payload.AnchorActionSet, pld.Action)
		assert.Equal(t, root, pld.RootHash)
		assert.Equal(t, "ipfs://manifest", pld.ManifestURI)
		assert.Equal(t, uint8(0x02), pld.AnchorType)
		assert.Equal(t, anchorDeposit, pld.Deposit)
		assert.Equal(t, defaultFee, trx.Fee())
		assert.Equal(t, types.Height(7), trx.LockTime())
		assert.Equal(t, "stamp", trx.Memo())
	})

	t.Run("delete", func(t *testing.T) {
		testHeight := td.RandHeight()
		td.mockProvider.EXPECT().LastBlockHeight().Return(testHeight, nil)

		trx, err := td.wallet.MakeAnchorDeleteTx(sender.String())
		require.NoError(t, err)
		require.NoError(t, trx.Payload().BasicCheck())

		pld := trx.Payload().(*payload.AnchorPayload)
		assert.Equal(t, sender, pld.From)
		assert.Equal(t, payload.AnchorActionDelete, pld.Action)
		assert.Empty(t, pld.RootHash)
		assert.Zero(t, pld.Deposit)
		assert.Equal(t, testHeight+1, trx.LockTime())
	})

	t.Run("update without a new deposit", func(t *testing.T) {
		trx, err := td.wallet.MakeAnchorSetTx(sender.String(), root, "", 0, 0, OptionLockTime(7))
		require.NoError(t, err)
		require.NoError(t, trx.Payload().BasicCheck())
		assert.Zero(t, trx.Payload().Value())
	})

	t.Run("manifest uri too long", func(t *testing.T) {
		_, err := td.wallet.MakeAnchorSetTx(sender.String(), root, strings.Repeat("u", 129), 0,
			anchorDeposit, OptionLockTime(7))
		require.Error(t, err)
	})

	t.Run("invalid root hash", func(t *testing.T) {
		_, err := td.wallet.MakeAnchorSetTx(sender.String(), bytesOf(0x51, 31), "", 0,
			anchorDeposit, OptionLockTime(7))
		require.Error(t, err)
	})

	t.Run("validator cannot own an anchor", func(t *testing.T) {
		_, err := td.wallet.MakeAnchorSetTx(td.RandValAddress().String(), root, "", 0,
			anchorDeposit, OptionLockTime(7))
		require.Error(t, err)
	})

	t.Run("invalid sender address", func(t *testing.T) {
		_, err := td.wallet.MakeAnchorDeleteTx("invalid_addr_string", OptionLockTime(7))
		require.Error(t, err)
		_, err = td.wallet.MakeAnchorSetTx("invalid_addr_string", root, "", 0, anchorDeposit, OptionLockTime(7))
		require.Error(t, err)
	})

	t.Run("invalid option", func(t *testing.T) {
		_, err := td.wallet.MakeAnchorSetTx(sender.String(), root, "", 0, anchorDeposit, OptionFee("not-a-fee"))
		require.Error(t, err)
		_, err = td.wallet.MakeAnchorDeleteTx(sender.String(), OptionFee("not-a-fee"))
		require.Error(t, err)
	})
}

func TestLockedDeposit(t *testing.T) {
	td := setup(t)

	accInfo1, _ := td.testVault.NewBLSAccountAddress("anchored")
	accInfo2, _ := td.testVault.NewBLSAccountAddress("plain")
	accInfo3, _ := td.testVault.NewBLSAccountAddress("missing")

	addr1, err := crypto.AddressFromString(accInfo1.Address)
	require.NoError(t, err)
	addr2, err := crypto.AddressFromString(accInfo2.Address)
	require.NoError(t, err)

	_, acc1 := td.GenerateTestAccount(testsuite.AccountWithAddress(addr1))
	require.NoError(t, acc1.SetAnchor(account.AnchorData{
		RootHash:      bytesOf(0x61, 32),
		LockedDeposit: anchorDeposit,
	}))
	_, acc2 := td.GenerateTestAccount(testsuite.AccountWithAddress(addr2))

	t.Run("one account", func(t *testing.T) {
		td.mockProvider.EXPECT().GetAccount(accInfo1.Address).Return(acc1, nil)
		locked, err := td.wallet.LockedDeposit(accInfo1.Address)
		require.NoError(t, err)
		assert.Equal(t, anchorDeposit, locked)

		td.mockProvider.EXPECT().GetAccount(accInfo3.Address).Return(nil, errors.New("not found"))
		locked, err = td.wallet.LockedDeposit(accInfo3.Address)
		require.Error(t, err)
		assert.Zero(t, locked)
	})

	t.Run("whole wallet", func(t *testing.T) {
		td.mockStorage.EXPECT().AllAddresses().Return([]*wtypes.AddressInfo{accInfo1, accInfo2, accInfo3})
		td.mockProvider.EXPECT().GetAccount(accInfo1.Address).Return(acc1, nil)
		td.mockProvider.EXPECT().GetAccount(accInfo2.Address).Return(acc2, nil)
		td.mockProvider.EXPECT().GetAccount(accInfo3.Address).Return(nil, errors.New("not found"))

		total, err := td.wallet.TotalLockedDeposit()
		require.NoError(t, err)
		assert.Equal(t, anchorDeposit, total)
	})
}

// The wallet service can create addresses and read the wallet from several calls at once.
// Each new address takes the next index of the vault: run with the race detector.
func TestConcurrentAddressCreation(t *testing.T) {
	mnemonic, _ := GenerateMnemonic(128)
	wlt, err := Create(t.Context(), util.TempFilePath(), mnemonic, "password", genesis.Mainnet,
		WithOfflineProvider())
	require.NoError(t, err)
	defer wlt.Close()

	const count = 16
	addrs := make(chan string, count)
	errs := make(chan error, 2*count)
	var wg sync.WaitGroup
	for i := range count {
		wg.Go(func() {
			info, err := wlt.NewBLSAccountAddress(fmt.Sprintf("address-%d", i))
			errs <- err
			if err == nil {
				addrs <- info.Address
			}
		})
		wg.Go(func() {
			errs <- wlt.SetDefaultFee(amount.Amount(i))
			_ = wlt.Info().DefaultFee
			_ = wlt.ListAddresses()
		})
	}
	wg.Wait()
	close(addrs)
	close(errs)

	for err := range errs {
		require.NoError(t, err)
	}

	unique := make(map[string]bool)
	for addr := range addrs {
		unique[addr] = true
	}
	assert.Len(t, unique, count)
	assert.Equal(t, count, wlt.AddressCount())
}

// The provider that SetProvider passes is the one that the address list uses.
func TestSetProviderForAddresses(t *testing.T) {
	td := setup(t)

	accInfo, _ := td.testVault.NewBLSAccountAddress("account")
	addr, err := crypto.AddressFromString(accInfo.Address)
	require.NoError(t, err)
	_, acc := td.GenerateTestAccount(testsuite.AccountWithAddress(addr))

	newProvider := provider.NewMockWalletProvider(td.MockController())
	td.wallet.SetProvider(newProvider)
	defer td.wallet.SetProvider(td.mockProvider)

	td.mockStorage.EXPECT().AllAddresses().Return([]*wtypes.AddressInfo{accInfo})
	newProvider.EXPECT().GetAccount(accInfo.Address).Return(acc, nil)

	infos := td.wallet.ListAddresses(WithAddressBalance(true))
	require.Len(t, infos, 1)
	assert.Equal(t, acc.Balance(), infos[0].Balance)
}
