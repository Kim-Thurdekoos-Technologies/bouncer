# Judge each slice against the promise approved before work

## Outcome

The judge can parse, bind, collect isolated evidence for, and verify test strength on approved slice criteria deterministically, without any AI model verdict.

## Decision

On 5 December 2026 Mia decided AI never blocks anywhere (dropping the AI plan-completion judge). This epic covers the deterministic slice form, binding, evidence collection and test-strength foundations.

## Done when

- Slice 01 validates the two-line promise and selector format locally.
- Slices 02 and 03 bind a change to its approved slice and read frozen criteria verbatim.
- Slices 04 and 05 collect isolated passing evidence and verify each named test catches a relevant break.

## Not in this epic

- Wiring into `judge / verdict` or updating Bouncer's caller workflow (planned separately once slices 01 to 05 pass).
- AI model verdicts, model-impact tracking, epic-level prose grading or replacing existing CI checks.

## Open questions for Mia

- Which approved slice should pilot the deterministic slice-binding and test-strength check first?
