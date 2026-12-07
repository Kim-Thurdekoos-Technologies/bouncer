#!/usr/bin/env bash
# Tests scripts/guard.sh and that the git hooks in .githooks/ call it.
# Runs in a temporary repository made by scripts/tests/guard-helpers.sh.
#
# Exit code: 0 every test passed, 1 at least one did not.
set -uo pipefail
# shellcheck source=scripts/tests/guard-helpers.sh
. "$(dirname "$0")/guard-helpers.sh"

push() { printf '%s\n' "$@" | scripts/guard.sh push; }
push_unterminated() {
  local first=1 line
  for line in "$@"; do
    if [ "$first" = 1 ]; then
      printf '%s' "$line"
      first=0
    else
      printf '\n%s' "$line"
    fi
  done | scripts/guard.sh push
}
zeros=0000000000000000000000000000000000000000

echo "before the first commit"
check 0 "a commit is allowed on main" scripts/guard.sh commit
init_guard_repo

echo "guard.sh commit"
check 1 "refused on main, outside the sandbox" env -u IS_SANDBOX scripts/guard.sh commit
says "branch main"
git checkout -q -b side
check 1 "refused in the main checkout on another branch, in the sandbox" scripts/guard.sh commit
says "main checkout"
check 0 "allowed in the main checkout on another branch, outside the sandbox" \
  env -u IS_SANDBOX scripts/guard.sh commit
git checkout -q main
check 0 "allowed in a worktree on its branch" sh -c "cd '$one' && scripts/guard.sh commit"
git -C "$one" checkout -q --detach HEAD
check 0 "allowed in a worktree on a detached HEAD" sh -c "cd '$one' && scripts/guard.sh commit"
git -C "$one" checkout -q one
git checkout -q --detach HEAD
check 1 "refused in the main checkout on a detached HEAD, in the sandbox" scripts/guard.sh commit
says "main checkout"
check 0 "allowed in the main checkout on a detached HEAD, outside the sandbox" \
  env -u IS_SANDBOX scripts/guard.sh commit
git checkout -q main
mkdir -p "$tmp/nongit"
check 1 "refused outside a git repo, in the sandbox" \
  sh -c "cd '$tmp/nongit' && '$repo/scripts/guard.sh' commit"
check 1 "refused outside a git repo, outside the sandbox" \
  env -u IS_SANDBOX sh -c "cd '$tmp/nongit' && '$repo/scripts/guard.sh' commit"
git checkout -q --orphan orphan-branch
check 1 "refused on an orphan branch in the main checkout, in the sandbox" scripts/guard.sh commit
says "main checkout"
git checkout -q -f main
orphan_repo="$tmp/orphan-main"
mkdir -p "$orphan_repo"
git -C "$orphan_repo" init -q -b other .
git -C "$orphan_repo" config user.name test
git -C "$orphan_repo" config user.email test@example.invalid
git -C "$orphan_repo" commit -q --allow-empty -m "first"
git -C "$orphan_repo" checkout -q --orphan main
check 1 "refused on unborn main in a non-empty repo, outside the sandbox" \
  env -u IS_SANDBOX sh -c "cd '$orphan_repo' && '$repo/scripts/guard.sh' commit"
says "branch main"
check 64 "an unknown word is wrong usage" scripts/guard.sh other

echo "guard.sh push"
check 1 "refused when it changes main" push "refs/heads/one 1111 refs/heads/main 2222"
check 1 "refused when it deletes main" push "(delete) $zeros refs/heads/main 2222"
check 1 "refused when main is the second of two" \
  push "refs/heads/one 1111 refs/heads/one 2222" "refs/heads/main 1111 refs/heads/main 2222"
check 0 "allowed when it creates main" push "refs/heads/main 1111 refs/heads/main $zeros"
check 0 "allowed for another branch" push "refs/heads/one 1111 refs/heads/one 2222"
check 1 "refused on unterminated line changing main" \
  push_unterminated "refs/heads/one 1111 refs/heads/main 2222"
