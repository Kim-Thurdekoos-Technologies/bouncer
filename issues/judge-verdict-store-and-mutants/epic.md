# Persist judge verdicts and harden Rust mutation checks

## Outcome

`bouncer-judge` records verified merged-slice verdicts, reports unviable enum mutants cleanly without leaking patches, pins Bouncer's workflow, and passes live Rust trials.

## Decision

The 6 December 2026 `#115` pilot trial (`PR #205`) passed end-to-end, left `verdicts.json` empty, exposed `cargo-mutants` custom-enum friction, and ran no live failing Rust PR on Bouncer; on 7 December 2026 Mia asked to file this follow-up epic.

## Done when

- Slice 01 records verified merged-slice verdicts in `actions/slice-gate/policy/verdicts.json` and blocks pre-merge replays from that store.
- Slice 02 reports zero viable custom-enum mutants fail-closed with per-selector counts and no patch leaks.
- Slice 03 pins `.github/workflows/ci.yml` to the tested slice 02 `bouncer-judge` SHA.
- Slice 04 records live Bouncer trials for weak Rust tests, store replay, and passing Rust code.

## Not in this epic

- Calling AI models in `judge / verdict`.
- Replacing `bouncer-judge` diagnostic summaries, pipeline layering, or merge-queue epics.
- Implementing Stage 5 Rust product crates.

## Open questions for Mia

- Keep `verdicts.json` entries as Mia-merged records in `bouncer-judge` (slice 01 default), or amend slice 01 for an automated post-merge judge workflow?
- When a changed Rust function returns a custom non-`Default` enum with zero viable mutants, should `bouncer-judge` keep failing closed until refactored or allow a Mia-bound selector exception?
