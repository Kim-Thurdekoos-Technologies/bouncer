# Stage 4: keep, fix or drop

> **Superseded as the active feature list on 5 December 2026.** Keep this file as the Round 2
> baseline. The active white-room catalog is [feature-catalog.md](feature-catalog.md), and
> [crosswalk-keep-fix-drop-to-feature-catalog.md](crosswalk-keep-fix-drop-to-feature-catalog.md)
> maps the 62 rows and 6 upfront questions here (plus the 12 omitted Round 2 wishes) to the 106
> entries in `feature-catalog.md`, alongside Mia's 5 December decisions.

Written on 4 December 2026 (UTC) by a session on Mia's Mac, for Mia. It is the first page of
stage 4 of [PLAN.md](../../PLAN.md), "The description and the design". Mia started the stage on
that day with the words "lets work in our own work tree for Description and design".

## What this page is

A draft description lists 62 things that Stage Manager does. This page has one row for each, with
a recommendation. Mia marks each row keep, fix or drop. **Nothing on this page is decided until
she marks it.**

- **Keep:** Bouncer does what Stage Manager does here, as the first cell of the row tells it.
- **Fix:** Bouncer does it in a changed form. The cell "What changes, or why" names the change.
- **Drop:** Bouncer does not do this.

The recommendation and Mia's mark use the same three words, and her mark is her own. A "keep"
from her on a row where I recommend fix means that the change is not made. A "fix" from her with
no other words means the change that the row names. When she wants another change, she says it.

A mark says whether Bouncer does a thing. It does not say when. The order of the building is
stage 6.

**Where a mark goes.** A mark goes in the last cell of its row. An answer to one of the six
questions goes on the line "Mia's answer" under it. The session that hears her writes it there,
with her words, in a pull request. `PLAN.md`, stage 0, says that her answers also go into
`HANDOFF.md` and `LOG.md`.

**What silence means.** One rule holds for a row and for a question. What Mia has not marked or
answered is not decided. The design of the modules may still go on. It then takes the
recommendation, or the line "If you say nothing", as an assumption, and it names each part that
rests on one. Such a part is not decided either, until she marks the row or answers the question.

## Where the rows come from, and what was not checked

- **The draft** is six pages that a reader wrote on 4 December 2026. The planning session started
  that reader. The pages are on Mia's Mac in `~/dev/tmp/bouncer-inventory-2026-12-04/`. They are
  not in this repository. The full entry for each row is in `capabilities.md` there.
- **The exact page.** The rows were drawn from the `capabilities.md` whose SHA-256 is
  `41bd7bc3728b9b341bbb0e9f7259730545b005c8b20d202143702fd704d10b16`. When the description is
  refreshed, each row whose entry changed is open again, whatever its mark.
- **Builders do not read that folder.** It also holds `evidence.md`, and the sandbox cannot see
  it. Whether the other pages come into this repository is a later change.
- **What I read:** five of the six pages. I did not read `evidence.md`, because it names the files
  of the old code. I opened nothing in Stage Manager's folder. So I checked no claim of the draft
  against Stage Manager.
- **The reader ran nothing.** "Tested" below means that the reader saw tests and a record that
  they passed.
- **The draft is of one hour.** It describes Stage Manager between about 01:20 and 02:30 UTC on
  4 December 2026, during round 2 of its build. `PLAN.md` says the description is refreshed when
  that build stops.
- **The recommendations are mine.** "On record as Mia's" means that the draft quotes a decision of
  hers from Stage Manager's own record. I did not see that record.
- **Twelve more things** are wished for or set aside in the draft. They are not on this page.

**The columns.** State is how far Stage Manager got: **Tested**, **Unproven** (built, with tests
not shown passing), **Model** (designed, and a made-up engine that only tests use behaves that
way), or **Design** (designed only). "Apart from the app" means that it is tested by itself and
not yet joined to the running app. Scope is **G** for any workflow, **P** for proposals only,
and **G/P** for part each. In the cell "What changes, or why", a fix row names the change, and a
keep or drop row gives a reason or an open point.

## Six questions first

Each of these touches several rows, so they come before the rows. "Touches" names the rows a
question bears on most. It is not a full list.

