#!/usr/bin/env bash
# Tests unified .claude/hooks/worktree-guard.sh for both Claude Code and Antigravity.
# Runs in a temporary repository made by scripts/tests/guard-helpers.sh.
#
# Exit code: 0 every test passed, 1 at least one did not.
set -uo pipefail
# shellcheck source=scripts/tests/guard-helpers.sh
. "$(dirname "$0")/guard-helpers.sh"

guard="$repo/.claude/hooks/worktree-guard.sh"
# edit FILE CWD [PROJECT_DIR]: what the hook is given when Claude is about to edit FILE.
edit() {
  jq -n --arg f "$1" --arg c "$2" '{tool_name: "Edit", cwd: $c, tool_input: {file_path: $f}}' \
    | CLAUDE_PROJECT_DIR=${3:-$2} "$guard"
}

echo "before the first commit"
check 0 "an edit in the main checkout is allowed" edit "$repo/a.txt" "$repo"
init_guard_repo
make_nojq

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
mkdir -p "$repo/nest"
git init -q "$repo/nest"
check 2 "editing inside a nested repository does not count as a worktree" \
  edit "$repo/nest/a.txt" "$repo/nest" "$repo"
rm -rf "$repo/nest"

echo "worktree-guard.sh, input it cannot judge"
check 2 "input that names no file is refused" sh -c "echo '{}' | '$guard'"
check 2 "input that is not JSON is refused" sh -c "echo 'not json' | '$guard'"
notebook() {
  jq -n --arg f "$1" --arg c "$2" '{cwd: $c, tool_input: {notebook_path: $f}}' \
    | CLAUDE_PROJECT_DIR=${3:-$2} "$guard"
}
check 0 "a notebook in its own worktree is allowed" notebook "$one/n.ipynb" "$one"
check 2 "a notebook in the main checkout is refused" notebook "$repo/n.ipynb" "$one"
says "outside this session's worktree"
real_realpath=$(command -v realpath)
mkdir -p "$tmp/bsd-bin" "$tmp/fail-bin" "$tmp/nongit"
cat > "$tmp/bsd-bin/realpath" << EOF
#!/bin/sh
for a in "\$@"; do
  case "\$a" in
    --) break ;;
    -m|--canonicalize-missing) echo "realpath: illegal option -- m" >&2; exit 1 ;;
  esac
done
exec "$real_realpath" "\$@"
EOF
cat > "$tmp/fail-bin/realpath" << EOF
#!/bin/sh
for a in "\$@"; do
  case "\$a" in */fail-target) exit 1 ;; esac
done
exec "$real_realpath" "\$@"
EOF
chmod +x "$tmp/bsd-bin/realpath" "$tmp/fail-bin/realpath"
orig_path=$PATH
PATH="$tmp/bsd-bin:$orig_path"
touch "$one/existing.txt"
check 0 "BSD realpath allows existing file in worktree" edit "$one/existing.txt" "$one"
check 0 "BSD realpath allows nonexistent file in worktree" edit "$one/new/missing.txt" "$one"
check 2 "BSD realpath refuses .. climb-out" edit "$one/../two/a.txt" "$one"
check 2 "BSD realpath refuses missing-tail .. climb-out" edit "$one/missing-dir/../../two/a.txt" "$one"
ln -s "$repo/scripts" "$one/bsd-link"
check 2 "BSD realpath refuses symlink into main checkout" edit "$one/bsd-link/ci.sh" "$one"
check 2 "BSD realpath refuses <missing>/../<symlink> into main checkout" edit "$one/missing-dir/../bsd-link/ci.sh" "$one"
rm "$one/bsd-link"
ln -s "$repo/missing-dir/x" "$one/dangling"
check 2 "BSD realpath refuses dangling symlink into main checkout" edit "$one/dangling" "$one"
check 2 "BSD realpath refuses <missing>/../<dangling> into main checkout" edit "$one/missing-dir/../dangling" "$one"
rm "$one/dangling" "$one/existing.txt"
ln -s "../../../missing-dir/x" "$one/rel-dangling"
check 2 "BSD realpath refuses relative dangling symlink into main checkout" edit "$one/rel-dangling" "$one"
rm "$one/rel-dangling"
ln -s "$repo/missing-dir" "$one/mid-dangling"
check 2 "BSD realpath refuses intermediate dangling symlink into main checkout" edit "$one/mid-dangling/sub/file.txt" "$one"
rm "$one/mid-dangling"
ln -s "$one/loop-b" "$one/loop-a"
ln -s "$one/loop-a" "$one/loop-b"
check 2 "BSD realpath refuses symlink cycle" edit "$one/loop-a" "$one"
says "could not be resolved"
rm "$one/loop-a" "$one/loop-b"
PATH=$orig_path
touch "$one/fail-target"
PATH="$tmp/fail-bin:$orig_path"
check 2 "refused when realpath fails on target path" edit "$one/fail-target" "$one"
says "could not be resolved"
PATH=$orig_path
rm "$one/fail-target"
check 2 "refused when the session's folder is gone and its current folder is the main checkout" \
  edit "$repo/a.txt" "$repo" "$tmp/gone"
