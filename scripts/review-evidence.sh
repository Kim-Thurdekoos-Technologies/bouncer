#!/usr/bin/env bash
# Collects what a merge review is allowed to rest on: the exact change, and the raw output of
# every check that was run against it. It judges nothing. The reviewer does that.
#
#   scripts/review-evidence.sh [--allow-extra-round] [BASE]
#
# BASE is the commit the change will be merged onto. Left out, it is the point where this
# branch left main. The change is everything between BASE and the files as they are now,
# committed or not. At most two distinct trees are reviewed per branch unless Mia approves
# an extra round (`--allow-extra-round`).
#
# Everything is written to .bouncer-dev/review/<tree>/ and the path is printed at the end.
# Exit code: 0 done, 3 files changed mid-run, 4 round cap reached, 64 usage, 70 tree-hash failed.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 70

allow_extra=0; base=""
for arg in "$@"; do
  case "$arg" in
    --allow-extra-round) allow_extra=1 ;;
    --*) echo "usage: scripts/review-evidence.sh [--allow-extra-round] [BASE]" >&2; exit 64 ;;
    *) [ -z "$base" ] || { echo "usage: scripts/review-evidence.sh [--allow-extra-round] [BASE]" >&2; exit 64; }; base=$arg ;;
  esac
done

empty_tree=4b825dc642cb6eb9a060e54bf8d69288fbee4904
if [ -z "$base" ]; then
  if git rev-parse -q --verify origin/main > /dev/null; then
    base=$(git merge-base origin/main HEAD)
  elif git rev-parse -q --verify main > /dev/null && git rev-parse -q --verify HEAD > /dev/null; then
    base=$(git merge-base main HEAD)
  else
    base=$empty_tree
  fi
fi
if ! git rev-parse -q --verify "$base^{tree}" > /dev/null; then
  echo "review-evidence: '$base' is not a commit or a tree." >&2
  exit 64
fi
base=$(git rev-parse "$base")

tree=$(scripts/tree-hash.sh) || exit 70

max_rounds=2
branch=$(git symbolic-ref -q --short HEAD 2> /dev/null || echo detached)
rounds_file=".bouncer-dev/review/rounds/$(printf '%s' "$branch" | tr -c 'A-Za-z0-9._-' '_').txt"
round_count=0; existing_round=0
if [ -f "$rounds_file" ]; then
  round_count=$(grep -c '^[0-9a-f]\{40\}$' "$rounds_file" || true)
  existing_round=$(awk -v t="$tree" '/^[0-9a-f]{40}$/ { n++; if ($0 == t) { print n; exit } }' "$rounds_file")
  [ -n "$existing_round" ] || existing_round=0
fi
if [ "$existing_round" -gt 0 ]; then
  round_num=$existing_round
elif [ "$round_count" -ge "$max_rounds" ] && [ "$allow_extra" = 0 ]; then
  echo "review-evidence: branch '$branch' already used $round_count/$max_rounds review rounds ($(tr '\n' ' ' < "$rounds_file" | sed 's/ $//'))." >&2
  echo "Stop after $max_rounds rounds and escalate to Mia, or rerun with --allow-extra-round only after Mia approves." >&2
  exit 4
else
  round_num=$((round_count + 1))
fi

out=".bouncer-dev/review/$tree"
rm -rf "$out"
mkdir -p "$out"

git diff "$base" "$tree" > "$out/change.diff"
git diff --stat "$base" "$tree" > "$out/change.stat"
git diff --name-only "$base" "$tree" > "$out/files.txt"
# Lines added and removed, leaving out the lock file, which no person writes.
lines=$(git diff --numstat "$base" "$tree" -- . ':(exclude)Cargo.lock' \
  | awk '{ if ($1 != "-") n += $1 + $2 } END { print n + 0 }')

echo "review-evidence: running the checks"
scripts/ci.sh > "$out/ci.txt" 2>&1
ci_code=$?
ci_result=$(cat ".bouncer-dev/ci/$tree/result" 2> /dev/null || echo NONE)

advisories="not run (no dependency file changed)"
if grep -qE '(^|/)Cargo\.(toml|lock)$|^deny\.toml$' "$out/files.txt"; then
  echo "review-evidence: a dependency file changed, checking advisories"
  cargo deny check advisories > "$out/advisories.log" 2>&1
  advisories="exit $? ($out/advisories.log)"
