# Key review-guard round caps by branch instead of checkout

## Outcome

`scripts/review-evidence.sh` records the git branch in `evidence.md`, and `.claude/hooks/review-guard.py` keys its two-round blind cap by checkout and branch instead of checkout path alone.

## Done when

- `scripts/review-evidence.sh` writes the current git branch name into `evidence.md` metadata for every evidence run.
  `hooks::review_evidence_records_branch_metadata`
- `.claude/hooks/review-guard.py` allows round 1 on a new branch in the same checkout after two distinct rounds already ran on an earlier branch.
  `hooks::review_guard_keys_rounds_by_branch`
- `.claude/hooks/review-guard.py` still blocks a third distinct tree on the same branch unless `evidence.md` records an approved extra round.
  `hooks::review_guard_enforces_two_round_cap_per_branch`

## Not in this slice

- Changing the 32-call cap, prompt matching, or Antigravity `flash` model routing.
- Weakening `scripts/review-evidence.sh`'s two-round branch cap.

## Read first

- issues/review-guard-branch-rounds/epic.md
- .claude/hooks/review-guard.py
- scripts/review-evidence.sh
- scripts/tests/guards.sh
