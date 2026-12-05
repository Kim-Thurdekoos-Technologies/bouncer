# Post one Shape diff comment and update it in place

## Outcome

Given a pull request number and a Markdown file, `scripts/shape-comment.sh NUMBER FILE` posts
the text or updates the publisher's existing Shape diff comment.

## Done when

- `scripts/tests/shape-comment.sh` shows one POST with the hidden first line
  `<!-- bouncer:shape-diff -->`, then one PATCH to the same ID with the new text.
- The same `scripts/tests/shape-comment.sh` leaves unrelated comments and another author's marked comment alone.
- At GitHub's 65,536-character limit, `scripts/tests/shape-comment.sh` counts the marker too.
  An oversized body gives a short note explaining how to print the diff.
- A failed `gh` call reports the error and exits nonzero. Success writes nothing to standard output.
- After two sandbox runs on this slice's pull request, `gh api` shows one marked publisher comment
  with the second text and the original ID.

## Not in this slice

- Generating the Markdown or wiring posting into a workflow.

## Read first

- `scripts/stack.sh`
- `scripts/tests/stack.sh`
- `scripts/issue-sync.sh`
- `scripts/tests/lib.sh`
