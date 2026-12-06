# Reject assertion-free tests in the engine grade

## Outcome

The grader checks every claiming test for real failure-detecting assertions so an empty or assertion-free test cannot earn requirement credit.

## Done when

- A claiming test with no assertion or check macro fails the assertion-strength check.
  `whole_engine_grade::empty_test_fails_strength_check`
- A claiming test that only asserts a tautology or trivial constant is rejected.
  `whole_engine_grade::trivial_assertion_rejected`
- Claiming tests with genuine behavioral assertions pass and retain their requirement credit.
  `whole_engine_grade::behavioral_assertion_passes_strength_check`

## Not in this slice

- Full mutation testing already handled by `scripts/review-evidence.sh`.
- CLI formatting of the final grade report.

## Read first

- issues/whole-engine-grade/epic.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- AGENTS.md
