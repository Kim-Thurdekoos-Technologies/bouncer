#!/usr/bin/env bash
# Runs when Claude is about to end its turn. If the watcher is running and the checks fail on
# the files as they are now, Claude is sent back to work with the failure in front of it.
#
# It does nothing when no watcher is running, and it never sends Claude back twice in a row.
set -uo pipefail
input=$(cat)
# Judge the checkout the session was started in. Only a session that was started in the main
# checkout and is now inside a worktree is judged on that worktree. A session that was started
# in a worktree is always judged on it, wherever it is now.
dir=${CLAUDE_PROJECT_DIR:-.}
common=$(git -C "$dir" rev-parse --path-format=absolute --git-common-dir 2> /dev/null)
if [ -n "$common" ] && [ "$(git -C "$dir" rev-parse --path-format=absolute --git-dir)" = "$common" ]; then
  cwd=$(printf '%s' "$input" | jq -r '.cwd // empty' 2> /dev/null)
  if [ -n "$cwd" ] \
    && [ "$(git -C "$cwd" rev-parse --path-format=absolute --git-common-dir 2> /dev/null)" = "$common" ]; then
    dir=$(git -C "$cwd" rev-parse --show-toplevel 2> /dev/null) || dir=${CLAUDE_PROJECT_DIR:-.}
  fi
fi
cd "$dir" || exit 0

if printf '%s' "$input" | grep -q '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
  exit 0
fi
[ -f .bouncer-dev/watch/lock ] || exit 0
if flock -n .bouncer-dev/watch/lock true; then
  exit 0 # the lock is free, so no watcher is running
fi

report=$(scripts/status.sh --wait 90)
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
