# The verification engine, without the proposal

This page was written on 3 December 2026 for Mia, at her request. It answers her question: "If I abstract away
the proposal part of what we're building and just the underlying verification engine, what does
that look like?" She liked the first answer and asked for it to be saved, and then asked for the
subparts of each part.

This page describes. It decides nothing, and nothing was built or changed for it. Three read-only
agents read the code of six tools to find what is below. The split into parts and subparts is my
reading of that code, and Mia has not yet reviewed the subparts.

Last reviewed: 2026-12-03

## The answer in one paragraph

Without the proposal, what is left is a gate. Something an AI made goes in. A locked list of rules
is held against it. It only comes out when the checks that count have passed, or when a person has
put her name on an exception. The same gate has already been built six times here, with a different
list of rules each time. The six are the grader (`sbirgrade2`), the proposal kit's checks, the fact library,
the contract review tool, the shape checks, and the build's own grader (`tools/plan_done.py`).

```
PEOPLE DECIDE     lock the rules ───────────────┐      accept one / go on anyway (name, reason)
                                                │                 ▲
THE AI WRITES     work (a file and its hash) ───┼──┐              │ same problem twice
                        ▲  list of problems     ▼  ▼              │
SCRIPTS CHECK           └──── fail ──── checkers ── verdict ── PASS / FAIL / NOT COMPLETE
```

## The parts

| Part | What it is, in any subject | Where it exists today |
|---|---|---|
| Work | A file and its hash. The engine never needs its meaning. | Stage Manager's design, the kit's build pin |
| Rules | Rows of data. Each says where it comes from, who answers it and whether it is a must. They are locked by hash on a person's word. | The requirements matrix checks, `requirements/matrix.lock`, the frozen "Done when" lines |
| Checkers | A measurement, a comparison with a frozen copy, a yes-or-no question to a model, and a person's word. | `sbirgrade2` has all of them |
| Evidence | Raw output, or a word-for-word quote with its place. Never a sentence the maker wrote. | `tools/plan_done.py`, the fact library's quote check |
| Verdict | A person beats a measurement, which beats a model. A model can never fail a gate. Unknown is not a pass. | The kit's `check_checklist.py`, the screen in `sbirgrade2` |
| Exception | A named person, a reason, and the hash of the passage, so that it ends when the text changes. | Suppressions in `sbirgrade2`, `test-strength --accepted` |
| Trust in the judge | The model is tested on known-true and known-false cases before each use, and switched off when it fails. | Calibration in `sbirgrade2`, `tools/grader_cases.json` |
| History | Every verdict is kept. | `state/done/history/`, the fact library's event log |
| Guard on what is sent | Text leaves the machine only for a destination a person allowed, or behind a mask. | The privacy layer of `sbirgrade2`, `tools/plan_done.py` |

The first answer had eight parts. The ninth, the guard on what is sent, was added with the
subparts. The code has it in two tools, and the design has it as the secure mark and the mask. It
fits under none of the other eight.

## What the proposal becomes

The proposal becomes a folder of data that the engine reads: the 145 rules, the 29 questions, the
rubric, the page limits, the word lists and the six stages. Two measurements suggest the split is
real.

- **The grader.** About 9,000 of the 32,763 lines of `sbirgrade2` are general. The rest is tied
  to one solicitation.
- **Stage Manager.** The engine package is 1,315 lines and mentions a bid once, in a comment.

The build's own grader is already a second subject on the same pattern: there the work is code and
the rules are the plan's lines.

## How it sits beside Stage Manager

This is my reading and not a decision of Mia's. Stage Manager as built answers when and who: the
order, the waits and the person's decision. The verification engine answers whether. Stage Manager
would call it as one command and get back a verdict file.

In Stage Manager's code today a check is only a script's exit code. Marks, "Go on anyway", "Accept
this one" and versions of the rules are in the design only.

## Parts and subparts

There are 9 parts and 52 subparts. A part's name stands once, on its first row, and the rows under
it belong to it. The number after a name is how many subparts it has.

