# Persist verified slice verdicts in bouncer-judge

## Outcome

`bouncer-judge` records verified merged-slice verdicts in `actions/slice-gate/policy/verdicts.json` and enforces replay blocking from that store independently of GitHub issue closing by `issue-sync`.

## Done when

- Recording a verified merged slice writes approval, slice path, tested tree, selectors, judge revision, and run audit IDs in `actions/slice-gate/policy/verdicts.json` without firing on pre-merge pull requests.
  `judge_verdicts::records_merged_slice_verdict_only`
- A pull request or merge group targeting a slice already recorded in `verdicts.json` fails as a closed-slice replay even while its GitHub issue remains open.
  `judge_verdicts::blocks_replay_from_verdict_store`
- A malformed or incomplete `verdicts.json` entry fails closed instead of being ignored.
  `judge_verdicts::rejects_incomplete_verdict_record`

## Not in this slice

- Automated post-merge workflow writing unless Mia chooses it on `epic.md` (defaulting to Mia-merged records via a judge recorder helper).
- Slice 02 enum mutants, slice 03 pinning, or Bouncer changes; this slice belongs in `bouncer-judge` and Mia closes it by hand.

## Read first

- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
- issues/done-when/02-slice-assignment.md
- issues/judge-verdict-store-and-mutants/epic.md
