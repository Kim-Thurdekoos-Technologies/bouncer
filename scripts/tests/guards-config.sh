#!/usr/bin/env bash
# Tests that .claude/settings.json and Antigravity config in .agents/ call the guards.
# Runs in a temporary repository made by scripts/tests/guard-helpers.sh.
#
# Exit code: 0 every test passed, 1 at least one did not.
set -uo pipefail
# shellcheck source=scripts/tests/guard-helpers.sh
. "$(dirname "$0")/guard-helpers.sh"

echo "settings.json calls the hooks"
settings=.claude/settings.json
check 0 "the edit guard runs before Edit, Write and NotebookEdit" jq -e \
  '.hooks.PreToolUse | any(.matcher == "Edit|Write|NotebookEdit" and (.hooks | any(.command | endswith("/.claude/hooks/worktree-guard.sh"))))' "$settings"
check 0 "the stop gate runs on Stop" jq -e \
  '.hooks.Stop | any(.hooks | any(.command | endswith("/.claude/hooks/stop-gate.sh")))' "$settings"
check 0 "the issue guard runs before Bash" jq -e \
  '.hooks.PreToolUse | any(.matcher == "Bash" and (.hooks | any(.command | endswith("/.claude/hooks/issue-guard.sh"))))' "$settings"
check 0 "settings.json runs review-guard before Agent and Task" jq -e \
  '.hooks.PreToolUse | any(.matcher == "Agent|Task" and (.hooks | any(.command | endswith("/.claude/hooks/review-guard.py --claude"))))' "$settings"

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
