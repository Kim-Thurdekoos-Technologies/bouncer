#!/usr/bin/env bash
# Runs when Claude is about to end its turn. If the watcher is running and the checks fail on
# the files as they are now, Claude is sent back to work with the failure in front of it.
#
# It does nothing when no watcher is running, and it never sends Claude back twice in a row.
set -uo pipefail
input=$(cat)

common_of() {
  local c
  c=$(git -C "$1" rev-parse --path-format=absolute --git-common-dir 2> /dev/null) || return 1
  realpath -- "$c" 2> /dev/null
}

# Judge the checkout the session was started in. Only a session that was started in the main
# checkout and is now inside a worktree is judged on that worktree. A session that was started
# in a worktree is always judged on it, wherever it is now.
dir=${CLAUDE_PROJECT_DIR:-.}
common=$(common_of "$dir") && [ -n "$common" ] || exit 0
git_dir=$(git -C "$dir" rev-parse --path-format=absolute --git-dir 2> /dev/null) || exit 0
git_dir=$(realpath -- "$git_dir" 2> /dev/null) && [ -n "$git_dir" ] || exit 0
root=$(dirname "$common")
if [ "$git_dir" = "$common" ] && command -v jq > /dev/null 2>&1; then
  cwd=$(printf '%s' "$input" | jq -r '.cwd | strings' 2> /dev/null)
  if [ -n "$cwd" ] && [ "$(common_of "$cwd" || true)" = "$common" ]; then
    dir=$(git -C "$cwd" rev-parse --show-toplevel 2> /dev/null) || dir=${CLAUDE_PROJECT_DIR:-.}
  fi
fi
dir=$(git -C "$dir" rev-parse --show-toplevel 2> /dev/null) || exit 0
cd "$dir" || exit 0

if command -v jq > /dev/null 2>&1; then
  if printf '%s' "$input" | jq -e '.stop_hook_active == true' > /dev/null 2>&1; then
    exit 0
  fi
elif printf '%s' "$input" | grep -q '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
  exit 0
fi

[ -f .bouncer-dev/watch/lock ] || exit 0
command -v flock > /dev/null 2>&1 || exit 0
rc=0
flock -n -E 42 .bouncer-dev/watch/lock true 2> /dev/null || rc=$?
[ "$rc" -eq 42 ] || exit 0 # only lock contention means a watcher is running

[ -x "$root/scripts/status.sh" ] || exit 0
report=$("$root/scripts/status.sh" --wait 90)
code=$?
if [ "$code" = 1 ]; then
  {
    echo "The checks fail on the files as they are now. Fix this, or say plainly why it is"
    echo "left failing, before you stop."
    echo
    printf '%s\n' "$report" | head -n 80
  } >&2
  exit 2
fi
exit 0
