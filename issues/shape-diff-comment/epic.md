# Read the Shape diff in a Bouncer pull request

## Outcome

Each Bouncer pull request shows one Shape diff comment. A fixed program shows how its workflow changes.

## Decision

On 4 December 2026 Mia asked for "the updated shape diff as a comment" and said
"1. they all stay" about the seven parts of the demo.

## Done when

- On a stacked trial pull request, changing one JSON transition shows its removed and added
  lines. Changes from the underlying pull request are absent.
- A pinned Shape commit reads JSON files. Two runs of `just shape-diff` produce identical
  Markdown with all seven sections. Python-only sections disclose their limits.
- A second push updates the same comment. A PR with no table changes shows "No program changed shape."
- A failed comparison is reported as a failure. A failed post leaves `judge / verdict` unaffected.
- `AGENTS.md` and the development guide name the publisher, the tool source and the local command.

## Not in this epic

- The first engine table, a Rust source reader or an AI reviewer.

## Open questions for Mia

- Should the sandbox publish through `just pr`, or should GitHub cover every push?
- Where should Bouncer fetch the pinned Shape commit?
- Should each Rust state machine export its running table to JSON and test that copy for drift?
