#!/usr/bin/env bash
# Tests unified .claude/hooks/review-guard.py (caps-only, scoped to review subagents) and
# scripts/review-evidence.sh round caps.
# Runs in a temporary repository made by scripts/tests/guard-helpers.sh.
#
# Exit code: 0 every test passed, 1 at least one did not.
set -uo pipefail
# shellcheck source=scripts/tests/guard-helpers.sh
. "$(dirname "$0")/guard-helpers.sh"

init_guard_repo
make_nojq

echo "review-guard hooks and review-evidence round cap"
agy_rev=$(jq -er '."bouncer-guards".PreToolUse[] | select(.matcher == "invoke_subagent") | .hooks[0].command' "$repo/.agents/hooks.json")
export BOUNCER_REVIEW_GUARD_STATE_DIR="$tmp/rev-state"
t1="1111111111111111111111111111111111111111"
t2="2222222222222222222222222222222222222222"
t3="3333333333333333333333333333333333333333"
for t in "$t1" "$t2" "$t3"; do
  mkdir -p "$one/.bouncer-dev/review/$t"
  printf 'scripts/tool.sh\ndocs/a.md\n' > "$one/.bouncer-dev/review/$t/files.txt"
  printf '| Tree judged | `%s` |\n' "$t" > "$one/.bouncer-dev/review/$t/evidence.md"
done
mkdir -p "$two/.bouncer-dev/review/$t1"
printf 'README.md\ndocs/guide.md\n' > "$two/.bouncer-dev/review/$t1/files.txt"
agy_sub() {
  jq -n --arg id "$1" --arg tn "$2" --arg role "$3" --arg p "$4" --arg m "${5:-inherit}" --arg c "${6:-root1}" --arg r "${7:-root1}" --arg w "${8:-$one}" \
    '{hookEventName: "PreToolUse", conversationId: $c, rootConversationId: $r, cwd: $w, workspacePaths: [$w], toolCall: {id: $id, name: "invoke_subagent", args: {TypeName: $tn, Role: $role, Model: $m, Prompt: $p}}}'
}
for i in 1 2 3 4; do
  agy_decision allow "code PR round 1 lens $i allowed (40-hex dir)" "$agy_rev" "$(agy_sub "r1-$i" merge-lens "Lens $i" "Evidence folder: $one/.bouncer-dev/review/$t1")"
done
cp "$tmp/out" "$tmp/r1.json"
check 0 "caps-only review-guard does not rewrite inherit model" jq -e 'has("overwrite") | not' "$tmp/r1.json"
agy_decision allow "replaying same toolCall.id is idempotent" "$agy_rev" "$(agy_sub "r1-1" merge-lens "Lens 1" "Evidence folder: $one/.bouncer-dev/review/$t1")"
agy_decision deny "5th lens in round 1 is refused" "$agy_rev" "$(agy_sub "r1-5" merge-lens "Lens 5" "Evidence folder: $one/.bouncer-dev/review/$t1")"
says "per-round limit"
for i in 1 2 3 4; do
  agy_decision allow "refuter $i uses separate refuters bucket" "$agy_rev" "$(agy_sub "rf-$i" merge-refuter "Check $i" "Evidence folder: $one/.bouncer-dev/review/$t1")"
done
agy_decision deny "5th refuter in round 1 is refused" "$agy_rev" "$(agy_sub "rf-5" self "Check 5" "**REFUTED** Evidence folder: $one/.bouncer-dev/review/$t1")"
agy_decision allow "code PR round 2 allowed with explicit pro model preserved" "$agy_rev" "$(agy_sub "r2-1" merge-lens "Lens 1" "Evidence folder: .bouncer-dev/review/$t2" pro)"
cp "$tmp/out" "$tmp/rev.json"
check 0 "explicit pro model is not overwritten" jq -e 'has("overwrite") | not' "$tmp/rev.json"
agy_decision deny "code PR round 3 refused on 3rd 40-hex tree" "$agy_rev" "$(agy_sub "r3-1" merge-lens "Lens 1" "Evidence folder: $one/.bouncer-dev/review/$t3")"
says "2/2 blind review rounds"
printf '| Review round | 3 of 2 (extra round approved) |\n' >> "$one/.bouncer-dev/review/$t3/evidence.md"
agy_decision allow "Mia-approved extra round in evidence.md is allowed" "$agy_rev" "$(agy_sub "r3-ok" merge-lens "Lens 1" "Evidence folder: $one/.bouncer-dev/review/$t3")"
agy_decision allow "docs-only PR allows 1 reviewer" "$agy_rev" "$(agy_sub "d1-1" merge-lens "Reviewer" "Evidence folder: $two/.bouncer-dev/review/$t1" inherit root1 root1 "$two")"
agy_decision deny "docs-only PR refuses 2nd lens" "$agy_rev" "$(agy_sub "d1-2" merge-lens "Lens 2" "Evidence folder: $two/.bouncer-dev/review/$t1" inherit root1 root1 "$two")"
says "Markdown files"
agy_decision deny "research with Evidence folder anchor cannot bypass docs-only review cap" \
  "$agy_rev" "$(agy_sub "d1-3" research "Combined Reviewer" "Evidence folder: $two/.bouncer-dev/review/$t1" inherit root1 root1 "$two")"
says "Markdown files"
agy_decision allow "research mentioning merge-lens, merge-refuter, and .bouncer-dev/review/ is not misclassified" \
  "$agy_rev" "$(agy_sub "nr-1" research "Codebase Explorer" "Audit merge-lens, merge-refuter, and .bouncer-dev/review/ docs" inherit root1 root1 "$two")"
