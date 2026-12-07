# Persist verified slice verdicts in bouncer-judge

## Outcome

`bouncer-judge` persists verified slice outcomes in `actions/slice-gate/policy/verdicts.json` so closed-slice replay blocking works independently of GitHub issue closing by `issue-sync`.

## Done when

- A passing slice verdict records approval, slice path, tested tree, selectors, judge revision, and run audit IDs in `actions/slice-gate/policy/verdicts.json`.
  `judge_verdicts::records_complete_verdict_entry`
- A candidate targeting a slice already recorded in `verdicts.json` fails as a closed-slice replay even while its GitHub issue remains open.
  `judge_verdicts::blocks_replay_from_verdict_store`
- A malformed or incomplete entry in `verdicts.json` fails the judge check closed rather than being ignored.
  `judge_verdicts::rejects_incomplete_verdict_record`

## Not in this slice

- Hardening `cargo-mutants` custom-enum diagnostics (slice 02) or pinning `.github/workflows/ci.yml` (slice 03).
- Changes in Bouncer; this slice belongs in `bouncer-judge` and Mia closes it by hand.

## Read first

- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
- issues/done-when/02-slice-assignment.md
- issues/judge-verdict-store-and-mutants/epic.md