| Part | Subpart | In one line |
|---|---|---|
| **Work** (4) | Identity | A path and a hash. The engine keeps these and never the contents. |
|  | Draft number | Draft 3 replaces draft 2, and each result names the draft it judged. |
|  | Unit | The piece a rule points at: a section, a passage or a page. |
|  | Closed mark | Once the work is handed in it is a record, and nothing writes to it. |
| **Rules** (8) | Row | One thing that is asked for, with an id that never changes. |
|  | Source | The words the row comes from, quoted word for word, with their place. |
|  | Answerer | Who answers the row: a measurement, a fact, a model or a person. |
|  | Weight | Whether the row is a must or a should, and whether failing it ends everything. |
|  | Layers | The rules shared by every job, and the rules of this one job, kept apart and merged. |
|  | Lock | The hash of the rules, taken when a person says they are right. |
|  | Change | A named person, a reason and a new version. Results under the old version are marked out of date. |
|  | Held-out part | Rules the maker is never shown, so that it cannot write to the test. |
| **Checkers** (6) | Measurement | A script that measures the work and ends with pass or fail. |
|  | Comparison | The work beside a frozen copy: a hash, a before and after, or two runs that must agree. |
|  | Fact lookup | A value in the work beside a fact that a person confirmed. |
|  | Model question | One yes-or-no question to a model, which also says how sure it is. |
|  | Reviewer panel | Several model readers, each alone, who vote. One reader cannot fail the work. |
|  | Person's word | A named person says a thing is true, tied to the hash of the file she looked at. |
| **Evidence** (5) | Raw output | What the check itself printed, and never a sentence about it. |
|  | Quote and place | Words from the work, which code confirms are really there. |
|  | Hashes | The hash of the work, of the rules and of the evidence, so that a verdict names what it judged. |
|  | Allowed kinds | The short list of things that may count as evidence. Anything else is refused. |
|  | Snapshot | A dated copy of an outside source, kept with its hash. |
| **Verdict** (6) | Answer on a row | Pass, fail or unknown. For a model: yes, no, unsure or not asked. |
|  | Finding | One problem, named by the rule and the words it is about, so the same problem is known when it comes back. |
|  | Rank | A person beats a measurement, and a measurement beats a model. |
|  | Who can fail | Only a measurement or a person can fail a gate. A model can only send a row to a person. |
|  | Gate result | PASS, FAIL or NOT COMPLETE. Unknown is never a pass. |
|  | Advice | A score or a model's answer that is shown beside the work and never blocks it. |
| **Exception** (5) | Kind | Accept one problem, go on past a gate, set a row aside, or switch a step off. |
|  | Name and reason | Who allowed it and why, written down every time. |
|  | Tie | The hash of the passage it covers. When the words change, the exception ends. |
|  | Limits | What can never be excepted, such as a measured limit. |
|  | Report back | Each exception that was refused or has ended is listed, and none is dropped quietly. |
| **Trust in the judge** (7) | Cases | Examples with a known answer, true ones and false ones. |
|  | Bar | How sure the model must be, measured on the cases and not chosen by feel. |
|  | Steadiness | The same answer when asked again, and when the choices are given in the other order. |
|  | Fixed wording | The question is frozen. A reworded question has to be tested again. |
|  | Pin | The model's id and the hash of the question. If either changes, the question is off. |
|  | Fallback | When a question is off or unsure, the row goes to a person. |
|  | Tests of the scripts | A rule is broken on purpose, to see whether the script's own tests notice. |
| **History** (5) | Every verdict | Each run is kept, and not only the last one. |
|  | Event log | Who did what and when, in a record that is only added to. |
|  | Out of date | A result is marked old when the work, the rules or the model has changed. |
|  | Reuse | An old result is used again only when everything it read is the same, hash for hash. |
|  | Valid run | The rules are hashed at the start and at the end of a run. A change in between voids the run. |
| **Guard on what is sent** (6) | Mark on the destination | A person says which model may get the text as it is. |
|  | Mask | Names and numbers are taken out, or replaced by stand-ins such as "Person A". |
|  | Blocked parts | Sections that go nowhere, such as cost and personnel. |
|  | Fail closed | A passage with a possible name that nobody cleared is held back. |
|  | Not-stored proof | If the service does not confirm that it kept nothing, everything stops. |
|  | Send log | Every send is written down first. If the log cannot be written, nothing is sent. |

Three notes on the list.

- **Checkers has six kinds, not four.** The first answer folded the fact lookup into the
  measurement and the reviewer panel into the model question. They are separate in the code and
  they behave differently, so they stand apart here.