1. **Mia's older tools.** Stage Manager calls about twenty of them as outside commands. Among
   them are the scripts that build a bid's documents, the proposal grader, the writing check and
   the client of the decision model. Does Bouncer call them as they are, or are they rewritten
   too?
   - **I recommend:** Bouncer calls them as they are, through row A3. On record as Mia's: "I
     prefer not to rewrite tools but if we need to we can."
   - **If you say nothing:** they are called as they are.
   - **Touches:** the rows where an older tool does the work: A18, B4, C2, C3, C4, C5, C7, C8,
     D2, D4.
   - **Mia's answer:**
2. **What a model may hold up.** On record as Mia's: a score and a decision model's answers never
   stop a bid. The draft finds three places where a model still holds work up. A matrix row that
   no model answered blocks the bid at the last stage. A model that declines sends the work to a
   person. The judge of Stage Manager's own build completes a line only on a model's yes.
   - **I recommend:** one rule. A model's answer is advice. Only a fixed check or a named person
     stops work or lets it through. Where a model was asked and gave no answer, the question goes
     to a person as a wait.
   - **If you say nothing:** that rule.
   - **Touches:** A15, B4, C2, C5, H4.
   - **Mia's answer:**
3. **What stands behind "a named person".** On her own machine nothing can tell Mia from a
   program that runs as her user. The draft says so of Stage Manager. `PLAN.md`, stage 2, says
   the same of merges here, and Mia dropped the key that needs her touch on 3 December 2026.
   - **I recommend:** Bouncer records a person's word with who, when, why and the exact thing it
     was about. Its documents say that this guards against mistakes, and not against a hostile
     program on her own machine.
   - **If you say nothing:** that.
   - **Touches:** A4, A16, B1, B5, D3, D4, E3, E8.
   - **Mia's answer:**
4. **One record of what happened.** Stage Manager has three: the history kept by the workflow
   service it is built on, the item's own list of events, and the audit log. They do not agree on
   what a refused request leaves behind.
   - **I recommend:** one record. Every change and every refusal is written to it once. A refusal
     changes nothing else.
   - **If you say nothing:** one record.
   - **Touches:** A9, A10, E8.
   - **Mia's answer:**
5. **Finished work.** On record as Mia's: a submitted bid leaves the tiles and is listed under
   Finished. As Stage Manager is built, a finished bid would leave that list after 30 days,
   because the workflow service forgets it and nothing else remembers.
   - **I recommend:** a finished item stays listed until Mia removes it.
   - **If you say nothing:** it stays.
   - **Touches:** A6, A8, C8, E10, G1.
   - **Mia's answer:**
6. **Made-up things outside tests.** On record as Mia's: "I don't want any stand-ins or fakes
   anywhere in this." Stage Manager ships a made-up sample workflow outside its tests, and plans
   a command that fills a fresh install with made-up data.
   - **I recommend:** her words hold. The sample lives with the tests, and there is no such
     command.
   - **If you say nothing:** her words hold.
   - **Touches:** F2, H5.
   - **Mia's answer:**

**Not asked here:** whether Bouncer is built on the same workflow service as Stage Manager. In
rows A2, A4, A6 to A12 and A18 the draft names that service as the outside tool that does the
work. A keep or a fix on those rows is about the behaviour. The design of the modules says what
provides it.

## A. Moving work through stages

All twenty are scope G.

