package sqlitestorage

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"time"

	_ "github.com/glebarez/go-sqlite" // sqlite driver
	"github.com/google/uuid"
	"github.com/pactus-project/pactus/genesis"
	"github.com/pactus-project/pactus/types"
	"github.com/pactus-project/pactus/types/amount"
	"github.com/pactus-project/pactus/types/tx/payload"
	"github.com/pactus-project/pactus/util"
	"github.com/pactus-project/pactus/wallet/storage"
	wtypes "github.com/pactus-project/pactus/wallet/types"
	"github.com/pactus-project/pactus/wallet/vault"
)

// Wallet metadata keys.
const (
	keyVersion    = "version"
	keyUUID       = "uuid"
	keyCreatedAt  = "created_at"
	keyNetwork    = "network"
	keyDefaultFee = "default_fee"
	keyVault      = "vault"
)

// Storage represents the SQLite-based wallet storage implementing IStorage interface.
type Storage struct {
	ctx  context.Context
	db   *sql.DB
	path string
	info *wtypes.WalletInfo
	vlt  *vault.Vault

	// lk protects the addresses: the event pipeline reads them for each block
	// while the wallet service adds new addresses.
	lk         sync.RWMutex
	addressMap map[string]*wtypes.AddressInfo
}

func dbPath(path string) string {
	return filepath.Join(path, "wallet.db")
}

func configurePragmas(ctx context.Context, db *sql.DB, lockingMode string) error {
	pragmas := []string{
		fmt.Sprintf("PRAGMA locking_mode=%s;", lockingMode),
		"PRAGMA journal_mode=WAL;",
		"PRAGMA synchronous=NORMAL;",
	}

	for _, pragma := range pragmas {
		if _, err := db.ExecContext(ctx, pragma); err != nil {
			return fmt.Errorf("failed to set pragma %q: %w", pragma, err)
		}
	}

	return nil
}

// createDBFile creates an empty database file that only its owner can access.
// SQLite creates the file with the default permissions otherwise,
// and the journal files take the permissions of the database file.
func createDBFile(path string) error {
	file, err := os.OpenFile(dbPath(path), os.O_CREATE|os.O_EXCL|os.O_WRONLY, 0o600)
	if err != nil {
		return fmt.Errorf("failed to create database file: %w", err)
	}

	return file.Close()
}

func openDB(ctx context.Context, path string, opts ...Option) (*sql.DB, error) {
	// Restrict a database file that an older version created with the default permissions.
	for _, suffix := range []string{"", "-wal", "-shm"} {
		_ = os.Chmod(dbPath(path)+suffix, 0o600)
	}

	dsn := fmt.Sprintf("file:%s?_busy_timeout=5000", dbPath(path))
	db, err := sql.Open("sqlite", dsn)
	if err != nil {
		return nil, fmt.Errorf("failed to open database: %w", err)
	}

	// The pragmas below are set on one connection only.
	// With the exclusive locking mode, a second connection of the pool can never get the lock,
	// and all its queries fail with "database is locked".
	db.SetMaxOpenConns(1)

	p := defaultSettings()
	for _, opt := range opts {
		opt(&p)
	}
	if err := configurePragmas(ctx, db, p.lockingMode); err != nil {
		_ = db.Close()

		return nil, err
	}

	return db, nil
}

