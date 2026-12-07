# Enable GitHub merge queue in the bouncer-main ruleset

## Outcome

GitHub ruleset `bouncer-main` enables merge queues requiring `judge / verdict` on `merge_group` while preserving signed merge commits, strict up-to-date checks, and `bouncer-require-owner-review`.

## Done when

- The `bouncer-main` ruleset enables merge queues with Mia's approved batch limits, timeout, merge-commit method, and zero bypass.
  `merge_queue::enables_bouncer_main_queue_ruleset`
- Queue configuration requires `judge / verdict` on `merge_group` while preserving signed merge commits and strict up-to-date branch checks.
  `merge_queue::requires_judge_verdict_and_signed_merges`
- The `bouncer-require-owner-review` ruleset still blocks unapproved non-admin merges on the latest push after queue activation.
  `merge_queue::preserves_owner_review_ruleset`

## Not in this slice

- Live `merge_group` trials (slice 02) or documentation updates (slice 03).
- Repository code changes; this is a GitHub settings change on Bouncer and closes by hand.
- Editing `bouncer-judge`, `.github/workflows/ci.yml`, or `athurdekoos-bot` token scopes.

## Read first

- docs/adr/0005-builder-identity-and-judge-enforcement.md
- docs/done-when-contract.md
- .github/workflows/ci.yml
- issues/done-when-activation/epic.md
- issues/judge-merge-queue-activation/epic.md
