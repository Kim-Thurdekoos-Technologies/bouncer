#!/usr/bin/env bash
# Antigravity PreToolUse adapter for .claude/hooks/worktree-guard.sh.
set -uo pipefail
input=$(cat)
if ! command -v jq > /dev/null; then
  printf '{"decision":"deny","reason":"worktree-guard: jq is not installed, so the guard cannot tell which file this is."}\n'
  exit 0
fi
deny() {
  printf '%s' "$*" | jq -cRs '{decision: "deny", reason: .}' \
    || printf '{"decision":"deny","reason":"worktree-guard: refused."}\n'
  exit 0
}
common_of() {
  local c
  c=$(git -C "$1" rev-parse --path-format=absolute --git-common-dir 2> /dev/null) || return 1
  realpath -- "$c" 2> /dev/null
}

printf '%s' "$input" | jq -e 'type == "object"' > /dev/null 2>&1 \
  || deny "worktree-guard: the hook input is not JSON."
printf '%s' "$input" | jq -e '.toolCall.args.Path | type == "string" and length > 0' > /dev/null 2>&1 \
  || deny "worktree-guard: the hook input names no file."
printf '%s' "$input" | jq -e '.toolCall.args.Path | test("^[A-Za-z][A-Za-z0-9+.-]*:") | not' > /dev/null 2>&1 \
  || deny "worktree-guard: URI paths are not allowed; use a plain file path."
cwd=$(printf '%s' "$input" | jq -er 'if has("cwd") and .cwd != null then (.cwd | if type == "string" then . else error("bad") end) else "" end' 2> /dev/null) \
  || deny "worktree-guard: cwd in the hook input is not a string."
case "$cwd" in "" | /*) ;; *) deny "worktree-guard: cwd in the hook input must be an absolute path." ;; esac
printf '%s' "$input" | jq -e 'if has("workspacePaths") and .workspacePaths != null then (.workspacePaths | type == "array" and all(type == "string")) else true end' > /dev/null 2>&1 \
  || deny "worktree-guard: workspacePaths in the hook input is not a list of strings."
is_abs=$(printf '%s' "$input" | jq -r '.toolCall.args.Path | startswith("/")')
[ "$is_abs" = true ] || [ -n "$cwd" ] \
  || deny "worktree-guard: a relative path needs cwd in the hook input."

repo_root=$(cd "$(dirname "$0")/../.." && pwd) \
  || deny "worktree-guard: could not locate the repository root."
delegate="$repo_root/.claude/hooks/worktree-guard.sh"
[ -x "$delegate" ] || deny "worktree-guard: $delegate is missing or not executable."
repo_common=$(common_of "$repo_root") \
  || deny "worktree-guard: could not locate the repository git common directory."
# Leave .agents/ so the delegate's $PWD fallback cannot adopt this hook's worktree.
cd / || deny "worktree-guard: could not leave .agents directory."

has_ws=0
bouncer_ws=""
while IFS= read -r -d '' ws; do
  has_ws=1
  case "$ws" in /*) ;; *) deny "worktree-guard: workspacePaths entries must be absolute paths." ;; esac
  if [ "$(common_of "$ws" || true)" = "$repo_common" ]; then
    top=$(git -C "$ws" rev-parse --show-toplevel 2> /dev/null) || continue
    top=$(realpath -- "$top" 2> /dev/null) || continue
    if [ -z "$bouncer_ws" ]; then
      bouncer_ws=$top
    elif [ "$bouncer_ws" != "$top" ]; then
      deny "worktree-guard: workspacePaths mixes two checkouts of this repository ($bouncer_ws and $top)."
    fi
  fi
done < <(printf '%s' "$input" | jq -j '(.workspacePaths // [])[] | . + "\u0000"')

[ "$has_ws" = 1 ] || [ -n "$cwd" ] \
  || deny "worktree-guard: the hook input names no workspace or cwd."
# Default to Bouncer's main checkout when no Bouncer workspace is listed; the delegate then
# allows a Bouncer worktree only if cwd is inside it and still refuses main-checkout edits.
project_dir=${bouncer_ws:-$(dirname "$repo_common")}
payload=$(printf '%s' "$input" | jq -ce '{tool_name: "Edit", cwd: (if has("cwd") and .cwd != null then .cwd else "" end), tool_input: {file_path: .toolCall.args.Path}}' 2> /dev/null) \
  || deny "worktree-guard: could not build delegate input."

msg=$(printf '%s' "$payload" | CLAUDE_PROJECT_DIR="$project_dir" "$delegate" 2>&1)
rc=$?
[ "$rc" = 0 ] && { printf '{"decision":"allow"}\n'; exit 0; }
[ -n "$msg" ] || msg="worktree-guard: refused (exit $rc)."
deny "$msg"
