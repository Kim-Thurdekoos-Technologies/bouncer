#!/usr/bin/env bash
# Runs before Claude runs a shell command with the Bash tool. It refuses a command that would
# run gh issue create (or its other name, gh issue new). No agent files an issue by hand. An
# issue is written as a file in issues/ in a pull request, and a job on GitHub files it.
#
# "Would run" means: after quotes are taken off, a simple command's first word is gh, and its
# first two words that are not flags are issue and create (or new). Before that word it skips
# NAME=value, command, env, exec, nohup, time, sudo, xargs, nice, "{", "(", "!", if, then,
# do and the like, and flags. A flag -R or --repo takes the next word with it. It looks
# after ; & | && || and newlines, inside $( ) and backticks (also within double quotes), and
# inside the text given to bash -c, sh -c and eval.
#
# It allows a command that only mentions the words: an argument in quotes (grep "gh issue
# create"), a comment, and anything given to echo, printf, grep or rg.
#
# It refuses, and says that it cannot tell, when the words gh, issue and create appear as
# separate words after some other first word (timeout 9 gh, find -exec gh), after a first word
# that is a variable ("$GH" issue create), in a command with a here-document, or in a
# command whose quotes or brackets do not close.
#
# It is an aid and not a lock. It sees only the Bash tool (and Monitor) of a Claude session
# started in this repository. It does not see a script that calls gh, another tool, gh api,
# a gh alias, or a session started elsewhere. The lock is the token in the sandbox, which
# has no right to write issues.
#
# Exit code: 0 allowed, 2 refused (Claude is shown the reason).
set -uo pipefail
export LC_ALL=C
input=$(cat)

instead="Write the issue as a file in issues/ in a pull request; a job on GitHub files it."
deny() {
  printf 'issue-guard: %s\n%s\n' "$*" "$instead" >&2
  exit 2
}

# Like worktree-guard.sh, it refuses what it cannot read. Allowing would let any command
# through unseen; a refusal is loud and is fixed once.
command -v jq > /dev/null || deny "jq is not installed, so the guard cannot read the command."
printf '%s' "$input" | jq -e 'type == "object"' > /dev/null 2>&1 \
  || deny "the hook input is not JSON."
cmd=$(printf '%s' "$input" | jq -er '.tool_input.command | strings') \
  || deny "the hook input names no command."
case "$cmd" in
  *issue*) ;;
  *) exit 0 ;;
esac

verdict=""   # "runs" when a command runs gh issue create, "unsure" when it cannot tell
broken=0     # 1 when a quote or bracket does not close
heredoc=0    # 1 when the command has a here-document

# judge WORD...: one simple command, its words with the quotes taken off.
judge() {
  local a="" b="" seen=""
  while [ $# -gt 0 ]; do
    case "$1" in
      [A-Za-z_]*=* | -*) ;;
      command | builtin | env | exec | nohup | time | sudo | xargs | nice | '{' | '(' | '!') ;;
      if | then | elif | else | while | until | do) ;;
      *) break ;;
    esac
    shift
  done
  [ $# -gt 0 ] || return 0
  case "$1" in
    gh | */gh)
      shift
      while [ $# -gt 0 ] && [ -z "$b" ]; do
        case "$1" in
          -R | --repo) shift ;;
          -*) ;;
          *) if [ -z "$a" ]; then a=$1; else b=$1; fi ;;
        esac
        [ $# -eq 0 ] || shift
      done
      case "$a $b" in
        "issue create" | "issue new") verdict=runs ;;
      esac
      return 0
      ;;
    bash | sh | zsh | dash | ksh | */bash | */sh | */zsh | */dash | */ksh)
      shift
      while [ $# -gt 0 ]; do
        case "$1" in
          --*) ;;
          -*c*) [ $# -lt 2 ] || scan "$2"; return 0 ;;
          -*) ;;
          *) return 0 ;;
        esac
        shift
      done
      return 0
      ;;
    eval) shift; scan "$*"; return 0 ;;
    echo | printf | grep | egrep | fgrep | rg) return 0 ;;
  esac
  for w; do
    case "$seen $w" in
      " gh" | " */gh" | *' $'* | *' "$'*) seen=gh ;;
      "gh issue") seen=issue ;;
      "issue create" | "issue new") [ -n "$verdict" ] || verdict=unsure ;;
    esac
  done
}

