#!/usr/bin/env bash
# Runs every guard test suite matching scripts/tests/guards-*.sh in sorted order.
# Any suite can also be run directly, for example: scripts/tests/guards-worktree.sh
#
# Exit code: 0 every suite passed, 1 at least one failed or none could be run.
set -uo pipefail
export LC_ALL=C

dir=$(cd "$(dirname "$0")" && pwd) || exit 1
shopt -s nullglob
suites=("$dir"/guards-*.sh)
shopt -u nullglob

if [ "${#suites[@]}" -eq 0 ]; then
  echo "guards: no guards-*.sh suites found in $dir" >&2
  echo "guards: FAIL"
  exit 1
fi

failed=0
for suite in "${suites[@]}"; do
  name=$(basename "$suite" .sh)
  if [ ! -f "$suite" ] || [ ! -x "$suite" ]; then
    echo "guards: $name is not an executable file ($suite)" >&2
    failed=1
    continue
  fi
  echo "=== $name ==="
  if ! "$suite"; then
    failed=1
  fi
done

if [ "$failed" = 0 ]; then
  echo "guards: PASS"
else
  echo "guards: FAIL"
fi
exit "$failed"
