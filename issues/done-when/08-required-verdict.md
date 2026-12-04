# Require the slice verdict before merge

## Outcome

GitHub requires every implementation PR to pass the slice gate on its merge candidate.

## Done when

- Only a yes on every approved item satisfies the slice gate inside the required verdict.
  `gate::requires_every_yes`
- A merge-group run evaluates each assignment on the combined candidate tree.
  `gate::checks_merge_candidate`
- A judge outage blocks the merge and shows that a retry is needed.
  `gate::reports_retryable_outage`

## Not in this slice

- Changing the Bouncer caller. This slice belongs in bouncer-judge.

## Read first

- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
