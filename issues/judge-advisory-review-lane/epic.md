# Add non-blocking stateless advisory review lane in CI

## Outcome

An optional CI advisory lane on `bouncer-privacy` runs parallel stateless checks on a pruned packet and reports advice without blocking merge or touching `judge / verdict`.

## Decision

On 6 December 2026 Mia asked to file post-Stage-5 judge gap epics after reviewing the system-one principles, keeping her 5 December rule that AI never blocks. Nothing is approved to build until she answers the open questions.

## Done when

- Slice 01 builds a bounded, sanitized XML packet from frozen diffs and `Done when` criteria, dropping noise and private controls and fencing PR prose.
- Slice 02 runs parallel single-turn checks via `bouncer-privacy` for scope, PR body, surviving mutants, and priority, recording a human note on decline or outage.
- Slice 03 wires a separate optional GitHub workflow off `judge / verdict` and rulesets so negative advice, decline, or outage never blocks merge.

## Not in this epic

- Blocking merges, failing `judge / verdict`, or requiring AI checks.
- Building `bouncer-privacy` (`issues/privacy-and-model-layer/`) or replacing local review.
- Multi-turn CI reviewers, stateful chats, or auto-edits.

## Open questions for Mia

- Does PR volume justify an optional CI advisory lane alongside local review?
- Which model provider and budget cap apply once `bouncer-privacy` is built?
