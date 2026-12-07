# Trim and unify local agent hooks

## Outcome

Local agent hooks drop `issue-guard`, share one script per kept guard across Claude and Antigravity, and tighten `review-guard` limits before Codex adds a third client.

## Decision

On 6 December 2026 Mia asked to review our hooks and save the cleanup as an issue ("Can you save this as a issue for me to get to later.").

## Done when

- `issue-guard` scripts and config entries are removed, relying on sandbox `issues: read` tokens.
- `worktree-guard` and `stop-gate` each run from one shared script directly, removing `.agents/hooks/` shell wrappers.
- `review-guard` scopes caps to review subagents, narrows matching, preserves explicit `pro` requests, and drops its bash wrapper.
- Protected `scripts/tests/guards.sh` updates and `hooks::*` controls land in `bouncer-judge` before each slice builds.

## Not in this epic

- Weakening `.githooks/pre-commit`, `.githooks/pre-push`, or `scripts/guard.sh`.
- Codex hooks (`issues/codex-workflow/03-hooks.md`), Rust crates, or `docs/development.md` updates.
- Portable `realpath` and `flock` fixes in `issues/multi-agent-hardening/`.

## Open questions for Mia

- Keep `stop-gate` unified in slice 02, or amend slice 02 to drop `stop-gate`?
- Keep `review-guard` rewriting unset or `inherit` review models to `flash`, or amend slice 03 for caps only?
- Keep `worktree-guard` blocking main-checkout `HANDOFF.md` and `LOG.md`, or amend slice 02 to allow them?