| # | What Stage Manager does | State | I recommend | What changes, or why | Mia's mark |
|---|---|---|---|---|---|
| A1 | Describes a kind of work in one file: its stages, its steps, who does each, and where each answer leads. A started item keeps the definition it started with. | Tested; marks and versions are Design | Keep | The file is the only table of what may follow what. | |
| A2 | Starts an item. Its automatic steps run in order, with no further request, until a person must decide. | Tested | Keep | | |
| A3 | Runs an outside command as a step. The step names it by a short name. Exit code 0 passes and any other fails. | Tested; recording files is Design | Fix | A result is pass, fail or did not finish, and never an exit code alone. The definition says what each exit code of a tool means. The files a step wrote are recorded by path and hash. | |
| A4 | Holds an item at a step until a named person decides. A decision names the wait by its id. The refusals come in one fixed order. | Tested | Keep | The draft counts this among what Stage Manager does best. | |
| A5 | Sends an item forward or back by the answer, or hands the decision to another person. | Tested; handing on is Model | Keep | | |
| A6 | Reads one item as it is now: its stage, owner, open waits, whether it is blocked, and its status. | Tested; newer fields are Model | Fix | "Stopped" and "blocked" get one meaning each. Nothing can end an item there, so no item is ever "stopped". A named person can end an item, with a reason. | |
| A7 | Counts the items at each stage, with the total, the blocked number and the instant of the reading. | Tested; waiting, late and finished are Model | Keep | | |
| A8 | Lists items by kind, stage, person waited on and status, and lists the open waits oldest first. | Model | Keep | | |
| A9 | Keeps the history of every move: when, who or what caused it, from where to where, the answer and the reason. | Model | Fix | One record and not three. See question 4. | |
| A10 | Refuses a request and changes nothing. | Tested for decisions | Fix | "Nothing" gets one meaning: a refusal changes no state, and the one record says that it was refused. See question 4. | |
| A11 | Acts once when a request is sent twice, by a retry key on the request. | Tested | Fix | One place keeps the keys. There two places keep them, "by the same rules". | |
| A12 | Keeps its place through waits of weeks and through restarts. | Tested in part | Keep | | |
| A13 | Lets the parts of an item move by themselves. The item sits at the earliest stage of any required part. | Unproven | Keep | The draft records this as Mia's. Open: whether an item that is blocked on one part and waits on a person for another can be late. A builder chose yes. | |
| A14 | Says that an item is blocked, why, and which actions clear it. | Tested for a failed script | Fix | A blocked item names the person it waits on, and it can be late. There it waits on nobody, though the documents say it "waits on Mia". | |
| A15 | Sends work back the first time a check fails. Stops the work, until a person acts, when the same problem fails twice. | Model | Fix | The check says whether a problem is the same one, and the engine hears only the outcome. What "the same" means is stated for each kind of work. On record as Mia's: the rule itself. | |
| A16 | Lets a named person make an exception, with a reason: send back, go on anyway, accept one problem, run again. | Model | Fix | An exception is tied to the exact text or file it excuses, and it ends when that changes. There it is tied to the item only. On record as Mia's: send back and go on, each with a reason. | |
| A17 | Marks each step as set up, required or optional. A person can switch an optional step for one item. | Model | Keep | On record as Mia's. | |
| A18 | Keeps a due date, says when an item is late, and sends one reminder. | Unproven for the date; "late" is Model; the reminder is Design | Fix | A wait has a deadline of its own, apart from the item's due date. A reminder on the closing date of a bid comes too late. | |
| A19 | Holds no AI in the engine. The engine knows nothing of the app, the screen or any tool. | Tested | Fix | Keep the rule and widen it: the engine holds no proposal words either. There it is asked to keep findings, matrix rows and masks. Those go to the parts that own them. | |
| A20 | Takes a new kind of step, a new action or a new "who decides" without a change to the engine. | Unproven | Keep | | |

## B. The rules of an item

| # | What Stage Manager does | State | Scope | I recommend | What changes, or why | Mia's mark |
|---|---|---|---|---|---|---|
| B1 | Locks the rules on a person's word. Each version lists the rules' files with their hashes. No model writes before the lock. | Model | G | Fix | The locked list is kept where the one who does the work cannot write it. There a change is only noticed afterwards. On record as Mia's: the AI reads the requirements and cannot change them. | |
| B2 | Notices a rules file that changed outside the tool, and blocks the item. | Model | G | Keep | | |
| B3 | Changes the rules through one form: what changes, why, and what happens to the current work. Results under the old version are marked out of date. | Model | G | Fix | The list of what can change comes from the kind's definition. There it is a fixed list of proposal words. On record as Mia's: "allow a mechanism to change the rules". | |
| B4 | Keeps the requirements matrix of a bid: one row for each thing asked, three fixed checks, and an answer on each row. A person's answer beats a measurement, which beats a model's. | Model; the tool's part is built | P | Fix | The general part is a list of rows, each with a source, an answerer and an answer. It gets one name. The bid's rows are data. See question 2 for a row that nobody answered. | |
| B5 | Lists what only a person can confirm, and records her ticks. It checks none of it. | Model | G | Fix | A tick is tied to the version of the work it was given for, and it ends when that changes. The definition says whether a missing tick refuses the last decision. On record as Mia's: "less strict and up to the human to confirm". | |

## C. The proposal workflow

