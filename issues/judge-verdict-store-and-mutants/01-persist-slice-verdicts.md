# Persist verified slice verdicts in bouncer-judge

## Outcome

`bouncer-judge` runs an automated post-merge workflow recording verified merged-slice verdicts in `actions/slice-gate/policy/verdicts.json` and enforces replay blocking independently of `issue-sync`.

## Done when

- An automated post-merge workflow records approval, slice path, tested tree, selectors, judge revision, and run audit IDs for verified merged slices in `actions/slice-gate/policy/verdicts.json` and never fires on pre-merge PRs.
  `judge_verdicts::records_merged_slice_verdict_only`
- A pull request or merge group targeting a slice already recorded in `verdicts.json` fails as a closed-slice replay even while its GitHub issue remains open.
  `judge_verdicts::blocks_replay_from_verdict_store`
- A malformed, unauthorized, or incomplete `verdicts.json` update or entry fails closed instead of being written or ignored.
  `judge_verdicts::rejects_incomplete_verdict_record`

## Not in this slice

- Granting `athurdekoos-bot` or untrusted PR workers `bouncer-judge` write access or verdict credentials.
- Slice 02 enum mutants, slice 03 pinning, or Bouncer changes; this slice belongs in `bouncer-judge` and Mia closes it by hand.

## Read first

- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
- issues/done-when/02-slice-assignment.md
- issues/judge-verdict-store-and-mutants/epic.md
