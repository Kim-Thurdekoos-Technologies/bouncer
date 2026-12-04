#!/usr/bin/env bash
# Files the issue files in issues/ as issues on GitHub, and keeps their text up to date. It is
# meant to run on GitHub, on main, after a merge. No job runs it yet.
#
#   scripts/issue-sync.sh [--dry-run]   --dry-run prints what it would do and writes nothing
#
# In order, and nothing is written before step 5:
#   1. It runs scripts/issue-check.sh, and refuses when that fails.
#   2. It reads every issue. When 1000 come back, it refuses: it cannot know that it saw all.
#   3. It finds the issue of each file: the issue whose body ends with the line that names that
#      file. Bodies are compared with carriage returns removed and blank space at the end cut.
#   4. It refuses when it would create more than MAX_CREATE issues, or when a file with no issue
#      has the title of an open issue.
#   5. It creates each missing issue, the epic before its slices, and updates a title or a body
#      that differs.
#   6. It puts the label no-file on each open issue that belongs to no file, unless it has it.
# It never closes, reopens, deletes or comments, and never removes a label. It prints one line
# for each file and each label, then a summary. With no issues/ folder it does nothing.
#
# Every call to gh goes through hub(), so that scripts/tests/issue-sync.sh can put a stand-in in
# its place. A gh call that fails stops the run at once. Running it again is safe. It has not
# run against GitHub: the flags it gives gh were read from "gh issue create --help" and the like
# in gh 2.106.0, and were not tried.
#
# It needs jq, and refuses when jq is not installed. gh only fetches the list as JSON, and jq
# reads it, so the tests run the same jq program that runs on GitHub.
#
# Exit code: 0 done, 1 refused or failed, 64 wrong usage.
set -euo pipefail
export LC_ALL=C

MAX_CREATE=11
MAX_ISSUES=1000
LABEL=no-file

die() {
  echo "issue-sync: $*" >&2
  exit 1
}
usage() {
  echo "usage: scripts/issue-sync.sh [--dry-run]" >&2
  exit 64
}
hub() { gh "$@" < /dev/null; }
b64() { printf '%s' "$1" | base64 | tr -d '\n'; }
# shellcheck disable=SC2016 # The backticks are Markdown.
footer() { printf '_This text is kept in `%s` on `main`. An edit made here is overwritten._' "$1"; }

case "$#:${1:-}" in
  0:) dry="" ;;
  1:--dry-run) dry="would " ;;
  *) usage ;;
esac
command -v jq > /dev/null || die "jq is not installed, and it is needed. Nothing was done."
cd "$(dirname "$0")/.."
if [ ! -d issues ]; then
  echo "no issues/ folder, nothing to file"
  exit 0
