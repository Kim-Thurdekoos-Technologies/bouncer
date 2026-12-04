# 0. Which skills, workflows and tools would help the Bouncer agent

Written on 3 December 2026, before the tool review in the other pages of this folder. It is a
recommendation and not a decision. Nothing in it was set up.

Last reviewed: 2026-12-03

## What the later review changed

The review in pages 1 to 5 was done after this page. It changes four rows below. Each of those
rows carries a note.

- **The rules-lock guard:** a hook cannot be the lock. The agent can edit the hook and the
  settings that wire it, and the agent in the Bouncer sandbox has `sudo` with no password. The
  lock has to sit outside the sandbox. See page 2, finding 1.
- **Red-green for Rust:** `tdd_log.py` has gaps of its own, so port its design with the fixes in
  page 1 and not the code as it is.
- **Plan grader:** the same holds for `plan_done.py`. See page 1.
- **Sandbox defaults:** install a small plugin with the hooks and the `tdd` skill only. The whole
  kit also carries the skills for the production server and for email. See page 2, finding 8.

## The recommendation in one line

The Bouncer agent needs your norms and a way to see the six existing gates before it needs more
skills. It is already building, and it has neither.

## What you want to build

- Bouncer is the verification engine: the gate that is left when the proposal is taken out of
  Stage Manager.
- You decided the name, that it lives at the dev level, that it is in Rust, and that CI should
  cut wall-clock time.
- You asked the Bouncer agent for a "would you merge this?" review skill, an `AGENTS.md`, and
  groundwork for a later autonomous build.
- The nine parts and 52 subparts are an agent's reading that you have not reviewed.

## Where the Bouncer agent stood when this was written

- **Built that day:** a Rust workspace, a background check loop, the `merge-review` skill with
  two review subagents, and a hook that stops it ending a turn on failing checks.
- **Not there:** `AGENTS.md` (its `CLAUDE.md` points at a file that did not exist) and any
  commit.
- **Missing from its sandbox:** its memory is empty, your `claude-defaults` kit was not applied
  (so workflows are off), and proj-mgmt is not mounted.

## Skills

| Skill | What it does | State |
|---|---|---|
| `merge-review` | Gives a merge verdict that rests on checks that were run. | Exists. Keep it. It was not part of the later review. |
| Red-green for Rust | A program runs the new test and refuses a "red" that passes. | Port Stage Manager's `tdd_log.py`. Your kit's version assumes pytest and takes the agent's word. Note from the review: port the design with the fixes in page 1. |
| Plain writing | Your house rule: whole sentences, and a name explained before use. | Port. The proj-mgmt voice skill is tied to that folder. Page 5, finding 9 says which part to copy. |
| Plan grader | Freezes the plan's "Done when" lines and judges each from raw test output. | Port the `plan_done.py` method. Needs your yes. Note from the review: port the design with the fixes in page 1. |
| `glide` | The yes-or-no decision model. | Later. Needs a mount, a key and network permission. Page 3 lists what to fix first. |

## Workflows

| Workflow | What it does | State |
|---|---|---|
| Build round | Opus builders each own named files, the orchestrator reruns every test, and reviewers only read. | Copy Stage Manager's loop. Needs workflows switched on. |
| Review fan-out | Four blind readers, then one agent that tries to disprove each blocking finding. | Exists inside `merge-review`. |
| Continuous checks | Checks run in the background while the agent works. | Exists. |
| The record | `AGENTS.md`, `PLAN.md`, `HANDOFF.md` with your decisions in your words, and `LOG.md`. | New. This carries the norms the agent lacks. |

## Tools

| Tool | Why |
|---|---|
| Rules-lock guard | As first written: a hook that refuses any agent write to the locked rules, backed by a GitHub ruleset. None of the six gates enforces this, and you said the AI should have read-only access to the requirements. Note from the review: withdrawn as a lock. Keep the GitHub ruleset, with a code owner and a narrow token for the agent, or mount the rules read-only. A hook is only a reminder. |
| Read-only copy of the reference gates | `plan_done.py`, `check_round.py`, the general parts of `sbirgrade2`, the fact library's confirm chain, and `glide`'s mask. Most are uncommitted in proj-mgmt, so a dated copy is safer than a live mount. |
| `cargo-mutants` | It breaks one line at a time in a throwaway copy to see whether a test notices. The review skill reads its result, and it was not installed when I looked. |
| `proptest`, `cargo-insta` | Tests over many generated inputs, and tests against a saved known-good output. |
| `cargo-llvm-cov`, `gitleaks`, `shellcheck`, `actionlint` | Coverage, a secrets scan, and checks on the shell and CI scripts. |
| Sandbox defaults | As first written: your `claude-defaults` kit, a git name and signing key, and your kit's branch guard. Note from the review: use a small plugin with the hooks and `tdd` only, and treat the branch guard as a reminder. |
| GitHub home | A private repository in your organisation with a board, through your `new-org-repo` skill, when you say. Note from the review: that skill applies no ruleset, so the ruleset has to be added by hand. See page 2, finding 5. |

## What I would leave out

- **`shape` and `fsm`, including `test-strength`:** they read only Python and JavaScript.
- **The proj-mgmt work skills and the engineering plugin's skills:** the first are tied to that
  work, and the second are prompt templates with no checks.
- **Section 0 of `sorting/AGENTS.md`:** it lifts human-approval gates, which is the opposite of
  Bouncer.
