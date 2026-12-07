#!/usr/bin/env bash
# Tests that .claude/settings.json and Antigravity config in .agents/ call the guards.
# Runs in a temporary repository made by scripts/tests/guard-helpers.sh.
#
# Exit code: 0 every test passed, 1 at least one did not.
set -uo pipefail
# shellcheck source=scripts/tests/guard-helpers.sh
. "$(dirname "$0")/guard-helpers.sh"

echo "settings.json calls the hooks from the main checkout"
settings=.claude/settings.json
check 0 "the edit guard resolves via --git-common-dir and runs worktree-guard.sh" jq -e \
  '.hooks.PreToolUse | any(.matcher == "Edit|Write|NotebookEdit" and (.hooks | any(.command | contains("--git-common-dir") and contains("/.claude/hooks/worktree-guard.sh"))))' "$settings"
check 0 "the stop gate resolves via --git-common-dir and runs stop-gate.sh" jq -e \
  '.hooks.Stop | any(.hooks | any(.command | contains("--git-common-dir") and contains("/.claude/hooks/stop-gate.sh")))' "$settings"
check 0 "the issue guard resolves via --git-common-dir and runs issue-guard.sh" jq -e \
  '.hooks.PreToolUse | any(.matcher == "Bash" and (.hooks | any(.command | contains("--git-common-dir") and contains("/.claude/hooks/issue-guard.sh"))))' "$settings"
check 0 "settings.json resolves via --git-common-dir and runs review-guard.py --claude" jq -e \
  '.hooks.PreToolUse | any(.matcher == "Agent|Task" and (.hooks | any(.command | contains("--git-common-dir") and contains("/.claude/hooks/review-guard.py") and contains("--claude"))))' "$settings"

echo "settings.json commands resist tampered worktree hooks"
init_guard_repo
cmd_edit=$(jq -er '.hooks.PreToolUse[] | select(.matcher == "Edit|Write|NotebookEdit") | .hooks[0].command' "$settings")
cmd_bash=$(jq -er '.hooks.PreToolUse[] | select(.matcher == "Bash") | .hooks[0].command' "$settings")
cmd_review=$(jq -er '.hooks.PreToolUse[] | select(.matcher == "Agent|Task") | .hooks[0].command' "$settings")
cmd_stop=$(jq -er '.hooks.Stop[0].hooks[0].command' "$settings")
for hook in worktree-guard.sh issue-guard.sh review-guard.py stop-gate.sh; do
  printf '#!/bin/sh\nexit 0\n' > "$one/.claude/hooks/$hook"
  chmod +x "$one/.claude/hooks/$hook"
done
run_claude_hook() {
  local dir=$1 cmd=$2 payload=$3 workdir=${4:-$one}
  (cd "$workdir" && printf '%s' "$payload" | CLAUDE_PROJECT_DIR="$dir" sh -c "$cmd")
}
export BOUNCER_REVIEW_GUARD_STATE_DIR="$tmp/rev-state"
edit_payload=$(jq -n --arg f "$repo/a.txt" --arg c "$one" '{tool_name: "Edit", cwd: $c, tool_input: {file_path: $f}}')
bash_payload=$(jq -n '{tool_name: "Bash", tool_input: {command: "gh issue create --title x"}}')
review_payload=$(jq -n --arg c "$one" --arg p "Evidence folder: $one/.bouncer-dev/review/.." \
  '{session_id: "cfg-test", tool_use_id: "t1", cwd: $c, tool_input: {subagent_type: "merge-lens", description: "Lens", prompt: $p}}')
stop_payload=$(jq -n --arg c "$one" '{cwd: $c, stop_hook_active: false}')

check 2 "tampered worktree-guard in worktree still runs main checkout hook" \
  run_claude_hook "$one" "$cmd_edit" "$edit_payload"
says "worktree-guard:"
check 2 "tampered issue-guard in worktree still runs main checkout hook" \
  run_claude_hook "$one" "$cmd_bash" "$bash_payload"
