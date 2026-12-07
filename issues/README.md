# Issues

This folder holds the text of Bouncer's managed issues. The sync job labels open GitHub
issues that have no matching file `no-file`.
Mia accepted this way of filing issues on 4 December 2026 ("Yes I accept the price We'll
implement your recommendations."). The limits below are a proposal of the session that built
the check, and she accepts them by merging.

## How an issue comes to be

1. An agent writes the file in a pull request.
2. `scripts/issue-check.sh` (`just issue-check`) holds the file to the form below.
3. Mia merges the pull request so the job on GitHub can file or update the issue from `main`.
4. GitHub Project board 11 adds new issues via board automation (landing in `Needs Review` once
   configured, or `Todo` until then). Mia reviews them on GitHub and authorizes building by
   moving an issue to `Ready` on Project 11 or adding the repository label `approved-to-build`.

Merging a planning pull request files the issue text on GitHub for review; it does not by itself
authorize a builder to start coding. Planning PRs (including new epics with at least one slice)
and closed-epic retirements use GitHub's native owner-review gate (`bouncer-require-owner-review`)
rather than judge-side approval commits. Builders start work only on a slice whose file is on `main`
and that Mia has moved to `Ready` on Project 11 or labeled `approved-to-build`.

The files are the text. The issues on GitHub are the status: open, closed, and progress. Never
edit an issue on GitHub. The job overwrites its text from `main`. Change the file instead, in a
pull request. Do not rename or renumber a file whose issue is open: the issue belongs to the file
by its path. A new path with the same open title stops sync before it writes. If both the path
and title change, sync can create a second issue and label the old one `no-file`. To keep the
original issue and its history, restore the original path in a PR.

Closing an issue is a person's act, with one exception. When a commit that `origin/main`
reaches has a line that reads exactly `Closes-slice: issues/<epic>/<NN>-<slug>.md`, the job
closes that slice's issue as completed. On GitHub the job checks out `main`, so `origin/main`
is the newest commit of `main`, and a run on a branch closes nothing for that branch's work.
The line is the whole line: no space before it, one space after the colon, and nothing after
the path. Mia asked for this on 4 December 2026. The planning session proposed
this form, and Mia accepts it by merging.

- An issue that a person reopened stays a person's to close. The job prints that it kept it.
  So the run that the reopen starts does not close it again.
- An epic, and a slice whose work is done outside this repository, are closed by hand.
- It works for merge commits. It has not been tried with a squash merge, so prefer merge commits
  for pull requests carrying `Closes-slice:` until squash-merge closing is verified.
- The job reads the commits with git. When its checkout is shallow, it prints that closes were
  not looked at.
- A close waits for the next run of the job. `.github/workflows/issues.yml` says when it runs.

The job starts a status comment when an open PR or a commit on `main` names the slice.
It updates its own comment in place. A newly filed slice can have no comment yet. Mia asked for it
on 4 December 2026. Its form is a proposal of the planning session, and Mia accepts it by
merging. A pull request works on a slice when one of its commits has the line
`Closes-slice: <path>`, as above. A commit may also have a line `Slice-note: <text>`, and the
newest note of a pull request counts. The comment names the commit on `main` that finishes the
slice and the open pull requests that work on it, each with its note. A note is shown only when
all of these hold:

- It is 1 to 120 characters long.
- It holds only letters, digits, spaces and `. , : ; ( ) ' / -`.
- It has no space at either end.
- It holds no web link: no `://` and no `www.`, in any letter case.
- It holds no issue reference `GH-<number>`, in any letter case.

Otherwise the comment says that a note was given and not shown. Of the text that GitHub shows as a
link, only web links and issue references are kept out. A commit hash in a note is shown, and GitHub
may show it as a link. The comment says that a note comes from the pull request's commits. The note
is the words of whoever wrote the commit, and not the job's. This keeps the rule in AGENTS.md to say
where the work stands in the pull request, not in issue comments. The job writes the status comment,
the note is one line taken from a commit, and nobody writes on the issue by hand. A note cannot be
taken back, only replaced by a newer one. A line that is exactly `Slice-note:` changes nothing. The
comment is the job's: an edit made there is overwritten. Only a comment that the account running the
job wrote counts as the status comment. When an issue has a status comment of another account and
none of the job's own, the job writes no status there until a person deletes that comment. So if the
account that runs the job changes, delete its old status comments. When the job may not read pull
requests, it prints that statuses were not written.

**The job.** `.github/workflows/issues.yml` runs the script on `main`, and the workflow file
says when. A run gives an open issue with no file the label `no-file`, and it overwrites an edit
that keeps the last line of the body. Never take that last line away or change it: it is how the
job finds the issue of a file, and such an edit is not undone. The run may then refuse, and so
may every run after it. The header of `scripts/issue-sync.sh` says what a run does with each
issue. If GitHub creates an issue but fails to set its type or parent, an operator must correct
that metadata. Sync sets it only at creation. To preview a run, see the
[issue operations guide](../docs/development.md#issue-files).

## The form

An epic is a folder `issues/<epic>/` with `epic.md` and its slices, `01-<slug>.md`,
`02-<slug>.md` and so on, in the order of work. Two slices of one epic may not share a number.
Gaps in the numbers are allowed. A name is lowercase letters, digits and hyphens, and starts
with a letter or a digit. This README, a file named `.DS_Store` and any path part that starts
with `_` are skipped. Any other name is a problem, and so is a symbolic link in a part that is
not skipped. `_templates/` holds a template for each kind.

Line 1 is `# Title`: 70 characters at most, no full stop at the end, and no other file has the
same title. Capital and small letters count as the same when titles are compared. Then these
headings, in this order, and no others:

- Epic: Outcome, Decision, Done when, Not in this epic, Open questions for Mia.
- Slice: Outcome, Done when, Not in this slice, Read first.

"Outcome" is one paragraph of 30 words at most, and "Decision" one paragraph of 40 words at
most. Neither holds a list item. Every other section is a list: each line starts with `- `, or
with two spaces to go on from the item above. An epic has 3 to 6 items in "Done when", 1 to 5
in "Not in this epic" and 1 to 3 questions. A slice has 1 to 5 in "Done when" (aim for 1 to 3), 1 to 3 in "Not in this slice" and 1 to 5 in
"Read first". For new slices under the [Done when contract](../docs/done-when-contract.md), each
"Done when" item is one single-line plain observable sentence followed immediately (no blank line)
by one two-space indented line listing its exact backtick-quoted test selectors separated by spaces
(use runner-qualified names where needed and keep routine CI steps out of the list). Any slice
whose "Done when" section has a balanced-backtick continuation line with no plain prose words
outside backticks is checked under this two-line contract: missing sentences, missing selector
lines, malformed backticks, or extra lines fail validation. Previously approved legacy slices whose
backticks stay inline with prose continue to pass, while unclosed or malformed backticks fail in
both modes.

Leaving out the title and the headings, an epic has 200 words at most and a slice 150. An epic
file has 2000 bytes at most and a slice file 1500. No line holds three backticks or three
tildes in a row, anywhere. No file holds a control character other than a tab, so a carriage return is a
problem too. Each epic holds at most 10 slices.

## What goes where

If a planned slice must be deferred, Mia approves the exact omission and records why.
A builder cannot grant that exception. The proposed judge check binds it to the reviewed tree.

One epic is for one module, or for one slice through all the modules. One slice is for one pull
request, except a slice whose work is done outside this repository. Such a slice says so, and a
person closes its issue by hand. Write the epic and all its slices together (at least one slice
for a new epic). Planning PRs and closed-epic retirements use GitHub's native
`bouncer-require-owner-review` gate instead of judge-side approval commits. Mia merges them to
file the issues on GitHub, then moves approved slices to `Ready` (or labels them
`approved-to-build`) before implementation starts. When an epic's issue is closed, a later pull
request removes its folder.
