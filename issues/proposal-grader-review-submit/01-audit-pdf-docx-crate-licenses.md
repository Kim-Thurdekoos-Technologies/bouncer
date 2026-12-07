# Audit and add native Rust PDF and DOCX crates

## Outcome

`bouncer-proposal` pins the audited native Rust PDF inspection, PDF rendering, and DOCX generation crates in `[workspace.dependencies]` and `Cargo.lock` with minimal smoke tests and zero copyleft licenses.

## Done when

- `bouncer-proposal` renders and reads back a minimal valid PDF byte buffer natively in Rust and returns an error on corrupted PDF bytes.
  `bouncer_proposal::smoke_renders_and_inspects_minimal_pdf`
- `bouncer-proposal` generates a minimal valid DOCX byte archive natively in Rust and returns an error on invalid archive inputs.
  `bouncer_proposal::smoke_generates_minimal_docx`

## Not in this slice

- Implementing DOCX assembly or PDF measurement logic.
- SQLite crate license audits.

## Read first

- issues/proposal-grader-review-submit/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- deny.toml
- AGENTS.md
