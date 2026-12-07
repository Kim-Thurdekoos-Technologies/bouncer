# Extend the judge test ledger to shell tests in scripts/tests

## Outcome

`bouncer-judge`'s base-vs-head test ledger checks shell tests in `scripts/tests/*.sh` alongside Rust tests, rejecting deleted or skipped cases unless Mia records a scoped exemption.

## Done when

- Removing a `scripts/tests/*.sh` test case compared to base fails the ledger check in `bouncer-judge`.
  `judge_pipeline::shell_ledger_rejects_deleted_case`
- Skipping or silently bypassing a `scripts/tests/*.sh` check compared to base fails the ledger check alongside Rust tests.
  `judge_pipeline::shell_ledger_rejects_skipped_case`
- Adding shell tests passes, and a removed shell test passes only when Mia records a scoped exemption in `bouncer-judge`.
  `judge_pipeline::shell_ledger_honors_scoped_exemption`

## Not in this slice

- Replacing the exact-copy protected-file check on `scripts/tests/*.sh` or altering local test helper scripts.
- Changes inside Bouncer; this slice belongs in `bouncer-judge` and Mia closes it by hand.

## Read first

- scripts/tests/lib.sh
- docs/adr/0005-builder-identity-and-judge-enforcement.md
- issues/judge-gaps/03-deleted-test-noticed.md
- scripts/ci.sh
