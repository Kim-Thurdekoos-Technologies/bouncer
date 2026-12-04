# Enable the approved judge on Bouncer changes

## Outcome

The Bouncer caller pins the reviewed judge version and the required check enforces the slice contract on GitHub.

## Done when

- An implementation PR assigned to the wrong slice stays blocked on GitHub.
  `integration::wrong_assignment_blocks_merge`
- A passing merge candidate receives the required verdict for its tested tree.
  `integration::required_verdict_matches_tree`

## Not in this slice

- Changing private judge logic. Mia approves the caller update after the judge trials.

## Read first

- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
