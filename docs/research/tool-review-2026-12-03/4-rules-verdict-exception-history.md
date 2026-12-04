# 4. Rules, evidence, verdict, exception and history

Part of the review of 3 December 2026. Start with `README.md` in this folder.

Last reviewed: 2026-12-03

Reviewed, as code and tests only: the fact library (`company-facts/src/factlib/`), the grader
(`sbirgrade2`), the proposal kit's checklist checks, Stage Manager's own grader package
(`stage-manager/src/stagemanager/grader/`), and the contract tool (`sowtool`).

## In short

The weakest place in all five parts is the same: every tool believes records that the party
being judged can write. In three tools that became a pass the work had not earned. Exceptions
and sign-offs are mostly not tied to the text they excuse. The quote check confirms words that
are not on the page.

For Bouncer, take the grader's verdict rules, the fact library's file writing and Stage
Manager's lock that refuses when in doubt. Do not copy any of their history stores.

"Rerun by me" means I ran the probe again and got the same output.

## Findings

### 1. Stage Manager's grader can be made to say "met" by the work it grades

- **Where:** `stagemanager/grader/plugin.py` 30, 90-92, 123-128. `verdict.py` 46-49, 104-108.
  `run.py` 57-63. `matrix.py` 143.
- **What is wrong:** The grader runs the tests inside the folder being graded. That folder's
  own `conftest.py`, a settings file of the test runner, is loaded in the same process as the
  grader. So the work can rewrite the table of outcomes just before it is saved. The grader
  never compares that table with the test runner's own exit status. Besides that:
  - A check that needs a person and has no sign-off never blocks exit 0.
  - A matrix in which every check has a phase gives exit 0 with nothing graded.
  - A sign-off needs only an id, a name and a date. It is tied to no file.
- **Shown, rerun by me.** The made-up test asserts `1 + 1 == 3`:
  ```
  pytest's own last line: 1 failed in 0.01s
  R1.a met {'tests/test_add.py::test_add': 'passed'} None
  R1.b signed {} {'id': 'R1.b', 'name': 'anyone', 'date': '2026-12-03'}
  exit code: 0
  ```
- **Change:** Run the tests in a separate process that cannot reach the grader. Compare the
  outcomes with the runner's exit status and stop on any disagreement. Make "nothing counted"
  and an unsigned person check read NOT COMPLETE. Tie each sign-off to the hash of what was
  signed. Medium.

### 2. The grader exits 0 when the rules screen never ran

- **Where:** `sbirgrade2/run/exitcodes.py` 31-35, 38-53. `run/runner.py` 483, 666.
- **What is wrong:** When the rules stage is missing, was not run, or gave a value the code does
  not know, the verdict is empty, and empty is treated as "nothing wrong". This is unknown read
  as a pass.
- **Shown, rerun by me:**
  ```
  only gate, PASS -> 0
  gate PASS, rules not_run -> 0
  gate PASS, rules admin 'pass' (lower case) -> 0
  ```
- **Change:** Require a known verdict from every stage the rules list. A missing one means NOT
  COMPLETE. Small.

### 3. The grader's history can be rewritten, and it has a built-in eraser

- **Where:** `sbirgrade2/workspace/__init__.py` 217-241, 276-302, 358-392. `cli.py` 268-274,
  473. `run/runner.py` 569-587. `loop/findings.py` 458-475.
- **What is wrong:** A later run reuses any stored result whose key matches, and every part of
  the key is a public hash that anyone can compute. Nothing signs or links the rows. A finding
  saved as "accepted" stays accepted with no decision left in the person's file. The `forget`
  command deletes the runs, the results, the findings and the send record of a draft.
- **Shown, rerun by me.** One plain database insert:
  ```
  honest stored rules result: {'admin': 'NOT COMPLETE', 'unknown': ['R-1']}
  what the next run would reuse: {'admin': 'PASS', 'unknown': []}
  ```
  And from the reviewer's run: `before: runs 1 sends 1`, then `after: runs 0 sends 0`.
- **Change:** Keep verdicts and send records in files that are only added to, where each line
  carries the hash of the line before. Check the chain before reusing anything. Never carry a
  state that only a person may set out of a cache. Turn "forget" into a new entry that says what
  was removed. Medium.

### 4. The fact library's log can be backdated, and `confirm` has an unattended yes

