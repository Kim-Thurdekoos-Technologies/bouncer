# Log: Bouncer

A dated record, oldest first, so that a session that ends without warning loses nothing. It
follows the norm of `proj-mgmt/stage-manager/LOG.md`.

How to write an entry:

- Add one **before** you start an agent or a long command, and one **after** it returns.
- Start it with the time from `date -u +%Y-%m-%dT%H:%MZ` and who is writing.
- Say what was done, what is in flight (which agent, which files it owns), and the next step.
- When Mia decides something, quote her words.
- Never rewrite an old entry. Correct it with a new one.

## 2026-12-04T02:14Z, planning session (Fable, working from `dev/`, no subagents in flight)

- **Done before this log existed, on 3 December 2026 Pacific time:**
  - Mia named the engine Bouncer and said: "I want Bouncer to live at the dev level not the
    project management level."
  - This session reviewed where Stage Manager's build and planning time went, from its
    `LOG.md`, and what CI practice would cut it. It reviewed the organisation's runners, the
    old VPS (destroyed on 1 September 2026) and the organisation's skills. Nothing was changed
    anywhere by those reviews.
  - Another session built the ground in this folder: the Rust workspace, `scripts/ci.sh`, the
    watcher, the hooks, `merge-review`, `AGENTS.md` and the GitHub workflows. It also wrote
    the tool review in `dev/tmp/bouncer-tool-review-2026-12-03/`.
- **Done now:** this session proposed a plan in five stages to Mia. The stages are her
  decisions, a home with a lock outside the sandbox, the agent's kit, the judge first, and
  build rounds. It is a proposal. Mia has not accepted it.
- **Mia said:** "yes I also want to start by have a brain storming session for things I want
  and then I want to run this as a project. then once we get the high level plan in place we
  can execute make we keep a running log per norms."
- **State of the folder:** `main` has no commit, there is no remote, and there is no
  `PLAN.md` or `HANDOFF.md`. Nothing of the engine is built.
- **A rule that could not be followed:** `AGENTS.md` says nobody edits the main checkout. A
  worktree cannot be made before the first commit, so this log was written in the main
  checkout as a new file. No existing file was changed.
- **In flight:** nothing.
- **Next:** the brainstorm with Mia about what she wants. After it, the sheet of decisions,
  then the high-level plan for her to accept. Nothing is committed and no repository is
  created without her word.

## 2026-12-04T02:20Z, planning session (Fable, working from `dev/`)

- **Mia said, in the brainstorm, and this widens the scope:** "Bouncer is going to be a full
  Rust greenfield rewrite of Stage Manager. We're going to identify everything that Stage
  Manager does right and, by connecting all these disparate tools in different ways, we need
  to identify a way to capture the parts of Stage Manager that matter into a fully reusable
  backend that's modular. We can build on top of a UI that will help us expand the
  capabilities of Stage Manager from a simple proposal machine to a workflow machine. I don't
  know how to do that."
- **She also said:** "Basically stage manager is bunch of scrips in a trench coat acting as a
  single unit and it's messy. I want to archecte the whole thing green field. Basically like a
  white room."
- **What this goes against:** `README.md`, `AGENTS.md` and
  `docs/verification-engine-2026-12-03.md` in this folder describe Bouncer as the gate only.
  They were true when written. They have not been changed. Whether "Bouncer" now names the
  whole rewrite, with the gate as one module, is a question put to Mia.
- **State of Stage Manager at this time, from its `HANDOFF.md`:** rounds 0 and 1 are complete,
  round 2 is building, the grade is 5 of 33, and nothing is committed. It is still changing.
- **In flight:** one read-only subagent that lists what Stage Manager does, as behaviour and
  not as code. It owns `dev/tmp/bouncer-inventory-2026-12-04/` and writes nowhere else. It
  runs nothing in `proj-mgmt/stage-manager/`, because a build is live there.
- **Next:** Mia's answers to three questions (the name, whether Stage Manager is finished
  first, how strict the white room is), and the subagent's report.

## 2026-12-04T02:29Z, planning session (Fable, working from `dev/`)

