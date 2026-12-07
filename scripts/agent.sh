#!/usr/bin/env bash
# Starts, lists and removes agents. Each agent gets a git worktree and a branch of its own,
# so that agents working at the same time never share files, an index or a build directory.
#
#   scripts/agent.sh new NAME [PROMPT...]   make .claude/worktrees/NAME on branch NAME, then
#                                           start Claude and a watcher there, in tmux
#   scripts/agent.sh list                   every checkout: branch, changes, checks, watcher.
#                                           CHECKS is what that checkout's own .bouncer-dev/
#                                           holds for its files. It is a record, not a verdict.
#   scripts/agent.sh rm NAME                remove a worktree that is clean and pushed
#
# new runs only inside the sbx sandbox. The worktree is always inside the repository, because
# that is the only directory the sandbox shares with the host: a worktree anywhere else would
# be lost with the sandbox. Worktrees are made one at a time, under a lock, because git can
# fail when two are made at once.
#
# Settings, from the environment:
#   BOUNCER_AGENT_JOBS      cores for each of the agent's cargo and its watcher: a whole
#                           number, 1 or more. Default: a quarter of the machine, at least 1.
#   BOUNCER_AGENT_CMD       the command to start in the worktree. Default: claude
#                           (for agy, -i is inserted before a prompt unless a prompt flag is last)
#   BOUNCER_AGENT_NO_START  1 makes the worktree and starts nothing.
#
# Exit code: 0 done, 1 refused or failed, 64 wrong usage.
set -euo pipefail

die() {
  echo "agent: $*" >&2
  exit 1
}
usage() {
  echo "usage: scripts/agent.sh new NAME [PROMPT...] | list | rm NAME" >&2
  exit 64
}

common=$(git rev-parse --path-format=absolute --git-common-dir 2> /dev/null) \
  || die "this is not a git repository."
root=$(dirname "$common")
wt_dir="$root/.claude/worktrees"
cd "$root"

check_name() {
  [[ "${1:-}" =~ ^[a-z0-9][a-z0-9-]{0,39}$ ]] \
    || die "a name is 1 to 40 characters: lower-case letters, digits and hyphens."
  [ "$1" != main ] || die "main is not a name for an agent."
}

watcher_alive() {
  local lock="$1/.bouncer-dev/watch/lock" rc=0
  [ -f "$lock" ] || return 1
  command -v flock > /dev/null 2>&1 || return 1
  flock -n -E 42 "$lock" true 2> /dev/null || rc=$?
  [ "$rc" -eq 42 ]
}

verify_worktree() {
  local p=$1 real_p real_common wt_top wt_common wt_git
  [ ! -L "$wt_dir" ] || die "$wt_dir is a symlink."
  [ ! -L "$p" ] || die "$p is a symlink, not a worktree of this repository."
  [ -d "$p" ] || die "$p exists and is not a worktree of this repository."
  real_p=$(realpath -- "$p" 2> /dev/null) \
    || die "$p exists and is not a worktree of this repository."
  real_common=$(realpath -- "$common" 2> /dev/null) \
    || die "could not resolve $common."
  wt_top=$(git -C "$p" rev-parse --show-toplevel 2> /dev/null) \
    || die "$p exists and is not a worktree of this repository."
  wt_top=$(realpath -- "$wt_top" 2> /dev/null) \
    || die "$p exists and is not a worktree of this repository."
  wt_common=$(git -C "$p" rev-parse --path-format=absolute --git-common-dir 2> /dev/null) \
    || die "$p exists and is not a worktree of this repository."
  wt_common=$(realpath -- "$wt_common" 2> /dev/null) \
    || die "$p exists and is not a worktree of this repository."
  wt_git=$(git -C "$p" rev-parse --path-format=absolute --git-dir 2> /dev/null) \
    || die "$p exists and is not a worktree of this repository."
  wt_git=$(realpath -- "$wt_git" 2> /dev/null) \
    || die "$p exists and is not a worktree of this repository."
  [ "$wt_top" = "$real_p" ] \
    && [ "$wt_common" = "$real_common" ] \
    && [ "$wt_git" != "$real_common" ] \
    || die "$p exists and is not a worktree of this repository."
}

