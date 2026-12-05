# Track when a model answer changes the required verdict

## Outcome

Mia can see which candidate verdicts would have passed their tools but were blocked by a model answer.

## Decision

Mia asked to keep a log automatically only when the decision model makes a difference. Use the private receipts from the done-when gate to show where an answer changed its outcome.

## Done when

- The private tracker shows a live blocked candidate only when removing the model answers alone would have let the same gate pass.
- One row identifies all blocking answers for that candidate and distinguishes a rejection from uncertainty.
- Replaying the same receipts preserves the same rows without calling the provider.
- The builder cannot see the private tracker.

## Not in this epic

- Counting agreements, estimating model accuracy or claiming that a block improved the code.
- Changing the required verdict, provider or existing retry history.

## Open questions for Mia

- Who besides Mia, if anyone, should be allowed to read the private tracker?
