# Reuse completed decisions on repeat attempts

## Outcome

A repeat submission gets the same completed decision when its inputs have stayed the same.

## Done when

- Concurrent and later retries of identical inputs share one completed item decision.
  `history::reuses_decision`
- Changed inputs receive a new decision with a record of the earlier attempt.
  `history::records_changed_inputs`
- A lost provider reply leaves the item unresolved or recovers its original answer without a second evaluation.
  `history::reconciles_lost_reply`

## Not in this slice

- Implementing in Bouncer. This slice belongs in bouncer-judge.

## Read first

- docs/done-when-contract.md
- docs/development.md
