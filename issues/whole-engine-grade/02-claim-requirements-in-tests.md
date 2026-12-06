# Map engine tests to requirements without skips

## Outcome

Each automatic requirement collects its claiming tests from test output, withholding credit when no test claims it or any claiming test is skipped or deselected.

## Done when

- A requirement with zero claiming tests is graded as no-test rather than passed.
  `whole_engine_grade::unclaimed_requirement_gets_no_credit`
- Skipping, ignoring, or deselecting any claiming test removes credit for that requirement.
  `whole_engine_grade::skipped_or_deselected_test_loses_credit`
- An unrelated passing test cannot credit a requirement or satisfy a human-only requirement.
  `whole_engine_grade::unrelated_test_grants_no_credit`

## Not in this slice

- Parsing the frozen requirements register.
- Checking assertion strength inside test bodies.

## Read first

- issues/whole-engine-grade/epic.md
- docs/description/feature-catalog.md
- AGENTS.md
