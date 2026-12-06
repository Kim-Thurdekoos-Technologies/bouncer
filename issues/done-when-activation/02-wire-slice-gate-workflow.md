# Wire the deterministic slice gate into judge / verdict

## Outcome

`bouncer-judge`'s reusable `judge / verdict` workflow runs PR code in an isolated worker and verifies slice evidence in a privileged verdict job that fails closed.

## Done when

- The candidate worker job executes PR tests with no judge credentials, private negative controls, or verdict storage access.
  `activation::wires_isolated_worker_job`
- The privileged verdict job binds evidence provenance without running PR code and fails closed on missing, failing, or unverified criteria.
  `activation::wires_privileged_verdict_job`
- Public logs and downloadable artifacts expose only item status, test names, and attempt counts without leaking control internals.
  `activation::wires_public_log_isolation`

## Not in this slice

- Running full GitHub runner qualification trials (slice 03) or pinning Bouncer's caller workflow (slice 04).
- Implementing in Bouncer. This slice belongs in bouncer-judge and closes by hand.

## Read first

- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
- issues/done-when/epic.md
- issues/done-when-activation/01-freeze-trial-matrix.md
