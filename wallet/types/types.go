package types

import (
	"fmt"
	"time"

	"github.com/pactus-project/pactus/crypto"
	"github.com/pactus-project/pactus/genesis"
	"github.com/pactus-project/pactus/types"
	"github.com/pactus-project/pactus/types/amount"
	"github.com/pactus-project/pactus/types/tx"
	"github.com/pactus-project/pactus/types/tx/payload"
)

// Storage driver names reported by WalletInfo.Driver.
const (
	// DriverSQLite is the driver name for SQLite-based wallets.
	DriverSQLite = "SQLite"
	// DriverLegacyJSON is the driver name for legacy JSON wallets.
	DriverLegacyJSON = "JSON (legacy)"
)

// IsLegacyDriver reports whether the given driver name refers to the legacy
// JSON wallet format.
func IsLegacyDriver(driver string) bool {
	return driver == DriverLegacyJSON
}

// WalletInfo represents the information about the wallet.
type WalletInfo struct {
	Version    int
	Driver     string
	Path       string
	Network    genesis.ChainType
	DefaultFee amount.Amount
	UUID       string
	Encrypted  bool
	Neutered   bool
	CreatedAt  time.Time
}

// AddressInfo represents the information about a wallet address.
type AddressInfo struct {
	Address   string             `json:"address"`
	PublicKey string             `json:"public_key"`
	Label     string             `json:"label"`
	Path      string             `json:"path"`
	Type      crypto.AddressType `json:"-"`
	Balance   amount.Amount      `json:"-"`
	Stake     amount.Amount      `json:"-"`
	CreatedAt time.Time          `json:"-"`
	UpdatedAt time.Time          `json:"-"`
}

type TransactionStatus int

const (
	TransactionStatusFailed    = TransactionStatus(-1)
	TransactionStatusPending   = TransactionStatus(0)
	TransactionStatusConfirmed = TransactionStatus(1)
)

func (ts TransactionStatus) String() string {
	switch ts {
	case TransactionStatusFailed:
		return "failed"
	case TransactionStatusPending:
		return "pending"
	case TransactionStatusConfirmed:
		return "confirmed"
	default:
		return "unknown"
	}
}

// TxDirection indicates whether to include incoming or outgoing transactions.
type TxDirection int

const (
	// TxDirectionAny includes both incoming and outgoing transactions.
	TxDirectionAny TxDirection = 0
	// TxDirectionIncoming includes only incoming transactions where the wallet receives funds.
	TxDirectionIncoming = 1
	// TxDirectionOutgoing includes only outgoing transactions where the wallet sends funds.
	TxDirectionOutgoing = 2
)

func (dir TxDirection) String() string {
	switch dir {
	case TxDirectionAny:
		return "any"
	case TxDirectionIncoming:
		return "incoming"
	case TxDirectionOutgoing:
		return "outgoing"
	default:
		return "unknown"
	}
}

type TransactionInfo struct {
	No          int64
	TxID        string
	Sender      string
	Receiver    string
	Direction   TxDirection
	Amount      amount.Amount
	Fee         amount.Amount
	Memo        string
	Status      TransactionStatus
	BlockHeight types.Height
	BlockTime   uint32
	PayloadType payload.Type
	Data        []byte
	Comment     string
	CreatedAt   time.Time
	UpdatedAt   time.Time
}

// MakeTransactionInfos builds one or more TransactionInfo entries from the given transaction.
//
// It may return multiple entries (one per recipient) to support batch transfer transactions.
// Note that the caller is responsible for setting the transaction direction.
func MakeTransactionInfos(trx *tx.Tx, status TransactionStatus, blockHeight types.Height) ([]*TransactionInfo, error) {
	data, err := trx.Bytes()
	if err != nil {
		return nil, fmt.Errorf("failed to serialize tx: %w", err)
	}

	type entry struct {
		receiver string
		amount   amount.Amount
	}

	value := trx.Payload().Value()
	entries := make([]entry, 0, 1)
	switch pld := trx.Payload().(type) {
	case *payload.TransferPayload:
		entries = append(entries, entry{pld.To.String(), value})
	case *payload.BondPayload:
		entries = append(entries, entry{pld.To.String(), value})
	case *payload.UnbondPayload:
		entries = append(entries, entry{pld.Validator.String(), value})
	case *payload.WithdrawPayload:
		entries = append(entries, entry{pld.To.String(), value})
	case *payload.SortitionPayload:
		entries = append(entries, entry{"", value})
	case *payload.AnchorPayload:
		// An anchor has no receiver: the deposit stays locked in the account of the sender.
		entries = append(entries, entry{"", value})
	case *payload.BatchTransferPayload:
		// Each recipient has its own entry, with the amount it receives.
		for _, recipient := range pld.Recipients {
			entries = append(entries, entry{recipient.To.String(), recipient.Amount})
		}
	}

	infos := make([]*TransactionInfo, len(entries))
	for i, ent := range entries {
		infos[i] = &TransactionInfo{
			TxID:        trx.ID().String(),
			Sender:      trx.Payload().Signer().String(),
			Receiver:    ent.receiver,
			Direction:   TxDirectionAny,
			Amount:      ent.amount,
			Fee:         trx.Fee(),
			Memo:        trx.Memo(),
			Status:      status,
			BlockHeight: blockHeight,
			PayloadType: trx.Payload().Type(),
			Data:        data,
		}
	}

	return infos, nil
}
