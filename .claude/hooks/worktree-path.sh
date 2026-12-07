#!/usr/bin/env bash
# Shared path resolution and case-folding helpers for worktree-guard.sh.

_split_path() {
  local rest=${1#/} seg
  _split_out=()
  while [ -n "$rest" ]; do
    case "$rest" in
      */*) seg=${rest%%/*}; rest=${rest#*/} ;;
      *) seg=$rest; rest="" ;;
    esac
    [ -n "$seg" ] && _split_out+=("$seg")
  done
}

# Resolves $1 left-to-right using POSIX realpath on existing prefixes and lexical normalization
# of missing segments, following dangling symlinks up to 40 hops.
resolve_path() {
  local probe=$1 hops=0 cur cand target seg idx s
  local -a stack=() rem=() _split_out=() t_segs=() next_rem=()
  [[ "$probe" == /* ]] || return 1
  cur=$(realpath -- "/" 2> /dev/null) && [ -n "$cur" ] || return 1
  _split_path "$probe"
  [ "${#_split_out[@]}" -gt 0 ] && rem=("${_split_out[@]}")
  idx=0
  while [ "$idx" -lt "${#rem[@]}" ]; do
    seg=${rem[$idx]}
    ((idx += 1))
    case "$seg" in
      "" | ".") continue ;;
      "..")
        if [ "${#stack[@]}" -le 1 ]; then
          stack=()
        else
          stack=("${stack[@]:0:$(( ${#stack[@]} - 1 ))}")
        fi
        continue
        ;;
    esac
    cand=""
    if [ "${#stack[@]}" -gt 0 ]; then
      for s in "${stack[@]}"; do cand+="/$s"; done
    fi
    cand+="/$seg"
    if [ -L "$cand" ] && [ ! -e "$cand" ]; then
      ((++hops <= 40)) || return 1
      target=$(readlink -- "$cand" 2> /dev/null) && [ -n "$target" ] || return 1
      _split_path "$target"
      if [ "${#_split_out[@]}" -gt 0 ]; then t_segs=("${_split_out[@]}"); else t_segs=(); fi
      case "$target" in /*) stack=() ;; esac
      next_rem=()
      [ "${#t_segs[@]}" -gt 0 ] && next_rem+=("${t_segs[@]}")
      [ "$idx" -lt "${#rem[@]}" ] && next_rem+=("${rem[@]:$idx}")
      if [ "${#next_rem[@]}" -gt 0 ]; then rem=("${next_rem[@]}"); else rem=(); fi
      idx=0
      continue
    elif [ -e "$cand" ]; then
      cur=$(realpath -- "$cand" 2> /dev/null) && [ -n "$cur" ] || return 1
      _split_path "$cur"
      if [ "${#_split_out[@]}" -gt 0 ]; then stack=("${_split_out[@]}"); else stack=(); fi
    else
      stack+=("$seg")
    fi
  done
  cand=""
  if [ "${#stack[@]}" -eq 0 ]; then
    cand="/"
  else
    for s in "${stack[@]}"; do cand+="/$s"; done
  fi
  printf '%s\n' "$cand"
}

init_case_folding() {
  local root=$1 common=$2 common_base common_parent flipped
  ignore_case=0
  common_base=${common##*/}
  common_parent=${common%/*}
  [ -n "$common_parent" ] || common_parent="/"
  flipped=$(printf '%s' "$common_base" | LC_ALL=C tr '[:lower:][:upper:]' '[:upper:][:lower:]')
  if [ "$(git -C "$root" config --bool core.ignorecase 2> /dev/null || true)" = "true" ] \
    || { [ "$flipped" != "$common_base" ] && [ "$common" -ef "${common_parent%/}/$flipped" ]; }; then
    ignore_case=1
  fi
}

fold_case() {
  if [ "${ignore_case:-0}" = 1 ]; then
    printf '%s' "$1" | LC_ALL=C tr '[:upper:]' '[:lower:]'
  else
    printf '%s' "$1"
  fi
}
