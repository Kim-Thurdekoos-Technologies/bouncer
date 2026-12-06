# Verify local SQLite and item-folder backup and restore

## Outcome

A local backup and restore workflow snapshots the SQLite database and item folders together and proves restored open waits and artifacts verify cleanly.

## Done when

- Backing up a store with an open wait and item artifacts produces a consistent SQLite copy and folder snapshot.
  `bouncer_store::creates_consistent_local_backup`
- Restoring into a clean scratch directory recovers the exact open wait, event history, and hash-verified artifacts.
  `bouncer_store::restores_waiting_item_and_artifacts`
- Restoring a corrupted archive, mismatched checksum, `..` path traversal, or escaping symlink fails closed with a clear error.
  `bouncer_store::rejects_corrupted_backup_restore`

## Not in this slice

- Remote cloud backup or multi-node replication.
- Hosted cluster deployment packages.

## Read first

- issues/unified-event-store/epic.md
- docs/description/feature-catalog.md
- docs/description/glossary.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
