#!/usr/bin/env bash
# Unified worktree edit guard for Claude Code and Antigravity.
# Inside this repository a session may edit only its own worktree. An edit to the main checkout,
# to another agent's worktree, or to the .git entry of its own worktree is refused.
#
# Allows:
#   - every file outside the repository (and outside any linked worktree of it);
#   - everything before the first commit, when there is no worktree to work in yet;
#   - .bouncer-dev/ in the main checkout, which is not in git and holds scratch files and results.
#
# Usage: worktree-guard.sh [--claude | --antigravity]
#   --claude      : exit 0 allow, exit 2 deny (reason on stderr)
#   --antigravity : exit 0 with JSON {"decision":"allow"|"deny",...} on stdout
set -uo pipefail

mode=""
for arg in "$@"; do
  case "$arg" in
    --claude) mode="claude" ;;
    --antigravity) mode="antigravity" ;;
    *)
      if [ "$mode" = "antigravity" ]; then
        printf '{"decision":"deny","reason":"worktree-guard: unknown argument."}\n'
        exit 0
      fi
      echo "worktree-guard: unknown argument: $arg" >&2
      exit 2
      ;;
  esac
done

input=$(cat)

is_agy=0
if [ "$mode" = "antigravity" ]; then
  is_agy=1
elif [ -z "$mode" ]; then
  case "$input" in
    *'"toolCall"'* | *'"hookEventName"'*) is_agy=1 ;;
  esac
fi

emit_allow() {
  if [ "$is_agy" = 1 ]; then
    printf '{"decision":"allow"}\n'
  fi
  exit 0
}

deny() {
  if [ "$is_agy" = 1 ]; then
    if command -v jq > /dev/null 2>&1; then
      printf 'worktree-guard: %s' "$*" | jq -cRs '{decision: "deny", reason: .}' \
        || printf '{"decision":"deny","reason":"worktree-guard: refused."}\n'
    else
      printf '{"decision":"deny","reason":"worktree-guard: jq is not installed, so the guard cannot tell which file this is."}\n'
    fi
    exit 0
  fi
  echo "worktree-guard: $*" >&2
  exit 2
}

command -v jq > /dev/null 2>&1 || deny "jq is not installed, so the guard cannot tell which file this is."

script_dir=$(cd "$(dirname "$0")" 2> /dev/null && pwd) \
  || deny "could not locate the hook directory."
helper="$script_dir/worktree-path.sh"
[ -r "$helper" ] || deny "worktree-path helper is missing."
# shellcheck source=.claude/hooks/worktree-path.sh
. "$helper"

printf '%s' "$input" | jq -e 'type == "object"' > /dev/null 2>&1 \
  || deny "the hook input is not JSON."

common_of() {
  local c
  c=$(git -C "$1" rev-parse --path-format=absolute --git-common-dir 2> /dev/null) || return 1
  realpath -- "$c" 2> /dev/null
}

checkout_of() {
  local c top
  c=$(common_of "$1") || return 1
  [ "$(fold_case "$c")" = "$common_cmp" ] || return 1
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
  checkout_of "$probe"
}

