# Audit and add native Rust PDF and DOCX crates

## Outcome

`bouncer-proposal` pins the audited native Rust PDF inspection, PDF rendering, and DOCX generation crates in `[workspace.dependencies]` and `Cargo.lock` with zero copyleft licenses and passing `judge / verdict`.

## Done when

- `crates/bouncer-proposal/Cargo.toml` declares the chosen PDF and DOCX crates via `[workspace.dependencies]` so `cargo tree` includes their transitive graph.
  `cargo tree -p bouncer-proposal --locked`
- Every transitive license in `bouncer-proposal` passes `deny.toml` with zero copyleft (`AGPL`, `GPL`, `LGPL`) crates.
  `cargo deny --offline check bans licenses sources`
- Any needed permissive license update lands in `bouncer-judge` first by Mia and passes GitHub's `deny.toml` parity check.
  `judge / verdict`

## Not in this slice

- Implementing DOCX assembly or PDF measurement logic.
- SQLite crate license audits.

## Read first

- issues/proposal-grader-review-submit/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- deny.toml
- AGENTS.md
