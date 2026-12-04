#!/usr/bin/env bash
# Runs the checks in the background, again and again, for as long as it is left running.
#
# Every two seconds it takes the tree hash of the working directory. When the hash is new it
# stops any run that is under way and starts scripts/ci.sh on the new tree. The result is
# there by the time anyone asks for it (scripts/status.sh).
#
# It builds in its own directories, so it never holds the lock that a `cargo` command typed
# by a person or an agent is waiting for.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)"

state=.bouncer-dev/watch
mkdir -p "$state"
exec 9> "$state/lock"
if ! flock -n 9; then
  echo "watch: a watcher is already running here (pid $(cat "$state/pid" 2>/dev/null))." >&2
  exit 1
fi
echo $$ > "$state/pid"

export CARGO_TARGET_DIR=target/watch
export CARGO_BUILD_BUILD_DIR='{cargo-cache-home}/build/{workspace-path-hash}-watch'
export CARGO_TERM_COLOR=never

run_pid=""
seen=""

stop_run() {
  if [ -n "$run_pid" ]; then
    kill -TERM -- "-$run_pid" 2>/dev/null || kill -TERM "$run_pid" 2>/dev/null
    wait "$run_pid" 2>/dev/null
    run_pid=""
  fi
}
trap 'stop_run; rm -f "$state/pid" "$state/running"; exit 0' INT TERM

echo "watch: started, pid $$"
while :; do
  tree=$(scripts/tree-hash.sh 2>/dev/null) || { sleep 2; continue; }
  if [ "$tree" != "$seen" ]; then
    stop_run
    seen=$tree
    echo "$tree" > "$state/running"
    echo "watch: $(date +%H:%M:%S) checking $tree"
    if command -v setsid > /dev/null; then
      setsid scripts/ci.sh > "$state/last.log" 2>&1 9>&- &
    else
      scripts/ci.sh > "$state/last.log" 2>&1 9>&- &
    fi
    run_pid=$!
  fi
  if [ -n "$run_pid" ] && ! kill -0 "$run_pid" 2>/dev/null; then
    wait "$run_pid"
    run_pid=""
    rm -f "$state/running"
    echo "watch: $(date +%H:%M:%S) $(tail -n 1 "$state/last.log")"
  fi
  sleep 2
done
