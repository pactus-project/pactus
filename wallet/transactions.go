package wallet

import (
	"github.com/pactus-project/gopkg/logger"
	"github.com/pactus-project/pactus/types"
	"github.com/pactus-project/pactus/types/block"
	"github.com/pactus-project/pactus/types/tx"
	"github.com/pactus-project/pactus/wallet/provider"
	"github.com/pactus-project/pactus/wallet/storage"
	wtypes "github.com/pactus-project/pactus/wallet/types"
)

type transactions struct {
	storage  storage.WalletStorage
	provider provider.WalletProvider
}

func newTransactions(storage storage.WalletStorage,
	provider provider.WalletProvider,
) transactions {
	return transactions{
		storage:  storage,
		provider: provider,
	}
}

// listTransactionsConfig contains options for listing transactions.
type listTransactionsConfig struct {
	direction wtypes.TxDirection
	address   string
	count     int
	skip      int
}

var defaultListTransactionsConfig = listTransactionsConfig{
	direction: wtypes.TxDirectionAny,
	address:   "*",
	count:     10,
	skip:      0,
}

// ListTransactionsOption is a functional option for ListTransactions.
type ListTransactionsOption func(*listTransactionsConfig)

// WithDirection filters transactions by direction (incoming or outgoing).
func WithDirection(dir wtypes.TxDirection) ListTransactionsOption {
	return func(cfg *listTransactionsConfig) {
		cfg.direction = dir
	}
}

// WithAddress filters transactions by the specified address.
func WithAddress(address string) ListTransactionsOption {
	return func(cfg *listTransactionsConfig) {
		if address != "" {
			cfg.address = address
		}
	}
}

// WithCount sets the maximum number of transactions to return.
func WithCount(count int) ListTransactionsOption {
	return func(cfg *listTransactionsConfig) {
		if count > 0 {
			cfg.count = count
		}
	}
}

// WithSkip sets the number of transactions to skip.
func WithSkip(skip int) ListTransactionsOption {
	return func(cfg *listTransactionsConfig) {
		if skip > 0 {
			cfg.skip = skip
		}
	}
}

func (t *transactions) ListTransactions(opts ...ListTransactionsOption) []*wtypes.TransactionInfo {
	if t.storage.IsLegacy() {
		return nil
	}

	cfg := defaultListTransactionsConfig
	for _, opt := range opts {
		opt(&cfg)
	}

	params := storage.QueryParams{
		Address:   cfg.address,
		Direction: cfg.direction,
		Count:     cfg.count,
		Skip:      cfg.skip,
	}

	txs, err := t.storage.QueryTransactions(params)
	if err != nil {
		logger.Warn("failed to query transactions", "error", err)
	}

	// Version 2 wallets may have confirmed transactions without a stored block time.
	t.fillMissingBlockTimes(txs)

	return txs
}

func (t *transactions) fillMissingBlockTimes(infos []*wtypes.TransactionInfo) {
	blockTimes := make(map[types.Height]uint32)
	for _, info := range infos {
		if info.Status != wtypes.TransactionStatusConfirmed || info.BlockTime != 0 {
			continue
		}

		blockTime, found := blockTimes[info.BlockHeight]
		if !found {
			_, height, timestamp, err := t.provider.GetTransaction(info.TxID)
			if err != nil || height != info.BlockHeight || timestamp == 0 {
				continue
			}
			blockTime = timestamp
			blockTimes[height] = timestamp
		}

		info.BlockTime = blockTime
		if err := t.storage.UpdateTransactionStatus(info.No, info.Status, info.BlockHeight, blockTime); err != nil {
			logger.Warn("failed to store transaction block time", "error", err, "id", info.TxID)
		}
	}
}

func (t *transactions) processEvent(event any) {
	if t.storage.IsLegacy() {
		return
	}

	switch evt := event.(type) {
	case *block.Block:
		t.processBlock(evt)
	case *tx.Tx:
		t.processTransaction(evt)
	default:
		// ignore other events
	}
}

