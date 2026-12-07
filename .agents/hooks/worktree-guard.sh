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

# Helper functions are sourced from .claude/hooks/worktree-path.sh below before cd /.

toplevel_of() {
  local c top
  c=$(common_of "$1") || return 1
  [ "$(fold_case "$c")" = "$repo_common_cmp" ] || return 1
  top=$(git -C "$1" rev-parse --show-toplevel 2> /dev/null) || return 1
  realpath -- "$top" 2> /dev/null
}
target_checkout_of() {
  local probe=$1 parent
  while [ ! -d "$probe" ]; do
    parent=$(dirname -- "$probe")
    [ "$parent" != "$probe" ] || return 1
    probe=$parent
  done
  toplevel_of "$probe"
}

printf '%s' "$input" | jq -e 'type == "object"' > /dev/null 2>&1 \
  || deny "worktree-guard: the hook input is not JSON."
raw_path=$(printf '%s' "$input" | jq -er '.toolCall.args.Path | if type == "string" and length > 0 then . else error("bad") end' 2> /dev/null) \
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
helper="$repo_root/.claude/hooks/worktree-path.sh"
[ -r "$helper" ] || deny "worktree-guard: $helper is missing."
# shellcheck source=.claude/hooks/worktree-path.sh
. "$helper"
delegate="$repo_root/.claude/hooks/worktree-guard.sh"
[ -x "$delegate" ] || deny "worktree-guard: $delegate is missing or not executable."
repo_common=$(common_of "$repo_root") \
  || deny "worktree-guard: could not locate the repository git common directory."
repo_main=$(dirname "$repo_common")
# Leave .agents/ so the delegate's $PWD fallback cannot adopt this hook's worktree.
cd / || deny "worktree-guard: could not leave .agents directory."

init_case_folding "$repo_main" "$repo_common"
repo_common_cmp=$(fold_case "$repo_common")
repo_main_cmp=$(fold_case "$repo_main")

has_ws=0
bouncer_ws=""
bouncer_ws_cmp=""
bouncer_main_seen=0
while IFS= read -r -d '' ws; do
  has_ws=1
  case "$ws" in /*) ;; *) deny "worktree-guard: workspacePaths entries must be absolute paths." ;; esac
  [ -d "$ws" ] || deny "worktree-guard: workspacePaths entry does not exist: $ws."
  if top=$(toplevel_of "$ws"); then
    top_cmp=$(fold_case "$top")
    if [ "$top_cmp" = "$repo_main_cmp" ]; then
      bouncer_main_seen=1
    elif [ -z "$bouncer_ws" ]; then
      bouncer_ws=$top
      bouncer_ws_cmp=$top_cmp
    elif [ "$bouncer_ws_cmp" != "$top_cmp" ]; then
      deny "worktree-guard: workspacePaths mixes two checkouts of this repository ($bouncer_ws and $top)."
    fi
  fi
done < <(printf '%s' "$input" | jq -j '(.workspacePaths // [])[] | . + "\u0000"')

[ "$has_ws" = 1 ] || [ -n "$cwd" ] \
  || deny "worktree-guard: the hook input names no workspace or cwd."

# Antigravity Workspace:"share" subagents receive both their linked worktree and the parent's
# main checkout in workspacePaths. Allow that combination only when cwd is inside the single
# linked worktree; still refuse mixed linked worktrees or main-checkout cwd.
if [ -n "$bouncer_ws" ] && [ "$bouncer_main_seen" = 1 ]; then
  cwd_top=""
  [ -n "$cwd" ] && cwd_top=$(toplevel_of "$cwd" || true)
  if [ "$(fold_case "$cwd_top")" != "$bouncer_ws_cmp" ]; then
    deny "worktree-guard: workspacePaths mixes two checkouts of this repository ($repo_main and $bouncer_ws) while cwd is outside $bouncer_ws."
  fi
fi

# Default to Bouncer's main checkout when no linked worktree is listed; the delegate then
# allows a Bouncer worktree only if cwd is inside it and still refuses main-checkout edits.
project_dir=${bouncer_ws:-$repo_main}

# Guard external linked worktrees outside $repo_main (for example Antigravity subagent
# worktrees under ~/.gemini/antigravity-cli/worktrees/) because the delegate only inspects
# paths under $repo_main.
commits=$(git -C "$repo_main" rev-list --all --max-count=1 2> /dev/null) \
  || deny "worktree-guard: could not inspect commits in $repo_main."
if [ -n "$commits" ]; then
  abs_input=$raw_path
  [ "$is_abs" = true ] || abs_input="$cwd/$raw_path"
  resolved_path=$(resolve_path "$abs_input") && [ -n "$resolved_path" ] \
    || deny "worktree-guard: the path of the file could not be resolved."
  resolved_cmp=$(fold_case "$resolved_path")
  case "$resolved_cmp" in
    "$repo_main_cmp" | "$repo_main_cmp"/*) ;;
    *)
      if target_checkout_of "$resolved_path" > /dev/null; then
        own=$project_dir
        if [ "$(fold_case "$own")" = "$repo_main_cmp" ] && [ -n "$cwd" ]; then
          own=$(toplevel_of "$cwd" || printf '%s' "$repo_main")
        fi
        own_cmp=$(fold_case "$own")
        if [ "$own_cmp" != "$repo_main_cmp" ]; then
          case "$resolved_cmp" in
            "$own_cmp"/.git | "$own_cmp"/.git/*)
              deny "worktree-guard: $resolved_path ties this worktree to the repository. It is not edited."
              ;;
            "$own_cmp"/*) ;;
            *)
              deny "worktree-guard: $resolved_path is outside this session's worktree, $own. Edit only files in that worktree."
              ;;
          esac
        else
          deny "worktree-guard: $resolved_path is in another session's worktree, and this session has none of its own."
        fi
      fi
      ;;
  esac
fi

payload=$(printf '%s' "$input" | jq -ce '{tool_name: "Edit", cwd: (if has("cwd") and .cwd != null then .cwd else "" end), tool_input: {file_path: .toolCall.args.Path}}' 2> /dev/null) \
  || deny "worktree-guard: could not build delegate input."

msg=$(printf '%s' "$payload" | CLAUDE_PROJECT_DIR="$project_dir" "$delegate" 2>&1)
rc=$?
[ "$rc" = 0 ] && { printf '{"decision":"allow"}\n'; exit 0; }
[ -n "$msg" ] || msg="worktree-guard: refused (exit $rc)."
deny "$msg"
