# Run Shape against a separate checkout of JSON tables

## Outcome

The Shape maintainer publishes a pinned commit in a repository Mia chooses. This work happens outside Bouncer. A person closes the issue by hand.

## Done when

- The sandbox and GitHub can fetch the recorded commit with `git fetch`.
- From that commit, `shape --diff` reads a separate checkout containing only
  `shape/sources.json` and a changed JSON table. It exits zero and prints the changed transition without diagnostics.
- A `cmp` against expected Markdown from the accepted demo checks all seven section headings.
  Both Python-only sections disclose their limits on Rust.
- On oversized input, `shape --diff` follows Mia's chosen shortening order. The full marked comment fits
  65,536 characters. Two runs match with `cmp`.

## Not in this slice

- Installing Shape in Bouncer, posting a comment or parsing Rust.

## Read first

- `issues/shape-diff-comment/epic.md`
- `PLAN.md`
