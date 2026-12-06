# Make worktree guards portable and fail closed

## Outcome

Worktree edit guards run portably on stock macOS, fail closed on deleted project folders, unborn HEAD, or APFS case variants, and defend nested-repo, NotebookEdit, and realpath tests.

## Done when

- Editing files on stock macOS without GNU realpath resolves nearest ancestors cleanly, and nested-repo, `NotebookEdit`, and realpath-failure tests fail if their guards are removed.
  `scripts/tests/guards.sh`
- A deleted `CLAUDE_PROJECT_DIR` or an orphan unborn HEAD in a non-empty repo fails closed in `worktree-guard.sh` without adopting another worktree.
  `scripts/tests/guards.sh`
- Case-variant paths targeting the main checkout, another worktree, or `.git` on case-insensitive filesystems are refused.
  `scripts/tests/guards.sh`

## Not in this slice

- Watcher `flock` checks or stop-gate tests.
- Launcher validation or pre-push hook checks.

## Read first

- issues/multi-agent-hardening/epic.md
- .claude/hooks/worktree-guard.sh
- scripts/tests/guards.sh
- AGENTS.md
