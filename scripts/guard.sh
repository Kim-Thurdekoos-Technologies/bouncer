#!/usr/bin/env bash
# Refuses the git operations that would let work land outside a pull request.
#
#   scripts/guard.sh commit   called by the pre-commit hook
#   scripts/guard.sh push     called by the pre-push hook, with git's list of refs on stdin
#
# commit is refused on the branch main, and, inside the sbx sandbox, in the main checkout.
# Agents work in worktrees under .claude/worktrees/. The first commit of the repository is
# let through, because there is nothing to branch from before it.
#
# It runs from the git hooks, so it stops only what runs them. `git commit --no-verify`, a
# fast-forward `git merge` and `git branch -f` all move a branch without the pre-commit hook.
# Only branch rules on GitHub hold against those.
#
# push is refused when it would change main on the remote. Creating main there is let
# through. After that, main changes only when a person merges a pull request.
#
# Exit code: 0 allowed, 1 refused, 64 wrong usage.
set -euo pipefail

refuse() {
  echo "guard: $*" >&2
  exit 1
}

case "${1:-}" in
  commit)
    git rev-parse -q --verify HEAD > /dev/null || exit 0
    branch=$(git symbolic-ref -q --short HEAD || true)
    if [ "$branch" = main ]; then
      refuse "this is the branch main. Work on a branch of your own."
    fi
    git_dir=$(git rev-parse --path-format=absolute --git-dir)
    common=$(git rev-parse --path-format=absolute --git-common-dir)
    if [ "${IS_SANDBOX:-}" = 1 ] && [ "$git_dir" = "$common" ]; then
      refuse "this is the main checkout. In the sandbox, work in a worktree under .claude/worktrees/."
    fi
    ;;
  push)
    while read -r _local_ref _local_sha remote_ref remote_sha; do
      if [ "$remote_ref" = refs/heads/main ] && ! [[ "$remote_sha" =~ ^0+$ ]]; then
        refuse "this push would change main on the remote. Open a pull request. A person merges it."
      fi
    done
    ;;
  *)
    echo "usage: scripts/guard.sh commit|push" >&2
    exit 64
    ;;
esac
