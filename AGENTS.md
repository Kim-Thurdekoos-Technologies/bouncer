# Bouncer: instructions for agents

This file is for any AI agent that works in this repository. `CLAUDE.md` imports it, so there
is one set of instructions and not two. Keep it under 200 lines.

## What this is

Bouncer is the whole rewrite of Stage Manager in Rust. Mia said so on 3 December 2026, and
called it a greenfield rewrite. It is to be a modular backend that a UI can be built on. It is
meant to run any workflow, and the proposal is the first one.

The checking module is one module of Bouncer. The name Bouncer first meant this module alone.
Something an AI made goes in, a locked list of rules is held against it, and it comes out only
when the checks that count have passed or a named person has allowed an exception.
[PLAN.md](PLAN.md) plans to build the checking module first, in a stage that is still a proposal.

**Nothing of the engine is built yet.** The workspace holds a skeleton: one library crate
and one command that only prints its version. What exists is the ground to build on: the
checks, the watcher, the review procedure and this file.

[PLAN.md](PLAN.md) has the order of the work and the state of each stage. `HANDOFF.md` and
`LOG.md` are the running record: where the work stands, what Mia decided, and what happened.
The record is kept in the main checkout on Mia's Mac. It is not in the repository, so a
worktree does not have it. When you need the record and cannot read it, ask.

**The white room.** Builders never open Stage Manager's code, and the folder `proj-mgmt` is
not to be read. This is a working rule and not a decision of Mia's. The planning session took
it on 3 December 2026, after Mia twice asked what it thought. Mia can change it.

[docs/verification-engine-2026-12-03.md](docs/verification-engine-2026-12-03.md) describes
the checking module in nine parts and 52 subparts, and calls it "the verification engine". It
describes and decides nothing. Do not treat a line in it as a requirement. Mia decides what is
built and in what order. When a task leaves open how the engine should behave, stop and ask.
Do not fill the gap from that page.

[docs/ui-design-rules.md](docs/ui-design-rules.md) and
[docs/backend-design-rules.md](docs/backend-design-rules.md) are Mia's general rules for a web
UI and for a backend with an API. They are copies, and they were written for web apps and not
for Bouncer. Bouncer has no screen, API or server today, and the rules do not say that it gets
one. When a task builds one of those parts, read the rules first. When a rule does not fit a
command-line tool in Rust, or goes against this file, stop and ask.

[docs/stage-manager-sketches/](docs/stage-manager-sketches/README.md) holds the sketches of
Stage Manager's screen that Mia chose or accepted. They show what she liked in the earlier
work. They are not a design for Bouncer.

## Commands

| Command | What it does |
|---|---|
| `just setup` | Installs the tools and the git hooks. Run it once in a fresh checkout. |
| `just watch` | Keeps the checks running in the background. One per checkout, in its own terminal. |
| `just status` | What the checks found for the files as they are now. `just status --wait 120` waits for a run to finish. |
| `just ci` | Runs every check now, in the foreground. A tree that already passed is not rerun. |
| `just test <words>` | Runs the tests whose names match. Use this while you work on one thing. |
| `just fmt` | Formats the code. |
| `just review-evidence` | Collects the evidence for a merge review. |
| `just agent <name> [prompt]` | Starts an agent in `.claude/worktrees/<name>` on the branch `<name>`, with its own watcher. |
| `just agents` | Lists every checkout. Fails when the main checkout has changes. |
| `just agent-rm <name>` | Removes a worktree that is clean and pushed. |
| `just pr --title <t> --body-file <f>` | Opens the pull request for this branch, against the default branch. |
| `just stack` | Lists open pull requests from non-bot authors, each stack from the bottom to the top. |
| `just issue-check` | Checks the issue files in `issues/` against the form in `issues/README.md`. |

The watcher, `just ci`, the pre-push hook and GitHub use the steps in [scripts/ci.sh](scripts/ci.sh).
See the [development guide](docs/development.md) for setup, local results and workflow logs.
GitHub also runs zizmor on workflow files. Its required `judge / verdict` needs both jobs to pass.

## How to work here

