#!/usr/bin/env bash
# Antigravity Stop adapter for .claude/hooks/stop-gate.sh.
set -uo pipefail
input=$(cat)
allow() { printf '{"decision":"allow"}\n'; exit 0; }
continue_with() {
  # Pipe through stdin so large CI logs never hit MAX_ARG_STRLEN.
  printf '%s' "$*" | jq -cRs '{decision: "continue", reason: .}' \
    || printf '{"decision":"continue","reason":"The checks fail on the files as they are now."}\n'
  exit 0
}
common_of() {
  local c
  c=$(git -C "$1" rev-parse --path-format=absolute --git-common-dir 2> /dev/null) || return 1
  realpath -- "$c" 2> /dev/null
}
toplevel_of() {
  local top
  [ "$(common_of "$1" || true)" = "$repo_common" ] || return 1
  top=$(git -C "$1" rev-parse --show-toplevel 2> /dev/null) || return 1
  realpath -- "$top" 2> /dev/null
}

command -v jq > /dev/null || allow
printf '%s' "$input" | jq -e 'type == "object"' > /dev/null 2>&1 || allow
printf '%s' "$input" | jq -e '.continuationActive == true' > /dev/null 2>&1 && allow
reason=$(printf '%s' "$input" | jq -r '.terminationReason | strings' 2> /dev/null)
[ -z "$reason" ] || [ "$reason" = NO_TOOL_CALL ] || allow

repo_root=$(cd "$(dirname "$0")/../.." && pwd) || allow
delegate="$repo_root/.claude/hooks/stop-gate.sh"
[ -x "$delegate" ] || allow
repo_common=$(common_of "$repo_root") || allow
repo_main=$(dirname "$repo_common")
# Leave .agents/ so no relative lookup can accidentally read the hook's own worktree.
cd / || allow

cwd=$(printf '%s' "$input" | jq -r '.cwd | strings' 2> /dev/null)
case "$cwd" in /*) ;; *) cwd="" ;; esac
candidates=()
# Defer the main checkout unless no worktree of this repo is listed in workspacePaths.
bouncer_main_seen=0
while IFS= read -r -d '' ws; do
  case "$ws" in /*) ;; *) continue ;; esac
  top=$(toplevel_of "$ws") || continue
  if [ "$top" != "$repo_main" ]; then
    seen=0
    for c in ${candidates[@]+"${candidates[@]}"}; do [ "$c" = "$top" ] && seen=1; done
    [ "$seen" = 1 ] || candidates+=("$top")
  else
    bouncer_main_seen=1
  fi
done < <(printf '%s' "$input" | jq -j 'if (.workspacePaths | type) == "array" then (.workspacePaths[] | strings | select(length > 0) | . + "\u0000") else empty end')

if [ ${#candidates[@]} -eq 0 ]; then
  if [ "$bouncer_main_seen" = 1 ]; then
    candidates=("$repo_main")
  elif [ -n "$cwd" ] && top=$(toplevel_of "$cwd"); then
    candidates=("$top")
  fi
fi
[ ${#candidates[@]} -gt 0 ] || allow

for project_dir in "${candidates[@]}"; do
  msg=$(printf '%s' "$cwd" | jq -cRs '{cwd: ., stop_hook_active: false}' \
    | CLAUDE_PROJECT_DIR="$project_dir" "$delegate" 2>&1)
  if [ $? = 2 ]; then
    [ -n "$msg" ] || msg="The checks fail on the files as they are now."
    continue_with "$msg"
  fi
done
allow
