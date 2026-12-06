# Verify post-cutover Bouncer checks and first pilot slice

## Outcome

Judge-side verification records confirm post-merge `main` lookup, stale-base blocking, and the first Stage 5 pilot slice on Bouncer.

## Done when

- Judge verification records confirm post-merge `push` to `main` after slice 04 resolves the merged cutover PR and passes.
  `verify::bouncer_push_main_lookup`
- A lagging approved implementation PR (or planning-only PR with renewed head approval) blocks on stale-base rules until updated with `main` via a signed merge commit.
  `verify::bouncer_stale_base_blocks`
- The separate Stage 5 pilot PR (`issues/required-measurements/01-check-required-results.md`) passes clean execution and relevant-break checks.
  `verify::pilot_required_measurements_01`

## Not in this slice

- Implementing `issues/required-measurements/01-check-required-results.md` (tracked in its own slice) or changing `bouncer-judge` code.
- Changes in Bouncer; this records post-cutover observations in `bouncer-judge` and Mia closes it by hand.

## Read first

- docs/done-when-contract.md
- issues/done-when-activation/04-pin-caller-workflow.md
- issues/required-measurements/01-check-required-results.md
