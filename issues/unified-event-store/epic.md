# Build SQLite unified event store and bouncer CLI

## Outcome

`bouncer-store` persists one SQLite append-only event log, query views, and hash-verified artifacts with backup and restore, while `bouncer` CLI exposes local commands without a `seed` command.

## Decision

On 5 December 2026 Mia chose native Rust plus embedded SQLite for MVP 1, one unified append-only record (Q4), indefinite finished-item retention (Q5), CLI-first operation, and dropping `seed` outside tests (Q6/O-05).

## Done when

- `bouncer-store` pins its audited SQLite crate in `[workspace.dependencies]` and passes `deny.toml` and `judge / verdict`.
- One append-only SQLite log stores moves, approvals, refusals, and idempotent retry keys without duplicate progress tables.
- Views recover waits after restarts, order waits oldest first, keep finished items, and hash-verify artifact reads.
- `bouncer` CLI runs local commands with four exit codes, no auto-retry, no telemetry, and no `seed`.
- Local backup and restore recovers the SQLite file and item folders cleanly.

## Not in this epic

- HTTP API server, browser sessions, or Google sign-in.
- Privacy masking, model providers, or proposal checks.
- Any `seed` command or sample workflow outside tests.

## Open questions for Mia

- If the SQLite crate needs a permissive license outside `deny.toml` (such as BSD or Zlib), should `bouncer-judge` allow it?
- What local folder path and retention count do you want for SQLite and item backups?
