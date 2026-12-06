# Show that each test detects the promised failure

## Outcome

Each named test must detect a relevant change in behavior before the deterministic slice check clears.

## Done when

- Each named Rust test must reach a failing assertion on a relevant mutation.
  `strength::requires_named_assertion`
- A build error, timeout or unrelated failure gives the item no credit.
  `strength::rejects_other_failures`
- Each script, document or CI check must detect its approved behavioral negative control.
  `strength::requires_supported_control`

## Not in this slice

- Implementing in Bouncer. This slice belongs in bouncer-judge.

## Read first

- docs/done-when-contract.md
- docs/development.md
