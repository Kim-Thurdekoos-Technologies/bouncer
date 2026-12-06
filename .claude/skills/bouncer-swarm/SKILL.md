---
name: bouncer-swarm
description: Coordinate a Bouncer builder swarm for approved non-infrastructure slices. Enforces sandbox boundaries, wave scheduling, just agent worktree isolation, independent review evidence, blind merge review, and human-only merges. Use when Mia asks to run a builder swarm via /bouncer-swarm or a direct request (including an Antigravity /swarm session).
---

# Bouncer builder swarm

Use this skill only when Mia explicitly asks to build approved slices via `/bouncer-swarm` or a
direct request (including an Antigravity `/swarm` session she starts). Never start a swarm on
your own. Follow [AGENTS.md](../../../AGENTS.md), [issues/README.md](../../../issues/README.md),
[docs/development.md](../../../docs/development.md), and
[merge-review](../merge-review/SKILL.md) as the authoritative rules.

## Prerequisites and scope

1. **Run inside a hardened `sbx` sandbox.** Coordinator and builders must run inside `sbx`,
   where the sandbox exports `IS_SANDBOX=1` and holds only the narrow repository token. Verify
   `[ "${IS_SANDBOX:-}" = 1 ]` before spawning any builder. Never set `IS_SANDBOX=1` on the host
   or spawn builders from a host session carrying Mia's org-admin credential.
2. **Non-infrastructure slices only.** Use autonomous swarms for product and documentation
   slices. Handle slices touching `scripts/`, `justfile`, `.githooks/`, `.claude/`, `.agents/`,
   `.github/`, `.gitignore`, `AGENTS.md`, `CLAUDE.md`, `Cargo.toml` lints, or judge-locked
   files in supervised single-agent PRs instead.
3. **Follow repository rules.** Keep the white room, locked check files, and no-mixed-PR rules
   in [AGENTS.md](../../../AGENTS.md).

## Wave scheduling

1. **Read current state.** Fetch `origin/main`, list open issues (`gh issue list --state open
   --limit 1000` and `--label approved-to-build --limit 1000`), and list open PRs (`just stack`
   and `gh pr list --state open --limit 1000`). Stop and tell Mia if any list hits 1000 items.
2. **Check each epic's lowest-numbered open slice first.** If that lowest open slice already
   has an open PR, lacks authorization (`approved-to-build` or named by Mia as Project 11
   `Ready`), is labeled `no-file` or `blocked-on-mia`, touches infrastructure paths, or has an
   open question for Mia, pause that epic instead of skipping ahead to a later slice (unless
   Mia explicitly approved stacking or deferring it).
3. **Run disjoint epics in parallel.** Launch at most 3 to 4 eligible lowest slices whose
   crates, modules, and files do not overlap. Separate slices sharing a surface (such as root
   `Cargo.toml`) into different waves.
4. **Wait for Mia between waves.** Report finished PRs and stop. After she merges them, fetch
   `origin/main` and schedule the next wave.

## Builder isolation (`just agent`)

- Launch each builder in its own worktree under `.claude/worktrees/<name>` via
  `just agent <name> [prompt]` (see [docs/development.md](../../../docs/development.md);
  `scripts/agent.sh` creates the worktree, throttles build jobs, and starts the watcher, while
  `worktree-guard.sh` enforces edit boundaries). Never edit in the main checkout or outside
  `.claude/worktrees/`.
- For a Mia-approved stacked slice, create an untracked branch from the parent first:
  `git fetch origin <parent-branch> && git branch --no-track <name> origin/<parent-branch>`.
- Monitor builders via `just agents`, `git -C <worktree> log -1`, and
  `tmux capture-pane -t bouncer-<name> -p`. Send answers or fix instructions into the running
  `bouncer-<name>` `tmux` pane rather than re-invoking `just agent` on a live session.

## Slice lifecycle

Keep coordinator-written files (`verdict.md`, `pr-body-<name>.md`, and fallback refuter
`scratch/` crates) under the main checkout's `.bouncer-dev/` so `worktree-guard.sh` allows them.

1. **Build and commit (builder).** In `<worktree>`, read the slice and `Read first` files
   (stopping to ask Mia if behavior is unspecified), write failing tests (`just red`),
   implement the smallest change under about 400 lines, pass `just green` and `just ci` /
   `just status`, and commit signed (`git commit -S`) with
   `Closes-slice: issues/<epic>/<NN>-<slug>.md` alone on one line.
2. **Independent checks and evidence (coordinator).** Confirm `<worktree>` is clean and on its
   recorded branch, fetch `origin/<base>`, check `git -C <worktree> diff --name-only` stays in
   slice scope (no unexpected infrastructure/lint/hook edits), merge `origin/<base>` signed if
   behind, then run `scripts/ci.sh --force` and `scripts/review-evidence.sh` inside `<worktree>`
   (passing `git merge-base origin/<parent-branch> HEAD` for stacked slices).
3. **Blind merge review.** Follow steps 2–6 of [merge-review](../merge-review/SKILL.md) using
   fresh reviewers (never the builder), writing the verdict to
   `<main>/.bouncer-dev/review/<tree>/verdict.md`. Keep the standard practical: fix real
   blocking issues, drop unshown or theoretical nitpicks, and stop after at most 2 review
   rounds (escalate to Mia rather than looping on prose or edge-case churn).
4. **Open PR and verify.** Write `<main>/.bouncer-dev/pr-body-<name>.md` following
   `.github/pull_request_template.md`, run `just pr` inside `<worktree>` (`--onto <parent>`
   only when stacked), confirm `gh pr view <branch> --json headRefOid,baseRefName` matches the
   reviewed commit (if `just pr` merged a newer base, re-verify and update the PR body after
   pushing), wait for `judge / verdict` to pass, and report the PR URL, tree hash, raw check
   output, and verdict to Mia.

## Hard stops

- **Never merge a pull request** locally or on GitHub. Mia merges every PR by hand.
- **Never commit to `main`, force-push, pass `--no-verify`, or create/edit GitHub issues or
  issue comments by hand.**
- **Never remove a worktree (`just agent-rm`) before its commits are pushed.**
- **Never call a slice done** without passing `scripts/ci.sh`, a fresh blind `MERGE` verdict,
  signed commits, and a passing `judge / verdict` for the exact PR head tree hash.