- **Where:** `factlib/clock.py` 16-27. `events.py` 87-103. `commands/confirm.py` 21, 36.
- **What is wrong:** Any process can set `FACTLIB_NOW` and write an entry dated months ago. A
  "confirmed" entry needs only an id shaped like a person's and a snapshot id of the right
  shape, and the snapshot does not have to exist. A deleted line leaves no trace.
  `factlib confirm KEY --actor <owner> --yes` confirms a fact as its owner with nobody at the
  keyboard. The flag is marked for tests only, and nothing enforces that.
- **Shown:** An entry dated 15 January was written in December, resting on a snapshot that does
  not exist, and `has_confirmed_event` read True. One probe replaced the schema check with a
  stand-in because the `jsonschema` package is not installed on the Mac.
- **Change:** Honour `FACTLIB_NOW` only under a test flag. Refuse an entry earlier than the
  last one. Link each line to the one before. Check that the snapshot exists. Remove `--yes`
  from the shipped command. Small, each.

### 5. An exception is tied to any passage, not the one it excuses

- **Where:** `sbirgrade2/rules/suppress.py` 21-22, 56-60. `facts/__init__.py` 223-232.
  `model.py` 30-42.
- **What is wrong:** A suppression must name the hash of some passage that is in the document.
  It does not have to be the passage the failing result is about. Naming the title keeps the
  suppression alive through any rewrite of the body. The file hash is optional. The passage is
  put in lower case before hashing, so a change of case does not end the exception.
- **Shown, rerun by me:**
  ```
  draft 1 -> pass suppressed | report: applied
  draft 2 (body rewritten) -> pass suppressed | report: applied
  draft 3 (passage now in capitals) -> applied
  ```
- **Change:** Require the hash to be of the passage the result points at. Hash the exact text.
  Make the file hash required. Small.

### 6. Other records of a person's word are not tied to the work at all

- **Where:** `facts/__init__.py` 116-133 and `rules/attested.py` 86-91 (the grader's
  attestation). `check_checklist.py` 366-367 and 392-405 (the kit). `matrix.py` 125-164 (Stage
  Manager). `loop/findings.py` 478-491.
- **What is wrong:**
  - The grader's attestation needs only an owner: no reason, no date, no file. It beats a fact
    that fails a disqualifying limit, for every draft, for good.
  - A person's "met" in the kit's answers survives any rewrite of the draft.
  - In the kit, a model's "met" closes a mandatory row. Your design says a model can only send
    a row to a person.
- **Shown, rerun by me:**
  ```
  file 1111 -> pass attested | attested by someone
  file 9999 -> pass attested | attested by someone
  without the attestation -> fail disqualifying True
  ```
- **Change:** Every record of a person's word carries a reason, a date and the hash of what was
  looked at, and ends when that hash changes. An attestation that overrules a failed measurement
  is treated as an exception. A model's "met" on a mandatory row means "to a person". Medium.

### 7. The quote check confirms words that are not there

- **Where:** `sbirgrade2/ingest/quote.py` 11-16, 31. `factlib/corpus/snapshots.py` 48-50,
  162-180. The kit's `build_status.py` 84.
- **What is wrong:** The grader removes everything that is not a letter or a digit before
  comparing. All three tools let a quote start or end inside a word. In the fact library, a
  quote with no line number is accepted anywhere in the document.
- **Shown, rerun by me,** against a page that says "revenue of 105 million" and "unable to
  deliver":
  ```
  'revenue of $10.5 million' -> FOUND
  'revenue of 1.05 million' -> FOUND
  'able to deliver the prototype' -> FOUND
  ```
- **Change:** Tidy only white space and line-break hyphens. Keep digits, punctuation inside
  numbers, and case. Match on whole words. Require a place and a minimum length. Small.

### 8. The contract tool reports "landed" when there is nothing to check

- **Where:** `contract-review/src/sowtool/diffdoc.py` 187-198, 211-226. `checks.py` 559-571.
  `cli.py` 154-176.
- **What is wrong:** A fix whose section number no longer exists gets empty text to search, so
  "must not contain" passes and the fix reads "landed". A mistyped check name after `--select`
  runs nothing and exits 0.
- **Shown:** `F1 7 landed {'found': [], 'missing': [], 'forbidden': []}` and
  `findings with --select typo: []`.
- **Change:** A missing section gives "cannot verify". An unknown check name is refused. Small.

### 9. The grader's check for rules changed mid-run passes when it cannot read

