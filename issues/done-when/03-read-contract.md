# Read every criterion from its approved revision

## Outcome

The private judge reads criteria and evidence selectors from the recorded approval.

## Done when

- The judge copies each approved sentence verbatim and reads its test names separately.
  `criterion::reads_exact_sentence`
- An empty or malformed contract stops before any model call.
  `criterion::rejects_unreadable_contract`
- Changing a criterion requires a new approval linked to the one it replaces.
  `criterion::tracks_amendment`

## Not in this slice

- Implementing in Bouncer. This slice belongs in bouncer-judge.

## Read first

- docs/done-when-contract.md
- issues/README.md