// Create creates a new SQLite storage instance and initializes the schema.
func Create(ctx context.Context, path string, network genesis.ChainType, vlt *vault.Vault,
	opts ...Option,
) (*Storage, error) {
	if err := util.Mkdir(path); err != nil {
		return nil, err
	}

	if err := createDBFile(path); err != nil {
		return nil, err
	}

	db, err := openDB(ctx, path, opts...)
	if err != nil {
		return nil, err
	}

	// Initialize database schema
	tables := []string{
		createWalletTableSQL,
		createAddressesTableSQL,
		createTransactionsTableSQL,

		createAddressesUpdatedAtTriggerSQL,
		createTransactionsUpdatedAtTriggerSQL,

		createPendingNoIdxSQL,
		createTxSenderNoIdxSQL,
		createTxReceiverNoIdxSQL,
	}
	for _, query := range tables {
		if _, err := db.ExecContext(ctx, query); err != nil {
			_ = db.Close()

			return nil, fmt.Errorf("failed to create table: %w", err)
		}
	}

	// Marshal vault to JSON
	vaultJSON, err := json.Marshal(vlt)
	if err != nil {
		_ = db.Close()

		return nil, fmt.Errorf("failed to marshal vault: %w", err)
	}

	// Store wallet metadata
	// KeyValue represents a key-value pair for wallet entries.
	type KeyValue struct {
		Key   string
		Value string
	}

	entries := []KeyValue{
		{Key: keyVersion, Value: fmt.Sprintf("%d", VersionLatest)},
		{Key: keyUUID, Value: uuid.New().String()},
		{Key: keyCreatedAt, Value: fmt.Sprintf("%d", util.RoundNow(1).Unix())},
		{Key: keyNetwork, Value: fmt.Sprintf("%d", network)},
		{Key: keyDefaultFee, Value: fmt.Sprintf("%d", amount.Amount(10_000_000))},
		{Key: keyVault, Value: string(vaultJSON)},
	}

	for _, entry := range entries {
		if _, err := db.ExecContext(ctx, insertWalletEntrySQL, entry.Key, entry.Value); err != nil {
			_ = db.Close()

			return nil, fmt.Errorf("failed to insert wallet entry %s: %w", entry.Key, err)
		}
	}

	return open(ctx, db, path)
}

// Open opens an existing SQLite storage instance without creating schema.
func Open(ctx context.Context, path string, opts ...Option) (*Storage, error) {
	db, err := openDB(ctx, path, opts...)
	if err != nil {
		return nil, err
	}

	return open(ctx, db, path)
}

// open loads wallet info and returns a Storage instance.
func open(ctx context.Context, db *sql.DB, path string) (*Storage, error) {
	strg := &Storage{
		ctx:  ctx,
		db:   db,
		path: path,
	}

	// Load wallet info into memory
	if err := strg.loadWalletInfo(); err != nil {
		_ = db.Close()

		return nil, fmt.Errorf("failed to load wallet info: %w", err)
	}

	// Load addresses into memory
	if err := strg.loadAddresses(); err != nil {
		_ = db.Close()

		return nil, fmt.Errorf("failed to load addresses: %w", err)
	}

	// Upgrade the wallet
	if err := strg.upgrade(); err != nil {
		_ = db.Close()

		return nil, fmt.Errorf("failed to upgrade wallet: %w", err)
	}

	return strg, nil
}

// Close closes the database connection.
func (s *Storage) Close() error {
	if s.db != nil {
		return s.db.Close()
	}

	return nil
}

// WalletInfo returns the wallet information.
func (s *Storage) WalletInfo() *wtypes.WalletInfo {
	return s.info
}

// loadWalletInfo loads wallet information from the database into memory.
func (s *Storage) loadWalletInfo() error {
	// Fetch all wallet entries at once
	rows, err := s.db.QueryContext(s.ctx, selectAllWalletEntriesSQL)
	if err != nil {
		return fmt.Errorf("failed to query wallet entries: %w", err)
	}
	defer func() { _ = rows.Close() }()

	entries := make(map[string]string)
	for rows.Next() {
		var name, value string
		if err := rows.Scan(&name, &value); err != nil {
			return fmt.Errorf("failed to scan wallet entry: %w", err)
		}
		entries[name] = value
	}
	if err := rows.Err(); err != nil {
		return fmt.Errorf("failed to iterate wallet entries: %w", err)
	}

	version := 0
	if _, err := fmt.Sscanf(entries[keyVersion], "%d", &version); err != nil {
		return fmt.Errorf("failed to parse version: %w", err)
	}

	var defaultFee amount.Amount
	if _, err := fmt.Sscanf(entries[keyDefaultFee], "%d", &defaultFee); err != nil {
		return fmt.Errorf("failed to parse default fee: %w", err)
	}

	var createdAtUnix int64
	if _, err := fmt.Sscanf(entries[keyCreatedAt], "%d", &createdAtUnix); err != nil {
		return fmt.Errorf("failed to parse created_at: %w", err)
	}
	createdAt := time.Unix(createdAtUnix, 0)

	// Parse network type
	var network genesis.ChainType
	if _, err := fmt.Sscanf(entries[keyNetwork], "%d", &network); err != nil {
		return fmt.Errorf("failed to parse network: %w", err)
	}

	var vlt vault.Vault
	if vaultJSON, ok := entries[keyVault]; ok {
		if err := json.Unmarshal([]byte(vaultJSON), &vlt); err != nil {
			return fmt.Errorf("failed to unmarshal vault: %w", err)
		}
	}
	s.vlt = &vlt

	s.info = &wtypes.WalletInfo{
		Path:       s.path,
		Driver:     wtypes.DriverSQLite,
		Version:    version,
		Network:    network,
		DefaultFee: defaultFee,
		UUID:       entries[keyUUID],
		Encrypted:  s.vlt.IsEncrypted(),
		Neutered:   s.vlt.IsNeutered(),
		CreatedAt:  createdAt,
	}

	return nil
}

