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
pull request.

**Not built yet.** The job on GitHub does not exist, so no issue is filed from these files yet.
The check is not a step of the judge, so a person or an agent runs it by hand.

## The form

An epic is a folder `issues/<epic>/` with `epic.md` and its slices, `01-<slug>.md`,
`02-<slug>.md` and so on, in the order of work. A name is lowercase letters, digits and
hyphens, and starts with a letter or a digit. This README and any path part that starts with
`_` are skipped. Any other name is a problem, and so is a symbolic link in a part that is
not skipped. `_templates/` holds a template for each kind.

Line 1 is `# Title`: 70 characters at most, no full stop at the end, and no other file has the
same title. Then these headings, in this order, and no others:

- Epic: Outcome, Decision, Done when, Not in this epic, Open questions for Mia.
- Slice: Outcome, Done when, Not in this slice, Read first.

"Outcome" is one paragraph of 30 words at most, with no list. "Decision" is one paragraph of 40
words at most. Every other section is a list: each line starts with `- `, or with two spaces
to go on from the item above. An epic has 3 to 6 items in "Done when", 1 to 5 in "Not in this
epic" and 1 to 3 questions. A slice has 1 to 5 in "Done when", 1 to 3 in "Not in this slice"
and 1 to 5 in "Read first". Each "Done when" item of a slice names a test, a command or a check
in backticks. After the title an epic has 200 words at most and a slice 150. No code fences.
An epic holds 10 slices at most, and the folder holds 2 epics at most.

## What goes where

One epic is for one module, or for one slice through all the modules. One slice is for one pull
request. Slices are written just before they are built. When an epic's issue is closed, a later
pull request removes its folder.
