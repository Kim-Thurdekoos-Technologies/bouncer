# Enable GitHub merge queues with judge enforcement on Bouncer

## Outcome

Bouncer merges pull requests through a GitHub merge queue gated by `judge / verdict` on `merge_group`, keeping signed merge commits, strict up-to-date checks, and owner review.

## Decision

On 6 December 2026 Mia asked to file post-Stage-5 judge gap epics after reviewing the system-one principles. Nothing is approved to build until she answers the open questions.

## Done when

- Slice 01 enables merge queues in `bouncer-main` requiring `judge / verdict` on `merge_group`, keeping signed merge commits, strict up-to-date checks, and `bouncer-require-owner-review`.
- Slice 02 passes live `merge_group` trials on Bouncer for combined implementation batches, mixed batches, and failing-PR eviction without regressing `main`.
- Slice 03 updates `docs/development.md` and `docs/done-when-contract.md` with operator rules, stacked-PR handling, and queue eviction recovery.

## Not in this epic

- Blocking Stage 5 start or replacing `issues/done-when-activation/` fixture trials.
- Writing `merge_group` code in `bouncer-judge` or editing `ci.yml` triggers.
- Changing `athurdekoos-bot` scopes, owner-review rules, or merge-commit policy.

## Open questions for Mia

- What PR volume or stale-base conflict rate justifies enabling merge queues on Bouncer?
- What queue limits should `bouncer-main` use (max entries to build and merge, check timeout, and grouping)?
- Should stacked PRs merge base-first before queueing, or follow a different operator rule?
