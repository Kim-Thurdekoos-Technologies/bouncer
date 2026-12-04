# Plan: build Bouncer

Written on 4 December 2026 (UTC) by the planning session, with Mia. It is the high-level plan.
Mia said on that day: "Okay so lets start with stage 0-3". Stages 0 to 3 are started on that
word. Stages 4 to 6 are a proposal that she has not accepted.

`HANDOFF.md` has what Mia decided, in her words, and where the work stands. `LOG.md` has what
happened, entry by entry.

## What is being built

Bouncer is a new program in Rust that does what Stage Manager does, built from a description of
Stage Manager's behaviour and not from its code. Stage Manager runs a proposal through a fixed
set of steps. Bouncer is meant to run any workflow, with the proposal as the first one.

Two words used in this plan:

- A **module** is one part of the program with one job and a clear edge. It can be built, tested
  and replaced without opening the others.
- The **checking module** is the part that stops work and holds it against locked rules before it
  may go on. It was the first meaning of the name Bouncer.
  `docs/verification-engine-2026-12-03.md` describes it.

## The rule that orders the stages

The builder is an AI agent, and it can write every file in its working folder. So the locks go
in before the building starts, and each lock sits where the agent cannot write: on GitHub, in a
folder mounted read-only, or on Mia's Mac.

## The stages

| Stage | What it does | State |
|---|---|---|
| 0. Mia's decisions | The brainstorm, then sheets of questions, each with a recommendation and a default. | Started. |
| 1. A home with a lock | A private repository, and rules on GitHub for `main`. | Done, in the form Mia chose. See below. |
| 2. The foundation | Secrets, dev ops, receipts, and the separation that stops an agent from passing itself. | A review is in flight. |
| 3. The agent's kit | The record, a small plugin, and the Rust tools. | The record is started. |
| 4. The description and the design | What Stage Manager does, Mia's keep, fix or drop on each item, then the modules. | Proposal. A first draft of the description is in flight. |
| 5. The checking module first | It is built before the rest, because it judges the rest. | Proposal. |
| 6. Build rounds | One thin workflow through every module, then one slice for each pull request. | Proposal. |

Stages 1 to 3 do not depend on Stage Manager. Stage 4 is drafted now and is refreshed when
Stage Manager's build stops.

## Stage 0: Mia's decisions

- Questions come in sheets. Each question has a recommendation and says what happens if she
  gives no answer.
- A sheet is ordered so that an answer never changes a question above it.
- Every answer goes into `HANDOFF.md` with her words, and into `LOG.md`.

**Done when:** every question that blocks stages 1 to 3 has an answer of hers in `HANDOFF.md`.

## Stage 1: a home with a lock

The organisation already has a rule for every repository: a change to the default branch comes
only through a pull request, and its commits are signed. This session read that rule on
4 December 2026. So the first files cannot be pushed to `main` directly.

1. Create a private repository in the organisation, with a board. GitHub starts it with one
   empty commit on `main`.
2. Put the files of this folder on a branch, in signed commits, and open pull request number 1.
   `ci-ok` runs on GitHub's own machines for the first time. Mia merges it.
3. Add a rule set for this repository: a pull request, and `ci-ok` passing on an up-to-date
   branch. Nobody can bypass it.
4. Show by trying that a pull request with a failing check cannot merge.

**Changed on 3 December 2026 (Pacific), on Mia's word.** The plan first gave the builder an
account of its own and asked for Mia's approval on every pull request. She no longer has the
login of the old second account, and chose to have every session use her credential, with no
required approval, as the organisation has always worked. She merges by hand. `HANDOFF.md` has
her words.

**Done when:** a pull request with a failing check cannot be merged. This was shown with pull
request 4 on 4 December 2026 (UTC): GitHub reported the merge as blocked.

**What this stage does not give:** GitHub cannot tell Mia from an agent that uses her
credential. Such an agent could merge a pull request whose check passes, and could change the
check. Stage 2 is meant to close both, with the judge repository and the key that needs her
touch.

## Stage 2: the foundation