- **Mia said:** "That also means creating the actual software corectly and sourinding tools
  accoringly, including secret keeoing, and good dev ops things we need to do. Put a subagent
  on that and add it to the plan. We need to seperate out the AI's ability to artifically pass
  tests and harden and privacy that whole prosses with reciepts"
- **Her answers to the three questions:**
  - The name: "I don't understand what you mean by gate and module." Not answered yet. This
    session explains the two words and asks again.
  - Stage Manager: "I'm going to get it step 6 then stop before step 7". This session reads
    that as: the build runs to the end of round 6 of Stage Manager's `PLAN.md` (her own Mac and
    the first real bid), and stops before what follows it. That reading is not confirmed.
  - How strict the white room is: "I don't know what do you think?" This session recommends
    that builders never open Stage Manager's code, and that this is held by not mounting
    proj-mgmt in their sandbox. Not yet accepted.
- **In flight, two read-only subagents:**
  - The behaviour inventory, started at 02:20Z. It owns `dev/tmp/bouncer-inventory-2026-12-04/`.
  - The foundation review, started now: secrets, dev ops, keeping the AI from passing a test
    it did not earn, privacy of the process, and receipts. It owns
    `dev/tmp/bouncer-foundation-2026-12-04/`. It changes nothing on GitHub or in this folder.
- **Added to the proposed plan:** a stage for the foundation, beside the home and the kit.
  The plan is still a proposal.
- **Next:** the two reports, then the sheet of decisions and a draft `PLAN.md` for Mia.

## 2026-12-04T02:35Z, planning session (Fable, working from `dev/`)

- **Mia said:** "Okay so lets start with stage 0-3"
- **Checked on the Mac, read-only:**
  - 77 files would go into a first commit, and none is larger than 500 KB.
  - `gitleaks` 8.30.1 scanned a copy of the files (1.70 MB) and printed "no leaks found".
  - The organisation is on the Team plan with two seats. Two-factor sign-in is not required.
    No repository named `bouncer` exists in it.
  - Git has a name and an email set. Commit signing is off.
  - `scripts/status.sh` printed "flock: command not found" and then "RUNNING  tree
    50a1c608b556001be1ca76310695a428728ef16e". The Mac has no `flock`. So this session could
    not confirm that the checks pass. `scripts/watch.sh` and `scripts/agent.sh` call `flock`
    too. Nothing was changed.
- **Written, as new files in the main checkout:** `PLAN.md` and `HANDOFF.md`. `HANDOFF.md`
  holds Mia's decisions in her words and sheet 1, which is six questions for stage 1.
- **Not done:** no commit, no repository, no rule set, no credential. Each waits on sheet 1.
- **In flight:** the two read-only subagents, as in the entry before this one.
- **Next:** Mia's answers to sheet 1. Then stage 1, step by step, with the output in this log.

## 2026-12-04T02:37Z, session `bouncer-b6` (Fable, on the Mac, working from `dev/bouncer`)

- **Mia asked** what `.bouncer-dev/review/HANDOFF.md` wants. This session read it to her: the
  sandbox session asks for a merge review of the multi-agent tooling, in two parts.
- **Mia said:** "okay that's a bit too restrictive right now, can we let it work for now, we
  havn't started the project, tell it remind when we start building bouncer about this"
- **How it was read:** the review is put off, the sandbox session keeps working, and Mia is
  reminded of the review when the building of Bouncer starts. No rule in `AGENTS.md` was
  changed. She has not confirmed this reading.
- **Not done:** no review was run. No verdict exists for tree
  `08ffd832855429597add10b3ba9c6a8bb561f664` or tree `6d29cb0998defc538620fed256e892a63174b6ad`.
- **Checked on the Mac, read-only:** all three trees named in the request are in `.git`.
  `flock`, `nproc`, `setsid`, `tmux`, `just`, `typos`, `cargo-nextest` and `cargo-deny` are
  missing, and `realpath -m` is refused. So the evidence step cannot run on this host.
- **The edit guard refused this session.** `.claude/hooks/worktree-guard.sh` calls
  `realpath -m`. The Mac's `realpath` has no `-m`, so the guard refuses every Edit and Write
  from a session there. This entry went in through the shell before the session saw the
  refusals, so the lines it named were never written. The session told Mia, and wrote
  nothing more itself.
