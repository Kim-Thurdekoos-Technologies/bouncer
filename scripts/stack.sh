#!/usr/bin/env bash
# Opens independent pull requests on the default branch and dependent ones on an explicit base.
#
#   scripts/stack.sh base [--onto BRANCH]   print the branch a new pull request must sit on
#   scripts/stack.sh open --title TITLE --body-file FILE [--onto BRANCH]
#                                           merge that branch in if it is missing, push, and
#                                           open the pull request on it
#   scripts/stack.sh list                   the open pull requests, each stack from the bottom up
#
# open never rebases and never force-pushes. When the branch has an open pull request already,
# it only pushes. When the base does not merge cleanly, it undoes the merge and stops. On
# standard output it prints one line for a program: "STACKED #12 on BRANCH" when it opened a
# pull request, "EXISTS #12 on BRANCH" when there was one.
#
# Every call to gh goes through hub() and every push through push(), so that
# scripts/tests/stack.sh can put a stand-in in place of each. It runs on bash 3.2 too.
#
# Exit code: 0 done, 1 refused or failed, 64 wrong usage.
set -euo pipefail

die() {
  echo "stack: $*" >&2
  exit 1
}
usage() {
  echo "usage: scripts/stack.sh base [--onto BRANCH]" >&2
  echo "       scripts/stack.sh open --title TITLE --body-file FILE [--onto BRANCH]" >&2
  echo "       scripts/stack.sh list" >&2
  exit 64
}

hub() { gh "$@"; }
push() { git push --quiet origin "refs/heads/$1:refs/heads/$1"; }

# One line for each open pull request that no bot wrote: number, branch, base. Lowest number
# first, whatever order gh gives them in.
open_prs() {
  hub pr list --state open --limit 1000 --json number,headRefName,baseRefName,author \
    --jq '.[] | select(.author.is_bot | not) | [.number, .headRefName, .baseRefName] | @tsv' \
    | sort -n
}

default_branch() {
  hub repo view --json defaultBranchRef --jq .defaultBranchRef.name \
    || die "could not ask GitHub for the default branch."
}

cmd_base() {
  if [ -n "$onto" ]; then
    echo "$onto"
  else
    default_branch
  fi
}

cmd_open() {
  local branch default prs mine base clash url
  [ -f "$body" ] || die "there is no file $body to take the text of the pull request from."
  branch=$(git symbolic-ref -q --short HEAD) || die "this checkout is on no branch."
  default=$(default_branch)
  [ "$branch" != "$default" ] || die "this is the branch $default. Work on a branch of your own."
  [ -z "$(git status --porcelain)" ] \
    || die "there are changes that are not committed. Commit them first. Nothing was pushed."
  prs=$(open_prs) || die "could not list the open pull requests. Is gh signed in?"

  mine=$(printf '%s\n' "$prs" \
    | awk -F '\t' -v b="$branch" '$2 == b && !seen++ { print "#" $1 " on " $3 }')
  if [ -n "$mine" ]; then
    push "$branch" || die "the push of $branch was refused or failed. The pull request is as it was."
    echo "EXISTS $mine"
    return
  fi

  git fetch --quiet origin || die "could not fetch from origin."
  base=${onto:-$default}
  git rev-parse -q --verify "refs/remotes/origin/$base" > /dev/null \
    || die "origin has no branch $base to sit on."
  if ! git merge-base --is-ancestor "origin/$base" HEAD; then
    if ! git merge -S --no-edit --quiet "origin/$base" >&2; then
      clash=$(git diff --name-only --diff-filter=U | tr '\n' ' ')
      git merge --abort 2> /dev/null || true
      [ -z "$clash" ] || die "origin/$base and $branch are in conflict in: $clash" \
        "The merge was undone and nothing was pushed. Merge origin/$base by hand, then run this again."
      die "git could not merge origin/$base into $branch. Its message is above." \
        "The merge was undone and nothing was pushed."
    fi
    echo "stack: merged origin/$base into $branch." >&2
  fi

  push "$branch" || die "the push of $branch was refused or failed. No pull request was opened."
  url=$(hub pr create --base "$base" --head "$branch" --title "$title" --body-file "$body" | tail -n 1) \
    || die "gh could not open the pull request. $branch is pushed. Run this again."
  [[ "${url##*/}" =~ ^[0-9]+$ ]] || die "gh did not say which pull request it opened: $url"
  echo "STACKED #${url##*/} on $base"
}

# Walks up from every base that is not itself the branch of an open pull request.
cmd_list() {
  local prs
  prs=$(open_prs) || die "could not list the open pull requests. Is gh signed in?"
  printf '%s\n' "$prs" | awk -F '\t' '
    function up(b,    i) {
      for (i = 1; i <= n; i++) if (base[i] == b && !shown[i]++) {
        print "#" num[i] " " head[i] " on " base[i]
        up(head[i])
      }
    }
    NF { n++; num[n] = $1; head[n] = $2; base[n] = $3; is_head[$2] = 1 }
    END { for (j = 1; j <= n; j++) if (!(base[j] in is_head)) up(base[j]) }'
}

cmd=${1:-}
[ $# -eq 0 ] || shift
title="" body="" onto=""
while [ $# -gt 0 ]; do
  [ -n "${2:-}" ] || usage
  case "$1" in
    --title) title=$2 ;;
    --body-file) body=$2 ;;
    --onto) onto=$2 ;;
    *) usage ;;
  esac
  shift 2
done
case "$cmd" in
  base) [ -z "$title$body" ] || usage; cmd_base ;;
  open) [ -n "$title" ] && [ -n "$body" ] || usage; cmd_open ;;
  list) [ -z "$title$body$onto" ] || usage; cmd_list ;;
  *) usage ;;
esac
