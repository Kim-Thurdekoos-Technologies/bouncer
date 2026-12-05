# Apply the worktree, issue and stop guards in Codex

## Outcome

A trusted Codex project runs the existing guard decisions for patch paths, shell commands and failing checks.

## Done when

- In a temporary repository, `/hooks` lists the project hooks. A live trial applies an allowed patch and refuses an edit to the main checkout.
- Guard tests for `apply_patch` exercise add, update, delete and both paths of a move. A mixed patch with a refused path makes no changes.
- The `PreToolUse` tests permit a normal shell command, refuse manual issue creation and cover unreadable guard input.
- The `Stop` tests report a failing watched tree once, allow a clean tree and skip an inactive watcher.
- `scripts/tests/guards.sh` still exercises the Claude guard paths.

## Not in this slice

- Detecting arbitrary file writes inside shell commands.

## Read first

- `.claude/settings.json`
- `.claude/hooks/worktree-guard.sh`
- `.claude/hooks/issue-guard.sh`
- `.claude/hooks/stop-gate.sh`
- `scripts/tests/guards.sh`
