# Publish pruned structured diagnostic summaries from judge

## Outcome

`judge / verdict` publishes one bounded, deterministic diagnostic summary per run with tripped rules and pruned failure excerpts, using zero AI calls and leaking zero private control internals.

## Decision

On 6 December 2026 Mia asked to file judge gap epics for work after Stage 5 starts. Nothing here is approved to build until Mia answers the open questions.

## Done when

- Slice 01 defines and tests the bounded deterministic summary packet schema in `bouncer-judge`.
- Slice 02 prunes raw check dumps in `judge.yml`, writes one Step Summary, and fails closed on leaks.
- Slice 03 pins `.github/workflows/ci.yml` in Bouncer to the tested slice 02 `bouncer-judge` revision.
- Slice 04 records live Bouncer trial PRs confirming clean pass, policy fail, and `ci.sh` fail summaries.

## Not in this epic

- Calling AI models to summarize, rank, or explain judge failures.
- Exposing private negative-control internals, mutation patches, or judge secrets.
- Changing pass or fail rules for CI, policy, test-ledger, or slice-gate checks.

## Open questions for Mia

- Should summaries appear only in GitHub Step Summaries, or also in one updatable PR comment?
- What maximum line and byte cap should bound each pruned failing `scripts/ci.sh` excerpt?
