# 5. Test strength, same output, the writing check and the cleanroom ledger

Part of the review of 3 December 2026. Start with `README.md` in this folder.

Last reviewed: 2026-12-03

Reviewed: `fsm/bin/test-strength` (it breaks one condition at a time in a throwaway copy and
lists the breaks that no test noticed), `fsm/bin/same-output` (it records what commands print
and compares after a change), the writing check in `voice/`, and the ledger in
`cleanroom-kit/` (a log in which each line carries the hash of the line before).

## In short

`test-strength` can say that every break was noticed when that is not so, in four ways.
`same-output` passes after anyone records again on the changed code. The cleanroom ledger
accepts a dropped last line and a full rewrite as valid.

For Bouncer, reuse the designs and not the code. Standard Rust tools should do the mechanics.
Your ideas should carry over: accepted breaks with reasons, a report of entries that have gone
out of date, the baseline run twice, and recording twice and keeping only output that agrees.

"Rerun by me" means I ran the result again and got the same output.

## Findings

### 1. An accepted break silently moves to a different piece of code

- **Where:** `fsm/lib/teststrength.py` 1109-1123, 1784, 1798-1799, 1901-1902.
- **What is wrong:** An entry in the accepted list names a break by its table, its condition
  and a number, such as "comparison 1". When a new comparison is written earlier in that
  condition, the numbers shift. The old acceptance, with its old reason, then covers the new
  comparison, and the run still ends with 0.
- **Shown, rerun by me.** The accepted entry was written for
  `return ctx["degrees"] >= 100`, with the reason "the boundary at exactly 100 degrees cannot
  be measured". The code was then changed to
  `return ctx["power"] >= 1 and ctx["degrees"] >= 100`. The run ended with exit 0 and printed
  the old reason beside what is now the power check, which no test covers.
- **Change:** Key each entry by the text of the code before and after the break, and store a
  hash of the function around it. Add who accepted it and when. When the hash no longer
  matches, count the break again. Small in the tool. Medium as a rule in Bouncer.

### 2. Logic moved into a helper is never broken, and the run still ends with 0

- **Where:** `teststrength.py` 1090-1098, 1165-1186, 315-317, 1266-1268, 2207-2211.
- **What is wrong:** Only comparisons written directly inside the named condition are broken.
  If the condition just calls another function, the comparison inside that function is never
  changed. This is how the set of breaks can shrink without anyone editing a list.
- **Shown, rerun by me.** The same logic and the same weak tests, written two ways:
  ```
  inline exit=1  made 8, noticed 7, not noticed 1
  helper exit=0  made 7, noticed 7, not noticed 0
  ```
- **Change:** Follow calls from a condition into functions of the same program and break those
  too. Make "a condition could not be broken" end with exit 1 unless it is on the accepted
  list. Medium. In Bouncer, `cargo-mutants` changes every function body, so this gap goes away.

### 3. Any failing test counts as "noticed"

- **Where:** `teststrength.py` 711-713, 556-559, 737-740, 1782-1786.
- **What is wrong:** A break counts as noticed when any test fails. Nothing checks that the
  failure comes from the break. A test that compares the file's hash with a stored value
  notices every break without checking any behaviour. A test that passes twice and then fails
  for its own reasons also notices every break after the baseline.
- **Shown:** With a hash test as the only test, `made 8, noticed 8`. With a test that fails from
  its third run on, `noticed 8 of 8`, including the break that the real tests miss.
- **Change:** After each noticed break, run the failing test again on the unchanged code, where
  it must pass. In the report, name each test that noticed breaks, with its count, and warn when
  one test notices nearly all of them. Medium. `cargo-mutants` has the same blind spot.

### 4. The run is not tied to its inputs, and the caller picks them

- **Where:** `teststrength.py` 2016-2024, 1913-1931, 2286-2322, 2339-2357.
- **What is wrong:** The tables, the tests, the tests to leave out, the time limit and the
  accepted list all come from the command line. The plain report does not list the tests that
  ran or were left out, and neither report holds a hash of the code, the accepted list or the
  registry.
- **Traced.**
- **Change:** Print the exact command and those hashes in both reports. In Bouncer, fix the
  choice of tests in a locked rule file. Small.

### 5. `same-output` passes after a quiet re-record

- **Where:** `fsm/lib/sameoutput.py` 1741-1749, 1764-1769, 1824-1829.
- **What is wrong:** The promise that it never says "same" when the program's behaviour changed
  holds only if the recording was made before the change. Nothing checks that. Recording again
  after the change replaces the recording without a warning.
- **Shown:** After the program's output changed from `total: 3` to `total: 4`, the comparison
  exited 1. After `record` was run again, it exited 0 and said "same".
- **Change:** Save in each recording the commit it was made on. Make `compare` refuse when the
  "before" commit is the one being judged. Make `record` refuse to overwrite unless told to. In
  Bouncer, the frozen copy should be made by Bouncer and not by the agent. Small in the tool.

### 6. `same-output` does not compare files outside its watched list

- **Where:** `sameoutput.py` 1200-1208, 1466-1499, 1732-1734.
- **What is wrong:** A program that now writes or deletes a file that is not watched compares as
  "same". If a scenario and its recording are both deleted, nothing says it was ever there. The
  report never says what it did not compare.
