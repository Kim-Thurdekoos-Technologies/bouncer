#!/usr/bin/env bash
# Records that a named test was seen failing before the code was written ("red"), and passing
# after it ("green").
#
#   scripts/redgreen.sh red TEST FILE   run the one test TEST, which is in FILE, and record a
#                                       red when exactly one test ran and it failed
#   scripts/redgreen.sh green TEST      run it again, and add a green when it passes, FILE is
#                                       as it was at red, and the tree hash is a new one
#   scripts/redgreen.sh list            each recorded test: "red only" or "red then green"
#
# It is an aid and a record for the builder. It is not a lock and it is not proof: the builder
# can write the folder that holds the record, and can put any program named cargo on PATH.
#
# TEST is the whole name that `cargo nextest list` prints after the binary, such as
# tests::adds. The test is run with the words that scripts/ci.sh uses, and a filter that
# matches the name exactly. The result is taken from the exit code of cargo nextest (0 passed,
# 100 a test failed, 4 no test ran, 101 the build failed) and from the counts in the JUnit
# report that the ci profile in .config/nextest.toml writes. The printed summary is never read.
#
# The record is one file for each test in .bouncer-dev/redgreen/, named by the SHA-256 of the
# test's name. A line holds: red or green, the time, the tree hash (scripts/tree-hash.sh), the
# SHA-256 of FILE, FILE and TEST, with a tab between them. A line is added by writing the whole
# file under another name and moving it into place. A new red after a green starts again.
#
# Every call to cargo goes through tool(), so that scripts/tests/redgreen.sh can put a
# stand-in in its place. It runs on bash 3.2 too.
#
# Exit code: 0 recorded or listed, 1 refused or failed, 64 wrong usage.
set -euo pipefail

die() {
  echo "redgreen: $*" >&2
  exit 1
}
usage() {
  echo "usage: scripts/redgreen.sh red TEST FILE   record that TEST, which is in FILE, fails"
  echo "       scripts/redgreen.sh green TEST      record that it passes now, with FILE unchanged"
  echo "       scripts/redgreen.sh list            each recorded test and its state"
  echo "An aid and a record for the builder. It is not a lock and it is not proof: the builder"
  echo "can write .bouncer-dev/redgreen/, where the record is kept."
  exit "$1"
}

tool() { cargo "$@"; }
sha() { if command -v sha256sum > /dev/null; then sha256sum; else shasum -a 256; fi | cut -d ' ' -f 1; }

# attr NAME: the number in that attribute of the root element of the report, or nothing.
attr() {
  [ ! -f "$report" ] || sed -n "/^<testsuites /{s/.* $1=\"\([0-9][0-9]*\)\".*/\1/p;q;}" "$report"
}

# Runs the one test $name and sets result to passed or failed. Refuses when the run was
# neither: no test ran, more than one ran, nothing was built, or the outcome is not known.
run_one() {
  local target filter code=0 tests failures errors
  target=$(tool metadata --format-version 1 --no-deps \
    | sed -n 's/.*"target_directory":"\([^"]*\)".*/\1/p') && [ -n "$target" ] \
    || die "cargo metadata did not say where the target folder is."
  report="$target/nextest/ci/junit.xml"
  rm -f "$report"
  filter="test(=$(printf '%s' "$name" | sed 's/[\\),]/\\&/g'))"
  tool nextest run --workspace --locked --profile ci -E "$filter" >&2 || code=$?
  tests=$(attr tests) failures=$(attr failures) errors=$(attr errors)
  case "$code $tests $failures $errors" in
    "0 1 0 0") result=passed; return ;;
    "100 1 1 0") result=failed; return ;;
    "4 "* | "0 0 0 0")
      die "no test named exactly \"$name\" ran. A name that matches nothing is not a red and" \
        "not a green. Give the whole name, as \`cargo nextest list\` prints it. Nothing was recorded."
      ;;
    "101 "*)
      die "the build failed before any test ran (cargo nextest exit code 101). A compile error" \
        "is not a red, and not a green. For a red, add just enough code for the test to" \
        "compile and fail, then run red again. Nothing was recorded."
      ;;
  esac
  [ "${tests:-0}" -le 1 ] || die "$tests tests named \"$name\" ran, and exactly one must." \
    "Give the test a name that no other test in the workspace has. Nothing was recorded."
  die "cargo nextest ended with exit code $code, and its report $report does not show one test" \
    "that passed or one that failed (tests \"$tests\", failures \"$failures\", errors" \
    "\"$errors\"). This tool does not guess. Nothing was recorded."
}

