# Bind a change to its approved slice

## Outcome

The private judge resolves the same authorized slice and planning revision throughout a change.

## Done when

- Only a protected assignment authorized by Mia identifies which slice a change may satisfy.
  `assignment::requires_authorized_slice`
- PR, merge-group and main events apply the approved contract to each implementation PR and admit verified planning-only PRs under planning review.
  `assignment::resolves_each_event`
- An unassigned implementation change or mixed planning and implementation change cannot pass.
  `assignment::enforces_scope`
- Only an approved retirement of a complete closed epic can remove its planning files.
  `assignment::validates_retirement`

## Not in this slice

- Implementing in Bouncer. This slice belongs in bouncer-judge.

## Read first

- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
