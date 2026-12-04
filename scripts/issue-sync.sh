#!/usr/bin/env bash
# Files the issue files in issues/ as issues on GitHub, and keeps their text up to date. The job
# .github/workflows/issues.yml runs it on GitHub, on main, after a merge, and when an issue is
# opened, edited, reopened or loses a label.
#
#   scripts/issue-sync.sh [--dry-run]   --dry-run prints what it would do and writes nothing
#
# In order, and nothing is written before step 5:
#   1. It runs scripts/issue-check.sh, and refuses when that fails.
#   2. It reads every issue. When 1000 come back, it refuses: it cannot know that it saw all.
#   3. It finds the issue of each file: the issue whose body ends with the line that names that
#      file. Bodies are compared with carriage returns removed and blank space at the end cut.
#      Any issue that ends with that line counts, whoever wrote it. A job runs this since
#      4 December 2026, and it still does not check the writer. Whether it should is not decided.
#      So a file whose issue is open must not be renamed or renumbered.
#   4. It refuses when two issues end with the line of one file, or when a file with no issue
#      has the title of an open issue, as a renamed file does. The message says the way out:
#      put the old name back, or close that issue and the next run files a new one. The limits
#      of scripts/issue-check.sh bound what one run can create: 2 epics and 20 slices.
#      When it is to create an issue, it reads the issue types, also in --dry-run, and refuses
#      when one it needs is missing: Epic for an epic.md, Task for a slice.
#   5. It creates each missing issue, the epic before its slices, and updates a title or a body
#      that differs.
#   6. It puts the label no-file on each open issue that belongs to no file, unless it has it.
#   7. It closes, as completed, the open issue of a slice when a commit that origin/main reaches
#      has a line that reads exactly "Closes-slice: <path of the slice file>". On GitHub the
#      job checks out main, so origin/main is the newest commit of main. It does not close an
#      issue that a person reopened, also in the run that the reopen starts, nor one this run
#      created. When there is no origin/main, the clone is shallow or git cannot read the
#      commits, it says that closes were not looked at, and goes on.
# The type and the parent are set only when an issue is created. When gh creates the issue and
# then fails to set them, a later run does not repair that.
# It closes only in step 7. It never reopens, deletes or comments, and never removes a label. It
# prints one line for each file, each label and each close, then a summary. With no issues/
# folder it does nothing.
#
# Every call to gh goes through hub(), so that scripts/tests/issue-sync.sh can put a stand-in in
# its place. A gh call that fails stops the run at once. Running it again is safe. On its first
# run on GitHub, on 4 December 2026, gh created the epic and then failed: there was no type Epic.
# The next run made the slices, but the epic kept no type. That is why it checks the types first.
#
# It needs jq, and refuses when jq is not installed. gh only fetches the list as JSON, and jq
# reads it, so the tests run the same jq program that runs on GitHub.
#
# Exit code: 0 done, 1 refused or failed, 64 wrong usage.
set -euo pipefail
export LC_ALL=C

MAX_ISSUES=1000
LABEL=no-file
# Step 7 reads the commits this ref reaches, so a run on a branch closes nothing for its work.
MAIN_REF=refs/remotes/origin/main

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
# nothing), the title and the compared body in base64, and the state reason.
# shellcheck disable=SC2016 # This is jq, and each $ in it is jq's.
hub issue list --state all --limit "$MAX_ISSUES" --json number,title,body,state,labels,stateReason > "$tmp/json" \
  || die "the call gh issue list failed. Nothing was written."