1. **Do not stop to run the whole suite.** When the watcher is running it checks every change
   within two seconds of the edit, and builds in its own directories, so it never blocks
   your own `cargo` commands. Keep working, and ask `just status` when you want the result.
   If it says NOT CHECKED, no watcher is running: use `just ci`.
2. **A result belongs to a tree.** Every result is filed under the git tree hash of the files
   it judged (`scripts/tree-hash.sh`). When you report that the checks pass, give the hash.
   A pass for another tree says nothing about this one.
3. **Quote raw output.** When you say a command passed or failed, show what it printed. The
   logs are in `.bouncer-dev/ci/<tree>/`. A sentence of yours about the output is not evidence.
4. **Small changes.** One purpose for each branch and each pull request, and about 400 lines
   added and removed at most. The merge review returns SPLIT above that.
5. **Tests come with the code.** Every behavior you add has a test that fails when the
   behavior is broken. See it fail before you write the code: `just red`, then `just green`
   (a record, not a lock). `just review-evidence` breaks the changed lines to find out.

## Done

A change is done when all of these are true for the same tree:

- `just status` or `just ci` says PASS.
- The merge review (below) says MERGE.
- The work is committed on a branch, and the tree hash is in your report.

"It compiles" and "the tests I ran pass" are not done. If you stop before done, say exactly
what is left and what failed.

## Merge review

Before you call a change done, and whenever you are asked to review, follow
[.claude/skills/merge-review/SKILL.md](.claude/skills/merge-review/SKILL.md) (`/merge-review`
in Claude Code; discovered via `.agents/skills.json` in Antigravity). One question decides it:
**would you, as the reviewer, merge this into your codebase?**

Review rules, for any reviewer, human or AI:

- Run the change. A verdict names the tree it judged and the checks that were run.
- A blocking finding is shown: file and line, what sets it off, what happens, and the test,
  command or trace that proves it. A suspicion that cannot be shown is dropped.
- Read the diff before the author's description, and check the description against the code.
- No findings is not a pass. Unknown is not a pass.
- The reviewer does not edit the change. The author does not review their own change in the same
  session: the review runs in fresh subagents that are given only the diff and the evidence.
- Docs-only PRs and 1-line `bouncer-judge` SHA bumps in `.github/workflows/ci.yml` use one
  combined blind reviewer instead of four.

## Layout

- `crates/bouncer-core/` has the types and rules of judgement (pure: no files, no network, no
  clock). `crates/bouncer-cli/` is the thin `bouncer` command that reads arguments and calls the
  library. New crates go in `crates/` as `bouncer-<part>` only when a part needs something
  `bouncer-core` may not have, such as files or the network. Declare every dependency once in the
  root `Cargo.toml` under `[workspace.dependencies]`.
