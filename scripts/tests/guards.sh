#!/usr/bin/env bash
# Tests scripts/guard.sh, .claude/hooks/worktree-guard.sh, .claude/hooks/issue-guard.sh, the
# change of checkout in .claude/hooks/stop-gate.sh, and that the git hooks and .claude/settings.json call them.
# It works in a repository made for the purpose (scripts/tests/lib.sh).
#
# Exit code: 0 every test passed, 1 at least one did not.
set -uo pipefail
# shellcheck source=scripts/tests/lib.sh
. "$(dirname "$0")/lib.sh"

guard="$repo/.claude/hooks/worktree-guard.sh"
# edit FILE CWD [PROJECT_DIR]: what the hook is given when Claude is about to edit FILE.
edit() {
  jq -n --arg f "$1" --arg c "$2" '{tool_name: "Edit", cwd: $c, tool_input: {file_path: $f}}' \
    | CLAUDE_PROJECT_DIR=${3:-$2} "$guard"
}
# stop PROJECT_DIR CWD [ACTIVE]: what the stop hook is given when Claude ends its turn.
stop() {
  jq -n --arg c "$2" --argjson a "${3:-false}" '{cwd: $c, stop_hook_active: $a}' \
    | CLAUDE_PROJECT_DIR=$1 "$repo/.claude/hooks/stop-gate.sh"
}
push() { printf '%s\n' "$@" | scripts/guard.sh push; }
# bash_tool COMMAND: what the issue guard is given when Claude is about to run COMMAND.
bash_tool() {
  jq -n --arg c "$1" '{tool_name: "Bash", tool_input: {command: $c}}' | "$repo/.claude/hooks/issue-guard.sh"
}
zeros=0000000000000000000000000000000000000000

echo "before the first commit"
check 0 "a commit is allowed on main" scripts/guard.sh commit
check 0 "an edit in the main checkout is allowed" edit "$repo/a.txt" "$repo"
git add -A
git commit -q -m "first"
git remote add origin "$remote"
git push -q origin main

echo "guard.sh commit"
check 1 "refused on main, outside the sandbox" env -u IS_SANDBOX scripts/guard.sh commit
says "branch main"
git checkout -q -b side
check 1 "refused in the main checkout on another branch, in the sandbox" scripts/guard.sh commit
says "main checkout"
check 0 "allowed in the main checkout on another branch, outside the sandbox" \
  env -u IS_SANDBOX scripts/guard.sh commit
git checkout -q main
one="$repo/.claude/worktrees/one"
two="$repo/.claude/worktrees/two"
git worktree add -q -b one "$one"
git worktree add -q -b two "$two"
git worktree add -q -b one-b "$one-b"
check 0 "allowed in a worktree on its branch" sh -c "cd '$one' && scripts/guard.sh commit"
check 64 "an unknown word is wrong usage" scripts/guard.sh other

echo "guard.sh push"
check 1 "refused when it changes main" push "refs/heads/one 1111 refs/heads/main 2222"
check 1 "refused when it deletes main" push "(delete) $zeros refs/heads/main 2222"
check 1 "refused when main is the second of two" \
  push "refs/heads/one 1111 refs/heads/one 2222" "refs/heads/main 1111 refs/heads/main 2222"
check 0 "allowed when it creates main" push "refs/heads/main 1111 refs/heads/main $zeros"
check 0 "allowed for another branch" push "refs/heads/one 1111 refs/heads/one 2222"

echo "the git hooks call the guard"
check 1 "git commit on main is refused" git -c core.hooksPath=.githooks commit -q --allow-empty -m x
says "guard: this is the branch main"
git commit -q --allow-empty -m "second"
check 1 "git push of a changed main is refused" git -c core.hooksPath=.githooks push -q origin main
says "guard: this push would change main"
git reset -q --hard HEAD~1

echo "settings.json calls the hooks"
settings=.claude/settings.json
check 0 "the edit guard runs before Edit, Write and NotebookEdit" jq -e \
  '.hooks.PreToolUse | any(.matcher == "Edit|Write|NotebookEdit" and (.hooks | any(.command | endswith("/.claude/hooks/worktree-guard.sh"))))' "$settings"
check 0 "the stop gate runs on Stop" jq -e \
  '.hooks.Stop | any(.hooks | any(.command | endswith("/.claude/hooks/stop-gate.sh")))' "$settings"
check 0 "the issue guard runs before Bash" jq -e \
  '.hooks.PreToolUse | any(.matcher == "Bash" and (.hooks | any(.command | endswith("/.claude/hooks/issue-guard.sh"))))' "$settings"

