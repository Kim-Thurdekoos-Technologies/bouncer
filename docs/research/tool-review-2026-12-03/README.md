# Review of the tools Bouncer would reuse

Written on 3 December 2026 for Mia, at her request, by an AI agent (Claude) working on her Mac
outside the Bouncer sandbox. She asked for a look at the tools she built in the past, to see
whether any significant improvement or modification is due. The pages were first saved in a temp
folder on her Mac. She asked for this copy in Bouncer later the same day. The pages speak to
Mia, so "you" and "your" mean her.

This page describes and recommends. It decides nothing. Do not treat a line in it as a
requirement. Mia has not ruled on any of the nine questions near the end. No tool, setting or
repository was changed by the review. Every test ran on a copy in a scratch folder, with no
model call and no network.

Last reviewed: 2026-12-03

## The answer in short

The tools do what they say when the party being checked is honest. Most of them can be made to
give a pass that was not earned when that party can write files in the working folder. In Bouncer
that party is the AI agent, and it can write every file in the working folder.

One cause repeats across all five groups: **each tool believes something that the party being
judged can write.**

| What the tool believes | Where | What that allows |
|---|---|---|
| The test run itself | `plan_done.py`, Stage Manager's grader package | A settings file of the test runner turns a failing test into "passed", and the grader reads a clean pass. |
| The folder, the program, the environment and the expected exit code of a check | `plan_done.py` part file | A failed run counts as "ran as expected". |
| The frozen rules, the cases, the bar and the history | `state/done/`, `tools/grader_*.json` | A hand-written freeze with no lines gives "complete". Deleting history resets the run number. |
| A person's word | Sign-offs, attestations, approvals, the accepted list | A name in a file is accepted. Most are not tied to the text they excuse. |
| The record of what happened | The grader's database, the fact library's log, the cleanroom ledger | A row can be rewritten or a last line dropped, and the check still says valid. |
| The switches of the guard | `glide` flags, environment variables, the hooks | The caller can turn off the mask, the send record and each hook. |

So the most significant modification is not a fix to any one tool. It is **where Bouncer keeps
four things: the rules, the record, the person's word, and the place where a check runs.** All
four have to sit where the agent cannot write.

Two facts I checked myself sharpen that:

- **The agent in the Bouncer sandbox has `sudo` with no password.** A file owned by another user
  inside the sandbox locks nothing. "Where the agent cannot write" has to mean outside the
  sandbox: GitHub (a ruleset, code owners and a narrow token), a folder mounted read-only, or
  your Mac.
- **A hook cannot hold a rule against this agent.** A hook is a script that Claude Code runs
  before or after an action. The agent can edit the script, the settings that wire it and the
  files it reads. I recommended a "rules-lock guard" hook earlier today. I now withdraw that as a
  lock. A hook is still useful as a fast reminder.

## How the review was done

- Five reviewers on Opus, one per group of tools. Each read the code and built small made-up
  examples in a scratch folder to show each problem.
- Each finding is labelled. **Shown** means a command was run and its output kept. **Traced**
  means the lines were followed by reading. Anything only suspected is listed apart.
- There are 56 findings. I reran the example behind 19 of them myself before writing this, and
  each one gave the same result. Each detail page marks those as "rerun by me". For five more,
  on page 3, I opened the file and confirmed what the cited lines say.
- I confirmed that the copies the reviewers tested are byte-for-byte the same as your files.
- Line numbers are the reviewers'. I checked the ones I quote in the detail pages for the
  decision model.

## The findings that matter most

Sizes: small is under an hour, medium is about a day, large is more.

### Worth fixing in the tools as they are used today

These are small, and they matter whether or not Bouncer is built. Your rule is that a tool
changes only on your word, so each one waits for that.

