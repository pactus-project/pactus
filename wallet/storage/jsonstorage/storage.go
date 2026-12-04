package jsonstorage

import (
	"encoding/json"

	"github.com/google/uuid"
	"github.com/pactus-project/pactus/genesis"
	"github.com/pactus-project/pactus/types"
	"github.com/pactus-project/pactus/types/amount"
	"github.com/pactus-project/pactus/util"
	"github.com/pactus-project/pactus/wallet/storage"
	wtypes "github.com/pactus-project/pactus/wallet/types"
	"github.com/pactus-project/pactus/wallet/vault"
)

type Storage struct {
	path  string
	store store
}

func Create(path string, network genesis.ChainType, vault *vault.Vault) (*Storage, error) {
	store := store{
		Version:    VersionLatest,
		UUID:       uuid.New(),
		CreatedAt:  util.RoundNow(1),
		Network:    network,
		DefaultFee: amount.Amount(10_000_000),
		Vault:      *vault,
		Addresses:  make(map[string]*wtypes.AddressInfo),
	}

	if err := store.Save(path); err != nil {
		return nil, err
	}

	return Open(path)
}

func Open(path string) (*Storage, error) {
	if err := upgrade(path); err != nil {
		return nil, err
	}

	data, err := util.ReadFile(path)
	if err != nil {
		return nil, err
	}

	var store store
	if err := json.Unmarshal(data, &store); err != nil {
		return nil, err
	}

	if err := store.ValidateCRC(); err != nil {
		return nil, err
	}

	return &Storage{
		path:  path,
		store: store,
	}, nil
}

func (*Storage) Close() error {
	return nil
}

func (s *Storage) save() error {
	return s.store.Save(s.path)
}

func (s *Storage) WalletInfo() *wtypes.WalletInfo {
	return &wtypes.WalletInfo{
		Path:       s.path,
		Driver:     wtypes.DriverLegacyJSON,
		Version:    s.store.Version,
		Network:    s.store.Network,
		DefaultFee: s.store.DefaultFee,
		UUID:       s.store.UUID.String(),
		Encrypted:  s.store.Vault.IsEncrypted(),
		Neutered:   s.store.Vault.IsNeutered(),
		CreatedAt:  s.store.CreatedAt,
	}
}

func (s *Storage) Vault() *vault.Vault {
	return &s.store.Vault
}

func (s *Storage) UpdateVault(vault *vault.Vault) error {
	s.store.Vault = *vault

	return s.save()
}

func (s *Storage) SetDefaultFee(fee amount.Amount) error {
	s.store.DefaultFee = fee

	return s.save()
}

func (s *Storage) AllAddresses() []*wtypes.AddressInfo {
	addrs := make([]*wtypes.AddressInfo, 0, len(s.store.Addresses))
	for _, info := range s.store.Addresses {
		addrs = append(addrs, info)
	}

	return addrs
}

func (s *Storage) AddressInfo(address string) (*wtypes.AddressInfo, error) {
	info, exists := s.store.Addresses[address]
	if !exists {
		return nil, storage.ErrNotFound
	}

	return info, nil
}

func (s *Storage) InsertAddress(info *wtypes.AddressInfo) error {
	s.store.Addresses[info.Address] = info

	return s.save()
}

func (s *Storage) HasAddress(address string) bool {
	_, exists := s.store.Addresses[address]

	return exists
}

func (s *Storage) AddressCount() int {
	return len(s.store.Addresses)
}

func (s *Storage) UpdateAddress(info *wtypes.AddressInfo) error {
	s.store.Addresses[info.Address] = info

	return s.save()
}

func (*Storage) InsertTransaction(_ *wtypes.TransactionInfo) error {
	return ErrUnsupported
}

func (*Storage) UpdateTransactionStatus(_ int64, _ wtypes.TransactionStatus, _ types.Height, _ uint32) error {
	return ErrUnsupported
}

func (*Storage) HasTransaction(_ string) bool {
	return false
}

func (*Storage) GetTransaction(_ int64) (*wtypes.TransactionInfo, error) {
	return nil, ErrUnsupported
}

func (*Storage) GetPendingTransactions() (map[string]*wtypes.TransactionInfo, error) {
	return nil, ErrUnsupported
}

func (*Storage) QueryTransactions(_ storage.QueryParams) ([]*wtypes.TransactionInfo, error) {
	return nil, ErrUnsupported
}

func (s *Storage) Clone(path string) (storage.WalletStorage, error) {
	cloned := store{
		Version:    s.store.Version,
		UUID:       uuid.New(),
		CreatedAt:  util.RoundNow(1),
		Network:    s.store.Network,
		DefaultFee: s.store.DefaultFee,
		Vault:      s.store.Vault,
		Addresses:  s.store.Addresses,
	}

	strg := &Storage{
		path:  path,
		store: cloned,
	}

	err := strg.save()
	if err != nil {
		return nil, err
	}

	return strg, nil
}

func (*Storage) IsLegacy() bool {
	return true
}
