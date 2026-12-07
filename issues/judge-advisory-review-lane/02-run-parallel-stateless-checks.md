# Run parallel stateless advisory checks through bouncer-privacy

## Outcome

Parallel single-turn checks evaluate one shared packet through `bouncer-privacy` for slice scope, PR-body claims, surviving-mutant triage, and review priority, recording a human note on decline or outage.

## Done when

- Parallel stateless single-turn checks run on one shared packet through `bouncer-privacy` without chat state and record secret-free step receipts.
  `advisory_lane::runs_parallel_stateless_checks`
- Completed checks output binary slice-scope and PR-body flags, discrete surviving-mutant triage, and a non-blocking review priority score.
  `advisory_lane::emits_structured_advisory_report`
- A model decline, malformed reply, or provider outage records a human note while keeping the advisory result non-blocking.
  `advisory_lane::records_human_note_on_decline_or_outage`

## Not in this slice

- Building or pruning the XML evidence packet (slice 01).
- Wiring GitHub Actions workflows or PR output (slice 03).
- Multi-turn tool-using reviewers or blocking merge verdicts.

## Read first

- issues/judge-advisory-review-lane/epic.md
- issues/judge-advisory-review-lane/01-build-pruned-advisory-packet.md
- issues/privacy-and-model-layer/epic.md
- issues/privacy-and-model-layer/05-first-call-preview-and-advisory-routing.md
- docs/done-when-contract.md
