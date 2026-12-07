# Pin the layered judge SHA and verify Bouncer trial PRs

## Outcome

Bouncer's `.github/workflows/ci.yml` pins the tested layered `bouncer-judge` SHA, and Bouncer trial PRs verify fail-fast preflight rejection, parallel lane passes, and deleted-shell-test rejection.

## Done when

- `.github/workflows/ci.yml` pins the 40-char layered `bouncer-judge` SHA and a clean Bouncer trial PR passes all parallel lanes.
  `judge_pipeline::pinned_layered_judge_passes_clean_pr`
- A Bouncer trial PR violating preflight fails `outer-gate` immediately without starting untrusted CI lanes or `slice-worker`.
  `judge_pipeline::pinned_layered_judge_fails_fast_preflight`
- A Bouncer trial PR removing a `scripts/tests/*.sh` case without Mia's exemption fails `judge / verdict` in the shell ledger.
  `judge_pipeline::pinned_layered_judge_rejects_deleted_shell_test`

## Not in this slice

- Modifying `bouncer-judge` workflow logic or ledger code (slices 01 to 03).
- Changing any Bouncer file other than `.github/workflows/ci.yml` in the pinning pull request.

## Read first

- .github/workflows/ci.yml
- docs/adr/0002-judge-repository.md
- docs/adr/0005-builder-identity-and-judge-enforcement.md
- issues/done-when-activation/04-pin-caller-workflow.md
