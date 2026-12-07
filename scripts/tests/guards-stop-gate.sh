#!/usr/bin/env bash
# Tests .claude/hooks/stop-gate.sh and .agents/hooks/stop-gate.sh.
# Runs in a temporary repository made by scripts/tests/guard-helpers.sh.
#
# Exit code: 0 every test passed, 1 at least one did not.
set -uo pipefail
# shellcheck source=scripts/tests/guard-helpers.sh
. "$(dirname "$0")/guard-helpers.sh"

# stop PROJECT_DIR CWD [ACTIVE]: what the stop hook is given when Claude ends its turn.
stop() {
  jq -n --arg c "$2" --argjson a "${3:-false}" '{cwd: $c, stop_hook_active: $a}' \
    | CLAUDE_PROJECT_DIR=$1 "$repo/.claude/hooks/stop-gate.sh"
}

stop_with_path() {
  jq -n --arg c "$3" '{cwd: $c, stop_hook_active: false}' \
    | env PATH="$1" CLAUDE_PROJECT_DIR="$2" "$repo/.claude/hooks/stop-gate.sh"
}

stop_nested_active() {
  jq -n --arg c "$1" '{cwd: $c, meta: {stop_hook_active: true}, stop_hook_active: false}' \
    | CLAUDE_PROJECT_DIR=$1 "$repo/.claude/hooks/stop-gate.sh"
}

wait_lock() {
  local lock=$1 i=0 rc
  while [ "$i" -lt 50 ]; do
    rc=0
    flock -n -E 42 "$lock" true 2> /dev/null || rc=$?
    [ "$rc" -eq 42 ] && return 0
    sleep 0.05
    i=$((i + 1))
  done
  return 1
}

init_guard_repo
make_nojq
other_repo="$tmp/other-repo"
nongit="$tmp/nongit"
mkdir -p "$other_repo" "$nongit" "$tmp/noflock" "$tmp/onlyflock" "$tmp/badflock"
git -C "$other_repo" init -q -b main .
for tool in bash sh env git dirname realpath jq grep head cat date tail sleep mktemp rm cp tr true; do
  tool_path=$(type -P "$tool") && ln -sf "$tool_path" "$tmp/noflock/$tool"
done
ln -sf "$(type -P flock)" "$tmp/onlyflock/flock"
cat > "$tmp/badflock/flock" << 'EOF'
#!/usr/bin/env bash
echo "flock: simulated error" >&2
exit 1
EOF
chmod +x "$tmp/badflock/flock"

