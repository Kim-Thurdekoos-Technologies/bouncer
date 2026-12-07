# Document merge-queue operator rules and eviction recovery

## Outcome

`docs/development.md` and `docs/done-when-contract.md` document Bouncer's live merge-queue settings, operator workflow, stacked-PR handling, and queue eviction recovery steps.

## Done when

- `docs/development.md` replaces the no-merge-queue note with Bouncer's verified merge-queue ruleset settings and operator steps for queueing approved pull requests.
  `merge_queue::docs_record_live_queue_settings`
- `docs/development.md` documents stacked-PR handling with `just pr --onto` and recovery steps when GitHub evicts a pull request from the queue.
  `merge_queue::docs_cover_stacking_and_eviction_recovery`
- `docs/done-when-contract.md` records Bouncer's live `merge_group` enforcement, mixed-batch classification, and post-eviction head re-verification without weakening prior rules.
  `merge_queue::contract_records_live_merge_group_rules`

## Not in this slice

- Editing GitHub rulesets (slice 01) or running live queue trials (slice 02).
- Editing `AGENTS.md`, `scripts/stack.sh`, or `bouncer-judge` workflow files.

## Read first

- docs/development.md
- docs/done-when-contract.md
- docs/adr/0005-builder-identity-and-judge-enforcement.md
- scripts/stack.sh
- issues/judge-merge-queue-activation/epic.md
