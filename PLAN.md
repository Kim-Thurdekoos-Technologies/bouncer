# Plan: build Bouncer

Written on 4 December 2026 (UTC) by the planning session, with Mia. It is the high-level plan.
Mia said on that day: "Okay so lets start with stage 0-3". Stages 0 to 3 were started on that
word. Later that day she said: "lets work in our own work tree for Description and design".
Stage 4 was started on that word. She has not confirmed that reading. Stages 5 and 6 are a
proposal that she has not accepted.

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
| 0. Mia's decisions | The brainstorm, then sheets of questions, each with a recommendation and a default. | Done for stages 1 to 3, apart from the brainstorm. See below. |
| 1. A home with a lock | A private repository, and rules on GitHub for `main`. | Done, in the form Mia chose. See below. |
| 2. The foundation | Secrets, dev ops, and the separation that stops an agent from passing itself. | Closed on Mia's word. See below. |
| 3. The agent's kit | The record, the Rust tools, and the scripts a builder works with. | Done, apart from what is listed as left. See below. |
| 4. The description and the design | What Stage Manager does, Mia's keep, fix or drop on each item, then the modules. | Started. The first page is merged and waits for Mia's marks. See below. |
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

**Not held: the brainstorm.** Mia asked for it on 4 December 2026 (UTC), before the plan. She
gave the scope of Bouncer in one message. Seven questions were put to her then and have no
answer: who uses Bouncer first, the first usable thing, what must never happen again, her place
in the loop, a date, what Bouncer must not become, and wild wishes. It belongs before the
design of the modules in stage 4.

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

**Changed again in stage 2.** The check that the rule requires is now `judge / verdict`, and
not `ci-ok`. The branch need not be up to date. That rule was switched off on Mia's words "yes
to upto date.", which were read as a yes to switching it off. She has not confirmed that
reading.

**Done when:** a pull request with a failing check cannot be merged. This was shown with pull
request 4 on 4 December 2026 (UTC): GitHub reported the merge as blocked.

**What this stage does not give:** GitHub cannot tell Mia from an agent that uses her
credential. Such an agent could merge a pull request whose check passes, and could change the
check. Stage 2 is meant to close both, with the judge repository and the key that needs her
touch.

## Stage 2: the foundation

Closed on 3 December 2026 (Pacific time), on Mia's word. A review in
`dev/tmp/bouncer-foundation-2026-12-04/` gave the list. This is what was done, what she
dropped, and what she accepted as it is.

**Done.**

- **The judge.** The checks that count are in the private repository `bouncer-judge`. `bouncer`
  calls them at one exact commit, and the rule on `main` requires the result,
  `judge / verdict`. The judge compares ten check files with its own copies before it runs
  them. `docs/adr/0002-judge-repository.md` has the decision, and it is accepted. A pull
  request that changed a check file was blocked, which was shown by trying.
- **A narrow token for the sandbox.** The sandbox `claude-bouncer` works with a token for
  `bouncer` only, which can write code and open pull requests. It cannot read the judge and
  cannot change a workflow file. The sandbox tool keeps the token outside the sandbox.
- **SSH from the sandbox.** Network rules deny SSH to GitHub for `claude-bouncer`, and git in
  that sandbox goes over the web address.
- **The organisation.** Two-factor sign-in is required. The Claude GitHub App is limited to
  selected repositories. The second account was removed. `bouncer` runs only GitHub's own
  actions and two named ones, each pinned by hash.
- **Secrets on the Mac.** Two commented-out exports with token-shaped values were deleted from
  the shell profile. Mia believes that the cloud key which an agent printed was replaced.

**Dropped by Mia,** as more than the work needs: the key that needs her touch, and the
receipts.

**Accepted by Mia as it is.**

- Sessions on the Mac keep her full credential, which can administer the organisation.
- Every sandbox can use the SSH key of the Mac. For `claude-bouncer` the ordinary paths are
  denied. One path is left to a builder that looks for it.

**What this leaves open.** Nothing proves that a merge was Mia's decision. A session on the
Mac can change the judge and the rules. The judge does not yet notice a test that was deleted
or loosened, prove that a new test fails on the old code, or break changed lines to see that a
test notices. It does not compare `Cargo.toml`, the test scripts of the tooling, or the caller
workflow. The judge repository has no checks of its own.

The narrow token and the network rules are set for the sandbox `claude-bouncer` alone. Any
other sandbox that works on this folder is outside them, until it is given the same.

**Superseded on 6–8 December 2026 (Pacific time), see [ADR 0005](docs/adr/0005-builder-identity-and-judge-enforcement.md).**
`claude-bouncer` and legacy sandboxes were retired in favor of two hardened Antigravity (`agy`)
sandboxes under `~/dev/bouncer-parent/`: `shell-bouncer` (`bouncer` only, `workflows: write` off)
and `shell-bouncer-judge` (`bouncer-judge` only, `workflows: write` on). Both use `athurdekoos-bot`
with separate single-repo fine-grained PATs, fresh container-only signing keys, global
`ssh.agentForwardingEnabled = false`, and per-sandbox SSH/port-443/Cloudflare/Gmail deny rules.
`HANDOFF.md` and `LOG.md` now live in `~/dev/bouncer-parent/` outside both git repos.