- **The return to the maker is not in the list.** Sending failed work back, and stopping when the
  same problem fails twice, is the order of the work, and that is Stage Manager's half. What the
  verification engine gives it is the finding, which says whether a problem is the same one.
- **"Tests of the scripts" widens the seventh part.** It is about trusting a script and not a
  model. Only the shape tools do it today (`fsm/bin/test-strength`).

Three subparts are built in no tool yet and exist in Stage Manager's design only. They are the
change of the rules with results marked out of date, going on past a failed gate, and the mark on
the destination. Every other subpart runs in at least one of the six tools.

## How each subpart is captured today

Mia asked for this third table on 3 December 2026. For each subpart it says who does it today, what
kind of program that is, and what the AI does where an AI has a hand in it. Three more read-only
agents checked every row against the code. The first two tables above stand as they were.

"Done by" has four values. **Program** means that code does it and no AI or person is in it.
**AI and program** means that an AI supplies something and code checks or keeps it. **Person and
program** means that a person makes an entry and code checks or guards it. **File and program**
means that a data file holds it and the repository does not say who wrote the file.

Of the 52 subparts, 35 are done by a program alone, an AI has a hand in 9, a person makes an entry in
7, and 1 is a data file of unknown author.

The last column uses short names. "kit" is the proposal kit's `draft/` folder. `sbirgrade2/` is the
grader's package, `factlib/` is the fact library's package and `glidecli/` is the decision model's
command. A path with no name before it is in this folder.