- **Where:** `sbirgrade2/run/runner.py` 199-204, 645-649.
- **What is wrong:** If the rules cannot be hashed at the start and at the end, both sides are
  empty, and empty equals empty, so the run is valid. The check also leaves out the facts file,
  which is where a person's decisions live.
- **Traced.**
- **Change:** Treat unreadable hashes as a void run. Add the facts file and the code's hash to
  the check. Small.

### 10. Rule ids can collide and replace a measured failure

- **Where:** `sbirgrade2/rules/stage.py` 65-81, 206-208. `data/_validate.py` 87-89, 179, 955.
- **What is wrong:** Results are kept by id, and patterns are evaluated into the same store.
  Ids are checked for uniqueness inside each file only. A grading run never calls the
  validator. So a second row with the same id can overwrite a measured "fail" with a "pass".
- **Traced.**
- **Change:** Validate the rules at the start of every run. Use one id space for all rows.
  Small.

### 11. "Complete" and "PASS" mean different things in each tool

- **Where:** the kit's `check_checklist.py` 395-417, Stage Manager's `verdict.py` 46-49, the
  fact library's `result.py` 44-46, the grader's `exitcodes.py` 41-53.
- **What is wrong:** The kit's "complete" passes with every mandatory row "not met". Stage
  Manager's exit 0 ignores checks that need a person. The grader puts a failed stage ahead of
  NOT COMPLETE. A program that reads "0" from any of them learns something different each time.
- **Traced,** with the shown results of findings 1 and 2.
- **Change, for Bouncer:** One verdict file, with the exit code derived from it. 0 is PASS only.
  1 is FAIL. 2 is NOT COMPLETE. 3 and above mean the engine could not judge, and none of them is
  a pass. The file carries the hashes of the work, the rules and the engine, each checker's
  version, each model's id and question hash, the checks expected and the checks run, and every
  exception marked applied, refused or ended. Medium.

### 12. Smaller fragile spots

- Two processes writing an entry in the same second get the same id (`factlib/events.py`
  92-100).
- The tools use three time zones, so "today" can differ between them near midnight.
- One duplicate guard is an `assert`, which Python removes when run with `-O`
  (`build_status.py` 58).

All traced. Each is small.

## The best copy of each part

| Part | Best copy today | Keep | Drop |
|---|---|---|---|
| Rules | Stage Manager, `grader/matrix.py` | It refuses on a missing or empty lock and on a duplicate id. | A lock file that sits beside the rules. Sign-offs with no hash. |
| Evidence | Fact library, `jsonio.py` and `corpus/snapshots.py` | Writing that checks what it wrote. Refusing text whose hash differs. | Every quote matcher as written. |
| Verdict | Grader, `gate/stage.py` and `rules/stage.py`, with the kit's ranking | An empty gate is NOT COMPLETE. Only a measurement or a person can fail. Unknown never passes. | An empty verdict treated as fine. A model's "met" closing a mandatory row. |
| Exception | Grader, `rules/suppress.py` and `gate/stage.py` | A measured result cannot be suppressed. Refused and ended exceptions are reported. | The optional file hash. A passage not tied to the result. |
| History | Fact library, `events.py`, with the grader's reuse key | Fixed kinds of entry. Only a person writes "confirmed". A key that covers the code, the model and the data. | The database as the record. Updates in place. `forget`. |

## Making "who is the person" stronger

Each of these raises the bar. What it would cost you is in brackets.

1. **Approvals as signed git commits or tags,** made with a key on a hardware token or in the
   Mac's secure chip, which needs a touch. The sandbox cannot use that key. [An hour to set up.
   One touch per approval.]
2. **Rules change only through a pull request that you merge** on a protected branch. Bouncer
   compares its rules with the copy on that branch. [Bouncer needs the network or a saved
   signed copy.]
3. **An approve command that runs only outside the sandbox,** writing to a folder the sandbox
   does not mount. [Approvals are tied to your Mac.]
4. **A separate user on the machine** owns the rules and the log. [Strong locally, and it adds
   friction. It does not hold inside a sandbox where the agent has `sudo`.]
5. **With any of these, also link the log's lines** and publish its newest hash in a signed tag
   from time to time. [Small.]

## Suspected, not shown

- The cache of model answers in `sbirgrade2/dm/engine.py` may leave the model's id out of its
  key.
- A loose pattern in the grader's rule data would pass a rule on any match anywhere in the
  rule's passages (`rules/text.py` 263-274).
