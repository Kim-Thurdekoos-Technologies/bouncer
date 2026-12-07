#!/usr/bin/env bash
# Tests scripts/agent.sh in a repository made for the purpose (scripts/tests/lib.sh). A
# stand-in for tmux is put first on PATH. It writes down how it was called and keeps its
# sessions as files, so no real tmux session is read, started or killed.
#
# Exit code: 0 every test passed, 1 at least one did not.
set -uo pipefail
# shellcheck source=scripts/tests/lib.sh
. "$(dirname "$0")/lib.sh"

export TMUX_FAKE="$tmp/tmux"
mkdir -p "$tmp/bin" "$TMUX_FAKE/sessions"
cat > "$tmp/bin/tmux" << 'EOF'
#!/usr/bin/env bash
{ printf 'tmux'; printf ' [%s]' "$@"; echo; } >> "$TMUX_FAKE/log"
cmd=$1
name=""
while [ $# -gt 1 ]; do
  case "$1" in
    -s | -t) [ -n "$name" ] || { name=${2#=}; name=${name%%:*}; } ;;
  esac
  shift
done
case "$cmd" in
  has-session) [ -e "$TMUX_FAKE/sessions/$name" ] ;;
  new-session) : > "$TMUX_FAKE/sessions/$name" ;;
  kill-session) [ -e "$TMUX_FAKE/sessions/$name" ] && rm "$TMUX_FAKE/sessions/$name" ;;
esac
EOF
chmod +x "$tmp/bin/tmux"
export PATH="$tmp/bin:$PATH"
called() { grep -qF -- "$1" "$TMUX_FAKE/log"; }
agent() { scripts/agent.sh "$@"; }
head_of() { git -C "$1" rev-parse HEAD; }
wt="$repo/.claude/worktrees"

echo "new, when it must refuse"
check 1 "refused before the first commit" agent new one
check 0 "list passes before the first commit" agent list
git add -A
git commit -q -m "first"
check 1 "refused outside the sandbox" env -u IS_SANDBOX scripts/agent.sh new one
check 1 "refused for capitals and underscores" agent new One_Two
check 1 "refused for a leading hyphen" agent new -x
check 1 "refused for 41 characters" agent new "$(printf 'a%.0s' {1..41})"
check 1 "refused for no name" agent new
check 1 "refused for the name main" agent new main
check 64 "an unknown word is wrong usage" agent other
grep -v worktrees .gitignore > "$tmp/gitignore"
cp .gitignore "$tmp/gitignore.kept"
cp "$tmp/gitignore" .gitignore
check 1 "refused when .claude/worktrees/ is not ignored" agent new one
cp "$tmp/gitignore.kept" .gitignore
mkdir -p "$wt/plain"
check 1 "refused when the folder is there and is not a worktree" agent new plain
rmdir "$wt/plain"
for bad_jobs in abc 0 -1; do
  check 1 "refused when BOUNCER_AGENT_JOBS is $bad_jobs" env BOUNCER_AGENT_JOBS="$bad_jobs" scripts/agent.sh new one
  check 1 "refused BOUNCER_AGENT_JOBS=$bad_jobs creates no worktree" test -e "$wt/one"
  check 1 "refused BOUNCER_AGENT_JOBS=$bad_jobs creates no branch" git rev-parse -q --verify refs/heads/one
done
check 1 "refused when BOUNCER_AGENT_JOBS is invalid even with BOUNCER_AGENT_NO_START=1" \
  env BOUNCER_AGENT_NO_START=1 BOUNCER_AGENT_JOBS=abc scripts/agent.sh new one
check 1 "refused NO_START invalid jobs creates no worktree" test -e "$wt/one"
check 1 "refused NO_START invalid jobs creates no branch" git rev-parse -q --verify refs/heads/one
check 1 "nothing was started by any of these" test -e "$TMUX_FAKE/log"

echo "new, making worktrees"
before=$(scripts/tree-hash.sh)
BOUNCER_AGENT_NO_START=1 scripts/agent.sh new one > "$tmp/one.log" 2>&1 &
pid_one=$!
BOUNCER_AGENT_NO_START=1 scripts/agent.sh new two > "$tmp/two.log" 2>&1 &
pid_two=$!
wait "$pid_one"
rc_one=$?
wait "$pid_two"
rc_two=$?
if [ "$rc_one" = 0 ]; then
  echo "  ok    two asked for at the same moment: one exited 0"
