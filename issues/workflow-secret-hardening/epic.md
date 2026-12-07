# Harden workflow secrets and judge file coverage

## Outcome

`PROJECT_BOARD_TOKEN` never runs in `pull_request` workflows. `bouncer-judge` locks `scripts/project-board-sync.sh`, remaining workflows, `scripts/guard.sh`, and `scripts/redgreen.sh`.

## Decision

On 6 December 2026 Mia asked to save this work for after Stage 5 starts. Nothing here is approved to build until Mia answers the open questions.

## Done when

- Slice 01 moves `PROJECT_BOARD_TOKEN` off `pull_request` onto a default-branch-only trigger passing `actionlint` and `zizmor`, keeping Project 11 sync working.
- Slice 02 exact-compares `scripts/project-board-sync.sh`, remaining workflows, `scripts/guard.sh`, and `scripts/redgreen.sh` in `bouncer-judge` with symlink checks.
- Slice 03 pins `.github/workflows/ci.yml` to the tested judge revision and proves tampered PRs fail while ordinary PRs pass.

## Not in this epic

- Changing `athurdekoos-bot` scopes, GitHub rulesets, or `sbx` SSH settings from ADR 0005.
- Rotating the live `PROJECT_BOARD_TOKEN` secret on GitHub.
- Blocking pre-Stage-5 work in `issues/judge-gaps/`, `issues/done-when/`, or `issues/done-when-activation/`.

## Open questions for Mia

- Should `project-board.yml` use a zero-secret PR trigger plus `workflow_run`, or `pull_request_target` with `ref: main` if `zizmor` allows it?
- Should `issues.yml` (`issues: write` on `pull_request`) use the same default-branch-only trigger?
- Should `bouncer-judge` lock all six files (`project-board-sync.sh`, `project-board.yml`, `issues.yml`, `advisories.yml`, `guard.sh`, `redgreen.sh`), and should `scripts/tests/project-board-sync.sh` join `scripts/ci.sh`?