check 1 "refused on unterminated second line changing main" \
  push_unterminated "refs/heads/one 1111 refs/heads/one 2222" "refs/heads/main 1111 refs/heads/main 2222"
check 1 "refused on unterminated line deleting main" \
  push_unterminated "(delete) $zeros refs/heads/main 2222"
check 0 "allowed on unterminated line for another branch" \
  push_unterminated "refs/heads/one 1111 refs/heads/one 2222"
check 1 "refused on malformed push line with too few fields" \
  push "refs/heads/one 1111 refs/heads/one"
check 1 "refused on malformed push line with extra fields" \
  push "refs/heads/one 1111 refs/heads/one 2222 extra"
check 1 "refused on unterminated malformed push line" \
  push_unterminated "garbage"
check 0 "allowed with whitespace-only lines around another branch" \
  push "" "   " "refs/heads/one 1111 refs/heads/one 2222" ""

echo "the git hooks call the guard"
check 1 "git commit on main is refused" git -c core.hooksPath=.githooks commit -q --allow-empty -m x
says "guard: this is the branch main"
git commit -q --allow-empty -m "second"
check 1 "git push of a changed main is refused" git -c core.hooksPath=.githooks push -q origin main
says "guard: this push would change main"
git reset -q --hard HEAD~1

echo "pre-push verifies pushed commit SHA"
echo "one" > "$one/one.txt"
git -C "$one" add one.txt && git -C "$one" commit -q -m "commit on one"
echo "two" > "$two/two.txt"
git -C "$two" add two.txt && git -C "$two" commit -q -m "commit on two"
echo "one-b" > "$one-b/one-b.txt"
git -C "$one-b" add one-b.txt && git -C "$one-b" commit -q -m "commit on one-b"
one_sha=$(git -C "$one" rev-parse HEAD)
two_sha=$(git -C "$two" rev-parse HEAD)
one_tree=$(git -C "$one" rev-parse "HEAD^{tree}")
two_tree=$(git -C "$two" rev-parse "HEAD^{tree}")
one_b_tree=$(git -C "$one-b" rev-parse "HEAD^{tree}")
mkdir -p "$one/.bouncer-dev/ci/$one_tree"
echo PASS > "$one/.bouncer-dev/ci/$one_tree/result"

check 1 "pushing unchecked branch two from passing worktree one is refused" \
  git -C "$one" -c core.hooksPath=.githooks push -q origin two
says "refs/heads/two"
says "$two_sha"
says "$two_tree"
check 1 "remote does not have refs/heads/two after refused push" \
  git -C "$remote" rev-parse -q --verify refs/heads/two

mkdir -p "$one/.bouncer-dev/ci/$two_tree"
echo FAIL > "$one/.bouncer-dev/ci/$two_tree/result"
check 1 "pushing branch two with FAIL result from worktree one is refused" \
  git -C "$one" -c core.hooksPath=.githooks push -q origin two
says "FAIL"
check 1 "remote still does not have refs/heads/two after FAIL push" \
  git -C "$remote" rev-parse -q --verify refs/heads/two

echo PASS > "$one/.bouncer-dev/ci/$two_tree/result"
check 0 "pushing branch two with PASS result from worktree one succeeds" \
  git -C "$one" -c core.hooksPath=.githooks push -q origin two
check 0 "remote refs/heads/two matches pushed commit" \
  sh -c "[ \"\$(git -C '$remote' rev-parse -q --verify refs/heads/two)\" = '$two_sha' ]"

check 1 "pushing passing HEAD and unchecked one-b together is refused" \
  git -C "$one" -c core.hooksPath=.githooks push -q origin one one-b
says "$one_b_tree"
check 1 "remote does not have refs/heads/one-b after refused multi-ref push" \
  git -C "$remote" rev-parse -q --verify refs/heads/one-b

check 0 "deleting remote branch two succeeds" \
  git -C "$one" -c core.hooksPath=.githooks push -q origin :two
check 1 "remote no longer has refs/heads/two after delete push" \
  git -C "$remote" rev-parse -q --verify refs/heads/two