check 2 "refused when session folder is gone and cwd is another worktree" \
  edit "$two/a.txt" "$two" "$tmp/gone"
says "does not exist"
check 2 "refused when session folder is non-git and cwd is another worktree" \
  edit "$two/a.txt" "$two" "$tmp/nongit"

echo "Antigravity unified worktree-guard.sh"
agy_wt=$(jq -er '."bouncer-guards".PreToolUse[] | select(.matcher == "edit_file|write_file") | .hooks[0].command' "$repo/.agents/hooks.json")
other_repo="$tmp/other-repo"
nongit="$tmp/nongit"
mkdir -p "$other_repo" "$nongit"
git -C "$other_repo" init -q -b main .
agy_decision allow "edit_file in its own worktree is allowed" "$agy_wt" "$(agy_edit_payload edit_file "$one/a.txt" "$one")"
agy_decision allow "write_file with a relative path in its worktree is allowed" "$agy_wt" "$(agy_edit_payload write_file "a.txt" "$one")"
agy_decision deny "a relative path with no cwd is refused even from one/.agents" "$agy_wt" \
  "$(jq -n --arg w "$one" '{workspacePaths: [$w], toolCall: {name: "edit_file", args: {Path: "a.txt"}}}')"
says "relative path needs cwd"
agy_decision deny "edit in another worktree is refused" "$agy_wt" "$(agy_edit_payload edit_file "$two/a.txt" "$one")"
agy_decision deny "edit in the main checkout is refused" "$agy_wt" "$(agy_edit_payload write_file "$repo/a.txt" "$one")"
agy_decision deny "edit climbing out with .. is refused" "$agy_wt" "$(agy_edit_payload edit_file "$one/../two/a.txt" "$one")"
agy_decision deny "edit to the worktree .git is refused" "$agy_wt" "$(agy_edit_payload edit_file "$one/.git" "$one")"
agy_decision deny "file URI pointing to main checkout is refused" "$agy_wt" "$(agy_edit_payload edit_file "file://$repo/AGENTS.md" "$one")"
agy_decision deny "held to its worktree when cwd moves to another" "$agy_wt" "$(agy_edit_payload edit_file "$two/a.txt" "$two" "$one")"
agy_decision allow "edit outside the repository is allowed" "$agy_wt" "$(agy_edit_payload write_file "$tmp/elsewhere.txt" "$one")"
agy_decision deny "main-checkout session cannot edit main checkout" "$agy_wt" "$(agy_edit_payload edit_file "$repo/a.txt" "$repo")" "$repo/.agents"
says "main checkout"
agy_decision deny "main-checkout session cannot edit another worktree" "$agy_wt" "$(agy_edit_payload edit_file "$one/a.txt" "$repo")" "$repo/.agents"
says "another session's worktree"
agy_decision allow "main-checkout session may edit .bouncer-dev/" "$agy_wt" "$(agy_edit_payload write_file "$repo/.bouncer-dev/scratch/x" "$repo")" "$repo/.agents"
agy_decision allow "main-checkout session inside a worktree may edit it" "$agy_wt" "$(agy_edit_payload edit_file "$one/a.txt" "$one" "$repo")"
agy_decision deny "main-checkout session inside a worktree cannot edit another" "$agy_wt" "$(agy_edit_payload edit_file "$two/a.txt" "$one" "$repo")"
agy_decision allow "empty workspacePaths falls back to cwd worktree" "$agy_wt" "$(jq -n --arg c "$one" --arg f "$one/a.txt" '{workspacePaths: [], cwd: $c, toolCall: {name: "edit_file", args: {Path: $f}}}')"
agy_decision allow "null cwd with absolute path in own worktree is allowed" "$agy_wt" "$(jq -n --arg w "$one" --arg f "$one/a.txt" '{workspacePaths: [$w], cwd: null, toolCall: {name: "edit_file", args: {Path: $f}}}')"
agy_decision deny "main-checkout session with no cwd cannot leak one/.agents PWD" "$agy_wt" "$(jq -n --arg w "$repo" --arg f "$one/a.txt" '{workspacePaths: [$w], toolCall: {name: "edit_file", args: {Path: $f}}}')"
agy_decision deny "gone workspace with no cwd cannot leak one/.agents PWD" "$agy_wt" "$(jq -n --arg w "$tmp/gone" --arg f "$one/a.txt" '{workspacePaths: [$w], toolCall: {name: "edit_file", args: {Path: $f}}}')"
agy_decision deny "relative cwd is refused" "$agy_wt" "$(jq -n --arg w "$repo" '{workspacePaths: [$w], cwd: ".", toolCall: {name: "edit_file", args: {Path: "a.txt"}}}')"
agy_decision deny "multi-workspace with other git repo first still guards main checkout" "$agy_wt" "$(jq -n --arg o "$other_repo" --arg r "$repo" --arg f "$repo/a.txt" '{workspacePaths: [$o, $r], cwd: $r, toolCall: {name: "edit_file", args: {Path: $f}}}')"
agy_decision deny "multi-workspace with nongit first still pins session to worktree one" "$agy_wt" "$(jq -n --arg n "$nongit" --arg o "$one" --arg t "$two" --arg f "$two/a.txt" '{workspacePaths: [$n, $o], cwd: $t, toolCall: {name: "edit_file", args: {Path: $f}}}')"
agy_decision deny "other-repo-only workspace cannot edit Bouncer main checkout" "$agy_wt" "$(jq -n --arg o "$other_repo" --arg f "$repo/a.txt" '{workspacePaths: [$o], cwd: $o, toolCall: {name: "edit_file", args: {Path: $f}}}')"
agy_decision allow "multi-workspace listing the same worktree and a subdir is allowed" "$agy_wt" "$(jq -n --arg o "$one" --arg s "$one/scripts" --arg f "$one/a.txt" '{workspacePaths: [$o, $s], cwd: $o, toolCall: {name: "edit_file", args: {Path: $f}}}')"
agy_decision deny "multi-workspace mixing two Bouncer checkouts is refused" "$agy_wt" "$(jq -n --arg o "$one" --arg t "$two" --arg f "$one/a.txt" '{workspacePaths: [$o, $t], cwd: $o, toolCall: {name: "edit_file", args: {Path: $f}}}')"
for bad in "not json" '{"cwd":"/tmp","workspacePaths":["/tmp"],"toolCall":{"name":"edit_file","args":{}}}' \
  '{"cwd":"/tmp","workspacePaths":["/tmp"],"toolCall":{"name":"edit_file","args":{"Path":5}}}' \
  '{"cwd":5,"workspacePaths":["/tmp"],"toolCall":{"name":"edit_file","args":{"Path":"/tmp/x"}}}' \
  '{"cwd":"/tmp","workspacePaths":"/tmp","toolCall":{"name":"edit_file","args":{"Path":"/tmp/x"}}}' \
  '{"cwd":"/tmp","workspacePaths":[5],"toolCall":{"name":"edit_file","args":{"Path":"/tmp/x"}}}' \
  '{"cwd":"/tmp","workspacePaths":["."],"toolCall":{"name":"edit_file","args":{"Path":"/tmp/x"}}}' \
  '{"cwd":"/tmp","workspacePaths":[""],"toolCall":{"name":"edit_file","args":{"Path":"/tmp/x"}}}' \
  '{"toolCall":{"name":"edit_file","args":{"Path":"/tmp/x"}}}'; do
  agy_decision deny "malformed worktree-guard input is refused" "$agy_wt" "$bad"
