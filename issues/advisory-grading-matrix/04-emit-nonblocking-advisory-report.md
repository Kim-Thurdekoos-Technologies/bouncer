# Emit deterministic non-blocking advisory reports

## Outcome

The advisory lane emits deterministic read-only summary tables and PR comment payloads beside `D-01` after coarse checks pass, degrades cleanly on model outages, and leaves `judge / verdict` untouched.

## Done when

- Repeated runs on the same inputs render byte-identical advisory summary tables and read-only PR comment payloads pairing deterministic row status with advisory findings.
  `advisory_matrix::renders_deterministic_advisory_report`
- Any model outage, timeout, decline, or missing credential marks the advisory lane unavailable for human review and exits cleanly without blocking merges or altering `D-01` exit codes.
  `advisory_matrix::degrades_cleanly_on_model_outage`
- The advisory lane runs only after coarse deterministic checks pass and never writes to `bouncer-judge` or verdict storage.
  `advisory_matrix::enforces_coarse_gate_and_read_only_boundary`

## Not in this slice

- Editing `bouncer-judge` or making the advisory workflow required on GitHub.
- Proposal bid grading reports or submission gates.
- Retrying failed deterministic `D-01` or `done-when` checks.

## Read first

- issues/advisory-grading-matrix/epic.md
- issues/advisory-grading-matrix/03-triage-mutants-and-rank-review.md
- issues/whole-engine-grade/04-deterministic-grade-report.md
- issues/privacy-and-model-layer/05-first-call-preview-and-advisory-routing.md
- docs/adr/0004-module-boundaries-and-storage.md
