# Validate launcher inputs and worktree ancestry

## Outcome

`scripts/agent.sh` validates inputs, worktree ancestry, and unborn HEAD before acting, while `.claude/settings.json` and `scripts/agent.sh` run trusted hooks and `watch.sh` from the main checkout.

## Done when

- Invalid `BOUNCER_AGENT_JOBS` exits before mutating git state, the concurrency test checks both worker exit codes, and `agent list` fails closed on unborn HEAD in a non-empty main checkout.
  `scripts/tests/agent.sh`
- `cmd_new` and `cmd_rm` verify `git-common-dir` matches the main repository and reject symlinks or foreign repos, and `cmd_new` launches `$root/scripts/watch.sh` from the main checkout.
  `scripts/tests/agent.sh`
- `.claude/settings.json` invokes guard hooks from the main checkout rather than agent-writable worktree copies.
  `scripts/tests/guards.sh`

## Not in this slice

- Pre-push hook SHA verification or `stop-gate.sh` fixes.
- Antigravity launcher flag support.

## Read first

- issues/multi-agent-hardening/epic.md
- scripts/agent.sh
- .claude/settings.json
- scripts/tests/agent.sh
- scripts/tests/guards.sh
