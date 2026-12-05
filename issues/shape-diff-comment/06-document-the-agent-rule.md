# Record the Shape diff publishing rule for agents

## Outcome

An agent reading `AGENTS.md` knows who updates the marked PR comment, where Shape comes from and how to print the diff locally.

## Done when

- `rg -in 'shape diff' AGENTS.md` finds the chosen publisher, its trigger, the pinned tool's source
  and the local command documented in slice 05.
- `git diff --name-only BASE...HEAD` lists only `AGENTS.md`. The rule explains that the
  comment is for reading and that the issue job still files issues.
- `just ci` passes with the updated instructions.

## Not in this slice

- Changing the publisher or the development guide.

## Read first

- `AGENTS.md`
- `docs/development.md`
- `issues/shape-diff-comment/05-run-shape-diff-locally.md`