# add KIND TREE HASH FILE: the record with one more line, written whole and moved into place.
add() {
  mkdir -p "$dir"
  {
    [ ! -f "$rec" ] || cat "$rec"
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$1" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$2" "$3" "$4" "$name"
  } > "$dir/.new-$$"
  mv "$dir/.new-$$" "$rec"
}

cmd_red() {
  local file=$1 root tree hash
  case "$file" in /*) ;; *) file="$start/$file" ;; esac
  [ -f "$file" ] || die "there is no file $file. Name the file that holds the test."
  file=$(cd "$(dirname "$file")" && pwd -P)/$(basename "$file")
  root=$(pwd -P)
  case "$file" in
    *[[:cntrl:]]*) die "the path of the file may not hold a control character." ;;
    "$root"/*) file=${file#"$root"/} ;;
    *) die "the file $file is outside this repository." ;;
  esac
  tree=$(scripts/tree-hash.sh)
  hash=$(sha < "$file")
  run_one
  [ "$result" = failed ] || die "the test \"$name\" passes already, so this is not a red." \
    "A test must be seen failing before the code is written. Nothing was recorded."
  add red "$tree" "$hash" "$file"
  echo "RED $name"
}

cmd_green() {
  local red tree hash file now now_tree
  red=$(grep "^red$tab" "$rec" 2> /dev/null | tail -n 1) || true
  [ -n "$red" ] \
    || die "there is no red on record for \"$name\". Run red first, before the code is written."
  IFS=$tab read -r _ _ tree hash file _ <<< "$red"
  [ -f "$file" ] || die "the test file $file, named at red, is not there now."
  now=$(sha < "$file")
  [ "$now" = "$hash" ] || die "the test file $file changed after the red. Its SHA-256 was $hash" \
    "at red and is $now now. A green from a changed test is not recorded. If the test had to" \
    "change, run red again."
  now_tree=$(scripts/tree-hash.sh)
  [ "$now_tree" != "$tree" ] || die "the tree hash is $tree, as it was at red. Nothing was" \
    "changed, so nothing was made green."
  run_one
  [ "$result" = passed ] || die "the test \"$name\" still fails. Nothing was recorded."
  add green "$now_tree" "$now" "$file"
  echo "GREEN $name"
}

cmd_list() {
  local f
  for f in "$dir"/*; do
    [ ! -f "$f" ] || tail -n 1 "$f" | awk -F '\t' \
      '{ printf "%-14s  %s\n", ($1 == "green" ? "red then green" : "red only"), $6 }'
  done
}

start=$PWD
cd "$(git rev-parse --show-toplevel)"
dir=.bouncer-dev/redgreen
tab=$(printf '\t')
cmd=${1:-}
name=${2:-}
case "$cmd $#" in
  "red 3" | "green 2") ;;
  "list 1") cmd_list; exit ;;
  "help 1" | "-h 1" | "--help 1") usage 0 ;;
  *) usage 64 >&2 ;;
esac
case "$name" in
  "" | *[[:cntrl:]]*) die "a test name may not be empty or hold a tab or a line break." ;;
esac
rec="$dir/$(printf '%s' "$name" | sha)"
if [ "$cmd" = red ]; then cmd_red "$3"; else cmd_green; fi
