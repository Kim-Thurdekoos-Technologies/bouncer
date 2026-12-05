# Make the shared merge review discoverable in Codex

## Outcome

Codex discovers the same merge-review skill that Claude runs. Both use the repository's existing instructions, lenses, refutation procedure and verdict template.

## Done when

- Start `codex` from a fresh worktree. Its skills list includes the repository's merge-review skill.
- Invoke `$merge-review` on a small reviewed change. The independent readers receive the evidence and their lens. The verdict names the base, tree and checks.
- `git ls-files` shows a single maintained copy of the procedure and its reference files.

## Not in this slice

- The launcher and tool hooks.

## Read first

- `AGENTS.md`
- `.claude/skills/merge-review/SKILL.md`
- `.claude/agents/merge-lens.md`
- `.claude/agents/merge-refuter.md`
