# Run judge qualification trials on GitHub runners

## Outcome

GitHub runners execute every frozen pre-cutover trial on the wired candidate judge revision and produce code-checked passing records before cutover.

## Done when

- Trials pass PR resolution, protected storage, worker isolation, and isolated public logs.
  `trial::event_pr_resolution` `trial::protected_storage` `trial::worker_isolation` `trial::isolated_public_logs`
- Trials verify passing candidate, relevant break, missing test, build failure, and judge outage.
  `trial::passing_candidate` `trial::relevant_break` `trial::missing_test` `trial::build_failure` `trial::judge_outage`
- Trials reject wrong slice, reusing a closed slice, unapproved slice, conflicting PR override, inaccurate run, and stale head.
  `trial::wrong_slice` `trial::closed_slice_replay` `trial::unapproved_slice` `trial::override_precedence` `trial::inaccurate_same_run` `trial::stale_planning_head`
- Queue fixture verifies mixed merge groups; judge record checker validates all pre-cutover trial and `cutover::*` control records.
  `trial::mixed_merge_group` `activation::verifies_pre_cutover_records`

## Not in this slice

- Pinning `ci.yml` (slice 04) or post-cutover Bouncer checks (slice 05).
- Bouncer edits; trials run in bouncer-judge and its fixture, closed by hand.

## Read first

- docs/done-when-contract.md
- issues/done-when-activation/01-freeze-trial-matrix.md
- issues/done-when-activation/02-wire-slice-gate-workflow.md