| # | What Stage Manager does | State | Scope | I recommend | What changes, or why | Mia's mark |
|---|---|---|---|---|---|---|
| C1 | Takes a bid through six stages: Rules, Draft, Writing check, Grader, Read and comment, Submit. | Design | P | Keep | The draft calls the six stages data for the engine, and not engine. No bid has gone through them. On record as Mia's: the order. | |
| C2 | Has a model write a draft: one prompt in, text out, as files. The step uses no tools and writes no other file. | Design; the plumbing is Tested | G/P | Fix | Say who writes the prompt. There the engine expects a prompt file, and nothing writes it. See question 2 for a model that declines. | |
| C3 | Runs the writing check on a draft. | Design | P | Keep | It stays an outside tool, behind rows A3 and A15. Open: row A15 needs a lasting id for each problem, and the draft could not tell whether the tool gives one. | |
| C4 | Builds the PDF with the letterhead, and measures pages, type size and margins. | Design | P | Fix | Each of the four commands is a step in the definition, with its exit codes stated. There the order is held by shell commands. On record as Mia's: the letterhead. | |
| C5 | Asks the decision model fixed questions, as advice that never blocks. People are told when text goes to it. | Design | G/P | Keep | On record as Mia's. | |
| C6 | Shows what the checks found in one draft of one document. | Model | G/P | Fix | Findings belong to the checks and not to the engine. The general shape is findings for one version of one piece of work. | |
| C7 | Lets a person read a draft and pin comments to it. The comments are sent as one file. A new draft opens with no pins. | Design; the store is Tested apart from the app | G/P | Keep | The general part is review comments tied to a version of the work. Pins on a page wait for a screen. On record as Mia's: "Lets proof a pdf". | |
| C8 | Checks the upload files at the end, records her ticks, and marks the bid submitted. Nothing writes to it afterwards. | Design | P | Keep | The general part: finished work becomes a record that nothing writes to. See question 5. | |
| C9 | Serves a file that a step wrote, by an id, and only while it still has the recorded hash. | Unproven | G | Keep | | |

## D. Models and privacy

All five are scope G.

| # | What Stage Manager does | State | I recommend | What changes, or why | Mia's mark |
|---|---|---|---|---|---|
| D1 | Reaches any model through a named profile. A step never names a vendor. | Tested apart from the app, with a stand-in only | Keep | On record as Mia's: "It should be AI-agnostic." No real model has been called there. | |
| D2 | Refuses to send text to a model unless the model is marked secure or the text is masked. With nothing connected, nothing is sent. | Tested apart from the app | Fix | One guard in one place. There three tools each have a guard, and they agree only through environment variables and the order of the calls. On record as Mia's: the rule and the switch. | |
| D3 | Lets only the first admin mark a model secure. | Tested apart from the app | Keep | See question 3. | |
| D4 | Lets the first admin approve the mask of a bid by its hash. Any change to the mask ends the approval. | Tested apart from the app | Keep | The draft calls this the only word of a person there that is tied to a hash. It is the pattern for rows A16, B1 and B5. | |
| D5 | Keeps model keys out of every record, log line and error message. | Tested | Keep | | |

## E. The door, people and the record

All ten are scope G.

| # | What Stage Manager does | State | I recommend | What changes, or why | Mia's mark |
|---|---|---|---|---|---|
| E1 | Has one door for the screen, the command and an AI agent. The interface is written before the code, and tests fail when the two differ. | Tested | Fix | The interface carries no proposal words and no words of the build plan. There it carries both. `AGENTS.md` says Bouncer has no API today, so the design of the modules must say what the door is. | |
| E2 | Passes every request through one chain of checks in one order. Every error has one shape, with a stable code and a hint. | Tested for six checks | Keep | A caller gets the same answer for the same mistake, and every code has a hint that says what to do next. | |
| E3 | Signs her in on her own machine, with a token in a file that only her user can read. | Tested | Keep | The draft says this was the planner's proposal and not a decision of Mia's. | |
| E4 | Signs people in with Google, with only her address allowed. | Design | Keep | On record as Mia's. It is not needed while Bouncer runs on her machine only. | |
| E5 | Makes API tokens: shown once, kept as a hash, and capped by scope. | Tested apart from the app | Keep | An agent acts as a person and can do no more than that person. | |
| E6 | Has three roles and one decision about access. A record a person may not see answers as one that does not exist. | Tested apart from the app | Fix | One answer to "may this person act". There the roles decide one half and the wait decides the other, and no document works the case through. The draft says Mia has not ruled on the three roles. | |
| E7 | Lets an admin grant a role to a person, or deactivate a person. | Tested apart from the app | Keep | Open: what happens to the open waits of a deactivated person. | |
| E8 | Keeps an audit log: one event for each change, written together with the change, which cannot be edited. | Tested apart from the app | Fix | It is the one record of question 4. It sits where the checked party cannot write. | |
| E9 | Limits the requests of each person, and fails plainly when a part is down. | Tested | Keep | | |
| E10 | Keeps no second record of progress. | Tested | Fix | Keep the rule. Hold it by the structure and not by a search for words in names. See question 5 for finished work. | |

