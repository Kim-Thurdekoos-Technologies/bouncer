# Use Codex in a Bouncer worktree

## Outcome

A builder can launch Codex in its own worktree, run the checks, and call the same merge review that Claude uses.

## Decision

The repository owner asked, "I made this repo for claude, can you make sure it codex compatible". These slices cover the local Codex CLI in the existing sbx workflow.

## Done when

- A Codex session and its watcher start in the same worktree. The launcher checks pass with either agent selected.
- Codex finds the shared instructions and review skill. A review uses fresh readers and produces a verdict for the tree.
- With project hooks trusted, a Codex trial shows the worktree, issue and stop guards act on the same cases as their Claude counterparts.
- The development guide gives the launch command, trust steps, guard limits and checks for both clients.

## Not in this epic

- Changing the Rust engine, the GitHub judge or the default agent.

## Open questions for Mia

- Should a future change also cover Codex sessions started outside sbx?