echo "issue-guard.sh refuses a command that holds gh issue create"
check 2 "the plain command" bash_tool "gh issue create --title x"
says "git commit -F"
# shellcheck disable=SC2016 # the dollar signs are for the guard to read, not to expand
for c in "gh  issue   create" $'gh issue\n create' $'g\\\nh issue create' $'gh iss\\\nue create' \
  $'true\ngh issue create' $'gh i\\\nss\\\nue create' \
  $'true\\\\\ngh issue create' $'echo a\\\\\ngh issue create --title x' \
  $'echo hi # x\\\ngh issue create' "gh -R o/r issue create" "gh --repo o/r issue create" \
  "/usr/bin/gh issue create" "true; gh issue create" "true && gh issue create" \
  "false || gh issue create" "echo x | gh issue create -F -" 'echo $(gh issue create)' \
  'bash -c "gh issue create"' "env A=1 gh issue create" "command gh issue create" "gh issue new" \
  'grep "gh issue create" file' 'git commit -m "Refuse gh issue create"' "'gh' issue create" \
  'echo `gh issue create`' 'g\h issue create' 'gh i"ssue" create' "gh is''sue create" \
  'gh iss\ue create' "true;gh issue create" "true&&gh issue create" "echo x|gh issue create" \
  "(gh issue create)" "{gh issue create;}" 'echo $gh issue create' "x=gh issue create" "(true)gh issue create" "{ true;}gh issue create" \
  "gh issue create;true" "gh issue create&&true" "gh issue create|cat" "{ gh issue create}" \
  "gh issue create>/dev/null" "gh issue create<body.txt" "gh -R o/r --foo bar issue create" \
  "gh issue -R o/r create" "gh issue --repo o/r create"; do
  check 2 "$c" bash_tool "$c"
done

echo "issue-guard.sh allows a command without gh issue create"
for c in "gh issue list" "gh issue view 3" "gh pr create --fill" "just issue-check" \
  "ghx issue create" "gh issues create" "gh issue creates" "gh issue list --search create" \
  "gh issue new-thing" "gh issue create2" "gh issue create_x" "sigh issue create" \
  "echo high issue create" $'echo g\nh issue create' \
  "cargo test"; do
  check 0 "$c" bash_tool "$c"
done

echo "issue-guard.sh, input it cannot judge"
check 2 "input that is not JSON is refused" sh -c "echo 'not json' | '$repo/.claude/hooks/issue-guard.sh'"
check 2 "input that names no command is refused" sh -c "echo '{}' | '$repo/.claude/hooks/issue-guard.sh'"
check 2 "a command that is not a string is refused" \
  sh -c "echo '{\"tool_input\":{\"command\":5}}' | '$repo/.claude/hooks/issue-guard.sh'"
mkdir "$tmp/nojq"
for t in bash cat; do ln -s "$(command -v "$t")" "$tmp/nojq/$t"; done
check 2 "refused when jq is missing" env PATH="$tmp/nojq" "$repo/.claude/hooks/issue-guard.sh" < /dev/null
says "jq is not installed"

echo "worktree-guard.sh, a session started in a worktree"
check 0 "an edit in its own worktree is allowed" edit "$one/a.txt" "$one"
check 0 "a path relative to the worktree is allowed" edit "a.txt" "$one"
check 2 "an edit in another worktree is refused" edit "$two/a.txt" "$one"
check 2 "an edit in a worktree whose name starts the same is refused" edit "$one-b/a.txt" "$one"
check 2 "an edit in the main checkout is refused" edit "$repo/a.txt" "$one"
check 2 "an edit that climbs out with .. is refused" edit "$one/../two/a.txt" "$one"
ln -s "$repo/scripts" "$one/link"
check 2 "an edit through a link into the main checkout is refused" edit "$one/link/ci.sh" "$one"
rm "$one/link"
check 2 "an edit to the worktree's own .git is refused" edit "$one/.git" "$one"
check 2 "it is still held to its worktree when its current folder is another" edit "$two/a.txt" "$two" "$one"
check 0 "an edit outside the repository is allowed" edit "$tmp/elsewhere.txt" "$one"

echo "worktree-guard.sh, a session started in the main checkout"
check 2 "an edit in the main checkout is refused" edit "$repo/a.txt" "$repo"
says "main checkout"
check 2 "an edit in a worktree is refused, and called that" edit "$one/a.txt" "$repo"
says "another session's worktree"
check 0 "an edit in .bouncer-dev/ of the main checkout is allowed" edit "$repo/.bouncer-dev/scratch/x" "$repo"
check 0 "once it is inside a worktree, it may edit that worktree" edit "$one/a.txt" "$one" "$repo"
check 2 "once it is inside a worktree, another worktree is refused" edit "$two/a.txt" "$one" "$repo"
check 2 "once it is inside a worktree, the main checkout is refused" edit "$repo/a.txt" "$one" "$repo"
mkdir -p "$repo/.bouncer-dev/nest"
git init -q "$repo/.bouncer-dev/nest"
check 2 "a repository nested in the main checkout does not count as a worktree" \
  edit "$repo/a.txt" "$repo/.bouncer-dev/nest" "$repo"

echo "worktree-guard.sh, input it cannot judge"
check 2 "input that names no file is refused" sh -c "echo '{}' | '$guard'"
check 2 "input that is not JSON is refused" sh -c "echo 'not json' | '$guard'"
check 2 "a notebook is judged like a file" sh -c \
  "jq -n --arg f '$repo/n.ipynb' --arg c '$one' '{cwd: \$c, tool_input: {notebook_path: \$f}}' | CLAUDE_PROJECT_DIR='$one' '$guard'"
mkdir "$tmp/bin"
printf '#!/bin/sh\necho "realpath: illegal option" >&2\nexit 1\n' > "$tmp/bin/realpath"
chmod +x "$tmp/bin/realpath"
check 2 "refused when realpath fails" env PATH="$tmp/bin:$PATH" bash -c "$(declare -f edit); guard='$guard'; edit '$one/a.txt' '$one'"
check 2 "refused when the session's folder is gone and its current folder is the main checkout" \
  edit "$repo/a.txt" "$repo" "$tmp/gone"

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

finish guards