// loadAddresses loads addresses into memory.
func (s *Storage) loadAddresses() error {
	rows, err := s.db.QueryContext(s.ctx, selectAllAddressesSQL)
	if err != nil {
		return fmt.Errorf("failed to query addresses: %w", err)
	}
	defer func() { _ = rows.Close() }()

	addressMap := make(map[string]*wtypes.AddressInfo)
	for rows.Next() {
		addr, err := scanAddress(rows)
		if err != nil {
			return fmt.Errorf("failed to scan address: %w", err)
		}

		addressMap[addr.Address] = addr
	}

	if err := rows.Err(); err != nil {
		return err
	}

	s.lk.Lock()
	s.addressMap = addressMap
	s.lk.Unlock()

	return nil
}

// Vault returns the vault.
func (s *Storage) Vault() *vault.Vault {
	return s.vlt
}

// UpdateVault updates the vault in storage.
func (s *Storage) UpdateVault(vlt *vault.Vault) error {
	// A neutered wallet is given to others, so the key store it replaces must not stay in the file.
	scrub := vlt.IsNeutered() && !s.info.Neutered
	if scrub {
		if _, err := s.db.ExecContext(s.ctx, "PRAGMA secure_delete=ON;"); err != nil {
			return fmt.Errorf("failed to enable secure delete: %w", err)
		}
	}

	if err := s.saveVault(vlt); err != nil {
		return err
	}

	if scrub {
		if err := s.scrub(); err != nil {
			return err
		}
	}
	s.vlt = vlt
	s.info.Encrypted = vlt.IsEncrypted()
	s.info.Neutered = vlt.IsNeutered()

	return nil
}

// scrub rewrites the database file and empties the write-ahead log,
// so the replaced values can't be recovered from the free pages or from the log.
func (s *Storage) scrub() error {
	for _, query := range []string{"VACUUM;", "PRAGMA wal_checkpoint(TRUNCATE);"} {
		if _, err := s.db.ExecContext(s.ctx, query); err != nil {
			return fmt.Errorf("failed to scrub database: %w", err)
		}
	}

	return nil
}

// SetDefaultFee sets the default fee.
func (s *Storage) SetDefaultFee(fee amount.Amount) error {
	if err := s.updateWalletEntry(keyDefaultFee, fmt.Sprintf("%d", fee)); err != nil {
		return err
	}
	s.info.DefaultFee = fee

	return nil
}

// AllAddresses returns all addresses in the wallet.
func (s *Storage) AllAddresses() []*wtypes.AddressInfo {
	s.lk.RLock()
	defer s.lk.RUnlock()

	addresses := make([]*wtypes.AddressInfo, 0, len(s.addressMap))
	for _, addr := range s.addressMap {
		addresses = append(addresses, addr)
	}

	return addresses
}

// AddressCount returns the number of addresses in the wallet.
func (s *Storage) AddressCount() int {
	s.lk.RLock()
	defer s.lk.RUnlock()

	return len(s.addressMap)
}

// AddressInfo returns the address information for the given address.
func (s *Storage) AddressInfo(address string) (*wtypes.AddressInfo, error) {
	s.lk.RLock()
	defer s.lk.RUnlock()

	info, exists := s.addressMap[address]
	if !exists {
		return nil, storage.ErrNotFound
	}

	return info, nil
}

// InsertAddress inserts a new address.
func (s *Storage) InsertAddress(info *wtypes.AddressInfo) error {
	_, err := s.db.ExecContext(s.ctx, insertAddressSQL,
		info.Address, info.PublicKey, info.Label, info.Path)
	if err != nil {
		return err
	}

	return s.loadAddress(info.Address)
}

