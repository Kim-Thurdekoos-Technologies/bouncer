# Verify live merge_group trials and eviction on Bouncer

## Outcome

Judge-side verification records confirm live Bouncer `merge_group` trials pass combined implementation and mixed batches and evict failing pull requests without regressing `main`.

## Done when

- A queued multi-PR implementation batch evaluates each approved slice assignment against the combined `merge_group` tree and lands cleanly on `main`.
  `merge_queue::verifies_combined_implementation_batch`
- A mixed planning-and-implementation merge group classifies each constituent PR separately, checks the planning head approval, and passes combined implementation checks.
  `merge_queue::verifies_mixed_planning_and_impl_batch`
- A queued PR failing `judge / verdict` is evicted by GitHub without merging while remaining valid PRs rebuild and land without regressing `main`.
  `merge_queue::evicts_failing_pr_without_regressing_main`

## Not in this slice

- Changing `bouncer-main` ruleset settings (slice 01) or operator docs (slice 03).
- Editing `bouncer-judge` code or permanent changes in Bouncer; this records live trial evidence and closes by hand.

## Read first

- docs/done-when-contract.md
- docs/adr/0005-builder-identity-and-judge-enforcement.md
- issues/done-when-activation/epic.md
- issues/judge-merge-queue-activation/epic.md
- issues/judge-merge-queue-activation/01-configure-bouncer-merge-queue.md
