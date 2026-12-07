# Pin hardened judge coverage and verify Bouncer trial PRs

## Outcome

Bouncer pins `.github/workflows/ci.yml` to the tested slice 02 judge revision, and live trial PRs prove tampered files fail while ordinary PRs pass.

## Done when

- Only `.github/workflows/ci.yml` changes, pinning the exact 40-character SHA of the `bouncer-judge` revision tested in slice 02.
  `judge_coverage::pins_tested_judge_sha`
- A Bouncer trial PR modifying `scripts/project-board-sync.sh` fails `judge / verdict` on GitHub.
  `judge_coverage::blocks_tampered_board_sync_pr`
- An ordinary Bouncer PR touching none of the newly locked files passes `judge / verdict` on GitHub.
  `judge_coverage::passes_ordinary_bouncer_pr`

## Not in this slice

- Editing `bouncer-judge` files (slice 02) or merging any failing trial PR.
- Updating `docs/adr/0005-builder-identity-and-judge-enforcement.md` (handle in its own docs PR after Mia accepts the scope).

## Read first

- .github/workflows/ci.yml
- docs/adr/0002-judge-repository.md
- issues/workflow-secret-hardening/epic.md
- issues/workflow-secret-hardening/02-cover-board-workflows-and-scripts-in-judge.md
