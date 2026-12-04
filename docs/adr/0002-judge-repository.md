# 0002 The judge repository

**Status:** Accepted. Mia said yes on 2026-12-03 (Pacific time). Written by Claude (the
planning session) on 2026-12-04 (UTC). Nothing in it was built when she accepted it.

## Context

The builder of Bouncer is an AI agent, and it can write every file in its working folder. Today
the checks that decide whether a change may merge are files in that same folder:
`scripts/ci.sh` and `.github/workflows/ci.yml`. A change can rewrite the checks that judge it.
Mia asked on 3 December 2026 to take away the AI's ability to pass a test it did not earn.

A review on 4 December 2026 proposed a second repository for the checks, which the builder
cannot open. It could not confirm that this works on GitHub's Team plan. The planning session
tried it the same day on two throwaway repositories, which are now deleted. `LOG.md` has what
GitHub printed. The trial showed four things.

1. A private repository can hold a check, and another private repository in the organisation
   can run it on its pull requests, once the first is set to allow that.
2. The check ran the judge's own copy of a script on the other repository's files. A decoy
   script of the same name inside the pull request did not run.
3. A pull request that could change its workflow file replaced the call to the judge with a
   fake of the same name. GitHub reported the fake as a pass and could not tell the two apart.
4. A narrow token, for one repository, with the right to write code and open pull requests,
   could not read the judge, could not change a workflow file, by a push or through the API,
   and could not change a setting or a rule.

So the judge repository is not a lock by itself. It is a lock together with a credential that
cannot change workflow files.

## Decision

1. **A private repository named `bouncer-judge`** holds the checks that count: the workflow
   that decides `ci-ok`, and an action that carries the check script and its settings. It is
   set so that repositories in the organisation may call it.
2. **`bouncer` keeps one short workflow file.** It calls the judge's workflow at one exact
   commit hash and does nothing else. The rule set on `main` requires the check that the judge
   produces.
3. **`scripts/ci.sh` stays in `bouncer`** as the fast check for the watcher and for a person at
   a keyboard. It is a copy. The judge's copy is the one that counts. The judge fails a pull
   request in which the files of the checks differ from its own copies, so the two cannot
   drift apart without Mia.
4. **The builders in the sandbox use a narrow token:** for `bouncer` only, with the right to
   write code and open pull requests, and no right to change workflow files, settings or rules.
   It belongs to Mia's account, because she chose not to keep a second account.
5. **A change to the checks is a pull request in `bouncer-judge`,** followed by a pull request
   in `bouncer` that moves the commit hash in the caller. Both need a credential that the
   builder does not hold. Mia merges both.
6. **The switch is made in two steps.** First the judge runs beside the present checks on three
   pull requests, one of which fails on purpose, and the two results are compared. Then the rule set is pointed at the
   judge's check, and the old job is removed.

## What follows

**What this stops.** A builder with the narrow token cannot change what the checks do, cannot
read or write the judge, cannot swap the judge for a fake, and cannot change the rule that
requires it.

**What this does not stop.**

- **Mia's full credential.** A session on the Mac that uses it can change workflow files and
  rules. Signing `gh` in again with fewer rights narrows this. It does not end it.
- **A merge by the builder.** GitHub's documentation says that a token which may write code may
  also merge. The trial did not test this. The key that needs Mia's touch is meant to close
  it, and is a separate record.
- **A test that lies.** The builder's code runs on the same machine as the checks during the
  tests. It can read the judge's scripts there, and code under test could forge its own
  result. Reading structured results, the list of weakened tests, the proof of red then green
  and the mutants run make that hard and visible. Only tests that the builder never sees, run
  on another machine, remove it. Those come later.

**What it costs.**

- A change to a check takes two pull requests and Mia's hand twice.
- The sandbox needs the token put in place by Mia, and renewed when it ends.
- One more repository to keep, and one more place where a pass is defined. Point 3 of the
  decision is what keeps the two from drifting.
- No money. The checks use the same minutes on GitHub's machines as today.

**How to undo it.** Point the rule set back at the `ci-ok` job in `bouncer`, and restore that
job from git history. Nothing is lost.

**Answered by Mia on 3 December 2026 (Pacific).**

1. The repository is named `bouncer-judge`.
2. The planning session writes a change to the judge, on her word each time, with her full
   credential, because the builders must not hold it.
3. The sandbox gets the narrow token before the switch, so that the switch closes the gap on
   the same day.

4. The judge runs beside the present checks on three pull requests before the switch. At least
   one of them fails on purpose, because a judge that has only seen good changes has not shown
   that it can say no.

**Accepted.** Mia was asked whether she accepts this record and answered "Yes". She also said
that the planning session merges the pull requests of this work itself, up to and including the
switch.

**What is built later, on top of this, each with its own record:** the list of deleted, skipped
or loosened tests; the proof on GitHub's machine that a new test fails on the old code; the
mutants run there; the receipts; and the key that needs Mia's touch.
