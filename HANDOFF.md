# Handoff: build Bouncer

Read this before working here. It says where the work stands and what Mia decided. `PLAN.md`
has the order of the work, and `LOG.md` has what happened.

## Where we are

Update this block when a stage ends or a sheet of decisions is answered.

- **4 December 2026, 03:12Z.** Stage 1 of `PLAN.md` is under way. Nothing of the engine is
  built.
- **Done on GitHub, on Mia's word:** the private repository
  `Kim-Thurdekoos-Technologies/bouncer` exists and is empty. Its board is number 11, "bouncer
  board". `Pigeon-bit` is an ordinary member of the organisation with write access to `bouncer`,
  and Mia is the only owner. The repository runs only GitHub's own actions and two named
  actions, each pinned by hash.
- **Waiting on Mia, first:** one empty commit on `main`. The kit's hook refuses a push to
  `main` by an agent, and an empty repository has no branch to open a pull request against.
  The planning session gave her the command.
- **Ready for when `main` exists:** a copy of the 87 files, in the planning session's scratch
  folder. `gitleaks` 8.30.1 found no secret in it at 02:59Z. A test showed that a signed commit
  can be made on the Mac.
- **Not confirmed:** that the checks pass on the files as they are. The Mac lacks `flock` and
  other tools the scripts need. GitHub will run the checks on pull request number 1.
- **Waiting on Mia, after that:** to merge pull request number 1 and the pull request for the
  code owners file, to make the builder's credential while signed in as `Pigeon-bit`, and the
  clean-up steps of sheet 2.
- **Waiting on Mia, and not blocking:** her handoff about `merge-review` as an automatic
  reviewer on GitHub. Ask her again.
- **Owed to Mia:** a reminder, when the building of Bouncer starts, that the sandbox session
  asked for a merge review of the multi-agent tooling. See "The merge review that was put off".
- **Files here that still say Bouncer is the gate only:** `README.md`, `AGENTS.md` and
  `docs/verification-engine-2026-12-03.md`. The first two need a change, in a pull request.

## What Mia decided, and when

Her words are quoted as she wrote them. Dates are Pacific time.

### The name and the place, 3 December 2026

| What | Her words |
|---|---|
| The name | "Okay let's go with Bouncer." |
| Where it lives | "I want Bouncer to live at the dev level not the project management level." |

### What Bouncer is, 3 December 2026

| What | Her words |
|---|---|
| A full rewrite | "Bouncer is going to be a full Rust greenfield rewrite of Stage Manager." |
| A modular backend | "we need to identify a way to capture the parts of Stage Manager that matter into a fully reusable backend that's modular." |
| A UI, and any workflow | "We can build on top of a UI that will help us expand the capabilities of Stage Manager from a simple proposal machine to a workflow machine." |
| Why | "Basically stage manager is bunch of scrips in a trench coat acting as a single unit and it's messy. I want to archecte the whole thing green field. Basically like a white room." |

### How it is built, 3 December 2026

| What | Her words |
|---|---|
| Speed | "The main motivation is I'm trying to streamline wall-clock development time." |
| The foundation | "That also means creating the actual software corectly and sourinding tools accoringly, including secret keeoing, and good dev ops things we need to do." |
| Passes and receipts | "We need to seperate out the AI's ability to artifically pass tests and harden and privacy that whole prosses with reciepts" |
| A project, with a log | "I want to run this as a project. then once we get the high level plan in place we can execute make we keep a running log per norms." |
| The start | "Okay so lets start with stage 0-3" |

### Stage Manager, 3 December 2026

| What | Her words | How it was read |
|---|---|---|
| Where its build stops | "I'm going to get it step 6 then stop before step 7" | As round 6 of Stage Manager's `PLAN.md`: her own Mac and the first real bid. She has not confirmed this reading. |

### Sheet 1, answered on 3 December 2026

| Question | Her words | How it was read |
|---|---|---|
| 1. Bouncer names the whole rewrite, and the repository is `bouncer` | "yes" | As written. |
| 2. A private repository with a board | "in kt-tech. Also make sure kt-tech refrences the org, I don't want to write out the full name" | "kt-tech" is her short name for the organisation `Kim-Thurdekoos-Technologies`. |
| 3. The files go in as pull request number 1 | "yes you have pushing rights to kt-tech." | As written. |
| 4. She approves every merge | "Yes, but I want to make sure we use the .claude/skills/merge-review/SKILL.md. maybe. can we add this to the github org as an automated reviewer. I am working on a handoff for you for 4. as well, ask again later. This may be a significant added complication" | She approves every merge. The automatic reviewer is open until her handoff arrives. |
| 5. The builder's account | "sure we can make pigeon bit the ai" | `Pigeon-bit` becomes an ordinary member and the builder's account. |
| 6. The white room | "I don't know, what do you think" | She asked for the planning session's view a second time. See "Open, and not decided". |

### Sheet 2, answered on 3 December 2026

