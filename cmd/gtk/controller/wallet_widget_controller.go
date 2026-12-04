//go:build gtk

package controller

import (
	"context"
	"strconv"
	"time"

	"github.com/diamondburned/gotk4/pkg/core/gioutil"
	"github.com/diamondburned/gotk4/pkg/gdk/v4"
	"github.com/diamondburned/gotk4/pkg/gtk/v4"
	"github.com/pactus-project/gopkg/scheduler"
	"github.com/pactus-project/pactus/cmd/gtk/assets"
	"github.com/pactus-project/pactus/cmd/gtk/gtkutil"
	"github.com/pactus-project/pactus/cmd/gtk/model"
	"github.com/pactus-project/pactus/cmd/gtk/view"
	"github.com/pactus-project/pactus/crypto"
	"github.com/pactus-project/pactus/types/amount"
	"github.com/pactus-project/pactus/types/tx/payload"
	"github.com/pactus-project/pactus/wallet/types"
	pactus "github.com/pactus-project/pactus/www/grpc/gen/go"
)

const (
	upgradeWalletConfirm = "This wallet is stored in the legacy JSON format. " +
		"Upgrade it to the SQLite format?\n\n" +
		"The wallet file will be migrated in place. Please make sure you have a backup."
	upgradeWalletDone = "The wallet was upgraded to the SQLite format."
)

// addressRow wraps the model addressRow for display purposes.
type addressRow struct {
	no   int
	addr *pactus.AddressInfo
}

type transactionRow struct {
	trx *pactus.WalletTransactionInfo
}

type WalletWidgetController struct {
	view           *view.WalletWidgetView
	model          *model.WalletModel
	lsAddresses    *gioutil.ListModel[addressRow]
	lsTransactions *gioutil.ListModel[transactionRow]
	txSkip         int
	txCount        int
}

func NewWalletWidgetController(view *view.WalletWidgetView, model *model.WalletModel) *WalletWidgetController {
	lsAddresses := gioutil.NewListModel[addressRow]()
	lsTransactions := gioutil.NewListModel[transactionRow]()

	view.ColViewAddresses.SetModel(gtk.NewSingleSelection(lsAddresses))
	view.ColViewTransactions.SetModel(gtk.NewSingleSelection(lsTransactions))

	return &WalletWidgetController{
		view:           view,
		model:          model,
		lsAddresses:    lsAddresses,
		lsTransactions: lsTransactions,
		txCount:        20,
	}
}

