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

init_guard_repo
make_nojq
other_repo="$tmp/other-repo"
mkdir -p "$other_repo"
git -C "$other_repo" init -q -b main .

echo "stop-gate.sh"
# A watcher is "running" in worktree one, and its checks have failed on the files there.
tree=$(cd "$one" && scripts/tree-hash.sh)
mkdir -p "$one/.bouncer-dev/ci/$tree" "$one/.bouncer-dev/watch"
echo FAIL > "$one/.bouncer-dev/ci/$tree/result"
printf 'typos\t2\t0\ttypos\n' > "$one/.bouncer-dev/ci/$tree/steps.tsv"
echo "a spelling mistake" > "$one/.bouncer-dev/ci/$tree/typos.log"
: > "$one/.bouncer-dev/watch/lock"
(exec 9> "$one/.bouncer-dev/watch/lock" && flock 9 && exec sleep 60) &
holder=$!
sleep 0.3
check 2 "a session in a failing worktree is sent back" stop "$one" "$one"
says "a spelling mistake"
check 2 "it is sent back when its current folder is the main checkout" stop "$one" "$repo"
check 2 "it is sent back when its current folder is another worktree" stop "$one" "$two"
check 2 "a session started in the main checkout, now in the failing worktree, is sent back" stop "$repo" "$one"
check 0 "a session started in the main checkout and still there is not" stop "$repo" "$repo"
check 0 "a session in a worktree with no watcher is not" stop "$two" "$two"
check 0 "nobody is sent back twice in a row" stop "$one" "$one" true
kill "$holder" 2> /dev/null
wait "$holder" 2> /dev/null
check 0 "when the watcher has stopped, nobody is sent back" stop "$one" "$one"

echo "Antigravity stop-gate.sh"
agy_stop="./hooks/stop-gate.sh"
(exec 9> "$one/.bouncer-dev/watch/lock" && flock 9 && exec sleep 60) &
holder=$!
sleep 0.3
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