done
agy_decision deny "refuses when workspace is gone and cwd is main checkout" "$agy_wt" "$(agy_edit_payload edit_file "$repo/a.txt" "$repo" "$tmp/gone")"
agy_decision deny "refuses when workspace is gone and cwd is another worktree" "$agy_wt" "$(agy_edit_payload edit_file "$two/a.txt" "$two" "$tmp/gone")"
agy_nojq deny "worktree-guard refuses with valid JSON when jq is missing" "$agy_wt" '.decision == $w and (.reason | contains("jq"))'
PATH="$tmp/bsd-bin:$orig_path"
agy_decision allow "Antigravity BSD realpath allows nonexistent file" "$agy_wt" "$(agy_edit_payload edit_file "$one/new/missing.txt" "$one")"
agy_decision deny "Antigravity BSD realpath refuses missing-tail .. climb-out" "$agy_wt" "$(agy_edit_payload edit_file "$one/missing-dir/../../two/a.txt" "$one")"
ln -s "$repo/scripts" "$one/bsd-link"
agy_decision deny "Antigravity BSD realpath refuses <missing>/../<symlink>" "$agy_wt" "$(agy_edit_payload edit_file "$one/missing-dir/../bsd-link/ci.sh" "$one")"
rm "$one/bsd-link"
ln -s "$repo/missing-dir/x" "$one/dangling"
agy_decision deny "Antigravity BSD realpath refuses dangling symlink into main checkout" "$agy_wt" "$(agy_edit_payload edit_file "$one/dangling" "$one")"
agy_decision deny "Antigravity BSD realpath refuses <missing>/../<dangling>" "$agy_wt" "$(agy_edit_payload edit_file "$one/missing-dir/../dangling" "$one")"
rm "$one/dangling"
ln -s "../../../missing-dir/x" "$one/rel-dangling"
agy_decision deny "Antigravity BSD realpath refuses relative dangling symlink" "$agy_wt" "$(agy_edit_payload edit_file "$one/rel-dangling" "$one")"
rm "$one/rel-dangling"
ln -s "$repo/missing-dir" "$one/mid-dangling"
agy_decision deny "Antigravity BSD realpath refuses intermediate dangling symlink" "$agy_wt" "$(agy_edit_payload edit_file "$one/mid-dangling/sub/file.txt" "$one")"
rm "$one/mid-dangling"
ln -s "$one/loop-b" "$one/loop-a"
ln -s "$one/loop-a" "$one/loop-b"
agy_decision deny "Antigravity BSD realpath refuses symlink cycle" "$agy_wt" "$(agy_edit_payload edit_file "$one/loop-a" "$one")"
rm "$one/loop-a" "$one/loop-b"
PATH=$orig_path