- **Shown:** A change to an unwatched file gave `compare exit=0, same`.
- **Change:** Add a mode that lists any new, changed or deleted file. Keep a hashed index of the
  scenario names. Print one closing line that says what was not compared. Medium.

### 7. The cleanroom ledger accepts a dropped last line and a full rewrite

- **Where:** `cleanroom-kit/src/cleanroom/ledger.py` 28-66, 112-115. `audit.py` 68-110.
  `packets.py` 30-50.
- **What is wrong:** The chain is a plain hash from a fixed start, with no key. Anyone who can
  write the file can drop the newest lines, such as a failed check, or change any entry and
  work out every hash again from the start. The only anchor outside the file is written at each
  handover and is checked only when a flag is given. The "actor" on each entry comes from a
  flag.
- **Shown, rerun by me:**
  ```
  original: [init, seal, verify: fail]
  after deleting the last line: [init, seal] -> accepted
  after a full rewrite: [(init, mia), (seal, mia), (verify, agent, result: pass)] -> accepted
  ```
- **Change, for Bouncer's history:** Keep the format. Publish the newest hash where the agent
  cannot write after every entry. Make the audit always compare against it. Sign each entry, or
  at least the newest hash, with a key the agent does not hold. Medium to large. In
  `cleanroom-kit` today, make the anchor check required.
- **Also seen:** Bouncer's own `scripts/ci.sh` trusts a plain `result` file that holds PASS and
  reuses it, which is the same pattern.

### 8. The throwaway copy is not sealed from the rest of the computer

- **Where:** `teststrength.py` 1667-1668, 1676, 1923.
- **What is wrong:** Tests in the copy can read and write any path on the machine, and they
  inherit the whole environment. The report says that nothing in the copy leads to the real
  repository, which is then not true.
- **Shown** for writes outside the copy. **Traced** for the environment.
- **Change:** Drop `PYTHONPATH` and point `HOME` and the temp folder inside the copy, as
  `same-output` already does. Small.

### 9. The writing check is steady and portable, and noisy on text that is mostly code

- **Where:** `voice/src/voicekit/lint.py` 272-297. `config/rules.json`. `paths.py`.
- **What it does well:** It gives the same output on every run. Its core is four files that
  need no outside package and hold no path into proj-mgmt.
- **What it misses:** "~40 minutes", "=" used for "means", coined labels, and whether a reader
  who was not there can follow.
- **False alarms that matter in a Rust repository:** command help text is read as one long
  sentence. Separate error lines are merged. The usual style of a Rust doc comment, such as
  "Parses X, resolves Y and writes Z.", is flagged as having no verb.
- **Shown** on a made-up Rust README and a made-up help text. Three runs gave the same hash.
- **Change, for Bouncer:** Copy only the core and the rules into one file. Run it on prose only:
  the README, `AGENTS.md` and docs. Skip code blocks, lists of options and lines that start
  with `error:`. Keep the two errors as blocking and the warnings as advice. Small.

### 10. `same-output` against a Rust program needs a built binary

- **Where:** `sameoutput.py` 14, 30-37.
- **What is wrong:** Not a fault, but a limit. The environment is stripped, so `cargo run`
  inside a scenario would lose its toolchain and rebuild in each copy. The tool works as it is
  when the scenario runs a binary that was already built.
- **Traced.** The reviewer's own examples ran a shell program through it, so it is not tied to
  Python.
- **Worth knowing:** The record-twice rule helps Rust in particular. The order of a standard
  hash map changes in every process, so output that depends on it differs between the two runs
  and is refused.

## Reuse verdict

| Tool | Verdict | Why |
|---|---|---|
| `test-strength` | Replace the mechanics with `cargo-mutants`. Keep the design of the accepted list. | It breaks only state tables in Python. `cargo-mutants` changes any Rust function and reports timeouts apart. What yours has and that tool lacks: a reason on every accepted break, a report of entries gone out of date, and a baseline run twice. In Bouncer, any `#[mutants::skip]` added to the code should count as an exception that needs a named person. |
| `same-output` | Reuse the design. Use `trycmd`, `snapbox` or `insta` for the saved files. | It compares exit codes, output, error output and permissions, in any language. What yours has and those lack: recording twice and refusing output that disagrees, and naming recordings that no scenario ran. Their overwrite mode has the same weakness as finding 5. |
| `voice lint` | Reuse a cut-down copy. | Steady, and it needs no outside package. |
| Cleanroom ledger | Reuse the format, with an outside anchor and signatures. | The entry format and the locked, flushed append are good. |

## Keep as is

- `test-strength`: the baseline run twice with the same tests passing, a timeout not counted as
  noticed, breaks that change nothing not made, and the whole process group stopped at the end.
- `same-output`: recording twice across a turn of the clock, the stripped environment with a
  fixed time zone, linked folders checked before and after, and `open` replaced by a stand-in.
- The ledger's fixed text form of each entry and its locked, flushed append.
- The writing check's handling of quoted words, and its stable output format.

## Suspected, not shown

- A test that skips itself inside the throwaway copy would make the tool see fewer tests.
- A `--root` given through a link, such as `/tmp` for `/private/tmp`, may make the tool refuse
  tests named by their real path.
