# Move PROJECT_BOARD_TOKEN off the pull_request workflow trigger

## Outcome

Project 11 status sync runs from a default-branch-only trigger so an edited workflow on a PR branch never executes with `PROJECT_BOARD_TOKEN`.

## Done when

- No `pull_request` workflow references `secrets.PROJECT_BOARD_TOKEN`, and the syncing job runs strictly from `main`'s workflow definition.
  `workflow_secret::no_secret_on_pull_request`
- Opening, reopening, updating, drafting, marking ready, or closing a same-repo slice PR still runs `main`'s `scripts/project-board-sync.sh` with the lossless concurrency guard.
  `workflow_secret::syncs_project_board_from_default_branch`
- Both `actionlint` and `zizmor` pass on the updated workflow files without weakening any rule.
  `workflow_secret::passes_workflow_linters`

## Not in this slice

- Changes to `bouncer-judge` protected-file lists (slice 02) or pinning `.github/workflows/ci.yml` (slice 03).
- Changes to `scripts/project-board-sync.sh` logic, or moving `.github/workflows/issues.yml` (separate scope if Mia chooses it).

## Read first

- .github/workflows/project-board.yml
- scripts/project-board-sync.sh
- docs/adr/0005-builder-identity-and-judge-enforcement.md
- issues/workflow-secret-hardening/epic.md