git -C "$repo" checkout -q --orphan orphan-branch
check 2 "main checkout refused when repo HEAD is orphan unborn branch" edit "$repo/a.txt" "$repo"
check 2 "worktree edit from main checkout refused on orphan unborn branch" edit "$one/a.txt" "$repo"
agy_decision deny "Antigravity refuses main checkout on orphan unborn branch" "$agy_wt" "$(agy_edit_payload edit_file "$repo/a.txt" "$repo")" "$repo/.agents"
git -C "$repo" checkout -q main

ext_one="$tmp/ext-one"
ext_two="$tmp/ext-two"
git -C "$repo" worktree add -q -b ext-one "$ext_one"
git -C "$repo" worktree add -q -b ext-two "$ext_two"
agy_decision allow "Antigravity allows edit inside external worktree" "$agy_wt" "$(agy_edit_payload edit_file "$ext_one/a.txt" "$ext_one")"
repo_upper="$(dirname "$repo")/$(basename "$repo" | LC_ALL=C tr '[:lower:]' '[:upper:]')"
run_case_tests() {
  local label=$1
  check 2 "$label: Claude refuses case-variant main checkout" edit "$repo_upper/a.txt" "$one"
  check 2 "$label: Claude refuses case-variant other worktree" edit "$repo/.CLAUDE/WORKTREES/TWO/a.txt" "$one"
  check 2 "$label: Claude refuses case-variant own .git" edit "$one/.GIT" "$one"
  check 2 "$label: Claude refuses case-variant own .git/config" edit "$one/.GIT/config" "$one"
  agy_decision deny "$label: Antigravity refuses case-variant main checkout" "$agy_wt" "$(agy_edit_payload edit_file "$repo_upper/a.txt" "$one")"
  agy_decision deny "$label: Antigravity refuses case-variant other worktree" "$agy_wt" "$(agy_edit_payload edit_file "$repo/.CLAUDE/WORKTREES/TWO/a.txt" "$one")"
  agy_decision deny "$label: Antigravity refuses case-variant own .git/config" "$agy_wt" "$(agy_edit_payload edit_file "$one/.GIT/config" "$one")"
  agy_decision deny "$label: Antigravity refuses case-variant external worktree" "$agy_wt" "$(agy_edit_payload edit_file "$ext_two/A.TXT" "$ext_one")"
  agy_decision deny "$label: Antigravity refuses case-variant external .git/config" "$agy_wt" "$(agy_edit_payload edit_file "$ext_one/.GIT/config" "$ext_one")"
}
git -C "$repo" config core.ignorecase true
run_case_tests "core.ignorecase=true"
if [ "$repo/.git" -ef "$repo/.GIT" ]; then
  git -C "$repo" config core.ignorecase false
  run_case_tests "APFS ignorecase=false"
fi
git -C "$repo" config --unset core.ignorecase
git -C "$repo" worktree remove -f "$ext_one"
git -C "$repo" worktree remove -f "$ext_two"

finish guards-worktree
