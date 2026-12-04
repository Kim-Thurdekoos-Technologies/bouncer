# Run `just` to list the commands.

default:
    @just --list --unsorted

# Install the tools and the git hooks. Safe to run again.
setup:
    scripts/setup.sh

# Run every check on the files as they are now. A tree that already passed is not rerun.
ci *args:
    scripts/ci.sh {{args}}

# Keep the checks running in the background. Leave this going in its own terminal.
watch:
    scripts/watch.sh

# What the checks found for the files as they are now. `just status --wait 120` waits.
status *args:
    scripts/status.sh {{args}}

# Run the tests. Extra words go to nextest: `just test version`.
test *args:
    cargo nextest run --workspace {{args}}

# Record that one test fails before the code is written: `just red tests::adds crates/x/src/lib.rs`.
[positional-arguments]
red *args:
    scripts/redgreen.sh red "$@"

# Record that the same test passes now, with its file unchanged: `just green tests::adds`.
[positional-arguments]
green *args:
    scripts/redgreen.sh green "$@"

# Rewrite the code in the standard format.
fmt:
    cargo fmt --all

# Start an agent in a worktree and on a branch of its own: `just agent parser "Do issue 12"`.
[positional-arguments]
agent name *prompt:
    scripts/agent.sh new "$@"

# Every checkout: its branch, changes, check result and watcher. Fails if the main checkout is dirty.
agents:
    scripts/agent.sh list

# Remove an agent's worktree. Refused unless it is clean and pushed.
agent-rm name:
    scripts/agent.sh rm {{name}}

# Open a pull request on top of the newest open one: `just pr --title "..." --body-file body.md`.
[positional-arguments]
pr *args:
    scripts/stack.sh open "$@"

# The open pull requests, each stack from the bottom to the top.
stack:
    scripts/stack.sh list

# Check the form of the issue files in issues/, or in the folder given.
[positional-arguments]
issue-check *args:
    scripts/issue-check.sh "$@"

# Collect the evidence for a merge review. The base defaults to where the branch left main.
review-evidence base="":
    scripts/review-evidence.sh {{base}}

# Check the dependencies against the list of known security problems. Needs the network.
advisories:
    cargo deny check advisories
