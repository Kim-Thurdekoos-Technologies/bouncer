# Enable the approved judge on Bouncer changes

## Outcome

The Bouncer caller pins the reviewed judge version and the required check enforces the slice contract on GitHub.

## Done when

- An implementation PR claiming a slice that conflicts with its approved assignment stays blocked on GitHub.
  `integration::wrong_assignment_blocks_merge`
- A base change blocks a previously green PR until the new merge candidate passes.
  `integration::required_verdict_matches_tree`
- Activation requires passing GitHub trial records for every case in point 15 of the contract at the approved planning commit.
  `integration::requires_all_trial_records`

## Not in this slice

- Changing private judge logic. Mia approves the caller update after the judge trials.

## Read first

- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
