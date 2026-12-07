# Publish pruned structured diagnostic summaries from judge

## Outcome

`judge / verdict` publishes one bounded, deterministic diagnostic summary per run with tripped rules and pruned failure excerpts, using zero AI calls and leaking zero private control internals.

## Decision

On 6 December 2026 Mia asked to file post-Stage-5 judge gap epics after reviewing the system-one principles. Nothing is approved to build until Mia answers the open questions.

## Done when

- Slice 01 defines and tests the bounded deterministic summary packet schema in `bouncer-judge`.
- Slice 02 prunes raw check dumps in `judge.yml`, writes one Step Summary, and fails closed on leaks.
- Slice 03 pins `.github/workflows/ci.yml` and verifies clean pass, policy fail, and `ci.sh` fail trial PRs.

## Not in this epic

- Calling AI models to summarize, rank, or explain judge failures.
- Exposing private negative-control internals, mutation patches, or judge secrets.
- Changing pass or fail rules for CI, policy, test-ledger, or slice-gate checks.

## Open questions for Mia

- Should summaries appear only in GitHub Step Summaries, or also in one updatable PR comment?
- What maximum line and byte cap should bound each pruned failing `scripts/ci.sh` excerpt?
