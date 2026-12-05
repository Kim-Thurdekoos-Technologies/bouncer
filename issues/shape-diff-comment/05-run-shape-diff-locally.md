# Reproduce the published Shape diff with one local command

## Outcome

A builder can run `just shape-diff` in Bouncer and follow the development guide to reproduce a pull request's comment.

## Done when

- In a fresh checkout, `just setup` and `just shape-diff` use the pinned tool. The checked-in
  empty list in `shape/sources.json` produces "No program changed shape."
- Following the guide on a trial PR with a small changed table, `cmp` confirms the local
  Markdown matches the published body after removing its hidden marker.
- After slice 04, `rg -in 'shape diff' docs/development.md` finds the publisher, its trigger,
  the pin location, how to read an oversized diff and where to see posting errors.

## Not in this slice

- Changing the renderer, the publisher or the agent instructions.

## Read first

- `justfile`
- `docs/development.md`
- `issues/shape-diff-comment/03-render-shape-diff.md`
- `issues/shape-diff-comment/04-publish-pr-diff.md`
