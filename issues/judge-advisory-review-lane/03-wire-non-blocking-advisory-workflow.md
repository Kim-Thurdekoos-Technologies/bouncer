# Wire an optional non-blocking GitHub advisory workflow

## Outcome

A separate optional GitHub workflow runs outside `judge / verdict` and branch rulesets so negative advice, declines, or outages publish notes without blocking merge.

## Done when

- The advisory lane runs in its own optional workflow file, stays off required rulesets, and leaves `judge / verdict` unchanged.
  `advisory_lane::keeps_workflow_independent_of_judge`
- Negative scope, PR-body, or mutant-triage advice publishes its summary without failing `judge / verdict` or blocking merge.
  `advisory_lane::keeps_negative_advice_non_blocking`
- Model declines, missing keys, or provider outages publish a human note without failing `judge / verdict` or blocking merge.
  `advisory_lane::keeps_decline_and_outage_non_blocking`

## Not in this slice

- Changing `judge / verdict`, `.github/workflows/ci.yml`, or required rulesets.
- Building packets (slice 01) or check logic (slice 02).
- Auto-merging pull requests or replacing human review.

## Read first

- issues/judge-advisory-review-lane/epic.md
- issues/judge-advisory-review-lane/02-run-parallel-stateless-checks.md
- .github/workflows/ci.yml
- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
