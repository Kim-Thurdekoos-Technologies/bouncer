# Remove redundant issue-guard hooks and adapters

## Outcome

Claude and Antigravity drop `issue-guard` scripts and config entries, removing per-command overhead and regex false positives while sandbox `issues: read` tokens remain the lock.

## Done when

- Neither `.claude/settings.json` nor `.agents/hooks.json` registers `issue-guard`, and `.claude/hooks/issue-guard.sh` and `.agents/hooks/issue-guard.sh` are absent.
  `hooks::issue_guard_removed`
- Guard verification passes without `issue-guard` cases while keeping `worktree-guard`, `stop-gate`, and `review-guard` coverage intact after updating `bouncer-judge`.
  `hooks::remaining_guards_intact_without_issue_guard`

## Not in this slice

- Changing sandbox token scopes, `worktree-guard`, `stop-gate`, or `review-guard`.
- Updating `docs/development.md` or `issues/codex-workflow/03-hooks.md`.

## Read first

- issues/trim-agent-hooks/epic.md
- .claude/hooks/issue-guard.sh
- .agents/hooks/issue-guard.sh
- .claude/settings.json
- .agents/hooks.json
