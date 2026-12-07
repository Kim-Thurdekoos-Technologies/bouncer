# Audit and add the embedded SQLite crate to bouncer-store

## Outcome

The `bouncer-store` crate skeleton pins the audited embedded SQLite crate in `[workspace.dependencies]` and `Cargo.lock` with a minimal in-memory SQLite smoke test and zero copyleft licenses.

## Done when

- `bouncer-store` opens an embedded in-memory SQLite database and runs a deterministic read-write query using the pinned workspace crate.
  `bouncer_store::opens_in_memory_sqlite`
- `bouncer-store` returns an error instead of panicking or succeeding silently when executing malformed SQL against an embedded in-memory database.
  `bouncer_store::rejects_invalid_sqlite_sql`

## Not in this slice

- Writing SQLite schema migrations or event-log logic in `bouncer-store`.
- PDF or DOCX crate license audits.

## Read first

- issues/unified-event-store/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- deny.toml
- AGENTS.md
