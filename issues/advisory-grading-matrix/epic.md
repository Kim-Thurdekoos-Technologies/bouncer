# Run a non-blocking System-One advisory grading matrix

## Outcome

An optional, non-blocking System-One advisory lane flags semantic promise gaps, scope drift, mutant triage, and review priority beside deterministic slice and whole-engine grades without affecting `judge / verdict`.

## Decision

On 6 December 2026 Mia chose Option B to apply the seven System-One classifier harness principles as a non-blocking advisory lane over the dev grading matrix, keeping her 5 December rule that AI never blocks.

## Done when

- Sanitized, XML-fenced row packets strip noise, omit illegal outcomes, and stop on missing or failing evidence.
- Stateless parallel checks flag promise gaps, scope drift, and PR-body mismatches on one shared packet.
- Surviving mutants get discrete triage tags, and tree-bound scores rank review without pass/fail averaging.
- Advisory reports run after coarse checks pass, handle outages cleanly, and leave deterministic verdicts untouched.

## Not in this epic

- Modifying `bouncer-judge` or blocking `judge / verdict`.
- Changing deterministic `whole-engine-grade` (`D-01`) pass/fail rules.
- Proposal bid grading (Stage 6 epics).

## Open questions for Mia

- Wait for Stage 6's planned `bouncer-privacy` classifier harness, or start earlier as a standalone dev tool?
- Post reports in a read-only, non-required PR workflow, stay local with `D-01`, or both?
- Which provider or decision-model service should back this lane first?