## F. The command

Both are scope G.

| # | What Stage Manager does | State | I recommend | What changes, or why | Mia's mark |
|---|---|---|---|---|---|
| F1 | Has a command that starts an item, decides, prints the counts and says who is signed in. It ends with one of four exit codes, and each failure is one plain line. | Tested | Fix | The command is `bouncer`. The name of Stage Manager's command is also the name of an unrelated tool. | |
| F2 | Plans more commands: who is waited on, a workflow on one page, made-up data, people and tokens. | Design | Fix | The command for made-up data goes. The others stay. See question 6. | |

## G. The screen

Nothing of the screen is built in Stage Manager, and Bouncer has no screen. A keep on these rows
keeps the row as input for a later screen.

| # | What Stage Manager does | State | Scope | I recommend | What changes, or why | Mia's mark |
|---|---|---|---|---|---|---|
| G1 | Designs a front page: one tile for each stage with its count, a sign for a blocked bid, and a list of finished bids. | Design | G/P | Keep | On record as Mia's. | |
| G2 | Designs a page for one bid, with a page for each stage. | Design | P | Keep | On record as Mia's. The sketches she chose are in `docs/stage-manager-sketches/`. | |
| G3 | Sets rules for every page: four states, one of each pattern, the keyboard, and phone width. | Design | G | Keep | The four things this row names are in `docs/ui-design-rules.md`. The draft's reader did not compare the rest with that file. | |

## H. Proof, and running it

All eight are scope G. Rows H1 to H4 judge the building of Stage Manager itself. They are not
part of what it does for a user.

| # | What Stage Manager does | State | I recommend | What changes, or why | Mia's mark |
|---|---|---|---|---|---|
| H1 | Grades the code against a locked list of requirements. A check with no test is never a pass. The grader never signs for a person. | Tested | Fix | The draft says this is the same pattern as the checking module, with code as the work. Two gaps close: a test that asserts nothing must not read "met", and the lock sits where the builder cannot write. | |
| H2 | Logs each red and each green of a test. | Tested | Keep | Already here: `just red` and `just green`. | |
| H3 | Checks a round of work with seven fixed checks. | Tested | Keep | Its job is done here by the judge on GitHub and by `scripts/ci.sh`. `PLAN.md`, stage 2, lists what the judge does not yet notice. | |
| H4 | Asks a decision model whether a part of the build plan is complete. | Tested | Drop | Here a model's "no" blocks, against question 2. The draft quotes Mia: it was "just for this build". Nothing takes its place here: the judge's fixed checks and Mia's own merge decide. | |
| H5 | Brings the whole stack up on one machine with one command, reachable from that machine only. | Tested, not on a Mac | Keep | What the stack is for a program in Rust is for the design of the modules. See question 6 for the sample. | |
| H6 | Plans a backup and a restore, with a runbook. | Design | Fix | The backup also holds the work files. The draft found that the plan leaves the folder of bids out. | |
| H7 | Carries the files to run as a pack for the company's platform, switched off. | Tested, as files only | Keep | The draft records this as Mia's decision, with no words of hers. It waits until Bouncer has something to deploy. | |
| H8 | Checks every dependency before it is added, and pins what is downloaded. | Tested | Keep | Already here in part: `deny.toml` lists the licences that may come in. | |

## The count, and what follows

I recommend keep on 35 rows, fix on 26 and drop on 1.

Two things follow in stage 4, each as a change of its own. For a row that is still blank, the
rule under "What silence means" holds.

1. The rows that Bouncer keeps or fixes are split into what any workflow needs and what only a
   proposal needs. The Scope column is the draft's first answer: 51 general, 6 for proposals,
   5 part each.
2. The modules are designed from this page and the description, and never from the old code. The
   draft sees eight groups of behaviour that belong together. The design is a record in
   `docs/adr/`, marked "Proposed" until Mia accepts it.

`PLAN.md` still calls stage 4 a proposal. Bringing it up to date is a change of its own.
