#!/usr/bin/env bash
# Tests .claude/hooks/issue-guard.sh and .agents/hooks/issue-guard.sh.
# Runs in a temporary repository made by scripts/tests/guard-helpers.sh.
#
# Exit code: 0 every test passed, 1 at least one did not.
set -uo pipefail
# shellcheck source=scripts/tests/guard-helpers.sh
. "$(dirname "$0")/guard-helpers.sh"

# bash_tool COMMAND: what the issue guard is given when Claude is about to run COMMAND.
bash_tool() {
  jq -n --arg c "$1" '{tool_name: "Bash", tool_input: {command: $c}}' | "$repo/.claude/hooks/issue-guard.sh"
}

init_guard_repo
make_nojq

echo "issue-guard.sh refuses a command that holds gh issue create"
check 2 "the plain command" bash_tool "gh issue create --title x"
says "git commit -F"
# shellcheck disable=SC2016 # the dollar signs are for the guard to read, not to expand
for c in "gh  issue   create" $'gh issue\n create' $'g\\\nh issue create' $'gh iss\\\nue create' \
  $'true\ngh issue create' $'gh i\\\nss\\\nue create' \
  $'true\\\\\ngh issue create' $'echo a\\\\\ngh issue create --title x' \
  $'echo hi # x\\\ngh issue create' "gh -R o/r issue create" "gh --repo o/r issue create" \
  "/usr/bin/gh issue create" "true; gh issue create" "true && gh issue create" \
  "false || gh issue create" "echo x | gh issue create -F -" 'echo $(gh issue create)' \
  'bash -c "gh issue create"' "env A=1 gh issue create" "command gh issue create" "gh issue new" \
  'grep "gh issue create" file' 'git commit -m "Refuse gh issue create"' "'gh' issue create" \
  'echo `gh issue create`' 'g\h issue create' 'gh i"ssue" create' "gh is''sue create" \
  'gh iss\ue create' "true;gh issue create" "true&&gh issue create" "echo x|gh issue create" \
  "(gh issue create)" "{gh issue create;}" 'echo $gh issue create' "x=gh issue create" "(true)gh issue create" "{ true;}gh issue create" \
  "gh issue create;true" "gh issue create&&true" "gh issue create|cat" "{ gh issue create}" \
  "gh issue create>/dev/null" "gh issue create<body.txt" "gh -R o/r --foo bar issue create" \
  "gh issue -R o/r create" "gh issue --repo o/r create"; do
  check 2 "$c" bash_tool "$c"
done

echo "issue-guard.sh allows a command without gh issue create"
for c in "gh issue list" "gh issue view 3" "gh pr create --fill" "just issue-check" \
  "ghx issue create" "gh issues create" "gh issue creates" "gh issue list --search create" \
  "gh issue new-thing" "gh issue create2" "gh issue create_x" "sigh issue create" \
  "echo high issue create" $'echo g\nh issue create' \
  "cargo test"; do
  check 0 "$c" bash_tool "$c"
done

echo "issue-guard.sh, input it cannot judge"
check 2 "input that is not JSON is refused" sh -c "echo 'not json' | '$repo/.claude/hooks/issue-guard.sh'"
check 2 "input that names no command is refused" sh -c "echo '{}' | '$repo/.claude/hooks/issue-guard.sh'"
check 2 "a command that is not a string is refused" \
  sh -c "echo '{\"tool_input\":{\"command\":5}}' | '$repo/.claude/hooks/issue-guard.sh'"
check 2 "refused when jq is missing" env PATH="$tmp/nojq" "$repo/.claude/hooks/issue-guard.sh" < /dev/null
says "jq is not installed"

echo "Antigravity issue-guard.sh"
agy_issue="./hooks/issue-guard.sh"
agy_decision deny "refuses plain gh issue create" "$agy_issue" "$(agy_cmd_payload "gh issue create --title x")"
says "git commit -F"
agy_decision deny "refuses backslash-newline split" "$agy_issue" "$(agy_cmd_payload $'g\\\nh issue create')"
agy_decision deny "refuses gh issue new with flags" "$agy_issue" "$(agy_cmd_payload "gh -R o/r issue new")"
agy_decision allow "allows gh issue list" "$agy_issue" "$(agy_cmd_payload "gh issue list")"
agy_decision allow "allows cargo test" "$agy_issue" "$(agy_cmd_payload "cargo test")"
agy_decision allow "allows an empty command string" "$agy_issue" "$(agy_cmd_payload "")"
for bad in "not json" "{}" '{"toolCall":{"name":"run_command","args":{"CommandLine":5}}}'; do
  agy_decision deny "malformed issue-guard input is refused" "$agy_issue" "$bad"
done
agy_nojq deny "issue-guard refuses with valid JSON when jq is missing" "$agy_issue" '.decision == $w and (.reason | contains("jq"))'

finish guards-issue