| Part | Subpart | Done by | Kind of program, or what the AI does | Where it is today |
|---|---|---|---|---|
| **Work** (4) | Identity | Program | Hasher (SHA-256). | `sbirgrade2/ingest/`; kit `tests/test_build_pin.py` |
|  | Draft number | Person and program | Record keeper: a database table keeps the drafts in order. A person types the label. | `sbirgrade2/workspace/`; kit `bid.json` |
|  | Unit | Program | Parser: reads the PDF's words and their positions and splits them into passages. Each passage's id is a hash of its words. | `sbirgrade2/ingest/pdf.py`, `ingest/blocks.py` |
|  | Closed mark | Person and program | Guard: a person edits a flag in a file, and the scripts read it and refuse to write. | kit `bid.json`, `publish/bid_settings.py` |
| **Rules** (8) | Row | AI and program | AI: agents read the solicitation and typed each row, with an id, the exact words and where they stand. Program: a combiner builds the matrix from the layers. | kit `checklist-layers/`, `checklist/build_checklist.py` |
|  | Source | AI and program | AI: the agent that wrote the row picked the quote. Program: a text matcher pulls the text out of the PDF and needs the exact words on the stated page. | kit `checklist/check_checklist.py` |
|  | Answerer | Program | Lookup table in code, with a field in the data. | `sbirgrade2/rules/common.py`; kit `check_checklist.py` |
|  | Weight | Program | Rule evaluator that reads a field in the data. | `sbirgrade2/rules/stage.py`; kit `build_checklist.py` |
|  | Layers | Program | Merger of data files. The most specific layer wins: the bid, then the release, then the family. | kit `check_writing.py`, `checklist/build_checklist.py` |
|  | Lock | Person and program | Hasher, and a file that can be created only once. The hash of the grading matrix was taken on Mia's yes. | `requirements/matrix.lock`, `tools/plan_done.py` |
|  | Change | Person and program | Record keeper: a new freeze file that holds her words. Elsewhere a hash comparison voids old results, with no name and no reason. | `tools/plan_done.py`; `sbirgrade2/run/runner.py` |
|  | Held-out part | File and program | A data file names the panels the maker never sees. A packager writes the maker's brief into a folder of its own. | `data/panels.json`, `sbirgrade2/loop/brief.py` |
| **Checkers** (6) | Measurement | Program | PDF measurer, word-list and pattern linter, and a runner that reads a script's exit code. | `sbirgrade2/gate/pdf.py`; kit `check_writing.py`; `sowtool/checks.py`; `engine/script.py` |
|  | Comparison | Program | Hasher, text comparer, and a runner that records a run twice and compares. | kit `tests/test_build_pin.py`, `check_live_edit.py`; `fsm/lib/sameoutput.py` |
|  | Fact lookup | Program | Rule evaluator that compares numbers and dates. A pattern matcher pulls identifiers out of a draft and compares them with the register. | `sbirgrade2/rules/attested.py`; `factlib/render/scan.py` |
|  | Model question | AI and program | AI: the decision model reads one passage and one fixed question, and returns how likely "yes" is. Program: sends, keeps the answer, and sorts it into yes, no or unsure. | `sbirgrade2/dm/engine.py`, `dm/bands.py`; `tools/plan_done.py`; `bin/glide` |
|  | Reviewer panel | AI and program | AI: separate model sessions with no tools. Each reads one packet from one viewpoint and fills a scorecard with ratings, reasons, quotes and findings. Program: checks the form and combines the cards. | `sbirgrade2/reviewers/runner.py`, `score/panel.py` |
|  | Person's word | Person and program | Field validator: a person makes the entry, and the program checks its fields and its tie. | `sbirgrade2/facts/`; `factlib/commands/confirm.py`; `requirements/signoffs.json` |
| **Evidence** (5) | Raw output | Program | Process runner that keeps what the command printed. A scrubber takes out paths and user names. | `tools/plan_done.py`; `engine/script.py` |
|  | Quote and place | AI and program | AI: the reviewer sessions supply the quotes, and the decision model then says whether a found quote is evidence. Program: a string matcher confirms the words are in the file. | `sbirgrade2/ingest/quote.py`, `reviewers/verify.py`; kit `checklist/build_status.py`; `factlib/corpus/snapshots.py` |
|  | Hashes | Program | Hasher (SHA-256). | `tools/plan_done.py`; `sbirgrade2/run/runner.py` |
|  | Allowed kinds | Program | Allow-list guard on the command that is named as evidence. | `tools/plan_done.py` |
|  | Snapshot | Program | Archiver: fetches or copies a source, pulls out its text and writes its hash. | `factlib/corpus/snapshots.py`, `corpus/drive.py`, `public/http.py` |
| **Verdict** (6) | Answer on a row | AI and program | AI: the decision model gives a number for "yes". Program: a rule evaluator turns it into yes, no or unsure, and answers the measured rows itself. | `sbirgrade2/rules/stage.py`, `rules/text.py`, `dm/bands.py` |
|  | Finding | AI and program | AI: the reviewer sessions write the findings. The decision model merges doubles, matches a finding to an earlier one and says "fixed" or "remains". Program: a hasher makes the id, and a database keeps the state. | `sbirgrade2/model.py`, `loop/findings.py` |
|  | Rank | Program | A fixed order written in code. | kit `checklist/check_checklist.py` |
|  | Who can fail | Program | Guard in code. | `sbirgrade2/rules/stage.py`, `score/panel.py` |
|  | Gate result | Program | Aggregator: the worst result wins. | `sbirgrade2/gate/stage.py`, `run/exitcodes.py`; `factlib/result.py`; `grader/verdict.py` |
|  | Advice | AI and program | AI: model sessions rate each sub-criterion and quote the work for each rating. Program: takes the middle rating, and sends a split to a person. | `sbirgrade2/score/panel.py`, `score/stage.py` |
| **Exception** (5) | Kind | Person and program | A data file that a person keeps, and a field validator. | `sbirgrade2/facts/`; kit `check_checklist.py`; `fsm/lib/teststrength.py` |
|  | Name and reason | Program | Field validator. It checks that a name and a reason are there, and cannot prove whose name it is. | `sbirgrade2/facts/`, `rules/suppress.py` |
|  | Tie | Program | Hasher of the passage. | `sbirgrade2/rules/suppress.py`, `loop/findings.py` |
|  | Limits | Program | Guard in code. | `sbirgrade2/rules/suppress.py` |
|  | Report back | Program | Report writer. | `sbirgrade2/rules/stage.py`, `results/report.py` |
| **Trust in the judge** (7) | Cases | AI and program | AI: an AI session wrote the 18 cases of the build's grader, and an AI wrote the 4,147 labelled examples from made-up text. No person has checked either. Program: asks the cases again before each verdict. | `tools/grader_cases.json`, `tools/plan_done.py`; `grading-toolkit-v2/data/labelled/` |
|  | Bar | Program | Calibrator (statistics). | `tools/plan_done.py`, `tools/grader_bar.json`; `sbirgrade2/dm/calibration.py` |
|  | Steadiness | Program | Calibrator: asks three times, and gives the choices in the other order where a question has choices. | `sbirgrade2/dm/calibration.py` |
|  | Fixed wording | Program | A constant in code, and a hasher of the question files. | `tools/plan_done.py`; `sbirgrade2/dm/questions.py` |
|  | Pin | Program | Hasher, and a comparison of the model's id. | `sbirgrade2/dm/questions.py`, `dm/engine.py` |
|  | Fallback | Program | Rule evaluator: anything but a sure yes becomes unknown and goes on a list for a person. | `sbirgrade2/rules/text.py`, `rules/stage.py` |
|  | Tests of the scripts | Program | Mutation tester: breaks one condition at a time in a throwaway copy and runs the tests. | `fsm/lib/teststrength.py` |
| **History** (5) | Every verdict | Program | Record keeper: files that cannot be overwritten, and a database. | `tools/plan_done.py`, `state/done/history/`; `sbirgrade2/workspace/` |
|  | Event log | Program | Record keeper: a log that is only added to, and the engine's own history. | `factlib/events.py`; `engine/workflow.py` |
|  | Out of date | Program | Comparison of hashes and of dates. | `sbirgrade2/run/runner.py`; `factlib/checks/lifecycle.py` |
|  | Reuse | Program | Cache with a hash as its key. | `sbirgrade2/dm/engine.py`, `reviewers/stage.py`, `run/runner.py` |
|  | Valid run | Program | Hasher, at the start and at the end of a run. | `sbirgrade2/run/runner.py`, `run/exitcodes.py` |
| **Guard on what is sent** (6) | Mark on the destination | Person and program | Allow-list guard: a person names the destinations for a run, and the program refuses any other. | `sbirgrade2/settings.py`, `privacy/`; `glidecli/bidprivacy.py` |
|  | Mask | Program | Redactor: patterns, name lists and an English word list. It reads the masked text again and refuses the send if anything is left. | `sbirgrade2/privacy/`; `glidecli/mask.py` |
|  | Blocked parts | Program | Pattern matcher on section titles and on runs of six words. | `sbirgrade2/privacy/` |
|  | Fail closed | Program | Pattern matcher with word lists. No model is used. | `sbirgrade2/privacy/names.py` |
|  | Not-stored proof | Program | Check of the service's reply. | `glidecli/policy.py`; `sbirgrade2/dm/engine.py`; `tools/plan_done.py` |
|  | Send log | Program | Record keeper: a database row written before the send. | `sbirgrade2/dm/engine.py`, `workspace/` |