fi

mutants="not run (no Rust source changed)"
if grep -qE '\.rs$' "$out/files.txt"; then
  if [ "$ci_result" != PASS ]; then
    mutants="not run (the checks did not pass)"
  elif command -v cargo-mutants > /dev/null; then
    echo "review-evidence: breaking the changed lines on purpose, to see whether a test notices"
    cargo mutants --in-diff "$out/change.diff" --output "$out" --no-times > "$out/mutants.log" 2>&1
    mutants="exit $? ($out/mutants.log, $out/mutants.out/)"
  else
    mutants="not run (cargo-mutants is not installed. Run: just setup)"
  fi
fi

if [ "$(scripts/tree-hash.sh)" != "$tree" ]; then
  echo "review-evidence: the files changed while the evidence was collected. Run it again." >&2
  rm -rf "$out"
  exit 3
fi

if [ -d ".bouncer-dev/ci/$tree" ]; then
  mkdir -p "$out/ci-logs"
  cp -f ".bouncer-dev/ci/$tree"/*.log ".bouncer-dev/ci/$tree/steps.tsv" ".bouncer-dev/ci/$tree/result" "$out/ci-logs/" 2> /dev/null || true
fi

review_scope="none (nothing changed)"
if [ -s "$out/files.txt" ]; then
  if awk '!/\.[mM][dD]$/ { bad = 1; exit } END { exit bad }' "$out/files.txt"; then
    review_scope="docs-only (1 combined reviewer, max $max_rounds rounds)"
  else
    review_scope="code/config (up to 4 lenses, max $max_rounds rounds)"
  fi
fi

round_label="not counted (checks did not pass)"
if [ "$ci_result" = PASS ] && [ ! -s "$out/files.txt" ]; then
  round_label="not counted (nothing changed)"
elif [ "$ci_result" = PASS ]; then
  if [ "$existing_round" = 0 ]; then
    mkdir -p "$(dirname "$rounds_file")"
    printf '%s\n' "$tree" >> "$rounds_file"
  fi
  round_label="$round_num of $max_rounds"
  [ "$round_num" -le "$max_rounds" ] || round_label="$round_label (extra round approved)"
fi

{
  echo "# Evidence for a merge review"
  echo
  echo "| | |"
  echo "|---|---|"
  echo "| Tree judged | \`$tree\` |"
  echo "| Base | \`$base\` |"
  echo "| HEAD | \`$(git rev-parse -q --verify HEAD || echo "no commit yet")\` |"
  echo "| Files changed | $(wc -l < "$out/files.txt" | tr -d ' ') |"
  echo "| Lines added and removed, without Cargo.lock | $lines |"
  echo "| Review scope | $review_scope |"
  echo "| Review round | $round_label |"
  echo "| Checks | $ci_result, exit $ci_code (\`$out/ci-logs/\`) |"
  echo "| Advisories | $advisories |"
  echo "| Mutants | $mutants |"
  echo
  echo "## Checks, step by step"
  echo
  echo '```'
  cat "$out/ci.txt"
  echo '```'
  if [ -f ".bouncer-dev/ci/$tree/steps.tsv" ]; then
    echo
    echo "The run that judged this tree. Each step's output is in \`$out/ci-logs/<step>.log\`."
    echo
    echo "| Step | Exit code | Seconds | Command |"
    echo "|---|---|---|---|"
    while IFS=$'\t' read -r name code secs cmd; do
      echo "| $name | $code | $secs | \`$cmd\` |"
    done < ".bouncer-dev/ci/$tree/steps.tsv"
  fi
  if [ -f "$out/mutants.log" ]; then
    echo
    echo "## Mutants"
    echo
    echo "cargo-mutants exit codes: 0 every mutant was caught, 2 a mutant was missed, 3 a test"
    echo "timed out, 4 the tests fail without any mutant."
    echo
    echo '```'
    tail -n 30 "$out/mutants.log"
    echo '```'
  fi
  echo
  echo "## Files"
  echo
  echo '```'
  cat "$out/change.stat"
  echo '```'
} > "$out/evidence.md"

cat "$out/evidence.md"
echo
echo "review-evidence: written to $out/"
