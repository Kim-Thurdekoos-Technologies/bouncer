# Verify Codex and Claude start with a working watcher

## Outcome

A builder can select Codex with the launcher. Both clients start with a watcher in their own worktree and see the correct check results.

## Done when

- With a fresh tmux server, `BOUNCER_AGENT_CMD=codex just agent trial` opens Codex in its worktree. The watcher judges that tree.
- `BOUNCER_AGENT_CMD=codex scripts/tests/agent.sh` passes. Its default-command test explicitly exercises an unset override and still checks for Claude.
- `scripts/tests/agent.sh` also verifies the Codex command receives a prompt containing spaces as one argument and starts the watcher in the same directory.
- On an otherwise passing tree the trial watcher reports `just status` as PASS.

## Not in this slice

- Hook registration, review skill discovery or a new default client.

## Read first

- `scripts/agent.sh`
- `scripts/tests/agent.sh`
- `scripts/tests/lib.sh`