## Stage 3: the agent's kit

**Done.**

- **The record:** `PLAN.md`, `HANDOFF.md` and `LOG.md`. `PLAN.md` is in the repository, so a
  change to the plan goes through a pull request. `HANDOFF.md` and `LOG.md` are kept in the
  main checkout on Mia's Mac and are not in the repository, on her word of 3 December 2026, so
  that an entry needs no pull request. They exist only there. `AGENTS.md` names all three.
  Since 4 December 2026 the log holds one line for each thing that happened, and a hook writes
  down what Mia types.
- **Pull request bases.** Independent worktrees open PRs against the default branch with
  `just pr`. Dependent work can name its base with `--onto <branch>`.
- **Signed commits in the sandbox.** A key made inside the sandbox `claude-bouncer` is
  registered on GitHub for signing only, and git there signs every commit. A test commit from
  the sandbox was read back from GitHub as verified.
- **The tools.** `scripts/setup.sh` also installs `cargo-insta`, `cargo-llvm-cov`, `gitleaks`,
  `shellcheck` and `actionlint`, and warns when signing is off. `cargo-mutants` was there
  already.
- **Red, then green, for Rust (retired 8 December 2026).** `just red` and `just green`
  (`scripts/redgreen.sh`) were initially added in Stage 3 and later removed in `bouncer-judge#86`
  and `bouncer#290` as redundant alongside `cargo-mutants` in `bouncer-judge`.
- **The builder was told.** The session in the sandbox read a note about the narrow token, the
  judge, signing and `just pr`, and answered each point.
- **The kit works from a clean clone.** On 4 December 2026 the session in the sandbox ran
  `just setup` and then `just ci` in a fresh clone there, and both ended with exit code 0. The
  tools and crates were already on that machine, so a clean machine has not been tried.

- **The page in `~/dev/tmp/bouncer-handoffs/` was reviewed,** as Mia asked on 3 December 2026.
  It is a request to plan the shape diff comment. See "Asked for by Mia, and not yet in a
  stage".

**Left.**

- **Pin the versions of the tools in `scripts/setup.sh`.** The cargo tools are installed at
  the newest release. The repository waits seven days before it takes a new release of a
  dependency, and the tools should follow the same rule.
- **The fingerprint of red, then green, covers the whole file.** A test that sits in the same
  file as its code can never go green. Builders keep new tests in `tests/` until the
  fingerprint covers the test alone.
- **A small plugin in the sandbox,** with the hooks and the red-green skill of the kit. It is
  open whether this is still wanted, now that the repository has its own hooks and its own
  tool for red, then green.
- **Three faults found on 4 December 2026.** Dependabot's weekly run for actions fails,
  because it cannot read the judge repository. On the Mac the stop hook waits 90 seconds and
  gates nothing, for want of `flock`. The edit guard works on the Mac only through a link to
  GNU `realpath`.
- **The merge review of the guards and the launcher.** Mia put it off on 3 December 2026 until
  the building starts, and asked to be reminded then. No verdict exists.

**Dropped by Mia** on 3 December 2026: making `scripts/status.sh`, `scripts/watch.sh` and
`scripts/agent.sh` run on the Mac. They call programs that the Mac does not have. Builders work
in the sandbox, and the judge checks every pull request on GitHub.

**Done when:** a new session that reads only `AGENTS.md` can say where the work stands and what
Mia decided, and `just setup` followed by `just ci` passes in a fresh checkout in the sandbox.
The second half was shown on 4 December 2026, in a clean clone.

## Stage 4: the description and the design

Started on 4 December 2026 (UTC), on Mia's words quoted at the top of this page.

Readers who see Stage Manager write down what it does. Mia marks each item keep, fix or drop.
The parts that any workflow needs are split from the parts that only a proposal needs. The
modules are then designed from the description alone.

**Done.**

- **A draft of the description:** 62 things that Stage Manager does, in eight groups. It is on
  Mia's Mac in `~/dev/tmp/bouncer-inventory-2026-12-04/`, and not in this repository. Its
  reader ran nothing, and it describes one hour of Stage Manager's build.
- **The keep, fix or drop sheet:**
  [docs/description/keep-fix-drop.md](docs/description/keep-fix-drop.md). It has one row for
  each of the 62, with a recommendation, and six questions that come first. Nothing on it is
  decided until Mia marks it.

**Left.** The order is a proposal.

1. Mia answers the six questions of the sheet, then marks the 62 rows.
2. The brainstorm of stage 0.
3. Three decisions that the sheet does not ask and that have no default: what Bouncer runs on
   (the same workflow service as Stage Manager, another, or its own store), what a person uses
   first (the command only, or also an API and a screen), and the privacy rules that the first
   module needs.
