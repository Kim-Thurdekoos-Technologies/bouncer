# Key review-guard round caps by git branch

## Outcome

`review-guard.py` counts the two-round cap per git branch instead of per checkout folder, so later PRs in one checkout are not blocked after earlier merges.

## Decision

On 6 December 2026 PR #204 hit `CANNOT ASSESS` because `review-guard.py` counted rounds across earlier merged PRs in one checkout. On 7 December 2026 Mia asked to file this fix before Stage 5 scales up.

## Done when

- `scripts/review-evidence.sh` records the reviewed git branch name in `evidence.md` metadata for each run.
- `.claude/hooks/review-guard.py` keys the two-round cap by checkout and branch rather than checkout path alone.
- Guard tests prove two rounds on one branch do not block a fresh branch in the same checkout while keeping the per-branch two-round cap intact.

## Not in this epic

- Removing `scripts/review-evidence.sh`'s two-round cap per branch or weakening extra-round approval rules.
- Dropping `issue-guard`, unifying `worktree-guard` and `stop-gate`, or changing the 32-call cap and model routing.
- Changing `bouncer-judge` workflows or Stage 5 Rust crates.

## Open questions for Mia

- When `evidence.md` has no branch line or `HEAD` is detached, should `review-guard.py` fall back to checkout keying or fail closed?
- Should updated `scripts/tests/guards.sh` and `hooks::*` controls land in `bouncer-judge` before moving slice 01 to `Ready`?
