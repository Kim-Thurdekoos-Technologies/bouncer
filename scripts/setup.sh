#!/usr/bin/env bash
# Makes a fresh checkout ready for work: the command-line tools and the git hooks.
# Safe to run again.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

# binary name | crate that provides it
tools=(
  "cargo-nextest|cargo-nextest"
  "cargo-deny|cargo-deny"
  "cargo-mutants|cargo-mutants"
  "typos|typos-cli"
  "just|just"
  "bacon|bacon"
)
missing=()
for tool in "${tools[@]}"; do
  command -v "${tool%%|*}" > /dev/null || missing+=("${tool#*|}")
done
if [ ${#missing[@]} -gt 0 ]; then
  echo "setup: installing ${missing[*]}"
  if command -v cargo-binstall > /dev/null; then
    cargo binstall -y "${missing[@]}"
  else
    cargo install --locked "${missing[@]}"
  fi
fi

git config core.hooksPath .githooks
cargo fetch --locked
echo "setup: done. Next: just watch (in its own terminal), then just status."