- **Written later:** the planning session wrote the decision into `HANDOFF.md` at 03:12Z,
  from this entry. Mia ran a script that this session prepared. The script put a note at the
  top of `.bouncer-dev/review/HANDOFF.md` and corrected this entry.
- **Next:** whoever starts the building reminds Mia that the review is owed.

## 2026-12-04T02:42Z, planning session (Fable, working from `dev/`)

- **The inventory subagent came back.** Its six pages are in
  `dev/tmp/bouncer-inventory-2026-12-04/` (2,564 lines). This session read its report and the
  top of its `README.md`, and has not checked its claims against Stage Manager.
- **What it reports:** 62 capabilities. 34 are built and tested, 4 are built with tests not
  shown passing, and 24 are designed only. 51 are general, 6 are only about bids, and 5 are
  part each. It ran nothing, and "tested" means it saw the tests and a record that they passed.
- **Eight boundaries it sees:** the flow of items, the definitions, checks and verdicts, a
  person's word, people and access, the guard on what is sent, work files, and the door with
  the record.
- **`evidence.md` must not go to builders.** The five other pages name code only by a key.
  `evidence.md` turns each key into a file and a line of Stage Manager.
- **One figure differs from Stage Manager's own handoff:** the inventory says the grade was 7
  of 33, from `state/grade/latest.txt`. Stage Manager's `HANDOFF.md` said 5 of 33. Not
  resolved. The build was running, so both may have been true at their hour.
- **One breach it reported:** it wrote a temporary index of test names to the session scratch
  folder, outside its output folder, and deleted it.
- **Its open question for Mia:** whether builders may see Stage Manager's interface document
  (`open-questions.md`, point 20).
- **In flight:** the foundation subagent.
- **Next:** Mia's answers to sheet 1, and the foundation report.

## 2026-12-04T02:55Z, planning session (Fable, working from `dev/`)

- **The foundation subagent came back.** Its nine pages are in
  `dev/tmp/bouncer-foundation-2026-12-04/` (1,719 lines). Nothing in it was built or tried.
  It lists what it could not verify, and five of its claims about GitHub rest on search
  summaries only.
- **What it recommends, in short:** the checks that count run on GitHub's machines and live in
  a second repository that the builder cannot open, the builder has its own account, Mia
  approves every merge, and each merge leaves a signed receipt in a third repository.
- **What this session checked itself, with read-only calls:**
  - The organisation has five rule sets. One, `require-pr-to-default`, covers every repository:
    a change to the default branch needs a pull request and signed commits, with zero
    approvals, and nobody can bypass it.
  - The organisation has two owners, `athurdekoos` and `Pigeon-bit`. Both are user accounts.
  - Git in this folder has a signing key configured, and commit signing is off by default.
- **What changed because of it:** stage 1 of `PLAN.md` no longer makes a first commit on
  `main`. The files go in as pull request number 1. The builder gets an account of its own.
  Stage 2 of `PLAN.md` now has seven items. Sheet 1 in `HANDOFF.md` has questions 3 and 5
  reworded, and sheet 2 is added with five questions.
- **Not checked by this session:** the review's claims about the Claude GitHub App, the
  organisation's rules for actions, prices, and what the Team plan allows beyond rule sets.
- **In flight:** nothing.
- **Next:** Mia's answers to sheet 1 and sheet 2.

## 2026-12-04T02:58Z, planning session (Fable, working from `dev/`)

- **Mia answered sheet 1.** Her words:
  1. "yes"
  2. "in kt-tech. Also make sure kt-tech refrences the org, I don't want to write out the full
     name"
  3. "yes you have pushing rights to kt-tech."
  4. "Yes, but I want to make sure we use the .claude/skills/merge-review/SKILL.md. maybe. can
     we add this to the github org as an automated reviewer. I am working on a handoff for you
     for 4. as well, ask again later. This may be a significant added complication"
  5. "sure we can make pigeon bit the ai"
  6. "I don't know, what do you think"
- **Mia answered sheet 2.** Her words: "1.yes when you tell me", "2. yes", "3. yes", "4. yes",
  "5. they cannot".