- `PLAN.md` has the stages in order and their state. `HANDOFF.md` and `LOG.md` are the running
  record (not in git; only in the main checkout on Mia's Mac). `issues/` holds the issue files,
  which a GitHub job files after a merge to `main`. `docs/` holds the checking module description,
  UI and backend design rules, Stage Manager sketches Mia liked, `development.md`, `research/`,
  and `adr/`. `scripts/` holds the command and hook scripts, with their tests in `tests/`.
- `.claude/` holds the merge-review skill, its two subagents, and the shared hooks (`worktree-guard.sh`,
  `review-guard.py`). `.agents/` holds Antigravity skill and hook registration pointing directly at
  those shared scripts. `.githooks/` holds the pre-commit and pre-push hooks that `just setup` installs. `.github/` holds the workflows,
  Dependabot, the code owners, and the pull request template. `.bouncer-dev/` holds check results
  and review evidence (not in git; safe to delete).

## Rules for code

Lints in the root `Cargo.toml` enforce most of these. They are listed so you know why a build fails.

- No `unsafe`. It is forbidden for the whole workspace.
- No `unwrap`, `expect`, `panic!`, `todo!` or `unimplemented!` outside tests. A gate that
  panics has given no verdict. Return an error.
- A failure is never turned into a success, a default or an empty value without saying so.
  When the code does not know, it says that it does not know.
- The same input gives the same output. No dependence on the order of a hash map, the clock,
  the locale or the current directory in `bouncer-core`.
- Every public item has a doc comment that says what it is for.
- An `#[allow(...)]` carries a `reason = "..."`.
- A new dependency needs a reason in the pull request. `deny.toml` lists the allowed licenses.

## The checks are not yours to weaken

Bouncer exists because work should not be let through by its author; the same holds for Bouncer.

- Do not make a check pass by loosening it: no deleted or weakened test, no lint switched
  off, no step taken out of `scripts/ci.sh`, no rule relaxed in `deny.toml`.
- **Two lanes.** Strict `Done when` (`approved-to-build`, `Closes-slice:`, `cargo-mutants`)
  governs `product` PRs (`crates/`, `Cargo.toml`, `Cargo.lock`, `*.rs`). Governance/tooling PRs
  (`docs/`, `AGENTS.md`, `.claude/`, `.agents/`, `scripts/`, `.github/`, `issues/README.md`) may
  bundle related governance edits; `docs/` may accompany `product` or `planning`, but never mix
  `product` or `planning` with each other or with non-`docs/` governance/tooling.
- The judge in `bouncer-judge` fails changes to 12 locked paths (`.cargo/`, `.config/`,
  `.github/CODEOWNERS`, `_typos.toml`, `clippy.toml`, `deny.toml`, `rust-toolchain.toml`,
  `rustfmt.toml`, `scripts/ci.sh`, `scripts/issue-check.sh`, `scripts/status.sh`,
  `scripts/tree-hash.sh`), `Cargo.toml` lints/profiles, or the `.github/workflows/ci.yml`
  template. Change `bouncer-judge` first. `scripts/tests/*`, `scripts/issue-sync.sh`, and
  `scripts/project-board-sync.sh` are unlocked so script fixes ship with their tests in one PR.
- If a check, slice, or `Done when` item is wrong or impossible, stop and report the path, raw
  evidence, and needed amendment for a separate PR. Never weaken checks or edit slice files or
  `PLAN.md` in an implementation branch.

## Git

- Work in your own worktree, made by `just agent <name>`. Nobody edits the main checkout or
  another agent's worktree. A hook refuses such an edit, and `scripts/guard.sh` refuses a
  commit in the main checkout and any push that changes `main`. The one exception is the
  running record, which the planning session keeps in the main checkout.
- Work on a branch. Never commit to `main`, never force-push, never merge a pull request. Sandbox
  builders run as `athurdekoos-bot` with a narrow token and sign every commit. `bouncer-main`
  requires a PR, signed merge commits, and `judge / verdict` (non-strict up-to-date).
  `bouncer-require-owner-review` requires Mia's (`@athurdekoos`) approving code-owner review on
  the latest push (with stale-review dismissal). Mia merges every pull request by hand.
- The pre-push hook refuses a push when there are changes that are not committed, or when
  the checks do not pass on what is being pushed. Do not skip it with `--no-verify`.
- Open every pull request with `just pr`. Independent worktrees target the repository's
  default branch (`main`). For work that depends on an open PR, pass `--onto <branch>`.
  Running the command again pushes the branch to its existing PR and keeps its base.
- An issue on GitHub is made from a file in `issues/`, written in a pull request. Never create or
  edit an issue by hand or with `gh`. Merging files issues on GitHub for Mia's review; start work
  only on a slice on `main` that Mia moved to `Ready` on Project 11 or labeled `approved-to-build`.
  Report progress in the pull request, not issue comments. Put `Closes-slice: issues/<epic>/<NN>-<slug>.md`
  alone on one line in the finishing commit; the job updates the status comment for open PRs and
  closes the slice once merged to `main`. See `issues/README.md`.
- A commit message says what changed and why, in plain sentences.
- Hard-to-undo decisions get a short record in `docs/adr/`, marked "Proposed" until Mia accepts.

## Writing

Documents here are written in plain English: short sentences, common words, and one idea in
each sentence. Say who did what. Do not claim that something was checked, decided or reviewed
unless it was, and say by whom.