func (c *WalletWidgetController) BuildView(ctx context.Context, nav *Navigator) error {
	gtkutil.IdleAddSync(func() {
		gtkutil.ColumnViewSetup(c.view.ColViewAddresses, c.lsAddresses)
		gtkutil.ColumnViewSetup(c.view.ColViewTransactions, c.lsTransactions)

		// Setup address columns
		gtkutil.ColumnViewAppendTextColumnEx(c.view.ColViewAddresses, "No", 0, false, "cell-dim",
			func(row addressRow) string {
				return strconv.Itoa(row.no)
			})
		gtkutil.ColumnViewAppendAddressColumn(c.view.ColViewAddresses, "Address", func(row addressRow) string {
			return row.addr.Address
		})
		gtkutil.ColumnViewAppendTextColumn(c.view.ColViewAddresses, "Type", func(row addressRow) string {
			typ := crypto.AddressType(row.addr.AddressType)
			if typ == crypto.AddressTypeTreasury {
				return ""
			}

			return typ.String()
		})
		gtkutil.ColumnViewAppendTextColumnEx(c.view.ColViewAddresses, "Label", 0, false, "",
			func(row addressRow) string {
				return row.addr.Label
			})
		gtkutil.ColumnViewAppendTextColumnEx(c.view.ColViewAddresses, "Balance", 1, false, "cell-num",
			func(row addressRow) string {
				return amount.Amount(row.addr.Balance).String()
			})
		gtkutil.ColumnViewAppendTextColumnEx(c.view.ColViewAddresses, "Stake", 1, false, "cell-num",
			func(row addressRow) string {
				return amount.Amount(row.addr.Stake).String()
			})
		// Setup transaction columns
		gtkutil.ColumnViewAppendTextColumnEx(c.view.ColViewTransactions, "No", 0, false, "cell-dim",
			func(row transactionRow) string {
				return strconv.Itoa(int(row.trx.No))
			})
		gtkutil.ColumnViewAppendTextColumnEx(c.view.ColViewTransactions, "Time", 0, false, "",
			func(row transactionRow) string {
				if row.trx.GetStatus() == pactus.TransactionStatus_TRANSACTION_STATUS_CONFIRMED {
					return gtkutil.FormatTimeAgo(int64(row.trx.GetBlockTime()))
				}
				return gtkutil.FormatTimeAgo(row.trx.GetCreatedAt())
			})
		gtkutil.ColumnViewAppendAddressColumn(c.view.ColViewTransactions, "ID", func(row transactionRow) string {
			return row.trx.TxId
		})
		gtkutil.ColumnViewAppendAddressColumn(c.view.ColViewTransactions, "Sender", func(row transactionRow) string {
			return row.trx.Sender
		})
		gtkutil.ColumnViewAppendAddressColumn(c.view.ColViewTransactions, "Receiver", func(row transactionRow) string {
			return row.trx.Receiver
		})
		gtkutil.ColumnViewAppendTextColumnEx(c.view.ColViewTransactions, "Type", 0, false, "",
			func(row transactionRow) string {
				return payload.Type(row.trx.PayloadType).String()
			})
		gtkutil.ColumnViewAppendTextColumnEx(c.view.ColViewTransactions, "Amount", 1, false, "cell-num",
			func(row transactionRow) string {
				return amount.Amount(row.trx.Amount).String()
			})
		gtkutil.ColumnViewAppendIconTextColumn(c.view.ColViewTransactions, "Direction",
			func(row transactionRow) (*gdk.Texture, string) {
				return getDirectionTextWithIcon(types.TxDirection(row.trx.Direction))
			})
		gtkutil.ColumnViewAppendTextColumnEx(c.view.ColViewTransactions, "Status", 0, false, "",
			func(row transactionRow) string {
				return types.TransactionStatus(row.trx.Status).String()
			})
		gtkutil.ColumnViewAppendEllipsizedColumn(c.view.ColViewTransactions, "Comment", func(row transactionRow) string {
			return row.trx.Comment
		})
	})

	info, err := c.model.WalletInfo()

	gtkutil.IdleAddSync(func() {
		if err == nil {
			c.view.LabelName.SetText(c.model.WalletName())
			c.view.LabelCreatedAt.SetText(time.Unix(info.CreatedAt, 0).Format(time.RFC1123))
			c.view.LabelLocation.SetText(info.Path)
		}

		gtkutil.ConnectButtonSignal(c.view.BtnNewAddress, nav.ShowWalletNewAddress)
		gtkutil.ConnectButtonSignal(c.view.BtnShowSeed, nav.ShowWalletShowSeed)
		gtkutil.ConnectButtonSignal(c.view.BtnChangePassword, nav.ShowWalletChangePassword)
		gtkutil.ConnectButtonSignal(c.view.BtnSetDefaultFee, nav.ShowWalletSetDefaultFee)
		gtkutil.ConnectButtonSignal(c.view.BtnRefreshAddresses, c.RefreshAddresses)
		gtkutil.ConnectButtonSignal(c.view.BtnUpgradeWallet, c.upgradeWallet)

		gtkutil.ConnectButtonSignal(c.view.BtnTxRefresh, c.RefreshTransactions)
		gtkutil.ConnectButtonSignal(c.view.BtnTxNext, c.nextTransactionsPage)
		gtkutil.ConnectButtonSignal(c.view.BtnTxPrev, c.prevTransactionsPage)

		gtkutil.CaptureDoubleClick(&c.view.ColViewAddresses.Widget, c.ShowAddressDetails)

		// The periodic refresh below skips the parts that are not on screen,
		// so refresh each part as soon as it is shown again. Otherwise the
		// wallet page shows stale values until the next refresh tick.
		// The refresh runs in the background to keep page switching smooth.
		c.view.BoxInfo.ConnectMap(func() { go c.RefreshInfo() })
		c.view.BoxAddresses.ConnectMap(func() { go c.RefreshAddresses() })
		c.view.BoxTransactions.ConnectMap(func() { go c.RefreshTransactions() })
	})

	scheduler.Every(refreshWalletInterval).Do(ctx, func(context.Context) {
		if gtkutil.IsWidgetShowing(&c.view.BoxInfo.Widget) {
			c.RefreshInfo()
		}

		if gtkutil.IsWidgetShowing(&c.view.BoxAddresses.Widget) {
			c.RefreshAddresses()
		}

		if gtkutil.IsWidgetShowing(&c.view.BoxTransactions.Widget) {
			c.RefreshTransactions()
		}
	})

	c.RefreshInfo()
	c.RefreshAddresses()
	c.RefreshTransactions()

	return nil
}

func (c *WalletWidgetController) SetupMenu(appWindow *gtk.ApplicationWindow) {
	gtkutil.CreateContextMenu(appWindow, &c.view.ColViewAddresses.Widget, []gtkutil.ContextMenuItem{
		{
			Label:  "Update _Label",
			Action: c.ShowUpdateLabel,
		},
		{
			Label:  "_Details",
			Action: c.ShowAddressDetails,
		},
		{
			Label:  "_Private Key",
			Action: c.ShowPrivateKey,
		},
	})
}

