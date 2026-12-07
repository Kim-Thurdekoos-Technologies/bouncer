# Enforce whole-engine grade and locked register in judge

## Outcome

`bouncer-judge` hash-locks Bouncer's frozen requirements register, runs the isolated deterministic whole-engine grade, and fails `judge / verdict` on register tampering or grade regressions.

## Decision

On 6 December 2026 Mia asked to file judge gap epics for work after Stage 5 starts, following J6 in ADR 0005. Nothing here is approved to build until Mia answers the open questions.

## Done when

- Slice 01 hash-locks the frozen requirements register in `bouncer-judge`, rejecting altered hashes, symlinks, missing files, or unauthorized edits.
- Slice 02 runs the isolated engine grade, predeclares pin controls, and fails `judge / verdict` on unclaimed, skipped, assertion-free, or regressed requirements.
- Slice 03 pins `.github/workflows/ci.yml` in Bouncer to the tested slice 02 `bouncer-judge` revision.
- Slice 04 records live Bouncer trial PRs rejecting tampered registers and grade regressions while passing a clean PR.

## Not in this epic

- Building D-01 grader tools (`issues/whole-engine-grade/`).
- Multi-builder round checks (D-02) or any AI model verdict.
- Pre-Stage-5 work in `issues/judge-gaps/` and `issues/done-when-activation/`.

## Open questions for Mia

- During early Stage 5 before all requirements have tests, should `judge / verdict` ratchet on grade regressions or require full automatic pass at a milestone?
- Where inside `bouncer-judge` should the baseline grade snapshot and approved register hash live?
