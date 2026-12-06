# Verify pushed commit SHA and fail closed on git errors

## Outcome

Pre-push refuses unchecked pushes when local SHA differs from HEAD, and `scripts/guard.sh` fails closed on git errors, non-empty orphan branches, and unterminated stdin lines.

## Done when

- A non-delete push whose local SHA differs from `HEAD` is refused unless that pushed tree passes checks.
  `scripts/tests/guards.sh`
- Running `scripts/guard.sh` outside a git repo or on an orphan branch of a non-empty repo fails closed while keeping the initial-commit exception.
  `scripts/tests/guards.sh`
- An unterminated final stdin line in `scripts/guard.sh push` is checked instead of skipped.
  `scripts/tests/guards.sh`

## Not in this slice

- Changes to judge-locked `scripts/ci.sh` or `scripts/tree-hash.sh`.
- Worktree edit guard or launcher unborn-HEAD checks.

## Read first

- issues/multi-agent-hardening/epic.md
- .githooks/pre-push
- scripts/guard.sh
- scripts/tests/guards.sh
- AGENTS.md
