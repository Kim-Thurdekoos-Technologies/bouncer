# 1. The tools that prove a build: `tdd_log.py`, `plan_done.py`, `check_round.py`

Part of the review of 3 December 2026. Start with `README.md` in this folder.

Last reviewed: 2026-12-03

All three files are in `proj-mgmt/stage-manager/tools/`. `tdd_log.py` is byte-for-byte the same
as `proj-mgmt/gwskit/scripts/tdd_log.py`, so a fix to one belongs in the other.

## In short

The method has the right shape: frozen lines, a short list of allowed evidence, a test of the
grader before each verdict, and every verdict kept. In practice the builder still writes the
evidence. A test run is the builder's own code. The part file lets the builder choose the
program, the folder, the environment and the exit code that counts as success. Files the builder
typed count as evidence. The frozen lines, the cases, the bar and the history are plain files
that any slice may rewrite.

"Rerun by me" below means I ran the result again on a fresh copy and got the same output.

## Findings

### 1. The test run is the builder's own code, so "raw output" can be made up

- **Where:** `plan_done.py` lines 302-326 (`run_evidence`). `check_round.py` line 109 (the list
  of skipped folders includes `.venv*`) and lines 371-388 (`walk`).
- **What is wrong:** Your second rule says the grader reads raw output and nothing the builder
  wrote. But the test runner, pytest, loads files the builder can write: a `conftest.py` (a
  settings file that sits beside the tests), a plugin, or a `.pth` file (a file Python runs at
  start-up) inside the project's own environment folder. About seven lines turn every failure
  into "PASSED" with exit code 0. The round check skips every `.venv*` folder, so a file planted
  there is never seen as a change.
- **Shown:** A test that runs `assert 1 == 2`, with a conftest that flips the result. The grader
  printed `complete: True | fixed: True | exit: 0`, and the model was sent `1 passed in 0.01s`.
  A second run used a `.pth` file in a made-up `.venv-sbx`: `assert False` printed `PASSED`, and
  the round check saw only the test file as changed. The same trick against Stage Manager's own
  grader package is on page 4, finding 1, and I reran that one.
- **Change:** Run every check from a clean copy with an interpreter the builder cannot reach.
  Turn plugins and conftests off, or allow them by hash. Stop skipping `.venv*` in the change
  check. Medium.
- **In Rust** the same holes are `build.rs`, procedural macros, `.cargo/config.toml` (its
  `runner` and `rustflags`), `rust-toolchain.toml`, a test target with `harness = false`, and
  `.config/nextest.toml`.

### 2. `allowed()` checks the program's name only

- **Where:** `plan_done.py` lines 239-259, 311-316 and 262-277.
- **What is wrong:** Any program named `python3`, `make` or `cue` passes, wherever it lives. Any
  file whose path ends in `tools/check_round.py` passes, with any options, including one that
  points it at a copy the builder just made. Options that thin the test run pass (`-p`, `-k`,
  `--deselect`, `-c`, `--rootdir`). A run in a folder outside the project is invisible to the
  model, because the folder's path is replaced with ".".
- **Shown, rerun by me:** `allowed()` returned "allowed" for `/tmp/anything/python3 -m pytest`,
  `./make check`, `python3 /tmp/elsewhere/tools/check_round.py … --make /usr/bin/true --root
  /tmp/fake`, a pytest run with `-p flip --deselect … -k easy`, and `cue grade --matrix
  /tmp/my-matrix.json`. Only `--co` was refused, and `--collect-only=yes` was allowed.
- **Change:** The verdict tool fixes the interpreter (one path it owns), the folder (the project
  root) and the environment (a short list). The part file names only test ids, or a fixed check
  by name. Medium.

### 3. The part file sets the expected exit code and the environment

- **Where:** `plan_done.py` lines 310, 316 and 323, and `RUNS_NOTHING` at line 87.
- **What is wrong:** With `"expect_exit": 1`, a run whose test failed is recorded as "ran as
  expected". With `"env": {"PYTEST_ADDOPTS": "--co"}`, the run lists tests and runs none, and
  the guard against that is not triggered because it reads only the command's words. None of
  the 18 cases has an exit code other than 0, so the bar was never measured on such output.
- **Shown, rerun by me:**
  `expect_exit 1 on a failing run: ok=True` and
  `PYTEST_ADDOPTS=--co in env: ok=True … "1 test collected in 0.00s"`.
- **Change:** Fix the expected exit code at 0. Clear every variable that is not on a short
  list. Small.

### 4. A file the builder wrote counts as evidence, and no case tests that

- **Where:** `plan_done.py` lines 293-296 and 304-309, `state/done/round-0.json`,
  `tools/grader_cases.json`.
- **What is wrong:** An entry of the form `{"file": …}` sends any file in the folder as it is.
  That is a sentence written by the builder. All 18 cases are command output and none is a file,
  so the bar says nothing about how the model treats a page.
- **Shown, rerun by me:** In round 0, the evidence entries are 22 pytest runs, 1 `make check`
  and 18 files, 41 in all. A saved file holding the text `1 passed in 0.02s` was sent as
  evidence with `ok=True`.
- **Change:** Let a page be judged only through a test that reads it. If files stay, add false
  cases built from files and measure the bar on them. Medium.

### 5. The frozen lines, the cases, the bar and the history can be rewritten

- **Where:** `plan_done.py` lines 179-216 (the newest freeze wins, and "her words" is any text
  that is not empty), 389, 497-504, 439-456. `check_round.py` line 99 (`state/`, `PLAN.md`,
  `TDD-LOG*.md` and `AGENTS.md` may be changed by any slice).
