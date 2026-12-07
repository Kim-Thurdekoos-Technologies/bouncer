#!/usr/bin/env bash
# Tests scripts/guard.sh and that the git hooks in .githooks/ call it.
# Runs in a temporary repository made by scripts/tests/guard-helpers.sh.
#
# Exit code: 0 every test passed, 1 at least one did not.
set -uo pipefail
# shellcheck source=scripts/tests/guard-helpers.sh
. "$(dirname "$0")/guard-helpers.sh"

push() { printf '%s\n' "$@" | scripts/guard.sh push; }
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

finish guards-git-hooks