| # | Tool | Finding | Size | Page |
|---|---|---|---|---|
| 1 | Claude kit, `tdd-guard.sh` | On every stop, in any repository, it runs the first line of a file named `.claude-kit-tdd` as a shell command. A repository you clone can use that to run code as you. | small | 2 |
| 2 | `glide` | Two environment variables (`HTTPS_PROXY` and `SSL_CERT_FILE`) route the request through any local program, which can read the text and the key. | small | 3 |
| 3 | `glide` | With `--mask-profile`, only the passage is masked. The question goes out as written. | small | 3 |
| 4 | `glide` | The send record is written after the send. A retry sends up to three times and records once. | small | 3 |
| 5 | `sbirgrade2` | A run that never reached the rules screen exits 0, the same as a full pass. | small | 4 |
| 6 | `sbirgrade2`, fact library, kit | The quote check confirms "$10.5 million" from a page that says "105 million", and "able to deliver" from "unable to deliver". | small | 4 |
| 7 | `plan_done.py` | The part file sets the expected exit code and the environment, so a failed or empty run counts as "ran as expected". | small | 1 |
| 8 | `plan_done.py` | A false case that was never sent to the model counts as passed in the grader's own test. | small | 1 |
| 9 | Fact library | An environment variable backdates the "append-only" log. `confirm --yes` confirms a fact as its owner with nobody at the keyboard. | small | 4 |
| 10 | `sowtool` | A fix whose section no longer exists reads "landed". A mistyped check name runs nothing and exits 0. | small | 4 |
| 11 | `protect_main.sh` | The ruleset asks for no approval, and its default check name (`ci-success`) is not the one Bouncer uses (`ci-ok`). | small | 2 |
| 12 | `sbirgrade2` calibration | A question is switched on from the raw share right on 16 test examples. The code's own figure says 59 are needed to show 95%. | small in code | 3 |

### Changes of design for Bouncer

| # | Subject | What to change | Page |
|---|---|---|---|
| 13 | Where a check runs | Run every check in a clean checkout of a recorded commit, with a cleared environment, in a process the work cannot reach. Read structured test results, not printed summary text. | 1, 4 |
| 14 | Who chooses the evidence | The verdict tool fixes the program, the folder, the environment and the exit code. The builder names only test ids or a fixed check. | 1 |
| 15 | Files as evidence | A file the builder typed should not count as evidence. In round 0, 18 of 41 evidence entries were such files. | 1 |
| 16 | Rules, cases, bar | Keep them outside the agent's tree. A freeze with fewer lines than the plan gives is refused. | 1, 4 |
| 17 | The record | One append-only log in which each line carries the hash of the line before, with the newest hash published where the agent cannot write. No delete command. | 4, 5 |
| 18 | A person's word | Every entry carries a reason, a date and the hash of what was looked at, and ends when that hash changes. Something the agent cannot forge has to stand behind the name. | 4 |
| 19 | Exceptions | The tie must be the hash of the passage the failing result is about, taken on the exact text. Today any passage in the document will do. | 4 |
| 20 | One verdict | One exit ladder and one result file. Today "0" and "complete" promise different things in each tool. | 4 |
| 21 | Trust in the judge | Ask known-true and known-false cases before each use. Switch a question on from the confidence bound, not the raw share. One calibration module, not three. | 3 |
| 22 | Guard on what is sent | Refuse by default. The record is written before each attempt, and a failed write stops the send. The "secure" mark is held where the agent cannot write. | 3 |
| 23 | Tests of the tests | Use `cargo-mutants` for the mechanics. Keep your accepted list with reasons, tied to the code by hash and to a named person. | 5 |
| 24 | Branch and merge | The lock is a GitHub ruleset that needs your approval, a check the agent cannot fake or edit, and a token that cannot change the ruleset. | 2 |

## What to reuse, and how

| Tool | Verdict for Bouncer | Why |
|---|---|---|
| `tdd_log.py` | Reuse the design, rewritten for `cargo nextest` | Refusing a red that passes is right. It needs a hash of the test at red, so that a green from a changed test is refused. |
| `plan_done.py` | Reuse the method, not the file | Frozen lines, allowed evidence, a self-test before each verdict and kept history are all right. The evidence and the storage need the changes above. |
| `check_round.py` | Reuse the idea, with git in place of the tar copy | A tracked repository gives the change list and the tamper evidence for free. |
| Claude kit hooks | Keep as reminders | They cannot be the lock. |
| `red-green` workflow | Rework before use | It takes the agents' word for each run, and a mistyped test name is green in Rust. |
| `glide` client | Rewrite in Rust | It is about 160 lines. Keep its strict handling of `store: false`. |
| `sbirgrade2` calibration | Reuse as the single base | Its statistics are sound. Switch on from the bound and seal the test part. |
| Mask | Reuse the numbered mode only | The default mode misses lower-case names, other scripts and numbers written as words. |
| Fact library file writing | Reuse | `write_atomic`, `append_line` and `verify_hash` are the best copies. |
| Grader verdict rules | Reuse | "Unknown never passes" and "a model can never fail a rule" are in code there. |
| `test-strength` | Replace the mechanics with `cargo-mutants` | It only breaks state tables in Python. |
| `same-output` | Reuse the design | Recording twice and keeping only output that agrees is worth carrying over. |
| `voice lint` | Reuse a cut-down copy | It is steady and needs no outside package. Run it on prose only. |
| Cleanroom ledger | Reuse the format, add an outside anchor | Today a dropped last line or a full rewrite still reads as valid. |