else
  failed=1
  echo "  FAIL  two asked for at the same moment: one exited $rc_one, wanted 0"
  sed 's/^/        /' "$tmp/one.log"
fi
if [ "$rc_two" = 0 ]; then
  echo "  ok    two asked for at the same moment: two exited 0"
else
  failed=1
  echo "  FAIL  two asked for at the same moment: two exited $rc_two, wanted 0"
  sed 's/^/        /' "$tmp/two.log"
fi
check 0 "two asked for at the same moment: one is on its branch" test "$(git -C "$wt/one" symbolic-ref --short HEAD)" = one
check 0 "two asked for at the same moment: two is on its branch" test "$(git -C "$wt/two" symbolic-ref --short HEAD)" = two
check 0 "the tree hash of the main checkout did not change" test "$(scripts/tree-hash.sh)" = "$before"
check 0 "40 characters is a name" env BOUNCER_AGENT_NO_START=1 scripts/agent.sh new "$(printf 'z%.0s' {1..40})"
check 1 "BOUNCER_AGENT_NO_START started nothing" test -e "$TMUX_FAKE/log"

echo "new, starting the agent"
check 0 "an agent is started" env BOUNCER_AGENT_JOBS=3 BOUNCER_AGENT_CMD="fake-claude --flag" \
  scripts/agent.sh new one "Do issue 12, please"
says "started one with 3 cores"
check 0 "Claude is started in the worktree, with the prompt as one word" called \
  "tmux [new-session] [-d] [-s] [bouncer-one] [-n] [claude] [-c] [$wt/one] [-e] [CARGO_BUILD_JOBS=3] [-e] [NEXTEST_TEST_THREADS=3] [fake-claude] [--flag] [Do issue 12, please]"
check 0 "the watcher is started beside it, with the same limit" called \
  "tmux [new-window] [-d] [-t] [=bouncer-one] [-n] [watch] [-c] [$wt/one] [-e] [CARGO_BUILD_JOBS=3] [-e] [NEXTEST_TEST_THREADS=3] [$repo/scripts/watch.sh]"
check 0 "asking again starts nothing new" agent new one "another prompt"
says "already running"
says "the prompt was not given"
check 0 "there was one start only" test "$(grep -c 'new-session' "$TMUX_FAKE/log")" = 1
want=$(($(nproc) / 4))
[ "$want" -ge 1 ] || want=1
check 0 "the default is a quarter of the cores, and the command is claude" \
  env -u BOUNCER_AGENT_CMD scripts/agent.sh new two
says "started two with $want cores"
check 0 "claude is the command" called "[CARGO_BUILD_JOBS=$want] [-e] [NEXTEST_TEST_THREADS=$want] [claude]"
check 0 "Antigravity with a prompt passes -i before the prompt" \
  env BOUNCER_AGENT_JOBS=2 BOUNCER_AGENT_CMD="/usr/local/bin/agy --model auto" scripts/agent.sh new agy-try "Check the hooks"
check 0 "path-qualified agy with flags gets -i before the prompt" grep -qxF -- \
  "tmux [new-session] [-d] [-s] [bouncer-agy-try] [-n] [claude] [-c] [$wt/agy-try] [-e] [CARGO_BUILD_JOBS=2] [-e] [NEXTEST_TEST_THREADS=2] [/usr/local/bin/agy] [--model] [auto] [-i] [Check the hooks]" "$TMUX_FAKE/log"
check 0 "the watcher is started beside agy" called \
  "tmux [new-window] [-d] [-t] [=bouncer-agy-try] [-n] [watch] [-c] [$wt/agy-try] [-e] [CARGO_BUILD_JOBS=2] [-e] [NEXTEST_TEST_THREADS=2] [$repo/scripts/watch.sh]"
check 0 "Antigravity bare command with a prompt passes -i before the prompt" \
  env BOUNCER_AGENT_JOBS=2 BOUNCER_AGENT_CMD=agy scripts/agent.sh new agy-prompt "Do slice 01"