// UpdateAddress updates an existing address.
func (s *Storage) UpdateAddress(info *wtypes.AddressInfo) error {
	_, err := s.db.ExecContext(s.ctx, updateAddressSQL,
		info.Label, info.PublicKey, info.Path, info.Address)
	if err != nil {
		return err
	}

	return s.loadAddress(info.Address)
}

// loadAddress reads one address from the database into memory, with the dates the database sets.
// Reading all the addresses again for each new one made the recovery of a wallet quadratic.
func (s *Storage) loadAddress(address string) error {
	info, err := scanAddress(s.db.QueryRowContext(s.ctx, selectAddressSQL, address))
	if err != nil {
		return fmt.Errorf("failed to load address: %w", err)
	}

	s.lk.Lock()
	s.addressMap[address] = info
	s.lk.Unlock()

	return nil
}

// HasAddress checks if an address exists.
func (s *Storage) HasAddress(address string) bool {
	s.lk.RLock()
	defer s.lk.RUnlock()

	_, exists := s.addressMap[address]

	return exists
}

// InsertTransaction inserts a new transaction.
// It returns an error if the transaction is already stored for the same receiver.
func (s *Storage) InsertTransaction(info *wtypes.TransactionInfo) error {
	result, err := s.db.ExecContext(
		s.ctx, insertTransactionSQL,
		info.TxID,
		info.Sender,
		info.Receiver,
		info.Direction,
		info.Amount,
		info.Fee,
		info.Memo,
		info.Status,
		info.BlockHeight,
		info.BlockTime,
		int(info.PayloadType),
		info.Data,
		info.Comment,
	)
	if err != nil {
		return err
	}

	info.No, _ = result.LastInsertId()

	return nil
}

// UpdateTransactionStatus updates the status, block height and block time of the transaction with the given primary key.
// A batch transfer has one entry per recipient, and all of them are updated.
func (s *Storage) UpdateTransactionStatus(no int64, status wtypes.TransactionStatus, blockHeight types.Height, blockTime uint32) error {
	_, err := s.db.ExecContext(s.ctx, updateTransactionStatusSQL, int(status), blockHeight, blockTime, no)

	return err
}

// HasTransaction checks if a transaction exists by transaction ID.
func (s *Storage) HasTransaction(txID string) bool {
	var count int
	err := s.db.QueryRowContext(s.ctx, countTransactionByTxIDSQL, txID).Scan(&count)
	if err != nil {
		return false
	}

	return count > 0
}

// scanner is an interface that both *sql.Row and *sql.Rows satisfy.
type scanner interface {
	Scan(dest ...any) error
}

// scanAddress scans a row into an AddressInfo struct.
func scanAddress(s scanner) (*wtypes.AddressInfo, error) {
	var info wtypes.AddressInfo

	err := s.Scan(
		&info.Address,
		&info.PublicKey,
		&info.Label,
		&info.Path,
		&info.CreatedAt,
		&info.UpdatedAt,
	)
	if err != nil {
		return nil, err
	}

	return &info, nil
}

// scanTransaction scans a row into a TransactionInfo struct.
func scanTransaction(s scanner) (*wtypes.TransactionInfo, error) {
	var info wtypes.TransactionInfo
	var status, payloadType int

	err := s.Scan(
		&info.No,
		&info.TxID,
		&info.Sender,
		&info.Receiver,
		&info.Direction,
		&info.Amount,
		&info.Fee,
		&info.Memo,
		&status,
		&info.BlockHeight,
		&info.BlockTime,
		&payloadType,
		&info.Data,
		&info.Comment,
		&info.CreatedAt,
		&info.UpdatedAt,
	)
	if err != nil {
		return nil, err
	}

	info.Status = wtypes.TransactionStatus(status)
	info.PayloadType = payload.Type(payloadType)

	return &info, nil
}

// GetTransaction retrieves a transaction by primary key.
func (s *Storage) GetTransaction(no int64) (*wtypes.TransactionInfo, error) {
	info, err := scanTransaction(s.db.QueryRowContext(s.ctx, selectTransactionByNoSQL, no))
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, storage.ErrNotFound
		}

		return nil, err
	}

	return info, nil
}

