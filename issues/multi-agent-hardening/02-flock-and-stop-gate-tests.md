# Fix missing flock inversion and stop-gate test gaps

## Outcome

Watcher checks fail cleanly when `flock` is absent, `.claude/hooks/stop-gate.sh` runs `$root/scripts/status.sh` from the main checkout, and stop-gate tests prove allow and block paths.

## Done when

- Missing `flock` never reports an active watcher in `scripts/agent.sh` `list`.
  `scripts/tests/agent.sh`
- Missing `flock` never reports an active watcher in `.claude/hooks/stop-gate.sh`, and it invokes `$root/scripts/status.sh` from the main checkout.
  `scripts/tests/guards.sh`
- The stop-gate test suite exercises both the passing allow path and the failing block path while a watcher runs.
  `scripts/tests/guards.sh`

## Not in this slice

- Portable realpath normalization or `worktree-guard.sh` tests.
- Pre-push SHA checks or launcher git-state validation.

## Read first

- issues/multi-agent-hardening/epic.md
- .claude/hooks/stop-gate.sh
- scripts/agent.sh
- scripts/tests/guards.sh
- scripts/tests/agent.sh