## What is good and should stay

- `plan_done.py` runs commands without a shell, refuses `python -c`, asks the frozen sentence,
  and never counts "unsure" or "not asked" as a pass.
- `check_round.py` strips `PYTEST_` variables, takes `make` from the system folders only, and
  refuses "no tests ran" as a red or a green.
- `glide` adds `store: false` itself, checks the exact bytes again, refuses redirects, and
  reports kinds and counts but never the text.
- The grader logs a send before it goes, and a failed log stops it.
- The fact library's file writing checks what it wrote and refuses a torn last line.
- `test-strength` runs the baseline twice and does not count a timeout as "noticed".
- `same-output` compares exit codes, error output and file permissions, and strips the
  environment.
- `guard-branch.sh` has a 461-line test file and handles worktrees and an unborn branch.

## Questions that are yours

In the order I would ask them. Each one changes what gets built.

1. **What stands behind "a named person" in Bouncer?** The choices are a touch on a hardware key
   or Touch ID for each approval, a pull request that only you can merge, or an approve command
   that runs only on your Mac. Each costs you a step per approval.
2. **Does a model's "no" block, or only advise?** The Bouncer page says a model can never fail a
   gate. `plan_done.py` completes a line only on the model's yes.
3. **May a file the builder wrote ever be evidence?** Or must every page be proved by a test
   that reads it?
4. **Who chooses which test proves which line:** the builder, a separate agent, or you?
5. **Do you want your approval on every merge in Bouncer?** It is the one lock that cannot be
   argued with, and it puts you in the loop on every pull request.
6. **Whose GitHub credential does the sandbox use, and can it change a ruleset?** If it is yours
   as an owner, the agent can remove the lock.
7. **May text ever leave unmasked under `store: false` alone,** or only to a destination you
   have marked?
8. **May a judge question decide a verdict before its test part can show 95%,** or does it read
   NOT COMPLETE until then?
9. **Should the two rounds of Stage Manager be judged again?** They passed under the grader
   reviewed on page 1, and your own rule is that verdicts made with a weak grader are judged
   again. I found no sign that anyone used these gaps. I only showed that they are there.

## Limits

- This is a review by reading and by small made-up examples. No real bid, fact, contract or
  model was touched, so nothing here was tested against real data.
- I reran the example behind 19 of the 56 findings. The rest stand on the reviewers' saved
  output or on their reading of the code. Each page says which.
- The reviewers did not read `tdp-sbir2/history`, any `.env` file, any private folder, or the
  voice samples.
- `merge-review`, the skill the Bouncer agent wrote today, is not one of your past tools and was
  not reviewed. Its stop hook and scripts are mentioned on pages 2 and 5 only for comparison.
- The fact library's schema check was replaced by a stand-in in one probe, because the
  `jsonschema` package is not installed on the Mac.
- Bouncer changed after the review was written. `AGENTS.md`, `scripts/guard.sh`,
  `scripts/agent.sh` and `.claude/hooks/worktree-guard.sh` were added later that day and were
  not reviewed. Where a page says what Bouncer has or lacks, it means the folder as it stood in
  the afternoon of 3 December 2026.

## Files in this folder

| File | What it holds |
|---|---|
| `README.md` | This page. |
| `0-recommendation-for-the-bouncer-agent.md` | The earlier recommendation on which skills, workflows and tools would help the Bouncer agent, with notes on the four rows the review changed. |
| `1-build-proof-tools.md` | `tdd_log.py`, `plan_done.py`, `check_round.py`. |
| `2-claude-kit-and-sandbox.md` | The kit's hooks, the red-green workflow, the ruleset script, the sandbox setup. |
| `3-decision-model-and-privacy.md` | `glide`, the grader's calibration and privacy layer. |
| `4-rules-verdict-exception-history.md` | The fact library, the grader, the kit's checklist, Stage Manager's grader package, `sowtool`. |
| `5-test-strength-same-output-voice-ledger.md` | `test-strength`, `same-output`, the writing check, the cleanroom ledger. |

The reviewers' 27 probe scripts are not in this folder. A probe is a small script that sets up a
made-up example and shows one finding. They are Python and shell scripts written against the
tools in proj-mgmt, and one holds a path on Mia's Mac. They stay in the temp folder on her Mac,
in `dev/tmp/bouncer-tool-review-2026-12-03/probes/`.