// QueryTransactions returns transactions matching the provided filters with pagination.
// Empty or "*" address value is treated as no filter. Filters are combined with AND.
func (s *Storage) QueryTransactions(params storage.QueryParams) ([]*wtypes.TransactionInfo, error) {
	conditions := make([]string, 0, 3)
	args := make([]any, 0, 6)

	if params.Direction != wtypes.TxDirectionAny {
		conditions = append(conditions, "direction = ?")
		args = append(args, params.Direction)
	}

	if params.Address != "*" {
		switch params.Direction {
		case wtypes.TxDirectionAny:
			conditions = append(conditions, "(sender = ? OR receiver = ?)")
			args = append(args, params.Address, params.Address)
		case wtypes.TxDirectionIncoming:
			conditions = append(conditions, "receiver = ?")
			args = append(args, params.Address)
		case wtypes.TxDirectionOutgoing:
			conditions = append(conditions, "sender = ?")
			args = append(args, params.Address)
		}
	}

	where := ""
	if len(conditions) > 0 {
		where = "WHERE " + strings.Join(conditions, " AND ")
	}

	// Apply pagination
	args = append(args, params.Count, params.Skip)

	var queryBuilder strings.Builder
	queryBuilder.WriteString(`
		SELECT
			no, tx_id, sender, receiver, direction, amount, fee, memo, status, block_height, block_time, payload_type,
			data, comment, created_at, updated_at
		FROM transactions
	`)
	if where != "" {
		queryBuilder.WriteString(where)
		queryBuilder.WriteString("\n")
	}
	queryBuilder.WriteString(`ORDER BY no DESC
		LIMIT ? OFFSET ?`)

	query := queryBuilder.String()

	rows, err := s.db.QueryContext(s.ctx, query, args...)
	if err != nil {
		return nil, err
	}
	defer func() { _ = rows.Close() }()

	transactions := make([]*wtypes.TransactionInfo, 0)
	for rows.Next() {
		info, err := scanTransaction(rows)
		if err != nil {
			return nil, err
		}

		transactions = append(transactions, info)
	}

	return transactions, rows.Err()
}

// GetPendingTransactions returns pending transactions keyed by transaction ID.
func (s *Storage) GetPendingTransactions() (map[string]*wtypes.TransactionInfo, error) {
	rows, err := s.db.QueryContext(s.ctx, selectPendingTransactionsSQL, int(wtypes.TransactionStatusPending))
	if err != nil {
		return nil, err
	}
	defer func() { _ = rows.Close() }()

	pending := make(map[string]*wtypes.TransactionInfo)
	for rows.Next() {
		info, err := scanTransaction(rows)
		if err != nil {
			return nil, err
		}

		pending[info.TxID] = info
	}

	return pending, rows.Err()
}

// Clone creates a copy of the storage at a new path.
func (s *Storage) Clone(path string) (storage.WalletStorage, error) {
	if err := util.Mkdir(path); err != nil {
		return nil, err
	}

	if err := createDBFile(path); err != nil {
		return nil, err
	}

	// Use VACUUM INTO to create a backup
	_, err := s.db.ExecContext(s.ctx, "VACUUM INTO ?", dbPath(path))
	if err != nil {
		return nil, fmt.Errorf("failed to backup database: %w", err)
	}

	// Open the cloned database
	clonedStorage, err := Open(s.ctx, path)
	if err != nil {
		return nil, err
	}

	// Update UUID and CreatedAt for the cloned wallet
	newUUID := uuid.New().String()
	if err := clonedStorage.updateWalletEntry(keyUUID, newUUID); err != nil {
		_ = clonedStorage.Close()

		return nil, err
	}
	clonedStorage.info.UUID = newUUID

	newCreatedAt := util.RoundNow(1)
	if err := clonedStorage.updateWalletEntry(keyCreatedAt, fmt.Sprintf("%d", newCreatedAt.Unix())); err != nil {
		_ = clonedStorage.Close()

		return nil, err
	}
	clonedStorage.info.CreatedAt = newCreatedAt
	clonedStorage.info.Path = path

	return clonedStorage, nil
}

func (s *Storage) updateWalletEntry(key, value string) error {
	_, err := s.db.ExecContext(s.ctx, updateWalletEntrySQL, value, key)

	return err
}

func (s *Storage) saveVault(vlt *vault.Vault) error {
	vaultJSON, err := json.Marshal(vlt)
	if err != nil {
		return fmt.Errorf("failed to marshal vault: %w", err)
	}

	return s.updateWalletEntry(keyVault, string(vaultJSON))
}

func (*Storage) IsLegacy() bool {
	return false
}