check 0 "bare agy gets -i before the prompt" grep -qxF -- \
  "tmux [new-session] [-d] [-s] [bouncer-agy-prompt] [-n] [claude] [-c] [$wt/agy-prompt] [-e] [CARGO_BUILD_JOBS=2] [-e] [NEXTEST_TEST_THREADS=2] [agy] [-i] [Do slice 01]" "$TMUX_FAKE/log"
check 0 "Antigravity without a prompt passes no -i flag" \
  env BOUNCER_AGENT_JOBS=2 BOUNCER_AGENT_CMD=agy scripts/agent.sh new agy-bare
check 0 "agy bare command has no trailing -i flag" grep -qxF -- \
  "tmux [new-session] [-d] [-s] [bouncer-agy-bare] [-n] [claude] [-c] [$wt/agy-bare] [-e] [CARGO_BUILD_JOBS=2] [-e] [NEXTEST_TEST_THREADS=2] [agy]" "$TMUX_FAKE/log"
for flag in -i --prompt-interactive -p --print --prompt; do
  n="agy-flag-${flag##*-}"
  check 0 "Antigravity with trailing $flag after flags does not add -i" \
    env BOUNCER_AGENT_JOBS=2 BOUNCER_AGENT_CMD="agy --model auto $flag" scripts/agent.sh new "$n" "One shot"
  check 0 "agy --model auto $flag keeps $flag without adding -i" grep -qxF -- \
    "tmux [new-session] [-d] [-s] [bouncer-$n] [-n] [claude] [-c] [$wt/$n] [-e] [CARGO_BUILD_JOBS=2] [-e] [NEXTEST_TEST_THREADS=2] [agy] [--model] [auto] [$flag] [One shot]" "$TMUX_FAKE/log"
  git worktree remove "$wt/$n"
  git branch -q -D "$n"
done
check 1 "refused when BOUNCER_AGENT_CMD is whitespace only" \
  env BOUNCER_AGENT_CMD="   " scripts/agent.sh new agy-blank
says "BOUNCER_AGENT_CMD is empty."
check 1 "whitespace-only BOUNCER_AGENT_CMD starts no tmux session" called "[bouncer-agy-blank]"
check 1 "whitespace-only BOUNCER_AGENT_CMD creates no worktree" test -e "$wt/agy-blank"
check 1 "whitespace-only BOUNCER_AGENT_CMD creates no branch" git rev-parse -q --verify refs/heads/agy-blank
for n in agy-try agy-prompt agy-bare; do
  git worktree remove "$wt/$n"
  git branch -q -D "$n"
done

echo "list"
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
check 0 "passes when the main checkout is clean and on main" agent list
says "(main checkout)"
cp "$tmp/out" "$tmp/list"
check 0 "it shows a running agent" grep -qE '^one +one +0 +NOT CHECKED +no +yes ' "$tmp/list"
mkdir -p "$wt/one/.bouncer-dev/watch" "$tmp/noflock" "$tmp/badflock"
: > "$wt/one/.bouncer-dev/watch/lock"
for tool in bash sh env git dirname sed wc tr cat mktemp rm cp true tmux; do
  tool_path=$(type -P "$tool") && ln -sf "$tool_path" "$tmp/noflock/$tool"
