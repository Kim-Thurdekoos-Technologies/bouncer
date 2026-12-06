# Activate the deterministic slice gate on Bouncer

## Outcome

Bouncer enforces deterministic slice checks through `judge / verdict` after workflow wiring, trials, legacy settlement, up-to-date rules, cutover pinning, and pilot checks pass.

## Decision

On 5 and 6 December 2026 Mia chose a deterministic-only slice gate, strict up-to-date `bouncer-main` rules, a separate activation epic, and `issues/required-measurements/01-check-required-results.md` as the Stage 5 pilot.

## Done when

- Slice 01 freezes the trial matrix, record checker, legacy inventory, and predeclared `cutover::*` controls.
- Slice 02 wires `issues/done-when` primitives into `bouncer-judge`'s isolated worker and privileged verdict workflow.
- Slice 03 produces code-checked passing records for every pre-cutover qualification trial on GitHub runners.
- Slice 04 pins `.github/workflows/ci.yml` after trials pass, legacy slices settle, and up-to-date rules apply.
- Slice 05 records passing post-merge `push`, stale-base blocking, and first Stage 5 pilot checks.

## Not in this epic

- Building `issues/done-when` slices 01 to 05 or implementing `issues/required-measurements/01-check-required-results.md`.
- AI verdicts, whole-engine grading (D-01), multi-builder round review (D-02), or Bouncer merge queues.

## Open questions for Mia

- Should each active legacy slice finish under original rules or get a prospective two-line amendment?
- Which org fixture repository should host the queue-enabled mixed merge-group qualification trial?
