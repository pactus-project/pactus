package sqlitestorage

import (
	"fmt"

	"github.com/pactus-project/gopkg/logger"
	"github.com/pactus-project/pactus/crypto"
)

func (s *Storage) upgrade() error {
	if !s.info.Network.IsMainnet() {
		crypto.ToTestnetHRP()
	}

	switch s.info.Version {
	case Version1:
		vlt := s.Vault()
		vlt.Purposes.PurposeBIP44.NextSecp256k1Index = 0
		err := s.saveVault(vlt)
		if err != nil {
			return err
		}

		s.info.Version = Version2
		logger.Info(fmt.Sprintf("wallet upgraded from version %d to version %d", Version1, Version2))

		if err := s.updateWalletEntry(keyVersion, fmt.Sprintf("%d", s.info.Version)); err != nil {
			return err
		}
		fallthrough

	case Version2:
		return s.upgradeToVersion3()

	case Version3:
		return nil

	default:
		return UnsupportedVersionError{
			WalletVersion:    s.info.Version,
			SupportedVersion: VersionLatest,
		}
	}
}

func (s *Storage) upgradeToVersion3() error {
	tx, err := s.db.BeginTx(s.ctx, nil)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback() }()

	if _, err := tx.ExecContext(s.ctx, "ALTER TABLE transactions ADD COLUMN block_time INTEGER NOT NULL DEFAULT 0"); err != nil {
		return err
	}
	if _, err := tx.ExecContext(s.ctx, updateWalletEntrySQL, fmt.Sprintf("%d", Version3), keyVersion); err != nil {
		return err
	}
	if err := tx.Commit(); err != nil {
		return err
	}

	s.info.Version = Version3
	return nil
}