done
check 1 "noflock PATH does not have flock" env PATH="$tmp/noflock" bash -c 'command -v flock'
check 0 "list runs with a stale lock when flock is absent" env PATH="$tmp/noflock" scripts/agent.sh list
cp "$tmp/out" "$tmp/list-noflock"
check 0 "stale lock without flock reports WATCHER as no" grep -qE '^one +one +0 +NOT CHECKED +no +yes ' "$tmp/list-noflock"
check 1 "missing flock prints no command-not-found error" grep -qF "flock:" "$tmp/list-noflock"
cat > "$tmp/badflock/flock" << 'EOF'
#!/usr/bin/env bash
echo "flock: simulated error" >&2
exit 1
EOF
chmod +x "$tmp/badflock/flock"
check 0 "list runs with a failing non-conflict flock" env PATH="$tmp/badflock:$PATH" scripts/agent.sh list
cp "$tmp/out" "$tmp/list-badflock"
check 0 "failing non-conflict flock reports WATCHER as no" grep -qE '^one +one +0 +NOT CHECKED +no +yes ' "$tmp/list-badflock"
check 1 "failing non-conflict flock prints no flock stderr" grep -qF "simulated error" "$tmp/list-badflock"
(exec 9> "$wt/one/.bouncer-dev/watch/lock" && flock 9 && exec sleep 60) &
holder=$!
check 0 "watcher lock holder acquired the lock" wait_lock "$wt/one/.bouncer-dev/watch/lock"
check 0 "list runs with a live watcher lock" agent list
cp "$tmp/out" "$tmp/list-live"
check 0 "live lock holder reports WATCHER as yes" grep -qE '^one +one +0 +NOT CHECKED +yes +yes ' "$tmp/list-live"
kill "$holder" 2> /dev/null
wait "$holder" 2> /dev/null
check 0 "list runs after the watcher lock holder stops" agent list
cp "$tmp/out" "$tmp/list-stopped"
check 0 "stopped lock holder reports WATCHER as no" grep -qE '^one +one +0 +NOT CHECKED +no +yes ' "$tmp/list-stopped"
rm -rf "$wt/one/.bouncer-dev"
echo stray > stray.txt
check 1 "fails when the main checkout has changes" agent list
rm stray.txt
git checkout -q -b side
check 1 "fails when the main checkout is not on main" agent list
git checkout -q main
git branch -q -D side
git checkout -q --orphan orphan-branch
check 1 "fails when the main checkout is on an orphan branch in a non-empty repo" agent list
git checkout -q main

echo "rm"
git remote add origin "$remote"
git push -q origin main
check 1 "refused for a name with no worktree" agent rm nobody
echo work > "$wt/one/work.txt"
git -C "$wt/one" add -A
git -C "$wt/one" commit -q -m "work"
check 1 "refused when commits are on no remote" agent rm one
says "on no remote"
check 0 "the refused worktree is still there" test -f "$wt/one/work.txt"
git -C "$wt/one" push -q -u origin one
echo more > "$wt/one/more.txt"
check 1 "refused when there are changes, though all is pushed" agent rm one
says "not committed"
rm "$wt/one/more.txt"

echo "ancestry, symlinks and foreign repos"
git init -q "$wt/foreign"
echo keep > "$wt/foreign/sentinel.txt"
check 1 "new refuses a foreign git repo" env BOUNCER_AGENT_NO_START=1 scripts/agent.sh new foreign
says "not a worktree of this repository"
check 0 "foreign repo is untouched after new" test -f "$wt/foreign/sentinel.txt"
check 1 "new on foreign repo creates no branch" git rev-parse -q --verify refs/heads/foreign
check 1 "rm refuses a foreign git repo" agent rm foreign
says "not a worktree of this repository"
check 0 "foreign repo is untouched after rm" test -f "$wt/foreign/sentinel.txt"
mkdir -p "$wt/plain"
check 1 "rm refuses a plain directory" agent rm plain
says "not a worktree of this repository"
check 0 "plain directory is untouched after rm" test -d "$wt/plain"
rmdir "$wt/plain"
ln -s "$wt/one" "$wt/sym-wt"
check 1 "new refuses a symlink to a valid worktree" env BOUNCER_AGENT_NO_START=1 scripts/agent.sh new sym-wt
says "symlink"
check 0 "symlink to worktree is untouched after new" test -L "$wt/sym-wt"
check 0 "target worktree is untouched after new" test -f "$wt/one/work.txt"
check 1 "new on symlink to worktree creates no branch" git rev-parse -q --verify refs/heads/sym-wt
check 1 "rm refuses a symlink to a valid worktree" agent rm sym-wt
says "symlink"
check 0 "symlink to worktree is untouched after rm" test -L "$wt/sym-wt"
check 0 "target worktree is untouched after rm" test -f "$wt/one/work.txt"
git init -q "$tmp/ext-foreign"
echo ext > "$tmp/ext-foreign/sentinel.txt"
ln -s "$tmp/ext-foreign" "$wt/sym-foreign"
check 1 "new refuses a symlink to a foreign repo" env BOUNCER_AGENT_NO_START=1 scripts/agent.sh new sym-foreign
says "symlink"
check 0 "foreign symlink target is untouched after new" test -f "$tmp/ext-foreign/sentinel.txt"
check 1 "new on symlink to foreign repo creates no branch" git rev-parse -q --verify refs/heads/sym-foreign
check 1 "rm refuses a symlink to a foreign repo" agent rm sym-foreign
says "symlink"
check 0 "foreign symlink target is untouched after rm" test -f "$tmp/ext-foreign/sentinel.txt"
ln -s "$tmp/missing" "$wt/dangling"
check 1 "new refuses a dangling symlink" env BOUNCER_AGENT_NO_START=1 scripts/agent.sh new dangling
says "symlink"
check 0 "dangling symlink is untouched after new" test -L "$wt/dangling"
check 1 "dangling symlink target was not created" test -e "$tmp/missing"
check 1 "new on dangling symlink creates no branch" git rev-parse -q --verify refs/heads/dangling
check 1 "rm refuses a dangling symlink" agent rm dangling
says "symlink"
check 0 "dangling symlink is untouched after rm" test -L "$wt/dangling"
rm -rf "$wt/foreign" "$wt/sym-wt" "$wt/sym-foreign" "$wt/dangling"

