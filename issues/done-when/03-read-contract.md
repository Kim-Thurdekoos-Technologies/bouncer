# Read every criterion from its approved revision

## Outcome

The private judge reads criteria and deterministic evidence selectors from the recorded approval.

## Done when

- The judge copies each approved sentence verbatim and reads its test names separately.
  `criterion::reads_exact_sentence`
- An empty or malformed contract stops before any evidence run begins.
  `criterion::rejects_unreadable_contract`
- A linked amendment applies only to a new head with a fresh check.
  `criterion::tracks_amendment`

## Not in this slice

- Implementing in Bouncer. This slice belongs in bouncer-judge.

## Read first

- docs/done-when-contract.md
- issues/README.md