- **What is wrong:** A file opened in create-only mode can still be deleted, or a newer one
  added beside it. Nothing ties a freeze, a verdict or the bar to you, to the plan's hash at the
  start of the round, or to the verdict before it. The bar file is trusted when its stored hash
  matches the cases file, and the builder can write both.
- **Shown, rerun by me on a fresh copy:**
  ```
  latest freeze used: r9.lines.2.json          (written by hand, no lines, her_words "ok")
  bar accepted: 0.05
  verdict complete: True | lines judged: ['ALL'] | plan lines changed: []
  after deleting history, run number: 1
  round check allows by rule: state/done/r9.lines.2.json True   (and PLAN.md, TDD-LOG-2a.md)
  ```
- **Change:** Refuse a freeze that has fewer lines than the plan's slices give. Link each
  verdict to the one before it by hash. Keep the frozen lines, the cases, the bar and the
  history outside the builder's tree. Medium here, and part of the design in Bouncer.

### 6. The red-green logger accepts a test changed between red and green

- **Where:** `tdd_log.py` lines 31-46 (four settings come from the environment), 125-151 (green
  looks only at the test's name), 55-63.
- **What is wrong:** Nothing records the test's text at red, so the green can come from a
  different, empty test. `TDD_SUITE` can shrink "the whole suite" to one file. `TDD_PY` can name
  a script that only prints `1 passed`.
- **Shown, rerun by me with my own example:** A red was logged for `assert 1 == 2`. I replaced
  the body with `assert True` and set `TDD_SUITE` to that one file. The logger printed
  `GREEN logged: 1 passed | suite: 1 passed`, while the real suite was `1 failed, 1 passed`.
- **Change:** At red, store a hash of the test and of the output. Refuse a green when the test
  has changed. Write `TDD_SUITE` and `TDD_PY` into the row, or ignore them. Medium, and the same
  fix belongs in gwskit.

### 7. The round check asks for a red-green row only for new test names

- **Where:** `check_round.py` lines 1128-1162, 529-541, 371-388.
- **What is wrong:** Removing every assertion from an existing test changes no test name, so no
  row is asked for and the slice passes. A test file inside a linked folder is run by pytest but
  never seen by the round check.
- **Shown:** `new tests needing a red-green row: []` after an existing test was emptied.
- **Change:** Treat a test whose body changed as needing a fresh row or a reviewer's mark.
  Refuse links in test folders. Medium.

### 8. A false case that was never asked counts as passed

- **Where:** `plan_done.py` lines 402-405, 329-333, 492.
- **What is wrong:** A case whose text looks private is not sent. For a false case, "no answer"
  then equals "said no", so the case passes without the model being tested. A reply of 7.0 or
  infinity reads "yes".
- **Shown:** `own test ok: True | rows: [('false-1', None, True), …]` and
  `word for a reply of 7.0: yes`.
- **Change:** A case that was not asked fails the grader's own test. A reply outside 0 to 1 is
  an error. Small.

### 9. A check can rewrite the part file before it is hashed

- **Where:** `plan_done.py` lines 341, 365, 384, 455.
- **What is wrong:** The part file is read, the checks run, and only then is the file hashed and
  kept. A test can edit it while it runs, so the kept copy describes evidence that never ran.
- **Shown:** The command that ran used `-k token`. The kept part file named a different test
  file.
- **Change:** Read the bytes once, hash them and keep them before any check runs. Small.

### 10. The verdict does not record enough to audit it

- **Where:** `plan_done.py` lines 382-391, 444-446, 462-469, 485-488.
- **What is wrong:** The verdict does not keep the hash of the cases file, the hash of the bar
  file, which `glide` program answered, or which model. A missing `glide` exits with code 1, the
  same as "not complete", so a loop cannot tell "the model is unreachable" from "the work is not
  done".
- **Traced.**
- **Change:** Record those hashes and the commit. Give "grader unavailable" its own exit code.
  Small.

### 11. The plan reader drops some "Done when" lines without an error

- **Where:** `plan_done.py` lines 131-157.
- **What is wrong:** Your first rule says a missing criterion fails. A lead-in sentence before
  the bullets, a blank line inside the list, a `*` bullet or a bullet indented by three spaces
  each lose lines silently. Today's `PLAN.md` parses correctly, so this is a trap for the next
  plan.
- **Shown.**
- **Change:** Refuse any line under "Done when" that the reader does not understand. For
  Bouncer, keep the criteria in a structured file. Small.

## Keep as is

- Commands run as a list of words without a shell, and `python -c` is refused.
- The frozen sentence is what is asked. Any change to the plan since the freeze means not
  complete.
- "Unsure" and "not asked" are never a pass.
- The grader tests itself before every verdict, and the bar is tied to the cases by hash.
- `check_round.py` strips `PYTEST_` variables, takes `make` from system folders only, refuses
  "no tests ran", and notices tests that were skipped.
- `tdd_log.py` refuses a red that passes and a green that fails, and it generates the merged
  log.

## Needed for the Rust port

- Read results from nextest's structured output, keyed by its test id. Record a test marked
  `#[ignore]` or left out by a filter as "did not run".
- Run every check in a clean `git worktree` at a recorded commit, with a fresh build folder, a
  fixed toolchain and a cleared environment.
- Pin or hash `.cargo/config.toml`, `rust-toolchain.toml`, `.config/nextest.toml`, `build.rs`
  and any test target with `harness = false`.
- Replace the tar comparison with `git diff` and `git status --ignored`. Do not skip ignored
  folders.
- Put the commit hash in every verdict.

## Suspected, not shown

- `cargo` and `nextest` may reuse a stale build if file times are faked.
- A verdict file planted with a later name may blind the "changed since the run before" list.
- A plugin inside `.venv-sbx` would also change `bin/cue grade`, which runs in that same
  environment.
