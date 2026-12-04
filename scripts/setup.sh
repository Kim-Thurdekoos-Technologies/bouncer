#!/usr/bin/env bash
# Makes a fresh checkout ready for work: the command-line tools and the git hooks.
# Safe to run again: a tool that is present is not installed a second time.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

# binary name | crate that provides it
tools=(
  "cargo-nextest|cargo-nextest"
  "cargo-deny|cargo-deny"
  "cargo-mutants|cargo-mutants"
  "cargo-insta|cargo-insta"
  "cargo-llvm-cov|cargo-llvm-cov"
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

# The tools that are not crates. On macOS a person installs them with Homebrew, so there the
# script only names the command. On Debian and Ubuntu, gitleaks and shellcheck are packages.
# actionlint is not a package there. One exact release is downloaded, and it is installed only
# when the SHA-256 of the file is the one written here. The two sums are the lines for these
# files in actionlint_1.7.12_checksums.txt, in that release on GitHub. A new version needs
# both of its sums.
actionlint_version=1.7.12
actionlint_sha256_arm64=325e971b6ba9bfa504672e29be93c24981eeb1c07576d730e9f7c8805afff0c6
actionlint_sha256_amd64=8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8

install_actionlint() {
  local arch sum file
  case "$(uname -m)" in
    aarch64 | arm64) arch=arm64 sum=$actionlint_sha256_arm64 ;;
    x86_64 | amd64) arch=amd64 sum=$actionlint_sha256_amd64 ;;
    *)
      echo "setup: actionlint is missing. This script has no checked download for $(uname -m)."
      return
      ;;
  esac
  file="actionlint_${actionlint_version}_linux_${arch}.tar.gz"
  echo "setup: installing actionlint $actionlint_version in /usr/local/bin"
  download=$(mktemp -d)
  trap 'rm -rf "$download"' EXIT
  curl --fail --silent --show-error --location --output "$download/$file" \
    "https://github.com/rhysd/actionlint/releases/download/v$actionlint_version/$file"
  if ! echo "$sum  $download/$file" | sha256sum --check --status; then
    echo "setup: the SHA-256 of $file is not the one in this script. It was not installed." >&2
    exit 1
  fi
  tar -xzf "$download/$file" -C "$download" actionlint
  sudo install -m 0755 "$download/actionlint" /usr/local/bin/actionlint
}

others=()
for tool in gitleaks shellcheck actionlint; do
  command -v "$tool" > /dev/null || others+=("$tool")
done
if [ ${#others[@]} -gt 0 ] && [ "$(uname -s)" = Darwin ]; then
  echo "setup: not installed: ${others[*]}. On macOS, run: brew install ${others[*]}"
elif [ ${#others[@]} -gt 0 ] && command -v apt-get > /dev/null; then
  packages=()
  for tool in "${others[@]}"; do
    [ "$tool" = actionlint ] || packages+=("$tool")
  done
  if [ ${#packages[@]} -gt 0 ]; then
    echo "setup: installing ${packages[*]} with apt-get"
    sudo apt-get update -qq
    sudo apt-get install -y -qq --no-install-recommends "${packages[@]}"
  fi
  command -v actionlint > /dev/null || install_actionlint
elif [ ${#others[@]} -gt 0 ]; then
  echo "setup: not installed: ${others[*]}. This system has no apt-get. Install them by hand."
fi

git config core.hooksPath .githooks
cargo fetch --locked
echo "setup: done. Next: just watch (in its own terminal), then just status."
if [ "$(git config --type=bool --get commit.gpgsign || true)" != true ]; then
  echo "setup: warning: commit.gpgsign is not true. Commits here must be signed, and main" \
    "refuses unsigned ones." >&2
fi
