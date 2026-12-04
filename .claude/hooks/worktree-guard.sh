#!/usr/bin/env bash
# Runs before Claude edits a file with Edit, Write or NotebookEdit. Inside this repository a
# session may edit only its own worktree. An edit to the main checkout, to another agent's
# worktree, or to the .git entry of its own worktree is refused.
#
# It allows:
#   - every file outside the repository;
#   - everything before the first commit, when there is no worktree to work in yet;
#   - .bouncer-dev/ in the main checkout, which is not in git and holds scratch files and
#     check results.
#
# A session's own worktree is the one it was started in. A session that was started in the
# main checkout has none, until its current folder is inside a worktree: then that one is
# its own.
#
# When the guard cannot tell where a file is, it refuses.
#
# It cannot see what a shell command writes. scripts/guard.sh covers that: a change made in
# the main checkout cannot be committed there. It compares paths letter for letter, so on a
# file system that ignores case a path spelled in another case is not recognised.
#
# Exit code: 0 allowed, 2 refused (Claude is shown the reason).
set -uo pipefail
input=$(cat)

deny() {
  echo "worktree-guard: $*" >&2
  exit 2
}

command -v jq > /dev/null || deny "jq is not installed, so the guard cannot tell which file this is."
path=$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty') \
  || deny "the hook input is not JSON."
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty') || cwd=""
[ -n "$path" ] || deny "the hook input names no file."
case "$path" in
  /*) ;;
  *) path="${cwd:-$PWD}/$path" ;;
esac
path=$(realpath -m -- "$path") && [ -n "$path" ] \
  || deny "the path of the file could not be resolved (realpath -m failed)."

common_of() {
  local c
  c=$(git -C "$1" rev-parse --path-format=absolute --git-common-dir 2> /dev/null) || return 1
  realpath -- "$c"
}
home=${CLAUDE_PROJECT_DIR:-${cwd:-$PWD}}
common=$(common_of "$home") || common=$(common_of "${cwd:-$PWD}") \
  || deny "neither the session's folder nor its current folder is a git checkout."
root=$(dirname "$common")
case "$path" in
  "$root"/*) ;;
  *) exit 0 ;;
esac
git -C "$root" rev-parse -q --verify HEAD > /dev/null || exit 0
case "$path" in
  "$root"/.bouncer-dev/*) exit 0 ;;
esac

# Prints the top folder of the checkout that holds $1, when it is a checkout of this repository.
checkout_of() {
  local top
  [ "$(common_of "$1")" = "$common" ] || return 0
  top=$(git -C "$1" rev-parse --show-toplevel 2> /dev/null) || return 0
  realpath -- "$top"
}
own=$(checkout_of "$home")
if [ -z "$own" ] || [ "$own" = "$root" ]; then
  own=$(checkout_of "${cwd:-$PWD}")
fi
if [ -n "$own" ] && [ "$own" != "$root" ]; then
  case "$path" in
    "$own"/.git | "$own"/.git/*) deny "$path ties this worktree to the repository. It is not edited." ;;
    "$own"/*) exit 0 ;;
  esac
  deny "$path is outside this session's worktree, $own. Edit only files in that worktree."
fi
case "$path" in
  "$root"/.claude/worktrees/*) deny "$path is in another session's worktree, and this session has none of its own." ;;
esac
deny "$path is in the main checkout, and this session has no worktree. Work in one under .claude/worktrees/."