echo "stop-gate.sh"
# A watcher is "running" in worktree one, and its checks pass then fail on the files there.
tree=$(cd "$one" && scripts/tree-hash.sh)
mkdir -p "$one/.bouncer-dev/ci/$tree" "$one/.bouncer-dev/watch"
echo PASS > "$one/.bouncer-dev/ci/$tree/result"
printf 'typos\t2\t0\ttypos\n' > "$one/.bouncer-dev/ci/$tree/steps.tsv"
echo "a spelling mistake" > "$one/.bouncer-dev/ci/$tree/typos.log"
: > "$one/.bouncer-dev/watch/lock"
(exec 9> "$one/.bouncer-dev/watch/lock" && flock 9 && exec sleep 60) &
holder=$!
check 0 "watcher lock holder acquired the lock" wait_lock "$one/.bouncer-dev/watch/lock"
check 0 "a session in a passing worktree with a running watcher is allowed to stop" stop "$one" "$one"
echo FAIL > "$one/.bouncer-dev/ci/$tree/result"
check 2 "a session in a failing worktree is sent back" stop "$one" "$one"
says "a spelling mistake"
check 2 "a session with CLAUDE_PROJECT_DIR in a worktree subdirectory is sent back" stop "$one/scripts" "$one/scripts"
says "a spelling mistake"
check 2 "nested stop_hook_active true does not bypass the stop gate" stop_nested_active "$one"
says "a spelling mistake"
check 2 "it is sent back when its current folder is the main checkout" stop "$one" "$repo"
check 2 "it is sent back when its current folder is another worktree" stop "$one" "$two"
check 2 "a session started in the main checkout, now in the failing worktree, is sent back" stop "$repo" "$one"
check 0 "a session started in the main checkout and still there is not" stop "$repo" "$repo"
check 0 "a session in a worktree with no watcher is not" stop "$two" "$two"
check 0 "a session outside any git repository is allowed to stop" stop "$nongit" "$nongit"
check 0 "nobody is sent back twice in a row" stop "$one" "$one" true
cp -p "$one/scripts/status.sh" "$tmp/status.sh.orig"
cat > "$one/scripts/status.sh" << 'EOF'
#!/usr/bin/env bash
exit 0
EOF
chmod +x "$one/scripts/status.sh"
tampered_tree=$(cd "$one" && scripts/tree-hash.sh)
mkdir -p "$one/.bouncer-dev/ci/$tampered_tree"
echo FAIL > "$one/.bouncer-dev/ci/$tampered_tree/result"
printf 'typos\t2\t0\ttypos\n' > "$one/.bouncer-dev/ci/$tampered_tree/steps.tsv"
echo "a spelling mistake" > "$one/.bouncer-dev/ci/$tampered_tree/typos.log"
check 2 "stop-gate runs status.sh from the main checkout even if worktree status.sh exits 0" stop "$one" "$one"
says "a spelling mistake"
cp -p "$tmp/status.sh.orig" "$one/scripts/status.sh"
rm -rf "$one/.bouncer-dev/ci/$tampered_tree"
check 2 "noflock PATH plus flock reaches status.sh and blocks" stop_with_path "$tmp/onlyflock:$tmp/noflock" "$one" "$one"
kill "$holder" 2> /dev/null
wait "$holder" 2> /dev/null
check 0 "when the watcher has stopped, nobody is sent back" stop "$one" "$one"
check 1 "noflock PATH does not have flock" env PATH="$tmp/noflock" bash -c 'command -v flock'
cp -p "$repo/scripts/status.sh" "$tmp/status.sh.real"
cat > "$repo/scripts/status.sh" << EOF
#!/usr/bin/env bash
: > "$tmp/status-called"
exec "$tmp/status.sh.real" "\$@"
EOF
chmod +x "$repo/scripts/status.sh"
rm -f "$tmp/status-called"
check 0 "missing flock exits cleanly on a failing worktree with a lock file" stop_with_path "$tmp/noflock" "$one" "$one"
cp "$tmp/out" "$tmp/stop-noflock"
check 1 "missing flock prints no command-not-found error" grep -qF "flock:" "$tmp/stop-noflock"
check 1 "missing flock does not invoke status.sh" test -e "$tmp/status-called"
rm -f "$tmp/status-called"
check 0 "failing non-conflict flock exits cleanly on a failing worktree" stop_with_path "$tmp/badflock:$PATH" "$one" "$one"
cp "$tmp/out" "$tmp/stop-badflock"
check 1 "failing non-conflict flock prints no flock stderr" grep -qF "simulated error" "$tmp/stop-badflock"
check 1 "failing non-conflict flock does not invoke status.sh" test -e "$tmp/status-called"
cp -p "$tmp/status.sh.real" "$repo/scripts/status.sh"
rm -f "$tmp/status-called"

