# Handle unviable enum mutants cleanly in slice-worker

## Outcome

`bouncer-judge`'s `slice-worker` handles zero-viable `cargo-mutants` enum returns fail-closed with actionable diagnostics and per-selector mutant counts, without leaking private mutation patches.

## Done when

- When `cargo-mutants` yields zero viable mutants for a changed custom non-`Default` enum function, the worker fails closed with an actionable diagnostic naming the selector.
  `judge_mutants::reports_zero_viable_mutants_fail_closed`
- A weak assertion-free Rust test fails mutation strength checks while builder-readable logs omit private mutation patch diffs.
  `judge_mutants::rejects_weak_rust_test_without_leak`
- Worker evidence records per-selector viable, caught, missed, and unviable mutant counts for verdict verification without exposing patch contents.
  `judge_mutants::records_per_selector_mutant_counts`

## Not in this slice

- Persisting verdicts in `verdicts.json` (slice 01), pinning `.github/workflows/ci.yml` (slice 03), or live Bouncer trials (slice 04).
- Changes in Bouncer; this slice belongs in `bouncer-judge` and Mia closes it by hand.

## Read first

- docs/done-when-contract.md
- issues/done-when/05-test-strength.md
- issues/judge-verdict-store-and-mutants/epic.md
- issues/judge-verdict-store-and-mutants/01-persist-slice-verdicts.md