fi
out=$(scripts/issue-check.sh) || { printf '%s\n' "$out" >&2; die "the check fails, so nothing is filed."; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# One line for each issue: number, state, has the label, the path its last line names (or
# nothing), and the title and the compared body in base64.
# shellcheck disable=SC2016 # This is jq, and each $ in it is jq's.
hub issue list --state all --limit "$MAX_ISSUES" --json number,title,body,state,labels > "$tmp/json" \
  || die "the call gh issue list failed. Nothing was written."
jq -r '
  .[] | ((.body // "") | gsub("\r"; "") | sub("\\s+\\z"; "")) as $b
  | [.number, .state, any(.labels[]; .name == "no-file"),
     ([$b | capture("(^|\n)_This text is kept in `(?<p>[^`\n]+)` on `main`\\. An edit made here is overwritten\\._\\z") | .p][0] // ""),
     (.title | @base64), ($b | @base64)] | @tsv' "$tmp/json" > "$tmp/issues" \
  || die "jq could not read the list that gh issue list gave. Nothing was written."
[ "$(grep -c . "$tmp/issues")" -lt "$MAX_ISSUES" ] \
  || die "$MAX_ISSUES issues came back, the limit, so some may be missing. Nothing was written."

# The plan: one line for each file, "what number path", the epic of a folder before its slices.
for d in issues/*/; do
  case "$d" in issues/_*) continue ;; esac
  for f in "$d"epic.md "$d"[0-9][0-9]-*.md; do if [ -f "$f" ]; then echo "$f"; fi; done
done > "$tmp/files"
creates=0 i=0
while read -r f; do
  i=$((i + 1))
  title=$(head -n 1 "$f" | tr -d '\r')
  printf '%s' "${title#\# }" > "$tmp/$i.title"
  rest=$(tail -n +2 "$f" | tr -d '\r' | sed '/[^[:space:]]/,$!d')
  printf '%s\n\n%s\n' "${rest%"${rest##*[![:space:]]}"}" "$(footer "$f")" > "$tmp/$i.body"
  t64=$(b64 "$(cat "$tmp/$i.title")")
  row=$(awk -F '\t' -v p="$f" '$4 == p { print; exit }' "$tmp/issues")
  if [ -z "$row" ]; then
    clash=$(awk -F '\t' -v t="$t64" '$2 == "OPEN" && $5 == t { print "#" $1; exit }' "$tmp/issues")
    [ -z "$clash" ] || die "$f has no issue, and its title is that of the open issue $clash. Nothing was written."
    creates=$((creates + 1))
    echo "create - $f $i"
  else
    IFS=$'\t' read -r num _ _ _ was_t was_b <<< "$row"
    if [ "$was_t $was_b" = "$t64 $(b64 "$(cat "$tmp/$i.body")")" ]; then
      echo "same $num $f $i"
    else
      echo "update $num $f $i"
    fi
  fi
done < "$tmp/files" > "$tmp/plan"
[ "$creates" -le "$MAX_CREATE" ] \
  || die "it would create $creates issues, the limit is $MAX_CREATE. Nothing was written."
awk -F '\t' 'NR == FNR { file[$0] = 1; next } $2 == "OPEN" && $3 == "false" && !($4 in file) { print $1 }' \
  "$tmp/files" "$tmp/issues" > "$tmp/label"

updates=0 same=0 labels=0 epic=""
while read -r what num f i; do
  case "$what" in
    same) same=$((same + 1)) ;;
    update)
      updates=$((updates + 1))
      [ -n "$dry" ] || hub issue edit "$num" --title "$(cat "$tmp/$i.title")" --body-file "$tmp/$i.body" \
        || die "the call gh issue edit $num failed, for $f."
      ;;
    create)
      if [ -n "$dry" ]; then
        :
      elif [ "${f##*/}" = epic.md ]; then
        num=$(hub issue create --title "$(cat "$tmp/$i.title")" --body-file "$tmp/$i.body" --type Epic \
          | tail -n 1) || die "the call gh issue create failed, for $f."
      else
        num=$(hub issue create --title "$(cat "$tmp/$i.title")" --body-file "$tmp/$i.body" --type Task \
          --parent "$epic" | tail -n 1) || die "the call gh issue create failed, for $f."
      fi
      if [ -z "$dry" ]; then
        [[ "${num##*/}" =~ ^[0-9]+$ ]] || die "gh issue create printed '$num' and no issue number, for $f."
        num=${num##*/}
      fi
      ;;
  esac
  [ "${f##*/}" != epic.md ] || epic=$num
  if [ "$what" = same ]; then printf '%-7s #%s  %s\n' same "$num" "$f"; fi
  if [ "$what" = update ]; then printf '%s%-7s #%s  %s\n' "$dry" update "$num" "$f"; fi
  if [ "$what" = create ]; then printf '%s%-7s %s\n' "$dry" create "$f"; fi
done < "$tmp/plan"
while read -r num; do
  if [ -z "$dry" ] && [ "$labels" = 0 ]; then
    hub label create "$LABEL" --description "An open issue that no file in issues/ belongs to" \
      --color ededed --force > /dev/null || die "the call gh label create $LABEL failed."
  fi
  labels=$((labels + 1))
  [ -n "$dry" ] || hub issue edit "$num" --add-label "$LABEL" > /dev/null \
    || die "the call gh issue edit $num --add-label $LABEL failed."
  printf '%s%-7s #%s  %s\n' "$dry" label "$num" "$LABEL"
done < "$tmp/label"
echo "issue-sync: ${dry}create $creates, update $updates, label $labels, same $same"
