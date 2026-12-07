# Publish pruned diagnostic Step Summaries from judge.yml

## Outcome

`judge.yml` prunes raw `scripts/ci.sh`, policy, test-ledger, and slice-gate outputs into one bounded GitHub Step Summary and fails closed on redaction leaks or unbounded dumps.

## Done when

- Failing `scripts/ci.sh`, policy, test-ledger, and slice-gate runs prune raw logs to the configured line and byte caps.
  `judge_summary::prunes_raw_check_outputs`
- `judge.yml` publishes one deterministic GitHub Step Summary packet per run with zero AI calls across `PASS`, `FAIL`, `INCOMPLETE`, and `VOID` outcomes.
  `judge_summary::publishes_one_step_summary`
- Redaction guards fail `judge / verdict` closed if summary output leaks private negative-control internals or exceeds the bounded dump limit.
  `judge_summary::fails_closed_on_redaction_or_overflow`

## Not in this slice

- Pinning Bouncer's `.github/workflows/ci.yml` (slice 03) or recording live Bouncer trial PRs (slice 04).
- Implementing in Bouncer. This slice belongs in `bouncer-judge` and closes by hand.

## Read first

- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
- docs/adr/0005-builder-identity-and-judge-enforcement.md
- scripts/ci.sh
