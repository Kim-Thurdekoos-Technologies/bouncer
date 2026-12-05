# Write short promises with fixed evidence names

## Outcome

The issue template, writing instructions and validator agree on how a planner writes one observable promise and names its evidence before building.

## Done when

- The issue check accepts a sentence followed by its indented test selectors.
  `issue_form::accepts_criterion_with_selectors`
- A new contract with a missing selector or an unrecognized line fails validation.
  `issue_form::rejects_incomplete_item`
- Existing issues keep passing under the form in which they were approved.
  `issue_form::preserves_existing_issues`

## Not in this slice

- Changing the judge parser, which has its own tests.

## Read first

- docs/done-when-contract.md
- issues/README.md
