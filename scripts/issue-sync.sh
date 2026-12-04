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
#      Any issue that ends with that line counts, whoever wrote it. Whether to check the writer
#      is to be decided before a job runs this.
#      A file with no issue by that line, for example a file that was renamed, takes the one
#      open issue that has its title and whose last line names a file that is gone. It keeps
#      the label no-file if it had it: a person removes that. A slice moved to another epic's
#      folder keeps its parent.
#   4. It refuses when two issues end with the line of one file, or when a file with no issue
#      has the title of any other open issue: more than one, one made by hand, or one that
#      belongs to another file. The limits of scripts/issue-check.sh bound what one run can
#      create: 2 epics and 20 slices.
#   5. It creates each missing issue, the epic before its slices, and updates a title or a body
#      that differs.
#   6. It puts the label no-file on each open issue that belongs to no file and was not taken
#      by one, unless it has it.
# The type and the parent are set only when an issue is created. When gh creates the issue and
# then fails to set them, a later run does not repair that.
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
# The last line of each body is PRE, the path of the file, then POST.
# shellcheck disable=SC2016 # The backticks are Markdown.
PRE='_This text is kept in `' POST='` on `main`. An edit made here is overwritten._'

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
jq -r --arg label "$LABEL" --arg pre "$PRE" --arg post "$POST" '
  .[] | ((.body // "") | gsub("\r"; "") | sub("\\s+\\z"; "")) as $b
  | ($b | split("\n") | last // "") as $l
  | [.number, .state, any(.labels[]; .name == $label),
     (if ($l | startswith($pre) and endswith($post))
      then $l[($pre | length):($l | length) - ($post | length)] else "" end),
     (.title | @base64), ($b | @base64)] | @tsv' "$tmp/json" > "$tmp/issues" \
  || die "jq could not read the list that gh issue list gave. Nothing was written."
[ "$(grep -c . "$tmp/issues")" -lt "$MAX_ISSUES" ] \
  || die "$MAX_ISSUES issues came back, the limit, so some may be missing. Nothing was written."
dup=$(awk -F '\t' '$4 != "" { n[$4]++; who[$4] = who[$4] " #" $1 }
  END { for (p in n) if (n[p] > 1) print p ":" who[p] }' "$tmp/issues" | sort | head -n 1)
[ -z "$dup" ] || die "the issues${dup#*:} all end with the line of ${dup%%:*}. Nothing was written."

# The plan: one line for each file, "what number path", the epic of a folder before its slices.
for d in issues/*/; do
  case "$d" in issues/_*) continue ;; esac
  for f in "$d"epic.md "$d"[0-9][0-9]-*.md; do if [ -f "$f" ]; then echo "$f"; fi; done
done > "$tmp/files"
creates=0 i=0
: > "$tmp/taken"
# shellcheck disable=SC2094 # It reads files and writes plan and taken, never the same file.
while read -r f; do
  i=$((i + 1))
  title=$(head -n 1 "$f")
  title=${title#\#}
  title=${title#"${title%%[![:space:]]*}"}
  printf '%s' "${title%"${title##*[![:space:]]}"}" > "$tmp/$i.title"
  rest=$(tail -n +2 "$f" | tr -d '\r' | sed '/[^[:space:]]/,$!d')
  printf '%s\n\n%s%s%s\n' "${rest%"${rest##*[![:space:]]}"}" "$PRE" "$f" "$POST" > "$tmp/$i.body"
  t64=$(b64 "$(cat "$tmp/$i.title")")
  row=$(awk -F '\t' -v p="$f" '$4 == p { print; exit }' "$tmp/issues")
  if [ -z "$row" ]; then
    # The open issues with this title, each as "number taken" when it belongs to a file, "number
    # gone" when its last line names a file that is gone, or "number hand" when it has no such
    # line. One that is gone, alone, is this file's: the file was renamed.
    match=$(awk -F '\t' -v t="$t64" 'NR == FNR { file[$0] = 1; next } $2 == "OPEN" && $5 == t {
      print $1, ($4 in file ? "taken" : $4 ~ /^issues\// ? "gone" : "hand") }' "$tmp/files" "$tmp/issues")
    if [ -z "$match" ]; then
      creates=$((creates + 1))
      echo "create - $f $i"
    elif [ "${match% gone}" = "${match%%[!0-9]*}" ]; then
      echo "${match% gone}" >> "$tmp/taken"
      echo "update ${match% gone} $f $i"
    else
      die "$f has no issue, and it has the title of the open issue$(printf '%s\n' "$match" | awk '{ printf " #%s", $1 }')." \
        "Rename the issue on GitHub, or change the title in the file. Nothing was written."
    fi
  else
    IFS=$'\t' read -r num _ _ _ was_t was_b <<< "$row"
    if [ "$was_t $was_b" = "$t64 $(b64 "$(cat "$tmp/$i.body")")" ]; then
      echo "same $num $f $i"
    else
      echo "update $num $f $i"
    fi
  fi
done < "$tmp/files" > "$tmp/plan"
# The open issues that belong to no file and were not taken by one, and have no label yet.
awk -F '\t' 'FILENAME == ARGV[1] { file[$0] = 1; next } FILENAME == ARGV[2] { taken[$0] = 1; next }
  $2 == "OPEN" && $3 == "false" && !($4 in file) && !($1 in taken) { print $1 }' \
  "$tmp/files" "$tmp/taken" "$tmp/issues" > "$tmp/label"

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