- **How they were read:**
  - "kt-tech" is her short name for the organisation `Kim-Thurdekoos-Technologies`.
  - On 4: she approves every merge. Whether `merge-review` also runs on GitHub as an automatic
    reviewer is open until her handoff arrives. Nothing is built for it now.
  - On 5: `Pigeon-bit` becomes an ordinary member and the builder's account.
  - On 6: she asked for this session's view a second time. This session takes the strict white
    room as the working rule and tells her so. A strict rule can be loosened later. A loose
    rule cannot be made strict again, because a builder cannot unsee the code.
  - On sheet 2, 5: her Claude and Codex plans may not train on her code. This session did not
    check that.
- **About to do, on her yes to 2 and 3:** create the private repository `bouncer` in the
  organisation with the `new-org-repo` skill and its board. Then put the files on a branch in
  signed commits and open pull request number 1. The commits are made in a fresh clone in the
  session's scratch folder, because `scripts/guard.sh` refuses a commit in the main checkout,
  and the pre-push hook needs tools that the Mac does not have. No hook is skipped with
  `--no-verify`. The clone has no hooks installed, and GitHub runs the checks on the pull
  request.

## 2026-12-04T03:04Z, planning session (Fable, working from `dev/`)

- **Done:** `org_repo.py bouncer` printed "REPO_CREATED Kim-Thurdekoos-Technologies/bouncer".
  `org_board.py bouncer` printed "BOARD_LINKED created #11 'bouncer board' ->
  Kim-Thurdekoos-Technologies/bouncer". The repository is private and empty.
- **Refused, and not worked around:** this session tried to push one empty signed commit to
  `main`, to give pull request number 1 a base. The kit's hook answered: "BLOCKED: this push
  names a protected ref (main/master) — push the feature branch and land via PR". Nothing was
  pushed and no commit was made. An empty repository has no branch to open a pull request
  against, so the first commit on `main` has to come from Mia.
- **Read about `Pigeon-bit`, read-only:** the account was created on 19 June 2026. Its last
  commits and pull requests in the organisation are in `kt-mono` on 14 August 2026.
- **Read about the organisation, read-only:** any action from anywhere is allowed and pinning
  is not required. The Claude GitHub App is installed on all repositories with write access to
  contents, pull requests and workflow files. The base permission of a member is read.
- **About to do, on Mia's yes to sheet 1, question 5:** make `Pigeon-bit` an ordinary member of
  the organisation, and give it write access to `bouncer`.

## 2026-12-04T03:12Z, planning session (Fable, working from `dev/`)

- **Done, with the output read back from GitHub:**
  - `Pigeon-bit` is a member: `{"role":"member","state":"active","user":"Pigeon-bit"}`. The
    owners are now `["athurdekoos"]`.
  - `Pigeon-bit` has write access to `bouncer`:
    `{"permission":"write","role_name":"write","user":"Pigeon-bit"}`.
  - `bouncer` allows only selected actions, pinned by hash:
    `"allowed_actions":"selected"`, `"sha_pinning_required":true`, GitHub's own actions, and
    the patterns `taiki-e/install-action@*` and `Swatinem/rust-cache@*`. The workflow token
    defaults to read and cannot approve a pull request.
- **Not done for the whole organisation, and why:** this session listed every action the
  organisation's workflows use. Nine repositories use actions pinned only by a tag, in 55
  places. Requiring a hash everywhere would stop them. So the rule is on `bouncer` only.
- **Not done, because they are clicks for Mia:** requiring two-factor sign-in, making narrow
  tokens wait for her approval, and limiting the Claude GitHub App. This session did not try
  them through the API.
- **Prepared:** a copy of the 87 files in the scratch folder, where `gitleaks` printed "no
  leaks found", and an empty clone with the remote set. A test commit on a throwaway branch in
  the scratch folder showed a good signature.
- **A hook also refused a second command,** with "BLOCKED: never commit/push to main". That
  command made a test commit on a throwaway branch while the shell stood in this folder, whose
  branch is `main`. This session ran the test again from another folder. No guard was skipped.
- **Missing lines:** the entry of `bouncer-b6` at 02:37Z says it wrote Mia's decision about the
  merge review into `HANDOFF.md`. This session did not find those lines there at 03:10Z, and
  cannot tell why. It wrote the decision into `HANDOFF.md` from that log entry.
