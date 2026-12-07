# Split a zero-execution outer preflight gate in bouncer-judge

## Outcome

`bouncer-judge` runs static PR integrity checks in a fast `outer-gate` job without executing PR code, blocking untrusted CI and `slice-worker` jobs when preflight fails.

## Done when

- `outer-gate` checks PR class, mixed paths, protected files, `Cargo.toml` policy, shadow configs, and epic completeness without running PR code.
  `judge_pipeline::outer_gate_runs_static_checks_only`
- Any `outer-gate` failure fails `judge / verdict` immediately and prevents untrusted CI lanes and `slice-worker` from starting.
  `judge_pipeline::outer_gate_failure_skips_untrusted_jobs`
- A clean PR passes `outer-gate` and records the verified candidate tree hash for downstream jobs.
  `judge_pipeline::outer_gate_passes_verified_tree_hash`

## Not in this slice

- Splitting `scripts/ci.sh` into parallel lanes (slice 02), shell test ledgers (slice 03), or pinning Bouncer's caller workflow (slice 04).
- Changes inside Bouncer; this slice belongs in `bouncer-judge` and Mia closes it by hand.

## Read first

- docs/adr/0005-builder-identity-and-judge-enforcement.md
- docs/done-when-contract.md
- issues/judge-gaps/01-judge-covers-every-file.md
- issues/done-when-activation/02-wire-slice-gate-workflow.md
