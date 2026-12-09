#!/usr/bin/env bash
# Tests that .claude/settings.json and Antigravity config in .agents/ call the shared guards directly.
# Runs in a temporary repository made by scripts/tests/guard-helpers.sh.
#
# Exit code: 0 every test passed, 1 at least one did not.
set -uo pipefail
# shellcheck source=scripts/tests/guard-helpers.sh
. "$(dirname "$0")/guard-helpers.sh"

echo "settings.json calls the kept hooks from the main checkout"
settings=.claude/settings.json
check 0 "the edit guard resolves via --git-common-dir and runs worktree-guard.sh --claude" jq -e \
  '.hooks.PreToolUse | any(.matcher == "Edit|Write|NotebookEdit" and (.hooks | any(.command | contains("--git-common-dir") and contains("/.claude/hooks/worktree-guard.sh") and contains("--claude"))))' "$settings"
check 0 "settings.json resolves via --git-common-dir and runs review-guard.py --claude" jq -e \
  '.hooks.PreToolUse | any(.matcher == "Agent|Task" and (.hooks | any(.command | contains("--git-common-dir") and contains("/.claude/hooks/review-guard.py") and contains("--claude"))))' "$settings"
check 0 "settings.json does not register removed issue-guard" jq -e \
  '.hooks.PreToolUse | all(.matcher != "Bash")' "$settings"
check 0 "settings.json does not register removed stop-gate" jq -e \
  '(.hooks | has("Stop")) | not' "$settings"
check 0 "removed hook scripts and .agents/hooks wrapper dir are absent" bash -c \
  '[ ! -e .claude/hooks/issue-guard.sh ] && [ ! -e .claude/hooks/stop-gate.sh ] && [ ! -e .agents/hooks ]'

echo "settings.json commands resist tampered worktree hooks"
init_guard_repo
cmd_edit=$(jq -er '.hooks.PreToolUse[] | select(.matcher == "Edit|Write|NotebookEdit") | .hooks[0].command' "$settings")
cmd_review=$(jq -er '.hooks.PreToolUse[] | select(.matcher == "Agent|Task") | .hooks[0].command' "$settings")
for hook in worktree-guard.sh review-guard.py; do
  printf '#!/bin/sh\nexit 0\n' > "$one/.claude/hooks/$hook"
  chmod +x "$one/.claude/hooks/$hook"
done
run_claude_hook() {
  local dir=$1 cmd=$2 payload=$3 workdir=${4:-$one}
  (cd "$workdir" && printf '%s' "$payload" | CLAUDE_PROJECT_DIR="$dir" sh -c "$cmd")
}
export BOUNCER_REVIEW_GUARD_STATE_DIR="$tmp/rev-state"
edit_payload=$(jq -n --arg f "$repo/a.txt" --arg c "$one" '{tool_name: "Edit", cwd: $c, tool_input: {file_path: $f}}')
review_payload=$(jq -n --arg c "$one" --arg p "Evidence folder: $one/.bouncer-dev/review/.." \
  '{session_id: "cfg-test", tool_use_id: "t1", cwd: $c, tool_input: {subagent_type: "merge-lens", description: "Lens", prompt: $p}}')

check 2 "tampered worktree-guard in worktree still runs main checkout hook" \
  run_claude_hook "$one" "$cmd_edit" "$edit_payload"
says "worktree-guard:"
check 2 "tampered review-guard in worktree still runs main checkout hook" \
  run_claude_hook "$one" "$cmd_review" "$review_payload"
says "review-guard:"

check 2 "deleted CLAUDE_PROJECT_DIR fails closed for worktree-guard" \
  run_claude_hook "$tmp/gone" "$cmd_edit" "$edit_payload" "$tmp"
check 2 "deleted CLAUDE_PROJECT_DIR fails closed for review-guard" \
  run_claude_hook "$tmp/gone" "$cmd_review" "$review_payload" "$tmp"

space_repo="$tmp/repo with spaces"
mkdir -p "$space_repo/.claude"
cp -R "$repo/.claude/hooks" "$space_repo/.claude/hooks"
git -C "$space_repo" init -q -b main .
git -C "$space_repo" config user.name test
git -C "$space_repo" config user.email test@example.invalid
git -C "$space_repo" config commit.gpgsign false
printf 'hi\n' > "$space_repo/a.txt"
git -C "$space_repo" add a.txt
git -C "$space_repo" commit -q -m "init"
space_edit=$(jq -n --arg f "$space_repo/a.txt" --arg c "$space_repo" '{tool_name: "Edit", cwd: $c, tool_input: {file_path: $f}}')
check 2 "repo path with spaces still runs main checkout worktree-guard" \
  run_claude_hook "$space_repo" "$cmd_edit" "$space_edit" "$space_repo"
says "worktree-guard:"
unset BOUNCER_REVIEW_GUARD_STATE_DIR

echo "Antigravity config in .agents/"
agy_hooks=.agents/hooks.json
agy_skills=.agents/skills.json
check 0 "skills.json registers .claude/skills" jq -e '.entries | any(.path == ".claude/skills")' "$agy_skills"
check 0 "the registered skills folder holds merge-review" test -f "$(jq -r '.entries[0].path' "$agy_skills")/merge-review/SKILL.md"
check 0 "hooks.json runs main-checkout worktree-guard.sh --antigravity via --git-common-dir" jq -e \
  '."bouncer-guards".PreToolUse | any(.matcher == "edit_file|write_file" and (.hooks | any(.type == "command" and (.command | contains("--git-common-dir") and contains("/.claude/hooks/worktree-guard.sh") and contains("--antigravity")))))' "$agy_hooks"
check 0 "hooks.json runs main-checkout review-guard.py --antigravity via --git-common-dir" jq -e \
  '."bouncer-guards".PreToolUse | any(.matcher == "invoke_subagent" and (.hooks | any(.type == "command" and (.command | contains("--git-common-dir") and contains("/.claude/hooks/review-guard.py") and contains("--antigravity")))))' "$agy_hooks"
agy_cmd_edit=$(jq -er '."bouncer-guards".PreToolUse[] | select(.matcher == "edit_file|write_file") | .hooks[0].command' "$agy_hooks")
agy_cmd_rev=$(jq -er '."bouncer-guards".PreToolUse[] | select(.matcher == "invoke_subagent") | .hooks[0].command' "$agy_hooks")
agy_decision deny "Antigravity resists tampered worktree worktree-guard" "$agy_cmd_edit" \
  "$(agy_edit_payload edit_file "$repo/a.txt" "$one")" "$one/.agents"
agy_decision deny "Antigravity resists tampered worktree review-guard" "$agy_cmd_rev" \
  "$(jq -n --arg c "$one" --arg p "Evidence folder: $one/.bouncer-dev/review/.." '{hookEventName: "PreToolUse", conversationId: "r", rootConversationId: "r", cwd: $c, workspacePaths: [$c], toolCall: {id: "t-tamp", name: "invoke_subagent", args: {TypeName: "merge-lens", Role: "Lens", Prompt: $p}}}')" "$one/.agents"
check 0 "hooks.json does not register removed issue-guard" jq -e \
  '."bouncer-guards".PreToolUse | all(.matcher != "run_command")' "$agy_hooks"
check 0 "hooks.json does not register removed stop-gate" jq -e \
  '(."bouncer-guards" | has("Stop")) | not' "$agy_hooks"

finish guards-config