func (t *transactions) processBlock(blk *block.Block) {
	pendingTxs, err := t.storage.GetPendingTransactions()
	if err != nil {
		logger.Warn("failed to get pending transactions", "error", err)
	}

	height := blk.Height()
	blockTime := blk.Header().UnixTime()

	for _, trx := range blk.Transactions() {
		txID := trx.ID().String()

		if pendingInfo, ok := pendingTxs[txID]; ok {
			err := t.storage.UpdateTransactionStatus(pendingInfo.No,
				wtypes.TransactionStatusConfirmed, height, blockTime)
			if err != nil {
				logger.Warn("failed to update transaction status", "error", err, "id", txID)
			} else {
				logger.Info("confirmed pending transaction", "id", txID)
			}

			delete(pendingTxs, txID)
			continue
		}

		_ = t.addTransactionWithStatus(trx, wtypes.TransactionStatusConfirmed, height, blockTime)
	}

	t.reconcilePendingTransactions(pendingTxs)
}

func (t *transactions) processTransaction(trx *tx.Tx) {
	_ = t.addTransactionWithStatus(trx, wtypes.TransactionStatusPending, 0, 0)
}

func (t *transactions) reconcilePendingTransactions(pendingTxs map[string]*wtypes.TransactionInfo) {
	for _, pendingInfo := range pendingTxs {
		trx, err := tx.FromBytes(pendingInfo.Data)
		if err != nil {
			continue
		}

		// A committed transaction is not pending anymore, and checking it again fails.
		// The wallet can miss its block, for example when the node restarts.
		_, height, blockTime, err := t.provider.GetTransaction(pendingInfo.TxID)
		if err == nil {
			err = t.storage.UpdateTransactionStatus(pendingInfo.No,
				wtypes.TransactionStatusConfirmed, height, blockTime)
			if err != nil {
				logger.Warn("failed to update transaction status", "error", err, "id", pendingInfo.TxID)
			}

			logger.Info("confirmed pending transaction", "id", pendingInfo.TxID, "blockHeight", height)

			continue
		}

		err = t.provider.CheckTransaction(pendingInfo.Data)
		if err != nil {
			logger.Warn("pending transaction is invalid", "error", err, "id", pendingInfo.TxID)
			err = t.storage.UpdateTransactionStatus(pendingInfo.No,
				wtypes.TransactionStatusFailed, 0, 0)
			if err != nil {
				logger.Warn("failed to update transaction status", "error", err, "id", pendingInfo.TxID)
			}

			continue
		}

		// Re-broadcast the transaction
		_, err = t.provider.SendTx(trx)
		if err != nil {
			logger.Debug("failed to re-broadcast pending transaction", "error", err, "id", pendingInfo.TxID)

			continue
		}
	}

}

func (t *transactions) AddTransactionByID(txID tx.ID) error {
	if t.storage.IsLegacy() {
		return nil
	}

	idStr := txID.String()
	if t.storage.HasTransaction(idStr) {
		return ErrTransactionExists
	}

	trx, height, blockTime, err := t.provider.GetTransaction(idStr)
	if err != nil {
		return err
	}

	return t.addTransactionWithStatus(trx, wtypes.TransactionStatusConfirmed, height, blockTime)
}

func (t *transactions) addTransactionWithStatus(trx *tx.Tx,
	status wtypes.TransactionStatus, blockHeight types.Height, blockTime uint32,
) error {
	txInfos, err := wtypes.MakeTransactionInfos(trx, status, blockHeight)
	if err != nil {
		return err
	}

	for _, info := range txInfos {
		info.BlockTime = blockTime
		if t.storage.HasAddress(info.Sender) {
			info.Direction = wtypes.TxDirectionOutgoing
		} else if t.storage.HasAddress(info.Receiver) {
			info.Direction = wtypes.TxDirectionIncoming
		} else {
			continue
		}

		if err := t.storage.InsertTransaction(info); err != nil {
			// The storage refuses a transaction that it holds already. It is the case of
			// a transaction of this wallet: it is recorded when it is broadcast, and
			// the pool reports it afterwards.
			if t.storage.HasTransaction(info.TxID) {
				logger.Debug("transaction is already recorded", "id", trx.ID())

				return nil
			}

			logger.Warn("failed to insert transaction into storage", "error", err, "id", trx.ID())

			return err
		}

		logger.Info("added outgoing transaction to wallet",
			"id", trx.ID(), "status", status, "blockHeight", blockHeight)
	}

	return nil
}
