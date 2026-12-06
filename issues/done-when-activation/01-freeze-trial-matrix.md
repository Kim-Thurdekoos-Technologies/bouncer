# Freeze the trial matrix, controls, and legacy inventory

## Outcome

The judge freezes a partitioned trial list, record checker, legacy-slice inventory, and predeclared `cutover::*` behavioral controls with negative checks before cutover.

## Done when

- The frozen matrix partitions pre-cutover `trial::*`, cutover `cutover::*`, and post-cutover `verify::*` checks, including unapproved, closed-slice replay, and override cases.
  `activation::freezes_trial_matrix`
- The record checker rejects missing or mismatched records lacking tree, judge revision, configuration, expected, or actual outcome.
  `activation::validates_trial_records`
- Every active legacy slice on main is classified to finish under original rules or await a prospective amendment before cutover.
  `activation::inventories_legacy_slices`
- Judge-owned `cutover::*` controls and behavioral negative controls are predeclared and fail on broken cutover inputs.
  `activation::predeclares_cutover_controls`

## Not in this slice

- Wiring `judge.yml` (slice 02), running live runner trials (slice 03), or editing `.github/workflows/ci.yml` (slice 04).
- Implementing in Bouncer. This slice belongs in bouncer-judge and closes by hand.

## Read first

- docs/done-when-contract.md
- issues/done-when-activation/epic.md
- issues/done-when-activation/03-run-judge-qualification-trials.md
- issues/done-when-activation/04-pin-caller-workflow.md
- issues/done-when-activation/05-verify-bouncer-cutover-and-pilot.md