4. One page of words, with one meaning for each. In Stage Manager "check" has five meanings.
5. The split of the kept and fixed rows into what any workflow needs and what only a proposal
   needs.
6. The design of the modules, as a record in `docs/adr/`, marked "Proposed" until Mia accepts
   it. The checking module gets its own.
7. A decision on whether the pages of the draft come into this repository. The page that names
   the old code never does.
8. A refresh of the description when Stage Manager's build stops. A row whose entry changed is
   open again, whatever its mark.

**Done when, as a proposal:** Mia has marked every row, or has said which recommendations
stand as assumptions, and she has accepted a record that names the modules and what each one
owns.

## Asked for by Mia, and not yet in a stage

Mia asked for both on 4 December 2026. Her full words are in `HANDOFF.md`.

### A grading matrix that GitHub runs as a check

On 4 December 2026 Mia asked that Bouncer "run a ai grading bot matrix as test that will be
used by github as a one it's tests", by the same mechanism as in Stage Manager. Stage Manager
had two tools that fit: deterministic grading against locked requirements, and an AI model
judging plan completion lines.

On 5 December 2026 Mia initially settled the question as non-blocking deterministic CI only. On
**8 December 2026** Mia superseded that rule for GitHub PR checks in [ADR 0005](docs/adr/0005-builder-identity-and-judge-enforcement.md):

- **Split Rulesets on `main`:** Ruleset A (zero-bypass) enforces deterministic checks
  (`judge / verdict`, `deterministic / *`); Ruleset B (Admin-bypassable) enforces PyTorch/NumPy-style
  per-category Fastino GLiDE Check Runs (`decision-model / *`: `promise-match`, `scope-discipline`,
  `pr-description-match`, `mutant-triage`) that **block immediately** for builders while letting
  `@athurdekoos` alone override a false positive or API outage.
- **Deterministic checks stay primary:** The [slice contract](docs/done-when-contract.md)
  (`approved-to-build`, frozen `Done when` selectors, `cargo-mutants`) and consolidated whole-engine
  requirements grade (D-01, `bouncer-judge#44`) remain deterministic and non-bypassable in
  `bouncer-judge` (D-02 deferred in `bouncer-judge#58`–`#61`). Judge and decision-model epics live
  natively in `bouncer-judge` (`bouncer-judge#29`–`#82`). Earlier model-verdict and model-impact
  issues (`#66`–`#69` and `#83`–`#86`) remain closed in `bouncer`.

### The shape diff comment on a pull request

She said: "I want a post by the sand box that will post the updated shape diff as a comment.
Only for reading? What ever is easier". She then asked for it to be in this plan.

- **How it was read:** the builder in the sandbox posts the comment on its pull request and
  replaces it on each push. It is for reading and holds no merge. She has not confirmed this.
- **What exists:** the command that prints the comment, in another repository of hers. Nothing
  posts it.
- **What stands in the way:** shape reads programs that are declared as tables in Python and
  JavaScript. Bouncer is Rust, so today the comment would have nothing to show. The command
  also lives in a folder that the sandbox cannot see.
- **A first step, as a proposal:** decide in the design of stage 4 that Bouncer's state
  machines and workflow definitions are tables in data files that shape can read. The posting
  can be tried from the sandbox with a made-up table before any Rust exists.

## Stages 5 and 6, in short

Stage 5 is underway (`checking-module-core`, `store-01`, `workflow-01`, and `workflow-04` merged).

- **White room lifted (8 December 2026):** Mia dropped the white-room restriction (*"you can drop
  the clean room model, at this point you don't need it"*). Builder sandboxes still mount only
  their own repo for clean isolation.
- **Stage 5:** `bouncer-core` (checking module and workflow engine), `bouncer-store` (SQLite unified
  event log), and `bouncer-cli`.
- **Stage 6:** `bouncer-privacy` (native Rust privacy gate + Fastino GLiDE classifier harness) and
  `bouncer-proposal`, built one slice per worktree and pull request.

## Who does what

- **The strategic coordinator session** (on Mia's Mac, in `~/dev/bouncer-parent/`) keeps
  `HANDOFF.md` and `LOG.md` outside both repositories, coordinates cross-repo SHA-pin handshakes,
  and manages sandbox provisioning and GitHub rulesets on Mia's word.
- **The `shell-bouncer` sandbox** (`athurdekoos-bot`, PAT #1, mounts `bouncer/` only) runs parallel
  Rust builders in `.claude/worktrees/<name>` via `just agent`.
- **The `shell-bouncer-judge` sandbox** (`athurdekoos-bot`, PAT #2, mounts `bouncer-judge/` only)
  runs parallel judge builders on native GitHub Issues (`gh issue list --label ready`) and local
  fixture/live Fastino GLiDE evals (`just eval`).
- **Mia (`@athurdekoos`)** decides, sets GitHub policy, and merges every pull request by hand (or
  explicitly authorizes a named PR merge).
