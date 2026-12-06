# Audit and add the embedded SQLite crate to bouncer-store

## Outcome

The `bouncer-store` crate skeleton pins the audited embedded SQLite crate in `[workspace.dependencies]` and `Cargo.lock` with zero copyleft licenses and passing `judge / verdict`.

## Done when

- `crates/bouncer-store/Cargo.toml` declares the chosen SQLite crate via root `[workspace.dependencies]` so `cargo tree` includes its transitive graph.
  `cargo tree -p bouncer-store --locked`
- Every transitive license in `bouncer-store` passes `deny.toml` with zero copyleft (`AGPL`, `GPL`, `LGPL`) crates.
  `cargo deny --offline check bans licenses sources`
- Any needed permissive license update lands in `bouncer-judge` first by Mia and passes GitHub's `deny.toml` parity check.
  `judge / verdict`

## Not in this slice

- Writing SQLite schema migrations or event-log logic in `bouncer-store`.
- PDF or DOCX crate license audits.

## Read first

- issues/unified-event-store/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- deny.toml
- AGENTS.md
