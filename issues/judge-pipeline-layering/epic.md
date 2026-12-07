# Layer judge preflight, isolated CI lanes, and shell ledger

## Outcome

`bouncer-judge` fails fast in a zero-execution preflight gate, runs `scripts/ci.sh` in isolated parallel lanes on one tree, and blocks deleted or skipped shell tests.

## Decision

On 6 December 2026 Mia asked to file post-Stage-5 judge gap epics after reviewing the system-one principles. Nothing is approved to build until she answers the open questions.

## Done when

- Slice 01 extracts a zero-execution `outer-gate` job in `bouncer-judge` that fails fast before untrusted jobs run.
- Slice 02 runs `scripts/ci.sh` in isolated parallel lanes on one tree under strict AND `judge / verdict` aggregation.
- Slice 03 extends `bouncer-judge`'s ledger to catch deleted or skipped `scripts/tests/*.sh` tests without Mia's exemption.
- Slice 04 pins `.github/workflows/ci.yml` to the layered judge SHA and verifies each behavior on Bouncer trial PRs.

## Not in this epic

- Pre-Stage-5 judge epics (`issues/judge-gaps/`, `issues/done-when/`, `issues/done-when-activation/`) or Stage 5 code.
- Local `scripts/ci.sh` changes or building before Mia answers the open questions.

## Open questions for Mia

- What CI wall-clock threshold triggers splitting `scripts/ci.sh` into parallel runners, or should parallel lanes always run?
- Should shell test exemptions share the existing Rust exemption file in `bouncer-judge`?