old=$(head_of "$wt/one")
check 0 "allowed when it is clean and pushed" agent rm one
says "kept the branch one"
check 1 "the worktree is gone" test -e "$wt/one"
check 0 "its session was stopped" called "tmux [kill-session] [-t] [=bouncer-one]"
check 0 "the branch that main does not hold is kept, though it has an upstream" test "$(git rev-parse refs/heads/one)" = "$old"
check 0 "a worktree with nothing of its own is removed" agent rm two
says "deleted the branch two"
check 1 "and its branch is deleted" git rev-parse -q --verify refs/heads/two
check 0 "detached worktree is created" env BOUNCER_AGENT_NO_START=1 scripts/agent.sh new det
git -C "$wt/det" checkout -q --detach
git branch -q -D det
git tag det
check 0 "rm removes a detached worktree whose branch is gone even with a matching tag" agent rm det
check 1 "the detached worktree is gone" test -e "$wt/det"
git tag -d det > /dev/null

echo "new, where it starts from"
export BOUNCER_AGENT_NO_START=1
origin_before=$(git rev-parse refs/remotes/origin/main)
git clone -q -b main "$remote" "$tmp/other"
git -C "$tmp/other" -c user.name=o -c user.email=o@example.invalid commit -q --allow-empty -m "newer"
git -C "$tmp/other" push -q origin main
check 0 "a name whose branch is still there gets that branch without fetching" agent new one
says "already there"
check 0 "at the commit it had" test "$(head_of "$wt/one")" = "$old"
check 0 "reusing an existing branch did not fetch origin/main" \
  test "$(git rev-parse refs/remotes/origin/main)" = "$origin_before"
git worktree remove "$wt/one"
git remote set-url origin "$tmp/unreachable-remote"
check 0 "reusing an existing branch succeeds when origin is unreachable" agent new one
says "already there"
check 0 "reopened worktree is still at the commit it had" test "$(head_of "$wt/one")" = "$old"
check 1 "a brand-new branch fails when origin is unreachable" agent new brand-new
says "could not fetch main from origin"
check 1 "failed fetch creates no worktree" test -e "$wt/brand-new"
check 1 "failed fetch creates no branch" git rev-parse -q --verify refs/heads/brand-new
git remote set-url origin "$remote"
check 0 "a new agent is made after main moved on the remote" agent new three
says "from origin/main"
check 0 "it starts from the newest main on the remote, not the local one" \
  test "$(head_of "$wt/three")" = "$(head_of "$tmp/other")"
check 1 "the local main is behind, so the test above means something" \
  test "$(git rev-parse main)" = "$(head_of "$tmp/other")"

mv "$wt" "$tmp/wt-saved"
mkdir -p "$tmp/wt-real"
ln -s "$tmp/wt-real" "$wt"
check 1 "new refuses a symlinked worktrees directory" agent new symdir
says "symlink"
check 1 "rm refuses a symlinked worktrees directory" agent rm one
says "symlink"
rm "$wt"
mv "$tmp/wt-saved" "$wt"

finish agent
