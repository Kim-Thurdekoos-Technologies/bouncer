# Persist workflow migrations and add CLI dry-run preview

## Outcome

`bouncer-store` appends migrations atomically with retry-key idempotency and restart recovery, while `bouncer-cli` adds zero-write `migrate --dry-run` previews and `migrate` with four exit codes.

## Done when

- Accepted migrations and refusals append atomically to the SQLite log with actor, reason, and target version, recovering identically across restarts.
  `bouncer_store::persists_and_recovers_migration`
- Replaying a migration retry key returns the original result; different inputs fail and refusals never consume the key.
  `bouncer_store::enforces_migration_retry_idempotency`
- `bouncer migrate --dry-run` prints stage mappings and expired locks or confirmations with zero database writes.
  `bouncer_cli::previews_migrate_dry_run_without_writes`
- `bouncer migrate` exits 0 on success, 1 on refusal, 2 on usage error, and 3 on I/O failure with single-line errors.
  `bouncer_cli::runs_migrate_with_four_exit_codes`

## Not in this slice

- HTTP API routes or web UI migration screens.
- Batch migrations across items or proposal-specific maps.

## Read first

- issues/workflow-version-migration/epic.md
- issues/workflow-version-migration/01-pure-migration-plan-and-apply.md
- issues/unified-event-store/02-sqlite-append-only-log.md
- issues/unified-event-store/05-bouncer-cli-local-commands.md
- docs/adr/0004-module-boundaries-and-storage.md