| Question | Her words |
|---|---|
| 1. The three clean-up steps that need her login | "yes when you tell me" |
| 2. Tighten the organisation's settings | "yes" |
| 3. Two more private repositories, for the checks and the receipts, after a trial | "yes" |
| 4. A signing key on the Mac that needs her touch | "yes" |
| 5. Whether her Claude and Codex plans may train on her code | "they cannot" |

### The merge review that was put off, 3 December 2026

Recorded in `LOG.md` by the session `bouncer-b6` at 02:37Z. The sandbox session had asked for a
merge review of the multi-agent tooling.

| What | Her words | How it was read |
|---|---|---|
| The review waits | "okay that's a bit too restrictive right now, can we let it work for now, we havn't started the project, tell it remind when we start building bouncer about this" | The review is put off, the sandbox session keeps working, and she is reminded when the building starts. No rule in `AGENTS.md` changed. She has not confirmed this reading. |

## Open, and not decided

- **The white room.** Mia has twice asked what the planning session thinks. It takes the strict
  form as the working rule: builders never open Stage Manager's code, and proj-mgmt is not
  mounted in their sandbox. A strict rule can be loosened later, and a loose one cannot be made
  strict again. She can change this with a word.
- **`merge-review` as an automatic reviewer on GitHub.** Her handoff is coming. Nothing is built
  for it. The foundation review's advice is that an AI review may advise and must never count
  as her approval.
- **Where Stage Manager's build stops.** Read as the end of round 6. Not confirmed.
- **Whether builders may see Stage Manager's interface document.** It is not code, and it
  carries the old shape.
- **The organisation's rules for actions.** Nine other repositories use actions pinned only by
  a tag, in 55 places. Requiring a hash for the whole organisation would stop their workflows.
  So the rule is set on `bouncer` only, and the rest waits for those workflows to be pinned.
- **The nine questions of the tool review,** in
  `dev/tmp/bouncer-tool-review-2026-12-03/README.md`, under "Questions that are yours".

## Sheet 1: what stage 1 needs

Asked on 4 December 2026, 02:35Z. Questions 3 and 5 were reworded at 02:55Z, after the
foundation review and a read of the organisation's rules. Answered: see "Sheet 1, answered
on 3 December 2026" above.

1. Is Bouncer the name of the whole rewrite, and is the repository named `bouncer`?
2. May the planning session create a private repository `bouncer` in the organisation, with a
   board?
3. May it put the files, as they are, on a branch in signed commits and open pull request
   number 1, for you to merge? (First asked as a direct first commit. The organisation's rule
   does not allow that.)
4. Do you approve every merge into `main`?
5. Who is `Pigeon-bit`, the second owner of the organisation? If it is an account for agents,
   may it become an ordinary member and be the builder's account? If it is a person, may a new
   account be made for the builder, as a third seat at 4 dollars a month? (First asked as a
   narrow credential on your own account. That would leave nobody to approve.)
6. Is the white room strict: builders never open Stage Manager's code?

## Sheet 2: what stage 2 needs

Asked on 4 December 2026, 02:55Z. Answered: see "Sheet 2, answered on 3 December 2026" above.
The full list of 13 decisions, with costs, is
in `dev/tmp/bouncer-foundation-2026-12-04/decisions-for-the-owner.md`.

1. Will you do the three clean-up steps that need your login: switch off the cloud key that an
   agent printed, revoke the two tokens in your shell profile and delete the lines, and sign
   `gh` in again without the right to administer the organisation? The third comes after
   stage 1, which needs that right once.
2. May the planning session tighten the organisation's settings while it still has that right:
   require two-factor sign-in, allow only pinned actions from a short list, and make new
   narrow tokens wait for your approval? You would limit the Claude GitHub App yourself, in the
   browser.
3. May there be two more private repositories, one for the checks and one for the receipts,
   after a trial on a throwaway repository?
4. Will you set up a signing key on the Mac that needs your touch, for changes to the checks
   and for releases?
5. Will you look at whether your Claude and Codex plans may train on your code?

Defaults that hold if you say nothing: the organisation stays on the Team plan, receipts are
signed with a key that the judge holds and nothing is published, GitHub's paid secret scanning
is not bought, there is no second AI reviewer, CI runs on the standard machines, and the tests
that the builder never sees wait for stage 5.

## Outside this folder

| Thing | Where | What happens without it |
|---|---|---|
| Stage Manager | `dev/proj-mgmt/stage-manager/` | It is what Bouncer is described from. Builders do not read it. |
| The tool review | `dev/tmp/bouncer-tool-review-2026-12-03/` | The 56 findings on the old checking tools are lost. `dev/tmp` is not kept safe. |
| The two reviews in flight | `dev/tmp/bouncer-inventory-2026-12-04/` and `dev/tmp/bouncer-foundation-2026-12-04/` | Stages 2 and 4 have no input. |
| GitHub | The organisation `Kim-Thurdekoos-Technologies` | No lock and no CI. |