The review in `dev/tmp/bouncer-foundation-2026-12-04/` came back on 4 December 2026. Nothing in
it was built or tried: every design is on paper, and it lists what it could not verify. The
plan takes these from it, each on Mia's word. Sheet 2 in `HANDOFF.md` asks her.

1. **Clean up first.** The eight steps of its page 4, starting with the cloud key that an agent
   printed, the two token-shaped values in the shell profile, and the `gh` token that can
   administer the organisation. While that token is on the Mac, an agent session there can
   remove every lock of stage 1.
2. **The judge repository.** The checks that count move to a second private repository that
   the builder's credential cannot open. Before it is built, two things are tried on a
   throwaway repository, because the review could not verify them: that the product repository
   can run a check held there, and that a credential without the right to change workflow files
   is refused when it tries.
3. **What the judge checks beyond the tests:** it reads the test tool's structured results,
   keeps a list of tests that were deleted, skipped or loosened, proves that each new test
   fails on the old code, and breaks changed lines to see that a test notices.
4. **Receipts.** One small signed file for each merge, which ties the verdict to the commit, the
   version of the checks, the hashes of the raw outputs and Mia's approval. Each receipt holds
   the fingerprint of the one before, in a third private repository. Mia checks one with one
   command.
5. **Mia's touch.** A change to the checks, and a release, need a tag signed with a key that
   needs her touch on the Mac.
6. **Privacy of the process.** Whether the agents' plans may train on the code is checked. Test
   data stays made up. No private text goes into a log or a receipt.
7. **What waits:** tests the builder never sees (stage 5), a second AI reviewer, faster CI
   machines, GitHub's paid secret scanning, and GitHub's Enterprise plan.

**Done when:** each item that Mia accepts from the review is either done, with its proof in
`LOG.md`, or is a card on the board with an owner.

## Stage 3: the agent's kit

- **The record:** `PLAN.md`, `HANDOFF.md` and `LOG.md`. `PLAN.md` is in the repository, so a
  change to the plan goes through a pull request. `HANDOFF.md` and `LOG.md` are kept in the
  main checkout on Mia's Mac and are not in the repository, on her word of 3 December 2026, so
  that an entry needs no pull request. They exist only there. `AGENTS.md` should name all
  three, and that change to `AGENTS.md` goes in a pull request of its own.
- **A small plugin** in the builders' sandbox, with the hooks and the red-green skill only. The
  hooks are reminders. They are not locks.
- **The Rust tools:** `cargo-mutants`, `proptest`, `cargo-insta`, `cargo-llvm-cov`, `gitleaks`,
  `shellcheck` and `actionlint`, added to `scripts/setup.sh` in a pull request of its own.
- **Red, then green, for Rust:** a program runs the new test, refuses a "red" that passes, and
  keeps a hash of the test, so that a "green" from a changed test is refused.
- **The scripts run on the Mac as well as in the sandbox.** Today `scripts/status.sh`,
  `scripts/watch.sh` and `scripts/agent.sh` call `flock`, which the Mac does not have.

**Done when:** a new session that reads only `AGENTS.md` can say where the work stands and what
Mia decided, and `just setup` followed by `just ci` passes in a fresh checkout in the sandbox
and on the Mac.

## Stages 4 to 6, in short

These are a proposal. They get their own detail when Mia accepts them.

- **Stage 4:** readers who see Stage Manager write down what it does. Mia marks each item keep,
  fix or drop. The parts that any workflow needs are split from the parts that only a proposal
  needs. The modules are then designed from the description alone.
- **The white room:** builders never open Stage Manager's code. Proj-mgmt is not mounted in
  their sandbox. They get the description, Mia's decisions, and the results of the old tests.
- **Stage 5:** the checking module is built first.
- **Stage 6:** each slice is one worktree and one pull request. It is reviewed as it lands. It
  comes to Mia after two rounds of fixes at most.

## Who does what

- **The planning session** (on the Mac, in `dev/`) keeps this plan, `HANDOFF.md` and the log,
  asks Mia the questions, and sets up GitHub on her word. It has read Stage Manager's documents,
  so it does not build the engine.
- **The Bouncer session** (in the sandbox) built the ground in this folder. Changes inside the
  repository are its work, through pull requests.
- **Mia** decides, merges each pull request by hand, and holds the keys.
