# Tighten review-guard caps and model routing

## Outcome

`review-guard.py` scopes its 32-call cap to review subagents, stops misclassifying research prompts, preserves explicit `pro` requests, drops dead Claude nesting code, and needs no bash wrapper.

## Done when

- Non-review subagents do not increment the 32-call review cap, and research prompts mentioning `merge-lens`, `merge-refuter`, or `.bouncer-dev/review/` are allowed without review classification.
  `hooks::review_guard_scopes_caps_and_matching`
- Antigravity review subagents rewrite unset or `inherit` models to `flash` without downgrading explicit `pro` requests, and `.agents/hooks.json` calls `review-guard.py` without `.agents/hooks/review-guard.sh`.
  `hooks::review_guard_model_routing_and_direct_call`
- Antigravity nested-subagent blocking stays enforced while the Claude payload path removes dead `session_id` self-comparison.
  `hooks::review_guard_nested_check_matches_platform`

## Not in this slice

- Removing `scripts/review-evidence.sh`'s two-round branch cap.
- Dropping `issue-guard` (slice 01) or unifying `worktree-guard` and `stop-gate` (slice 02).
- Disabling `flash` defaults for unset or `inherit` models (requires an amending planning PR if Mia chooses caps-only on `epic.md`).

## Read first

- issues/trim-agent-hooks/epic.md
- .claude/hooks/review-guard.py
- .agents/hooks/review-guard.sh
- .claude/settings.json
- .agents/hooks.json