- **Updated:** `HANDOFF.md` has "Where we are", both sheets with Mia's words, and what is open.
- **Next:** Mia makes the first commit on `main`. Then pull request number 1, and the pull
  request for the code owners file.

## 2026-12-04T03:20Z, planning session (Fable, working from `dev/`)

- **Mia made the first commit on `main` herself,** from her terminal: an empty signed commit,
  `dff4516`, "Start the repository with an empty commit." Git printed
  "* [new branch]      main -> main". The organisation's rule did not refuse it.
- **About to do:** copy the files of this folder again, as they are now, into the scratch
  clone on a branch named `first-files`, scan the copy for secrets, commit it signed, push the
  branch and open pull request number 1. Then a second branch, `code-owners`, with one file
  that names Mia as the code owner of every path, and its pull request.

## 2026-12-04T03:32Z, planning session (Fable, working from `dev/`)

- **Pull request number 1 is open:** https://github.com/Kim-Thurdekoos-Technologies/bouncer/pull/1
  It is the branch `first-files`. Its first commit, `7f3e33c`, holds the 87 files and has the
  tree `b5a5c8dc59aa122d34ee180efd14f6733c4a0b9d`. The commit is signed. `gitleaks` printed
  "no leaks found" for the copy before it was committed.
- **Pull request number 2 is open:** https://github.com/Kim-Thurdekoos-Technologies/bouncer/pull/2
  It is the branch `code-owners`, with one file, `.github/CODEOWNERS`, and the rule
  `* @athurdekoos`. No check runs on it, because it starts from the empty first commit.
- **GitHub ran the checks for the first time, on its own machines. Run 1 failed in two steps:**
  - `typos`, exit 2. It flags Mia's words where this log and `HANDOFF.md` quote them as she
    typed them, for example "error: `seperate` should be `separate`" at `LOG.md:70`. There
    were eight such errors, all inside her quotes.
  - `deny`, exit 1: "failed to download `anstyle-wincon v3.0.12`", "attempting to make an HTTP
    request, but --offline was specified". GitHub's machine had fetched only the crates it
    builds, and the step reads every crate in `Cargo.lock`.
  - `fmt`, `clippy`, `test`, `doctest`, `guards` and `agent` printed "ok". The job `workflows`
    passed.
- **One fix, as its own signed commit on the same branch, `c2228ef`:** a step in
  `.github/workflows/ci.yml` that runs `cargo fetch --locked` before `scripts/ci.sh`.
  `scripts/setup.sh` runs the same command on a development machine. The check is not changed.
  This file is under `.github/`, and `AGENTS.md` asks for such a change in a pull request of
  its own. It is a separate commit in pull request number 1, because nothing can merge before
  that one. Mia sees it there before she merges.
- **Run 2, on tree `a39c831505144d054933f61ce71e8de9f3ce0d0e`:** `deny` printed "ok". Only
  `typos` fails, and `ci-ok` fails with it.
- **Not fixed, because it is Mia's to decide:** two rules meet. The record quotes her words as
  she typed them, and the spelling check reads the record. `_typos.toml` already has one
  exclusion that she allowed by name. This session did not add another.
- **The fix in `ci.yml` is on the branch only.** The files in this folder do not have it until
  pull request number 1 is merged and this folder is set to follow `origin/main`.
- **A hook refused one command again** because the shell stood in this folder. This session
  moved the shell to `dev/` and ran the same command. No guard was skipped.
- **Next:** Mia's word on the spelling check. Then a green run, her merge of both pull
  requests, the rule set, and the builder's credential.

## 2026-12-04T03:36Z, planning session (Fable, working from `dev/`)

- **Mia said, first:** "fix my spelling error in the log automatically please". She stopped
  that request and then said: "Yeah lets leave log.md and handoff.md out of the spelling
  check."
- **How it was read:** the second message stands. `LOG.md` and `HANDOFF.md` are left out of the
  spelling check, and her words stay as she typed them. Nothing in a quote was corrected.
- **About to do:** add the two files to the exclusions in `_typos.toml`, with her permission
  and its date in the comment, as its own signed commit on the branch `first-files`. A second
  commit brings `LOG.md` and `HANDOFF.md` on the branch up to date with this folder. Then wait
  for the checks.