The AI in these rows is one of three things. The **decision model** is the yes-or-no model behind
`bin/glide`. The **reviewer sessions** are separate model sessions that the grader starts, one for
each reader, with no tools. The **writing agents** are the AI sessions that built the tools and
typed the data files.

What the check found that the first two tables do not say:

- **"Never the contents" holds in the design only.** The grader keeps the split text of a draft in
  its database. Stage Manager has not built the identity of the work yet.
- **The build's grader lets a model block.** In `tools/plan_done.py` a line is complete only on
  the model's yes, so there a model can fail a line. In `sbirgrade2` a model never can.
- **A finding is called "fixed" by the decision model,** not by a script or a person. Only
  "accepted" and "suppressed" need a person.
- **Nothing writes the kit's file of answers today.** The rank of a person over a measurement over
  a model is in code, and it ranks entries that no tool makes yet.
- **The not-stored check runs after the text has left.** What prevents storing is the setting
  sent with each request. The check only finds out afterwards.
- **Every case that tests the model judge was written by an AI.** Mia approved having known cases.
  She has not read these 18, and no person has read the 4,147.
- **Who typed two kinds of file is not on record.** The repository does not say whether a person
  or an AI wrote the exception entries of the grader's facts file, or the grader's own rule data.
- **The contract review tool has no program in its panel.** Five AI readers, an AI told to refute
  each finding and an AI that merges them do the whole review.

## Gaps the six copies share

- **Nothing enforces that the AI cannot change the rules.** Every copy relies on hashes and a
  written rule, and none on access control. The calibration "signature" in `sbirgrade2` is a
  plain hash that anyone who runs the code can make again.
- **Only two of the six tools test the model judge.** The reviewer panels are not tested at all, and the
  4,147 labelled examples were written by an AI and checked by no person.
- **The exception rules disagree.** `sbirgrade2` has no way past a failed gate, while Stage
  Manager's design has "Go on anyway".
- **`tools/plan_done.py` does not record which model answered.**
