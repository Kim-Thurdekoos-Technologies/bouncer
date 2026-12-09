# Shared by the scripts/tests/guards-*.sh suites. Source it, do not run it.
# Its name intentionally does not match guards-*.sh so scripts/tests/guards.sh does not run it.
#
#   init_guard_repo   commits the temp repo, pushes main to origin, and adds worktrees one, two, one-b
#   make_nojq         builds $tmp/nojq holding only sh, bash and cat
#   agy_decision      runs an Antigravity hook command from DIR (default: $one/.agents) and checks JSON decision
#   agy_nojq          runs an Antigravity hook command with PATH=$tmp/nojq and checks JSON with a jq expression
#   agy_edit_payload  builds an Antigravity PreToolUse payload for edit_file or write_file
# shellcheck source=scripts/tests/lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

init_guard_repo() {
  git add -A \
    && git commit -q -m "first" \
    && git remote add origin "$remote" \
    && git push -q origin main || exit 1
  one="$repo/.claude/worktrees/one"
  two="$repo/.claude/worktrees/two"
  git worktree add -q -b one "$one" \
    && git worktree add -q -b two "$two" \
    && git worktree add -q -b one-b "$one-b" || exit 1
}

make_nojq() {
  local t
  mkdir -p "$tmp/nojq"
  for t in sh bash cat git dirname; do
    ln -sf "$(command -v "$t")" "$tmp/nojq/$t"
  done
}

# Helpers run via sh -c from DIR (default: worktree one's .agents/), matching Antigravity's hook execution.
agy_decision() {
  local want=$1 what=$2 cmd=$3 payload=$4 dir=${5:-$one/.agents} out rc
  out=$(cd "$dir" && printf '%s' "$payload" | sh -c "$cmd")
  rc=$?
  printf '%s\n' "$out" > "$tmp/out"
  if [ "$rc" = 0 ] && printf '%s' "$out" | jq -se --arg w "$want" \
    'length == 1 and (.[0] | type == "object" and .decision == $w and (if ($w == "deny" or $w == "continue") then (.reason | type == "string" and length > 0) else true end))' > /dev/null 2>&1; then
    echo "  ok    $what"
  else
    failed=1
    echo "  FAIL  $what: exit $rc, output $out (wanted decision $want)"
  fi
}

agy_nojq() {
  local want=$1 what=$2 cmd=$3 expr=$4 out rc
  out=$(cd "$one/.agents" && env PATH="$tmp/nojq" sh -c "$cmd" < /dev/null)
  rc=$?
  if [ "$rc" = 0 ] && printf '%s' "$out" | jq -e --arg w "$want" "$expr" > /dev/null 2>&1; then
    echo "  ok    $what"
  else
    failed=1
    echo "  FAIL  $what: exit $rc, output $out"
  fi
}

agy_edit_payload() {
  jq -n --arg t "$1" --arg f "$2" --arg c "$3" --arg w "${4:-$3}" \
    '{hookEventName: "PreToolUse", cwd: $c, workspacePaths: [$w], toolCall: {id: "t1", name: $t, args: {Path: $f}}}'
}