// getDirectionTextWithIcon returns the icon and text for the transaction direction.
func getDirectionTextWithIcon(dir types.TxDirection) (*gdk.Texture, string) {
	switch dir {
	case types.TxDirectionIncoming:
		return assets.IconArrowIncomingTexture, "incoming"
	case types.TxDirectionOutgoing:
		return assets.IconArrowOutgoingTexture, "outgoing"
	case types.TxDirectionAny:
		return nil, "any"
	default:
		return nil, "unknown"
	}
}

func (c *WalletWidgetController) RefreshInfo() {
	gtkutil.Logf("refreshing wallet info")

	balance, _ := c.model.TotalBalance()
	stake, _ := c.model.TotalStake()
	balanceStr := balance.String()
	stakeStr := stake.String()

	info, err := c.model.WalletInfo()
	if err != nil {
		return
	}

	gtkutil.IdleAddSync(func() {
		c.view.LabelDriver.SetText(info.Driver)
		c.view.BtnUpgradeWallet.SetVisible(types.IsLegacyDriver(info.Driver))
		c.view.LabelEncrypted.SetText(gtkutil.YesNo(info.Encrypted))
		c.view.LabelEncrypted.SetText(gtkutil.YesNo(info.Encrypted))
		c.view.LabelTotalBalance.SetText(balanceStr)
		c.view.LabelTotalStake.SetText(stakeStr)
		c.view.LabelDefaultFee.SetText(amount.Amount(info.DefaultFee).String())
	})
}

// upgradeWallet migrates a legacy JSON wallet to the SQLite format.
func (c *WalletWidgetController) upgradeWallet() {
	parent := gtkutil.MainWindow()

	gtkutil.ShowQuestionDialog(parent, upgradeWalletConfirm, func(res int) {
		if res != int(gtk.ResponseYes) {
			return
		}

		go func() {
			if err := c.model.MigrateWallet(); err != nil {
				gtkutil.ShowErrorDialog(parent, err.Error(), nil)

				return
			}

			gtkutil.ShowInfoDialog(parent, upgradeWalletDone, nil)
			c.RefreshInfo()
		}()
	})
}

// RefreshAddresses updates the address list from the model.
func (c *WalletWidgetController) RefreshAddresses() {
	gtkutil.Logf("refreshing wallet addresses")

	infos, err := c.model.ListAddresses()
	if err != nil {
		return
	}
	var rows []addressRow
	for no, addr := range infos {
		rows = append(rows, addressRow{no: no + 1, addr: addr})
	}

	gtkutil.IdleAddSync(func() {
		gtkutil.SyncListModel(c.lsAddresses, rows)
	})
}

// RefreshTransactions updates the transaction list.
func (c *WalletWidgetController) RefreshTransactions() {
	gtkutil.Logf("refreshing wallet transactions: count: %v, skip:%v", c.txCount, c.txSkip)

	infos, err := c.model.Transactions(c.txCount, c.txSkip)
	if err != nil {
		return
	}

	var rows []transactionRow
	for _, trx := range infos {
		rows = append(rows, transactionRow{trx: trx})
	}

	gtkutil.IdleAddAsync(func() {
		gtkutil.SyncListModel(c.lsTransactions, rows)
		hasNext := len(infos) == c.txCount
		c.view.SetTxPager(c.txSkip > 0, hasNext)
	})
}

func (c *WalletWidgetController) ShowUpdateLabel() {
	addr := c.getSelectedAddress()
	if addr == nil {
		return
	}

	dlgView := view.NewAddressLabelDialogView()
	dlgCtrl := NewAddressLabelDialogController(dlgView, c.model)

	dlgCtrl.Show(addr.Address, func() {
		go c.RefreshAddresses()
	})
}

func (c *WalletWidgetController) ShowAddressDetails() {
	addr := c.getSelectedAddress()
	if addr == nil {
		return
	}

	dlgView := view.NewAddressDetailsDialogView()
	dlgCtrl := NewAddressDetailsDialogController(dlgView, c.model)

	dlgCtrl.Show(addr)
}

func (c *WalletWidgetController) ShowPrivateKey() {
	addr := c.getSelectedAddress()
	if addr == nil {
		return
	}

	dlgView := view.NewAddressPrivateKeyDialogView()
	dlgCtrl := NewAddressPrivateKeyDialogController(dlgView, c.model)

	dlgCtrl.Show(addr.Address)
}

func (c *WalletWidgetController) prevTransactionsPage() {
	if c.txSkip >= c.txCount {
		c.txSkip -= c.txCount
	} else {
		c.txSkip = 0
	}
	c.RefreshTransactions()
}

func (c *WalletWidgetController) nextTransactionsPage() {
	c.txSkip += c.txCount
	c.RefreshTransactions()
}

// getSelectedAddress returns the selected address, or nil when no address is selected,
// for example when the list is empty.
func (c *WalletWidgetController) getSelectedAddress() *pactus.AddressInfo {
	row := gtkutil.ColumnViewGetSelectedItem(c.view.ColViewAddresses, c.lsAddresses)

	return row.addr
}
