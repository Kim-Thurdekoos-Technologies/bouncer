#!/usr/bin/env bash
# Runs before Claude runs a shell command with the Bash tool. It refuses a command that holds
# gh issue create (or gh issue new). No agent files an issue by hand. An issue is written as a
# file in issues/ in a pull request. A job on GitHub will file it once that job is built;
# issues/README.md says where that stands.
#
# The rule is one pattern, not a parser. The quotes ' " ` and backslashes are taken out, and
# each run of blank space becomes one space. The text is refused when it holds the word gh
# (at the start, or after a space, / ; & | ( ) { } $ or =), then flags (a word that starts
# with -, with at most one word after it), then the word issue, then flags, then create or
# new, followed by the end or by a character that cannot go on a word. So it also refuses a
# command that only mentions the words, such as grep "gh issue create" or a commit message
# given with -m. That is accepted: such text goes in a file instead.
#
# It is an aid and not a lock. It sees only the Bash tool of a Claude session started in
# this repository. It does not see a variable in place of gh, gh api, a gh alias, a script
# that calls gh, another tool, or a session started elsewhere. The lock is the token in the
# sandbox, which has no right to write issues.
#
# Exit code: 0 allowed, 2 refused (Claude is shown the reason).
set -uo pipefail
export LC_ALL=C
input=$(cat)

deny() {
  echo "issue-guard: $*" >&2
  exit 2
}

# Like worktree-guard.sh, it refuses what it cannot read. Allowing would let every command
# through unseen. A refusal is loud and is fixed once.
command -v jq > /dev/null || deny "jq is not installed, so the guard cannot read the command."
printf '%s' "$input" | jq -e 'type == "object"' > /dev/null 2>&1 \
  || deny "the hook input is not JSON."
cmd=$(printf '%s' "$input" | jq -er '.tool_input.command | strings') \
  || deny "the hook input names no command."
# Bash deletes a backslash and the newline after it, but not after a doubled backslash or in
# a comment. So the pattern is tried on two readings: with each pair kept, and with each pair
# deleted. Either match refuses. A command that mixes both, a doubled backslash before one
# newline and a single one inside the word gh, gets through. \047 \042 \140 \134 are ' " ` and backslash.
flags='( -[^ ]*( [^ -][^ ]*)?)*'
pattern="(^|[ /;&|(){}\$=])gh$flags issue$flags (create|new)(\$|[^A-Za-z0-9_-])"
for raw in "$cmd" "${cmd//$'\\\n'/}"; do
  text=$(printf '%s' "$raw" | tr -d '\047\042\140\134' | tr -s '[:space:]' ' ')
  case "$text" in
    *issue*) ;;
    *) continue ;;
  esac
  if [[ $text =~ $pattern ]]; then
    echo "issue-guard: this command holds gh issue create or new, even if only as words in text." >&2
    echo "To mention them, put the text in a file and pass the file (git commit -F FILE). To file an issue, write it as a file in issues/ in a pull request. A job on GitHub will file it once that job is built; issues/README.md says where that stands." >&2
    exit 2
  fi
done
exit 0