jq -r --arg label "$LABEL" --arg pre "$PRE" --arg post "$POST" '
  .[] | ((.body // "") | gsub("\r"; "") | sub("\\s+\\z"; "")) as $b
  | ($b | split("\n") | last // "") as $l
  | [.number, .state, any(.labels[]; .name == $label),
     (if ($l | startswith($pre) and endswith($post)) and ($l | length) > ($pre + $post | length)
      then $l[($pre | length):($l | length) - ($post | length)] else "" end),
     (.title | @base64), ($b | @base64), (.stateReason // "")] | @tsv' "$tmp/json" > "$tmp/issues" \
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
    clash=$(awk -F '\t' -v t="$t64" '$2 == "OPEN" && $5 == t { printf " #%s", $1 }' "$tmp/issues")
    if [ -n "$clash" ]; then
      printf '%s\n' "issue-sync: $f has no issue, and its title is that of open issue$clash. An issue belongs to its file by the file's path." \
        "Do not rename or renumber a file whose issue is open: put the old name back, or close that issue on GitHub and the next run files a new one. If another file gave up this title in the same change, change one title. Nothing was written." >&2
      exit 1
    fi
    creates=$((creates + 1))
    echo "create - $f $i"
  else
    IFS=$'\t' read -r num _ _ _ was_t was_b _ <<< "$row"
    if [ "$was_t $was_b" = "$t64 $(b64 "$(cat "$tmp/$i.body")")" ]; then
      echo "same $num $f $i"
    else
      echo "update $num $f $i"
    fi
  fi
done < "$tmp/files" > "$tmp/plan"
awk -F '\t' 'NR == FNR { file[$0] = 1; next } $2 == "OPEN" && $3 == "false" && !($4 in file) { print $1 }' \
  "$tmp/files" "$tmp/issues" > "$tmp/label"
need=$(awk '$1 == "create" { print ($3 ~ /\/epic\.md$/ ? "Epic" : "Task") }' "$tmp/plan" | sort -u)
if [ -n "$need" ]; then
  # shellcheck disable=SC2016 # This is GraphQL, and each $ in it is GraphQL's.
  hub api graphql -F owner='{owner}' -F name='{repo}' -f query='query($owner:String!,$name:String!){
    repository(owner:$owner,name:$name){issueTypes(first:50){nodes{name}}}}' > "$tmp/types" \
    || die "the call gh api graphql for the issue types failed. Nothing was written."
  have=$(jq -r '.data.repository.issueTypes.nodes[].name' "$tmp/types") \
    || die "jq could not read the issue types that gh api graphql gave. Nothing was written."
  for t in $need; do
    grep -qxF "$t" <<< "$have" || die "the issue type $t does not exist, and this run needs it." \
      "The types are: ${have//$'\n'/, }. Add one in the organisation's settings, under Planning, Issue types. Nothing was written."
  done
fi

# Step 7 is decided here, from the table read at the start, before anything is written. A
# commit that MAIN_REF reaches closes a slice when a line of its message reads exactly
# "Closes-slice: <path>". The message comes from outside, so a path counts only when it has the
# form of a slice file and is, letter for letter, one of the slices this run listed. Any other
# line is skipped without a word. "close" lines go to the file close, "kept" lines say why not.
# When git cannot tell which commits MAIN_REF reaches, no_close says why, and nothing is closed.
no_close="" so="so the script cannot tell which commits main holds"
if [ "$(git rev-parse --is-inside-work-tree 2> /dev/null)" != true ]; then
  no_close="this folder is not a git work tree, $so"
elif ! git rev-parse -q --verify "$MAIN_REF^{commit}" > /dev/null; then
  no_close="there is no origin/main here, $so"
elif [ "$(git rev-parse --is-shallow-repository 2> /dev/null)" != false ]; then
  no_close="the clone is shallow, $so"
elif ! git -c log.showSignature=false log -z --format='%H%n%B' -F --grep='Closes-slice: ' "$MAIN_REF" \
  > "$tmp/commits" 2> /dev/null; then
  no_close="git log failed, $so"
fi
: > "$tmp/named"
if [ -z "$no_close" ]; then
  while IFS= read -r -d '' commit; do
    hash=${commit%%$'\n'*}
    [[ "$hash" =~ ^[0-9a-f]{40,64}$ ]] || continue
    while IFS= read -r line; do
      p=${line#Closes-slice: }
      # The pattern follows NAME in scripts/issue-check.sh. The real guard is that the path
      # must be one of the slices this run listed.
      if [ "$p" != "$line" ] && [[ "$p" =~ ^issues/[a-z0-9][a-z0-9-]*/[0-9][0-9]-[a-z0-9][a-z0-9-]*\.md$ ]]; then
        printf '%s\t%s\n' "$p" "${hash:0:12}"
      fi
    done <<< "${commit#*$'\n'}"
  done < "$tmp/commits" > "$tmp/named"
fi
# The newest commit that names a slice comes first, and only it counts. A slice whose issue
# this run creates has no number yet, so the next run closes it.
awk -F '\t' 'FILENAME == ARGV[1] { split($0, w, " "); if (w[1] != "create") num[w[3]] = w[2]; next }
  FILENAME == ARGV[2] { state[$1] = $2; why[$1] = $7; next }
  ($1 in num) && !seen[$1]++ && state[num[$1]] == "OPEN" {
    n = num[$1]
    if (why[n] == "") print "close", n, $1, $2
    else if (tolower(why[n]) == "reopened") print "kept", n, $1, "reopened by a person, and a person closes it"
    else print "kept", n, $1, "its state reason " why[n] " is not understood, and a person closes it"
  }' "$tmp/plan" "$tmp/issues" "$tmp/named" > "$tmp/close"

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
closes=0
if [ -n "$no_close" ]; then
  closes="not read"
  echo "closes not looked at: $no_close."
fi
while read -r what num f why; do
  if [ "$what" = kept ]; then
    printf '%-7s #%s  %s  %s\n' kept "$num" "$f" "$why"
    continue
  fi
  closes=$((closes + 1))
  [ -n "$dry" ] || hub issue close "$num" --reason completed > /dev/null \
    || die "the call gh issue close $num failed, for $f."
  printf '%s%-7s #%s  %s  (commit %s)\n' "$dry" close "$num" "$f" "$why"
done < "$tmp/close"
echo "issue-sync: ${dry}create $creates, update $updates, label $labels, close $closes, same $same"