if [ "$is_agy" = 1 ]; then
  raw_path=$(printf '%s' "$input" | jq -er '.toolCall.args.Path | if type == "string" and length > 0 then . else error("bad") end' 2> /dev/null) \
    || deny "the hook input names no file."
  printf '%s' "$input" | jq -e '.toolCall.args.Path | test("^[A-Za-z][A-Za-z0-9+.-]*:") | not' > /dev/null 2>&1 \
    || deny "URI paths are not allowed; use a plain file path."
  cwd=$(printf '%s' "$input" | jq -er 'if has("cwd") and .cwd != null then (.cwd | if type == "string" then . else error("bad") end) else "" end' 2> /dev/null) \
    || deny "cwd in the hook input is not a string."
  case "$cwd" in "" | /*) ;; *) deny "cwd in the hook input must be an absolute path." ;; esac
  printf '%s' "$input" | jq -e 'if has("workspacePaths") and .workspacePaths != null then (.workspacePaths | type == "array" and all(type == "string")) else true end' > /dev/null 2>&1 \
    || deny "workspacePaths in the hook input is not a list of strings."
  is_abs=$(printf '%s' "$input" | jq -r '.toolCall.args.Path | startswith("/")')
  [ "$is_abs" = true ] || [ -n "$cwd" ] \
    || deny "a relative path needs cwd in the hook input."

  repo_root=$(cd "$script_dir/../.." 2> /dev/null && pwd) \
    || deny "could not locate the repository root."
  common=$(common_of "$repo_root") \
    || deny "could not locate the repository git common directory."
  root=$(dirname "$common")
  # Leave .agents/ or the hook's checkout so $PWD can never adopt a worktree.
  cd / || deny "could not leave hook directory."

  init_case_folding "$root" "$common"
  root_cmp=$(fold_case "$root")
  common_cmp=$(fold_case "$common")

  has_ws=0
  bouncer_ws=""
  bouncer_ws_cmp=""
  bouncer_main_seen=0
  while IFS= read -r -d '' ws; do
    has_ws=1
    case "$ws" in /*) ;; *) deny "workspacePaths entries must be absolute paths." ;; esac
    [ -d "$ws" ] || deny "workspacePaths entry does not exist: $ws."
    if top=$(checkout_of "$ws"); then
      top_cmp=$(fold_case "$top")
      if [ "$top_cmp" = "$root_cmp" ]; then
        bouncer_main_seen=1
      elif [ -z "$bouncer_ws" ]; then
        bouncer_ws=$top
        bouncer_ws_cmp=$top_cmp
      elif [ "$bouncer_ws_cmp" != "$top_cmp" ]; then
        deny "workspacePaths mixes two checkouts of this repository ($bouncer_ws and $top)."
      fi
    fi
  done < <(printf '%s' "$input" | jq -j '(.workspacePaths // [])[] | . + "\u0000"')

  [ "$has_ws" = 1 ] || [ -n "$cwd" ] \
    || deny "the hook input names no workspace or cwd."

  # Antigravity Workspace:"share" subagents receive both their linked worktree and the parent's
  # main checkout in workspacePaths. Allow that combination only when cwd is inside the single
  # linked worktree; still refuse mixed linked worktrees or main-checkout cwd.
  if [ -n "$bouncer_ws" ] && [ "$bouncer_main_seen" = 1 ]; then
    cwd_top=""
    [ -n "$cwd" ] && cwd_top=$(checkout_of "$cwd" || true)
    if [ "$(fold_case "$cwd_top")" != "$bouncer_ws_cmp" ]; then
      deny "workspacePaths mixes two checkouts of this repository ($root and $bouncer_ws) while cwd is outside $bouncer_ws."
    fi
  fi

  home=${bouncer_ws:-$root}
  path=$raw_path
  [ "$is_abs" = true ] || path="$cwd/$raw_path"
  if ! path=$(resolve_path "$path") || [ -z "$path" ]; then
    deny "the path of the file could not be resolved."
  fi
else
  path=$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty') \
    || deny "the hook input is not JSON."
  cwd=$(printf '%s' "$input" | jq -r '.cwd // empty') || cwd=""
  [ -n "$path" ] || deny "the hook input names no file."
  case "$path" in
    /*) ;;
    *) path="${cwd:-$PWD}/$path" ;;
  esac
  if ! path=$(resolve_path "$path") || [ -z "$path" ]; then
    deny "the path of the file could not be resolved."
  fi

  if [ -n "${CLAUDE_PROJECT_DIR:-}" ] && [ ! -d "$CLAUDE_PROJECT_DIR" ]; then
    deny "the session's folder ($CLAUDE_PROJECT_DIR) does not exist."
  fi

  home=${CLAUDE_PROJECT_DIR:-${cwd:-$PWD}}
  common=$(common_of "$home") || common=$(common_of "${cwd:-$PWD}") \
    || deny "neither the session's folder nor its current folder is a git checkout."
  root=$(dirname "$common")

  init_case_folding "$root" "$common"
  root_cmp=$(fold_case "$root")
  common_cmp=$(fold_case "$common")
fi

path_cmp=$(fold_case "$path")
in_root=0
case "$path_cmp" in
  "$root_cmp" | "$root_cmp"/*) in_root=1 ;;
esac

commits=$(git -C "$root" rev-list --all --max-count=1 2> /dev/null) \
  || deny "could not inspect commits in $root."
[ -n "$commits" ] || emit_allow

ext_wt=0
if [ "$in_root" = 0 ]; then
  if target_checkout_of "$path" > /dev/null; then
    ext_wt=1
  else
    emit_allow
  fi
fi

case "$path_cmp" in
  "$root_cmp"/.bouncer-dev/*) emit_allow ;;
esac

own=$(checkout_of "$home" || true)
own_cmp=$(fold_case "$own")
if [ "$own_cmp" = "$root_cmp" ] && [ -n "$cwd" ]; then
  own=$(checkout_of "$cwd" || true)
  own_cmp=$(fold_case "$own")
fi

if [ -n "$own" ] && [ "$own_cmp" != "$root_cmp" ]; then
  case "$path_cmp" in
    "$own_cmp"/.git | "$own_cmp"/.git/*) deny "$path ties this worktree to the repository. It is not edited." ;;
    "$own_cmp"/*) emit_allow ;;
  esac
  deny "$path is outside this session's worktree, $own. Edit only files in that worktree."
fi

if [ "$ext_wt" = 1 ]; then
  deny "$path is in another session's worktree, and this session has none of its own."
fi
case "$path_cmp" in
  "$root_cmp"/.claude/worktrees/*) deny "$path is in another session's worktree, and this session has none of its own." ;;
esac
deny "$path is in the main checkout, and this session has no worktree. Work in one under .claude/worktrees/."
