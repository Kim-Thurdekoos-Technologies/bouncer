# Issues

This folder holds the text of Bouncer's issues. Each issue on GitHub is made from a file here.
Mia accepted this way of filing issues on 4 December 2026 ("Yes I accept the price We'll
implement your recommendations."). The limits below are a proposal of the session that built
the check, and she accepts them by merging.

## How an issue comes to be

1. An agent writes the file in a pull request.
2. `scripts/issue-check.sh` (`just issue-check`) holds the file to the form below.
3. Mia merges the pull request. Her merge is the word that the work may start.
4. A job on GitHub files the issue from the file on `main`, or updates it.

The files are the text. The issues on GitHub are the status: open, closed, and progress. Never
edit an issue on GitHub. The job overwrites its text from `main`. Change the file instead, in a
pull request. Closing an issue is a person's act. Do not rename or renumber a file whose issue
is open: the issue belongs to the file by its path, and the job refuses to run.

**The job.** `.github/workflows/issues.yml` runs on a merge to `main` that changes `issues/`,
or by hand with `dry_run`. It also runs when an issue is opened, edited, reopened or loses a
label. The run that such an event starts gives an open issue with no file the label `no-file`.
It overwrites an edit that keeps the last line of the body. An edit that takes the last line away
is not undone: the issue then belongs to no file, and its file has no issue. If that issue is open
and still has the title of the file, the run refuses, and so does every run after it. The message
says the way out: close that issue on GitHub, and the next run files a new one. In every other
case the run files a new issue for the file. An open issue that lost its last line gets the label.
A closed one is left as it is. The check is a step of the checks (`scripts/ci.sh`).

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
in "Not in this epic" and 1 to 3 questions. A slice has 1 to 5 in "Done when", 1 to 3 in "Not
in this slice" and 1 to 5 in "Read first". Each "Done when" item of a slice names a test, a
command or a check in backticks, and the backticks must hold more than blank space.

Leaving out the title and the headings, an epic has 200 words at most and a slice 150. An epic
file has 2000 bytes at most and a slice file 1500. No line holds three backticks or three
tildes in a row, anywhere. No file holds a control character other than a tab, so a carriage return is a
problem too. An epic holds 10 slices at most, and the folder holds 2 epics at most.

## What goes where

One epic is for one module, or for one slice through all the modules. One slice is for one pull
request, except a slice whose work is done outside this repository. Such a slice says so, and a
person closes its issue by hand. Slices are written just before they are built. When an epic's
issue is closed, a later pull request removes its folder.