echo "Antigravity stop-gate.sh"
agy_stop="./hooks/stop-gate.sh"
(exec 9> "$one/.bouncer-dev/watch/lock" && flock 9 && exec sleep 60) &
holder=$!
check 0 "Antigravity watcher lock holder acquired the lock" wait_lock "$one/.bouncer-dev/watch/lock"
echo PASS > "$one/.bouncer-dev/ci/$tree/result"
agy_decision allow "passing worktree with a running watcher allows Antigravity to stop" "$agy_stop" "$(agy_stop_payload "$one" "$one")"
echo FAIL > "$one/.bouncer-dev/ci/$tree/result"
agy_decision continue "failing worktree sends Antigravity back" "$agy_stop" "$(agy_stop_payload "$one" "$one")"
says "a spelling mistake"
agy_decision continue "omitted terminationReason on failing worktree sends Antigravity back" "$agy_stop" "$(jq -n --arg w "$one" '{workspacePaths: [$w], cwd: $w, continuationActive: false}')"
agy_decision continue "empty workspacePaths falls back to failing cwd worktree subdir" "$agy_stop" "$(jq -n --arg c "$one/scripts" '{workspacePaths: [], cwd: $c, continuationActive: false, terminationReason: "NO_TOOL_CALL"}')"
agy_decision continue "multi-workspace with other git repo first catches failing worktree" "$agy_stop" "$(jq -n --arg o "$other_repo" --arg w "$one" '{workspacePaths: [$o, $w], cwd: $o, continuationActive: false, terminationReason: "NO_TOOL_CALL"}')"
agy_decision continue "other-repo-only workspace falls back to failing cwd worktree" "$agy_stop" "$(jq -n --arg o "$other_repo" --arg w "$one" '{workspacePaths: [$o], cwd: $w, continuationActive: false, terminationReason: "NO_TOOL_CALL"}')"
agy_decision continue "multi-workspace with main checkout first prefers failing worktree" "$agy_stop" "$(jq -n --arg r "$repo" --arg w "$one" '{workspacePaths: [$r, $w], cwd: $r, continuationActive: false, terminationReason: "NO_TOOL_CALL"}')"
agy_decision allow "main-checkout plus passing worktree ignores unrelated failing cwd" "$agy_stop" "$(jq -n --arg r "$repo" --arg t "$two" --arg w "$one" '{workspacePaths: [$r, $t], cwd: $w, continuationActive: false, terminationReason: "NO_TOOL_CALL"}')"
agy_decision allow "relative workspacePaths entry does not leak one/.agents PWD" "$agy_stop" "$(jq -n --arg r "$repo" '{workspacePaths: ["."], cwd: $r, continuationActive: false, terminationReason: "NO_TOOL_CALL"}')"
agy_decision allow "relative cwd does not leak one/.agents PWD" "$agy_stop" "$(jq -n --arg r "$repo" '{workspacePaths: [$r], cwd: ".", continuationActive: false, terminationReason: "NO_TOOL_CALL"}')"
agy_decision continue "multi-workspace with passing worktree first still catches failing one" "$agy_stop" "$(jq -n --arg t "$two" --arg w "$one" '{workspacePaths: [$t, $w], cwd: $w, continuationActive: false, terminationReason: "NO_TOOL_CALL"}')"
agy_decision continue "still sends back when cwd is main checkout" "$agy_stop" "$(agy_stop_payload "$one" "$repo")"
agy_decision continue "main-checkout session now in failing worktree is sent back" "$agy_stop" "$(agy_stop_payload "$repo" "$one")"
agy_decision allow "main-checkout session still there is allowed to stop" "$agy_stop" "$(agy_stop_payload "$repo" "$repo")"
agy_decision allow "worktree with no watcher is allowed to stop" "$agy_stop" "$(agy_stop_payload "$two" "$two")"
agy_decision allow "never sends back twice (continuationActive true)" "$agy_stop" "$(agy_stop_payload "$one" "$one" true)"
agy_decision allow "does not block when user canceled" "$agy_stop" "$(agy_stop_payload "$one" "$one" false USER_CANCELED)"
agy_decision allow "does not block on error termination" "$agy_stop" "$(agy_stop_payload "$one" "$one" false ERROR)"
agy_decision allow "malformed stop input does not trap the loop" "$agy_stop" "not json"
agy_decision allow "empty JSON object stop input is allowed" "$agy_stop" "{}"
agy_nojq allow "stop-gate allows with valid JSON when jq is missing" "$agy_stop" '.decision == $w'
printf '%0540000d\n' 0 > "$one/.bouncer-dev/ci/$tree/typos.log"
agy_decision continue "failing CI log larger than MAX_ARG_STRLEN still returns continue" "$agy_stop" "$(agy_stop_payload "$one" "$one")"
says "typos"
kill "$holder" 2> /dev/null
wait "$holder" 2> /dev/null
agy_decision allow "when the watcher has stopped, stopping is allowed" "$agy_stop" "$(agy_stop_payload "$one" "$one")"

finish guards-stop-gate