cp "$tmp/out" "$tmp/nr.json"
check 0 "non-review subagent has no model overwrite" jq -e 'has("overwrite") | not' "$tmp/nr.json"
agy_decision deny "dot-dot evidence escape is refused" "$agy_rev" "$(agy_sub "esc-1" merge-lens "Lens" "Evidence folder: $one/.bouncer-dev/review/.." flash esc esc "$one")"
says "invalid evidence folder"
agy_decision deny "outside-workspace evidence folder is refused" "$agy_rev" "$(agy_sub "esc-2" merge-lens "Lens" "Evidence folder: $two/.bouncer-dev/review/$t1" flash esc esc "$one")"
says "outside the workspace"
agy_decision deny "nested subagent is refused" "$agy_rev" "$(agy_sub "n1" research "Helper" "hi" flash child1 root1)"
says "nested subagents"
BOUNCER_MAX_SESSION_SUBAGENTS=1 agy_decision allow "non-review subagent does not consume session review cap" "$agy_rev" "$(agy_sub "cap-nr1" research "Explorer" "read merge-lens docs" pro capc capc)"
BOUNCER_MAX_SESSION_SUBAGENTS=1 agy_decision allow "second non-review subagent still allowed under review cap 1" "$agy_rev" "$(agy_sub "cap-nr2" research "Explorer" "read .bouncer-dev/review/" pro capc capc)"
BOUNCER_MAX_SESSION_SUBAGENTS=1 agy_decision allow "first review subagent allowed under review cap 1" "$agy_rev" "$(agy_sub "cap-r1" merge-lens "Lens 1" "Evidence folder: $one/.bouncer-dev/review/$t1" pro capc capc)"
BOUNCER_MAX_SESSION_SUBAGENTS=1 agy_decision deny "second review subagent hits review cap 1" "$agy_rev" "$(agy_sub "cap-r2" merge-lens "Lens 2" "Evidence folder: $one/.bouncer-dev/review/$t1" pro capc capc)"
says "session review subagent limit"
BOUNCER_MAX_SESSION_SUBAGENTS=1 agy_decision allow "non-review subagent still allowed after review cap reached" "$agy_rev" "$(agy_sub "cap-nr3" research "Explorer" "read docs" pro capc capc)"
agy_decision deny "malformed review-guard JSON is refused" "$agy_rev" "not json"
agy_nojq deny "review-guard refuses with valid JSON when python3 is missing" "$agy_rev" '.decision == $w and (.reason | contains("python3"))'
claude_rev() {
  jq -n --arg id "$1" --arg t "$2" --arg c "$one" '{session_id: "c1", tool_use_id: $id, cwd: $c, tool_input: {subagent_type: "merge-lens", description: "Lens", prompt: ("Tree hash: " + $t)}}' \
    | "$repo/.claude/hooks/review-guard.py" --claude
}
check 0 "Claude review-guard allows rounds 1-2" sh -c "$(declare -f claude_rev); repo='$repo'; one='$one'; claude_rev cu1 '$t1' && claude_rev cu2 '$t2'"
check 2 "Claude review-guard refuses round 3" claude_rev "cu3" "$t3"
says "2/2 blind review rounds"
check 2 "Claude review-guard refuses malformed JSON" sh -c "echo 'not json' | '$repo/.claude/hooks/review-guard.py' --claude"
unset BOUNCER_REVIEW_GUARD_STATE_DIR

rev_wt="$repo/.claude/worktrees/revcap"
git worktree add -q -b revcap "$rev_wt"
cat > "$rev_wt/scripts/ci.sh" << 'EOF'
#!/usr/bin/env bash
tree=$(scripts/tree-hash.sh); mkdir -p ".bouncer-dev/ci/$tree"
printf 'PASS\n' > ".bouncer-dev/ci/$tree/result"; printf 'stub\t0\t0\ttrue\n' > ".bouncer-dev/ci/$tree/steps.tsv"
printf 'stub ok\n' > ".bouncer-dev/ci/$tree/stub.log"; echo "ci: PASS  tree $tree"
EOF
chmod +x "$rev_wt/scripts/ci.sh" && git -C "$rev_wt" add scripts/ci.sh && git -C "$rev_wt" commit -q -m "stub ci"
rev_base=$(git -C "$rev_wt" rev-parse HEAD)
printf 'hello\n' > "$rev_wt/notes.md"
check 0 "review-evidence round 1 passes on docs-only diff" bash -c "cd '$rev_wt' && scripts/review-evidence.sh '$rev_base'"
says "docs-only (1 combined reviewer, max 2 rounds)"
says "1 of 2"
rt1=$(cd "$rev_wt" && scripts/tree-hash.sh)
check 0 "review-evidence copies CI logs into evidence folder" test -f "$rev_wt/.bouncer-dev/review/$rt1/ci-logs/stub.log"
check 0 "re-running review-evidence on same tree stays round 1" bash -c "cd '$rev_wt' && scripts/review-evidence.sh '$rev_base'"
says "1 of 2"
printf '#!/usr/bin/env bash\necho ok\n' > "$rev_wt/tool.sh"
check 0 "review-evidence round 2 passes on code diff" bash -c "cd '$rev_wt' && scripts/review-evidence.sh '$rev_base'"
says "code/config (up to 4 lenses, max 2 rounds)"
says "2 of 2"
printf '# change 3\n' >> "$rev_wt/tool.sh"
check 4 "review-evidence refuses round 3 by default" bash -c "cd '$rev_wt' && scripts/review-evidence.sh '$rev_base'"
says "already used 2/2 review rounds"
check 0 "review-evidence allows extra round with --allow-extra-round" bash -c "cd '$rev_wt' && scripts/review-evidence.sh --allow-extra-round '$rev_base'"
says "3 of 2 (extra round approved)"
check 64 "review-evidence rejects unknown option" bash -c "cd '$rev_wt' && scripts/review-evidence.sh --bogus"

finish guards-review
