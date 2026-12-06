#!/usr/bin/env bash
# Antigravity PreToolUse adapter for .claude/hooks/issue-guard.sh.
set -uo pipefail
input=$(cat)
if ! command -v jq > /dev/null; then
  printf '{"decision":"deny","reason":"issue-guard: jq is not installed, so the guard cannot read the command."}\n'
  exit 0
fi
deny() {
  printf '%s' "$*" | jq -cRs '{decision: "deny", reason: .}' \
    || printf '{"decision":"deny","reason":"issue-guard: refused."}\n'
  exit 0
}

printf '%s' "$input" | jq -e 'type == "object"' > /dev/null 2>&1 \
  || deny "issue-guard: the hook input is not JSON."
payload=$(printf '%s' "$input" | jq -ce '(.toolCall.args.CommandLine | strings) as $cmd | {tool_name: "Bash", tool_input: {command: $cmd}}' 2> /dev/null) \
  || deny "issue-guard: the hook input names no command."

repo_root=$(cd "$(dirname "$0")/../.." && pwd) \
  || deny "issue-guard: could not locate the repository root."
delegate="$repo_root/.claude/hooks/issue-guard.sh"
[ -x "$delegate" ] || deny "issue-guard: $delegate is missing or not executable."

msg=$(printf '%s' "$payload" | "$delegate" 2>&1)
rc=$?
[ "$rc" = 0 ] && { printf '{"decision":"allow"}\n'; exit 0; }
[ -n "$msg" ] || msg="issue-guard: refused (exit $rc)."
deny "$msg"
