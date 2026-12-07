# Run isolated parallel CI lanes on one tree in bouncer-judge

## Outcome

After `outer-gate` passes, `bouncer-judge` runs `scripts/ci.sh` steps in isolated parallel jobs on one immutable tree hash, feeding structured lane results into strict `judge / verdict` aggregation.

## Done when

- Every `scripts/ci.sh` step executes across isolated parallel runner jobs with no judge credentials or verdict storage access.
  `judge_pipeline::parallel_lanes_run_isolated_ci_steps`
- Each lane binds its structured binary result to the exact candidate tree hash and rejects mismatched or mutated trees.
  `judge_pipeline::parallel_lanes_bind_immutable_tree_hash`
- `judge / verdict` applies strict AND aggregation, failing closed if any lane fails, is missing, is skipped, or reports an unverified tree.
  `judge_pipeline::verdict_requires_all_lanes_strict_and`

## Not in this slice

- Changing local `scripts/ci.sh` step definitions or adding the shell test ledger (slice 03).
- Changes inside Bouncer; this slice belongs in `bouncer-judge` and Mia closes it by hand.

## Read first

- scripts/ci.sh
- docs/adr/0002-judge-repository.md
- docs/done-when-contract.md
- issues/done-when-activation/02-wire-slice-gate-workflow.md
