# Bind a change to its approved slice

## Outcome

The private judge resolves the same authorized slice and planning revision throughout a change.

## Done when

- Only a protected assignment authorized by Mia identifies which slice a change may satisfy.
  `assignment::requires_authorized_slice`
- PR, merge-group and main events resolve every participating change to its approved contract.
  `assignment::resolves_each_event`
- An unassigned implementation change or mixed planning and implementation change cannot pass.
  `assignment::enforces_scope`

## Not in this slice

- Implementing in Bouncer. This slice belongs in bouncer-judge.

## Read first

- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