cmd_new() {
  local name=${1:-}
  check_name "$name"
  shift
  local prompt="$*"
  [ "${IS_SANDBOX:-}" = 1 ] \
    || die "this is not the sbx sandbox (IS_SANDBOX is not 1). Agents are started inside it."
  git rev-parse -q --verify HEAD > /dev/null \
    || die "there is no commit yet. A worktree needs one to start from."

  local jobs=${BOUNCER_AGENT_JOBS:-}
  local -a cmd=()
  if [ -n "$jobs" ]; then
    [[ "$jobs" =~ ^[1-9][0-9]*$ ]] \
      || die "BOUNCER_AGENT_JOBS is '$jobs'. It must be a whole number, 1 or more."
  fi
  if [ "${BOUNCER_AGENT_NO_START:-0}" != 1 ]; then
    if [ -z "$jobs" ]; then
      local cpus
      cpus=$(nproc) || die "could not determine core count."
      [[ "$cpus" =~ ^[1-9][0-9]*$ ]] || die "nproc returned '$cpus'."
      jobs=$((cpus / 4))
      [ "$jobs" -ge 1 ] || jobs=1
    fi
    [[ "$jobs" =~ ^[1-9][0-9]*$ ]] \
      || die "BOUNCER_AGENT_JOBS is '$jobs'. It must be a whole number, 1 or more."
    read -r -a cmd <<< "${BOUNCER_AGENT_CMD:-claude}"
    [ ${#cmd[@]} -gt 0 ] || die "BOUNCER_AGENT_CMD is empty."
  fi

  local path="$wt_dir/$name"
  [ ! -L "$wt_dir" ] || die "$wt_dir is a symlink."
  [ ! -L "$path" ] || die "$path is a symlink, not a worktree of this repository."
  git check-ignore -q .claude/worktrees/x \
    || die ".claude/worktrees/ is not in .gitignore. Worktrees there would change the tree hash."

  exec 8> "$common/bouncer-agent.lock"
  flock -w 120 8 || die "another worktree is being made, and it did not finish in 120 s."
  [ ! -L "$wt_dir" ] || die "$wt_dir is a symlink."
  [ ! -L "$path" ] || die "$path is a symlink, not a worktree of this repository."
  if [ ! -e "$path" ]; then
    if git rev-parse -q --verify "refs/heads/$name" > /dev/null; then
      git worktree add --quiet "$path" "$name"
      echo "agent: made $path on the branch $name, which was already there"
    else
      local base=main
      if git remote get-url origin > /dev/null 2>&1; then
        git fetch --quiet origin main || die "could not fetch main from origin."
        base=origin/main
      fi
      git worktree add --quiet --no-track -b "$name" "$path" "$base"
      echo "agent: made $path on the new branch $name, from $base"
    fi
  fi
  flock -u 8
  exec 8>&-
  verify_worktree "$path"

  if [ "${BOUNCER_AGENT_NO_START:-0}" = 1 ]; then
    return 0
  fi
  local session="bouncer-$name"
  if tmux has-session -t "=$session" 2> /dev/null; then
    echo "agent: $name is already running."
    [ -z "$prompt" ] || echo "agent: the prompt was not given to it. Attach and type it there." >&2
  else
    if [ -n "$prompt" ]; then
      if [ "$(basename -- "${cmd[0]}")" = agy ]; then
        case "${cmd[${#cmd[@]}-1]}" in
          -i | --prompt-interactive | -p | --print | --prompt) cmd+=("$prompt") ;;
          *) cmd+=(-i "$prompt") ;;
        esac
      else
        cmd+=("$prompt")
      fi
    fi
    local -a env=(-e "CARGO_BUILD_JOBS=$jobs" -e "NEXTEST_TEST_THREADS=$jobs")
    tmux new-session -d -s "$session" -n claude -c "$path" "${env[@]}" "${cmd[@]}"
    tmux new-window -d -t "=$session" -n watch -c "$path" "${env[@]}" "$root/scripts/watch.sh"
    echo "agent: started $name with $jobs cores for each of cargo and the watcher."
  fi
  echo "agent: to look at it: tmux attach -t $session"
}