echo "dirty" > "$one/dirty.txt"
check 1 "pushing dirty HEAD one is refused" \
  git -C "$one" -c core.hooksPath=.githooks push -q origin one
says "not committed"
check 1 "pre-push with empty stdin on dirty worktree is refused" \
  sh -c "cd '$one' && .githooks/pre-push < /dev/null"
says "not committed"
rm "$one/dirty.txt"

check 0 "pushing clean passing HEAD one succeeds" \
  git -C "$one" -c core.hooksPath=.githooks push -q origin one
check 0 "remote refs/heads/one matches pushed commit" \
  sh -c "[ \"\$(git -C '$remote' rev-parse -q --verify refs/heads/one)\" = '$one_sha' ]"
check 1 "pre-push forwards unterminated main ref line to guard" \
  sh -c "cd '$one' && printf 'refs/heads/one %s refs/heads/main 2222' '$one_sha' | .githooks/pre-push"
says "guard: this push would change main"
check 1 "pre-push refuses unresolvable commit SHA" \
  sh -c "cd '$one' && printf 'refs/heads/bad deadbeefdeadbeefdeadbeefdeadbeefdeadbeef refs/heads/bad %s\n' '$zeros' | .githooks/pre-push"
says "could not resolve pushed tree"
check 1 "pre-push refuses non-hex local SHA" \
  sh -c "cd '$one' && printf 'refs/heads/two two refs/heads/two %s\n' '$zeros' | .githooks/pre-push"
says "invalid commit SHA"

echo "pre-push runs scripts/ci.sh when pushing HEAD"
git -C "$one" checkout -q -b ci-check
cat > "$one/scripts/ci.sh" << EOF
#!/usr/bin/env bash
: > "$tmp/ci-ran"
if [ -f "$tmp/allow-ci" ]; then
  exit 0
fi
echo "stub ci: FAIL" >&2
exit 1
EOF
chmod +x "$one/scripts/ci.sh"
git -C "$one" add scripts/ci.sh && git -C "$one" commit -q -m "stub ci for pre-push test"
ci_sha=$(git -C "$one" rev-parse HEAD)

rm -f "$tmp/ci-ran" "$tmp/allow-ci"
check 1 "pushing clean HEAD fails when scripts/ci.sh fails" \
  git -C "$one" -c core.hooksPath=.githooks push -q origin ci-check
says "stub ci: FAIL"
check 0 "scripts/ci.sh ran for clean HEAD push" test -f "$tmp/ci-ran"
check 1 "remote does not have refs/heads/ci-check when scripts/ci.sh fails" \
  git -C "$remote" rev-parse -q --verify refs/heads/ci-check

rm -f "$tmp/ci-ran"
check 1 "pre-push with empty stdin on clean worktree fails when scripts/ci.sh fails" \
  sh -c "cd '$one' && .githooks/pre-push < /dev/null"
says "stub ci: FAIL"
check 0 "scripts/ci.sh ran for empty-stdin pre-push" test -f "$tmp/ci-ran"

rm -f "$tmp/ci-ran"
: > "$tmp/allow-ci"
check 0 "pushing clean HEAD succeeds when scripts/ci.sh passes" \
  git -C "$one" -c core.hooksPath=.githooks push -q origin ci-check
check 0 "scripts/ci.sh ran for passing HEAD push" test -f "$tmp/ci-ran"
check 0 "remote refs/heads/ci-check matches pushed commit" \
  sh -c "[ \"\$(git -C '$remote' rev-parse -q --verify refs/heads/ci-check)\" = '$ci_sha' ]"

rm -f "$tmp/ci-ran" "$tmp/allow-ci"
check 0 "deleting remote branch ci-check succeeds without running scripts/ci.sh" \
  git -C "$one" -c core.hooksPath=.githooks push -q origin :ci-check
check 1 "scripts/ci.sh did not run for delete-only push" test -f "$tmp/ci-ran"

finish guards-git-hooks
