#!/usr/bin/env bash
# Collects what a merge review is allowed to rest on: the exact change, and the raw output of
# every check that was run against it. It judges nothing. The reviewer does that.
#
#   scripts/review-evidence.sh [BASE]
#
# BASE is the commit the change will be merged onto. Left out, it is the point where this
# branch left main. The change is everything between BASE and the files as they are now,
# committed or not.
#
# Everything is written to .bouncer-dev/review/<tree>/ and the path is printed at the end.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)"

empty_tree=4b825dc642cb6eb9a060e54bf8d69288fbee4904
base=${1:-}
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
ci_result=$(cat ".bouncer-dev/ci/$tree/result" 2>/dev/null || echo NONE)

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
  echo "| Checks | $ci_result, exit $ci_code (\`.bouncer-dev/ci/$tree/\`) |"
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
    echo "The run that judged this tree. Each step's output is in \`.bouncer-dev/ci/$tree/<step>.log\`."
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