cmd_list() {
  local bad=0 wt label branch dirty tree result watcher session unpushed commits
  printf '%-22s %-22s %7s  %-11s %-7s %-5s %s\n' \
    CHECKOUT BRANCH CHANGES CHECKS WATCHER TMUX "NOT PUSHED"
  while read -r wt; do
    [ -d "$wt" ] || continue
    if [ "$wt" = "$root" ]; then label="(main checkout)"; else label=${wt#"$wt_dir"/}; fi
    branch=$(git -C "$wt" symbolic-ref -q --short HEAD || echo "(detached)")
    dirty=$(git -C "$wt" status --porcelain | wc -l | tr -d ' ')
    tree=$(cd "$wt" && "$root/scripts/tree-hash.sh" 2> /dev/null || true)
    result=$(cat "$wt/.bouncer-dev/ci/$tree/result" 2> /dev/null || echo "NOT CHECKED")
    if watcher_alive "$wt"; then watcher=yes; else watcher=no; fi
    session=no
    if [ "$wt" != "$root" ] && tmux has-session -t "=bouncer-$label" 2> /dev/null; then
      session=yes
    fi
    unpushed=$(git -C "$wt" rev-list --count HEAD --not --remotes 2> /dev/null || echo "?")
    printf '%-22s %-22s %7s  %-11s %-7s %-5s %s\n' \
      "$label" "$branch" "$dirty" "$result" "$watcher" "$session" "$unpushed commits"
    if [ "$wt" = "$root" ]; then
      if ! commits=$(git -C "$root" rev-list --all --max-count=1 2> /dev/null); then
        bad=1
      elif [ -n "$commits" ]; then
        if ! git -C "$wt" rev-parse -q --verify HEAD > /dev/null 2>&1 \
          || [ "$dirty" != 0 ] || [ "$branch" != main ]; then
          bad=1
        fi
      fi
    fi
  done < <(git worktree list --porcelain | sed -n 's/^worktree //p')
  if [ "$bad" = 1 ]; then
    echo
    echo "agent: the main checkout has changes, or is not on main. Nobody works there." >&2
    return 1
  fi
}

cmd_rm() {
  local name=${1:-}
  check_name "$name"
  local path="$wt_dir/$name"
  [ ! -L "$wt_dir" ] || die "$wt_dir is a symlink."
  [ ! -L "$path" ] || die "$path is a symlink, not a worktree of this repository."
  [ -d "$path" ] || die "there is no worktree $path."
  verify_worktree "$path"
  [ -z "$(git -C "$path" status --porcelain)" ] \
    || die "$name has changes that are not committed. Nothing was removed."
  local unpushed
  unpushed=$(git -C "$path" rev-list --count HEAD --not --remotes)
  [ "$unpushed" = 0 ] \
    || die "$name has $unpushed commits that are on no remote. Push them first. Nothing was removed."
  tmux kill-session -t "=bouncer-$name" 2> /dev/null || true
  git worktree remove "$path"
  echo "agent: removed the worktree $name."
  # The branch goes only when main already holds every commit of it. A branch with an open
  # pull request stays, and so does one that was merged by squashing.
  local base=main
  ! git rev-parse -q --verify refs/remotes/origin/main > /dev/null || base=origin/main
  if git rev-parse -q --verify "refs/heads/$name" > /dev/null; then
    if git merge-base --is-ancestor "refs/heads/$name" "$base"; then
      git branch -q -D "$name"
      echo "agent: deleted the branch $name: $base holds all of it."
    else
      echo "agent: kept the branch $name: $base does not hold all of it."
    fi
  fi
}

case "${1:-}" in
  new) shift; cmd_new "$@" ;;
  list) cmd_list ;;
  rm) shift; cmd_rm "$@" ;;
  *) usage ;;
esac