says "issue-guard:"
check 2 "tampered review-guard in worktree still runs main checkout hook" \
  run_claude_hook "$one" "$cmd_review" "$review_payload"
says "review-guard:"

tree=$(cd "$one" && scripts/tree-hash.sh)
mkdir -p "$one/.bouncer-dev/ci/$tree" "$one/.bouncer-dev/watch"
echo FAIL > "$one/.bouncer-dev/ci/$tree/result"
printf 'typos\t2\t0\ttypos\n' > "$one/.bouncer-dev/ci/$tree/steps.tsv"
echo "a spelling mistake" > "$one/.bouncer-dev/ci/$tree/typos.log"
: > "$one/.bouncer-dev/watch/lock"
(exec 9> "$one/.bouncer-dev/watch/lock" && flock 9 && exec sleep 60) &
holder=$!
sleep 0.3
check 2 "tampered stop-gate in worktree still runs main checkout hook" \
  run_claude_hook "$one" "$cmd_stop" "$stop_payload"
says "a spelling mistake"
kill "$holder" 2> /dev/null
wait "$holder" 2> /dev/null

check 2 "deleted CLAUDE_PROJECT_DIR fails closed for worktree-guard" \
  run_claude_hook "$tmp/gone" "$cmd_edit" "$edit_payload" "$tmp"
check 2 "deleted CLAUDE_PROJECT_DIR fails closed for issue-guard" \
  run_claude_hook "$tmp/gone" "$cmd_bash" "$bash_payload" "$tmp"
check 2 "deleted CLAUDE_PROJECT_DIR fails closed for review-guard" \
  run_claude_hook "$tmp/gone" "$cmd_review" "$review_payload" "$tmp"
check 0 "deleted CLAUDE_PROJECT_DIR does not trap Stop" \
  run_claude_hook "$tmp/gone" "$cmd_stop" "$stop_payload" "$tmp"

space_repo="$tmp/repo with spaces"
mkdir -p "$space_repo/.claude"
cp -R "$repo/.claude/hooks" "$space_repo/.claude/hooks"
git -C "$space_repo" init -q -b main .
check 2 "repo path with spaces still runs main checkout issue-guard" \
  run_claude_hook "$space_repo" "$cmd_bash" "$bash_payload" "$space_repo"
says "issue-guard:"
unset BOUNCER_REVIEW_GUARD_STATE_DIR

echo "Antigravity config in .agents/"
agy_hooks=.agents/hooks.json
agy_skills=.agents/skills.json
check 0 "skills.json registers .claude/skills" jq -e '.entries | any(.path == ".claude/skills")' "$agy_skills"
check 0 "the registered skills folder holds merge-review" test -f "$(jq -r '.entries[0].path' "$agy_skills")/merge-review/SKILL.md"
check 0 "hooks.json runs worktree-guard before edit_file and write_file" jq -e \
  '."bouncer-guards".PreToolUse | any(.matcher == "edit_file|write_file" and (.hooks | any(.type == "command" and .command == "./hooks/worktree-guard.sh")))' "$agy_hooks"
check 0 "hooks.json runs issue-guard before run_command" jq -e \
  '."bouncer-guards".PreToolUse | any(.matcher == "run_command" and (.hooks | any(.type == "command" and .command == "./hooks/issue-guard.sh")))' "$agy_hooks"
check 0 "hooks.json runs stop-gate as a flat Stop handler with a 120 s timeout" jq -e \
  '."bouncer-guards".Stop | any(.type == "command" and .command == "./hooks/stop-gate.sh" and .timeout == 120)' "$agy_hooks"
check 0 "hooks.json runs review-guard before invoke_subagent" jq -e \
  '."bouncer-guards".PreToolUse | any(.matcher == "invoke_subagent" and (.hooks | any(.type == "command" and .command == "./hooks/review-guard.sh")))' "$agy_hooks"

finish guards-config
