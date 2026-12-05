# Identify a verdict changed by model answers

## Outcome

The private judge compares the live verdict with the tool-only verdict for the same gate.

## Done when

- The existing private gate receipt binds enforcement mode, actual verdict and every required non-model result to the approvals, tree and item decisions.
  `impact::binds_gate_facts`
- A live enforced block qualifies only when all other required checks, evidence and controls passed on the same candidate under the same approvals.
  `impact::compares_same_gate`
- A verified no or unsure counts after a recovered outage and retains its item and answer.
  `impact::distinguishes_blocking_answers`
- Agreement, independent blockers, missing receipts, unresolved provider or calibration failures, advisory runs and trials yield no entry even alongside a no.
  `impact::suppresses_other_causes`

## Not in this slice

- Storing or displaying the private list.
- Work in Bouncer. The judge owner implements this in bouncer-judge and a person closes this issue.

## Read first

- docs/done-when-contract.md
- issues/done-when/07-retry-history.md
- issues/done-when/08-required-verdict.md
