# Collect evidence on an isolated worker

## Outcome

The judge receives verified deterministic evidence for the tested tree while the worker running PR code has no judge credentials, private negative controls or verdict storage.

## Done when

- A worker running PR code has no access to judge credentials, private negative controls or verdict storage.
  `collector::isolates_worker`
- Only the exact named tests that ran and passed on the candidate can supply evidence.
  `collector::requires_all_tests`
- Evidence from a different tree, assignment or worker run is rejected.
  `collector::checks_provenance`
- Oversized or truncated output leaves the item incomplete rather than passing.
  `collector::rejects_oversized_evidence`

## Not in this slice

- Implementing in Bouncer. This slice belongs in bouncer-judge.

## Read first

- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
