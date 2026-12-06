#!/usr/bin/env bash
# Antigravity PreToolUse adapter for .claude/hooks/review-guard.py.
set -uo pipefail
if ! command -v python3 > /dev/null 2>&1; then
  printf '{"decision":"deny","reason":"review-guard: python3 is not installed."}\n'
  exit 0
fi
script_dir=${0%/*}
repo_root=$(cd "$script_dir/../.." && pwd) \
  || { printf '{"decision":"deny","reason":"review-guard: could not locate repository root."}\n'; exit 0; }
delegate="$repo_root/.claude/hooks/review-guard.py"
if [ ! -x "$delegate" ]; then
  printf '{"decision":"deny","reason":"review-guard: %s is missing or not executable."}\n' "$delegate"
  exit 0
fi
exec python3 -B "$delegate" --antigravity
