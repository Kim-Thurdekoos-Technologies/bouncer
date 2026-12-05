# Print the Shape diff for the pull request locally

## Outcome

Bouncer's rendering script prints Shape's Markdown for the pull request head against its merge base with the actual target branch. It reads only JSON tables.

## Done when

- On a fresh checkout, `just setup` fetches the exact Shape commit from slice 02.
- With an empty JSON source list in a fixture, `scripts/shape-diff.sh` reports "No program changed shape."
- `scripts/tests/shape-diff.sh` changes a transition on the upper branch, then advances its target with another
  change. Only the upper branch's change appears. Two runs match byte for byte.
- With malformed JSON or an unavailable base, `scripts/shape-diff.sh` exits nonzero and reports the cause.

## Not in this slice

- The just recipe, the repository's empty source list, publishing or adding an engine table.

## Read first

- `issues/shape-diff-comment/02-portable-shape-diff.md`
- `scripts/setup.sh`
- `scripts/stack.sh`
- `justfile`
