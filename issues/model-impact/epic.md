# Track when a model answer changes the required verdict

## Outcome

Mia can see where a model answer blocked a candidate that passed its tools, and how much the judge spent across all judgments.

## Decision

Mia asked to keep a log automatically only when the decision model makes a difference. She also asked for a cost report. Use the gate’s private receipts for both views.

## Done when

- The private tracker shows a live blocked candidate only when removing the model answers alone would have let the same gate pass.
- One row identifies all blocking answers for that candidate and distinguishes a rejection from uncertainty.
- Replaying the same receipts preserves the same rows without calling the provider.
- For a selected period Mia can see total spend, cost per judged PR, paid calls and reused decisions, with estimates labeled.
- The builder cannot see the private tracker or cost report.

## Not in this epic

- Listing agreements as changed verdicts, estimating model accuracy or claiming that a block improved the code.
- Changing the required verdict, provider or retry policy.

## Open questions for Mia

- Who besides Mia, if anyone, should be allowed to read the private tracker?
