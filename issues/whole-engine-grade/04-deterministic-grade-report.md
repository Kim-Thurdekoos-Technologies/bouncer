# Emit deterministic whole-engine grade reports

## Outcome

A developer command outputs a deterministic grade summary separating passed, failed, no-test, human-sign-off, and deferred rows with predictable exit codes.

## Done when

- Running the grade twice on the same inputs prints byte-identical text and JSON output.
  `whole_engine_grade::report_is_deterministic`
- A missing human sign-off holds the overall grade and names the required reviewer.
  `whole_engine_grade::missing_human_signoff_holds_grade`
- Any failed, skipped, or unclaimed automatic requirement exits nonzero without touching proposal state.
  `whole_engine_grade::incomplete_grade_exits_nonzero`

## Not in this slice

- Multi-builder round ownership checks.
- Wiring the command into `bouncer-judge`.

## Read first

- issues/whole-engine-grade/epic.md
- docs/description/feature-catalog.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
