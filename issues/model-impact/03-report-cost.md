# Report what model judgments cost

## Outcome

Mia can compare spending across all judgments with changed verdicts for the same period.

## Done when

- For UTC [start, end), report total USD, paid calls by attempt start, reuses by reuse time, and distinct changed verdicts by first qualifying verdict time.
  `cost::reports_period`
- Count each charge once at attempt start, including calibration and paid retries, with zero added spend for reuse.
  `cost::counts_each_charge_once`
- Divide total spend by distinct PRs receiving a verdict during the period, including merge-group members, and show unavailable for zero PRs.
  `cost::averages_per_pr`
- Use billed amounts when available, label estimates, and mark totals and averages incomplete for unpriced or unresolved charges.
  `cost::labels_amounts`
- Reading identical private receipts reproduces the report without calls or writes and keeps it private from builders, including in logs and artifacts.
  `cost::replays_privately`

## Not in this slice

- Changing verdicts or spending limits. The judge owner implements this in bouncer-judge.

## Read first

- docs/done-when-contract.md
- issues/done-when/07-retry-history.md
