# Cover board sync, workflows, and local scripts in bouncer-judge

## Outcome

`bouncer-judge` exact-compares `scripts/project-board-sync.sh`, the remaining GitHub workflows, `scripts/guard.sh`, and `scripts/redgreen.sh` against judge-owned copies with symlink checks.

## Done when

- A PR modifying `scripts/project-board-sync.sh` fails `judge / verdict` against the judge-owned copy before merge.
  `judge_coverage::rejects_tampered_project_board_sync`
- A PR modifying `.github/workflows/project-board.yml`, `.github/workflows/issues.yml`, `.github/workflows/advisories.yml`, `scripts/guard.sh`, or `scripts/redgreen.sh` fails `judge / verdict`.
  `judge_coverage::rejects_tampered_workflows_and_local_scripts`
- Symlinked paths or ancestor directories for those six files fail while an unmodified candidate tree passes `bouncer-judge` self-check.
  `judge_coverage::rejects_symlinks_and_passes_clean_tree`

## Not in this slice

- Moving `PROJECT_BOARD_TOKEN` off `pull_request` (slice 01) or pinning `.github/workflows/ci.yml` in Bouncer (slice 03).
- Implementing in Bouncer. This slice belongs in `bouncer-judge` and closes by hand.

## Read first

- docs/adr/0005-builder-identity-and-judge-enforcement.md
- scripts/project-board-sync.sh
- scripts/guard.sh
- scripts/redgreen.sh
- issues/workflow-secret-hardening/epic.md
