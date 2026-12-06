# Unify kept agent hooks into shared scripts

## Outcome

Claude and Antigravity invoke one shared script each for `worktree-guard` and `stop-gate` directly, removing `.agents/hooks/worktree-guard.sh` and `.agents/hooks/stop-gate.sh`.

## Done when

- `.claude/settings.json` and `.agents/hooks.json` invoke one shared `worktree-guard` script handling both client payloads, and `.agents/hooks/worktree-guard.sh` is removed.
  `hooks::shared_worktree_guard_handles_both_clients`
- `.claude/settings.json` and `.agents/hooks.json` invoke one shared `stop-gate` script handling both client payloads, and `.agents/hooks/stop-gate.sh` is removed.
  `hooks::shared_stop_gate_handles_both_clients`
- Main-checkout edits remain refused outside `.bouncer-dev/` across both client payloads without changing existing allow or deny boundaries.
  `hooks::shared_worktree_guard_preserves_boundaries`

## Not in this slice

- Dropping `issue-guard` (slice 01) or changing `review-guard.py` (slice 03).
- Dropping `stop-gate` or allowing main-checkout `HANDOFF.md` and `LOG.md` (requires an amending planning PR if Mia chooses differently on `epic.md`).
- Portable `realpath` or `flock` fixes tracked in `issues/multi-agent-hardening/`, `docs/development.md`, or Codex hooks.

## Read first

- issues/trim-agent-hooks/epic.md
- .claude/settings.json
- .agents/hooks.json
- .claude/hooks/worktree-guard.sh
- .claude/hooks/stop-gate.sh