# close TEXT FROM: sets "end" to the index of the ")" that closes the "(" before FROM.
close() {
  local s=$1 k=$2 depth=1 c rest
  while [ "$k" -lt "${#s}" ]; do
    c=${s:k:1}
    case "$c" in
      \\) k=$((k + 1)) ;;
      "'" | '"')
        rest=${s:k+1}
        [ "${rest#*"$c"}" != "$rest" ] || return 1
        rest=${rest%%"$c"*}
        k=$((k + 1 + ${#rest}))
        ;;
      '(') depth=$((depth + 1)) ;;
      ')') depth=$((depth - 1)); [ "$depth" -gt 0 ] || { end=$k; return 0; } ;;
    esac
    k=$((k + 1))
  done
  return 1
}

# sub TEXT I: TEXT[I] starts $( or a backtick. Scans what runs inside, and sets "end".
sub() {
  local s=$1 i=$2 rest
  if [ "${s:i:1}" = '$' ]; then
    close "$s" $((i + 2)) || return 1
    scan "${s:i+2:end-i-2}"
  else
    rest=${s:i+1}
    [ "${rest#*\`}" != "$rest" ] || return 1
    rest=${rest%%\`*}
    end=$((i + 1 + ${#rest}))
    scan "$rest"
  fi
}

# scan TEXT: splits shell text into simple commands and judges each one.
scan() {
  local s=$1 i=0 c word="" inword=0 rest end=0
  local -a words=()
  while [ "$i" -le "${#s}" ]; do
    c=${s:i:1}
    case "$c" in
      \\) word+=${s:i+1:1}; inword=1; i=$((i + 1)) ;;
      "'")
        rest=${s:i+1}
        [ "${rest#*\'}" != "$rest" ] || { broken=1; return; }
        rest=${rest%%\'*}
        word+=$rest; inword=1; i=$((i + 1 + ${#rest}))
        ;;
      '"')
        inword=1; i=$((i + 1))
        while [ "$i" -lt "${#s}" ] && [ "${s:i:1}" != '"' ]; do
          c=${s:i:1}
          if [ "$c" = \\ ]; then
            word+=${s:i+1:1}; i=$((i + 1))
          elif [ "${s:i:2}" = "\$(" ] || [ "$c" = '`' ]; then
            sub "$s" "$i" || { broken=1; return; }
            word+=${s:i:end-i+1}; i=$end
          else
            word+=$c
          fi
          i=$((i + 1))
        done
        [ "$i" -lt "${#s}" ] || { broken=1; return; }
        ;;
      '$' | '`')
        if [ "$c" = '`' ] || [ "${s:i+1:1}" = '(' ]; then
          sub "$s" "$i" || { broken=1; return; }
          word+=${s:i:end-i+1}; inword=1; i=$end
        else
          word+=$c; inword=1
        fi
        ;;
      '#' | ' ' | $'\t' | '<' | '>' | ';' | '&' | '|' | '(' | ')' | $'\n' | '')
        if [ "$c" = '#' ] && [ "$inword" = 1 ]; then
          word+=$c
        else
          [ "$inword" = 0 ] || words+=("$word")
          word="" inword=0
          case "$c" in
            '#') rest=${s:i}; rest=${rest%%$'\n'*}; i=$((i + ${#rest} - 1)) ;;
            '<') [ "${s:i:3}" = '<<<' ] || [ "${s:i:2}" != '<<' ] || heredoc=1 ;;
            ';' | '&' | '|' | '(' | ')' | $'\n' | '')
              [ "${#words[@]}" -eq 0 ] || judge "${words[@]}"
              words=()
              ;;
          esac
        fi
        ;;
      *) word+=$c; inword=1 ;;
    esac
    i=$((i + 1))
  done
}

scan "$cmd"
why=""
[ "$heredoc" = 0 ] || why="it has a here-document"
[ "$broken" = 0 ] || why="a quote or bracket does not close"
if [ -n "$why" ]; then
  case "$cmd" in
    *gh*issue*create* | *gh*issue*new*) verdict=unsure ;;
  esac
fi
case "$verdict" in
  runs) deny "this command would run gh issue create. Agents do not file issues by hand." ;;
  unsure) deny "this command may run gh issue create, and the guard cannot tell${why:+ ($why)}, so it refuses." ;;
esac
exit 0
