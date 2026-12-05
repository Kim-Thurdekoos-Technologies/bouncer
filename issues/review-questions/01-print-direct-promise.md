# Print a direct promise with its named evidence

## Outcome

A planner can supply a sentence and exact test selectors to a local command and copy its output into a slice before approval.

## Done when

- The command reproduces a valid sentence verbatim as one bullet with its ordered selectors on the indented line.
  `questions::preserves_literal_item`
- An empty sentence, missing selector or extra input line fails before any item is emitted.
  `questions::rejects_partial_item`
- The existing issue validator accepts a slice containing the generated item.
  `questions::outputs_valid_slice_item`

## Not in this slice

- Pattern expansion and grading previews.
- Editing approved slices or changing the validator from the issue-form slice.

## Read first

- issues/README.md
- issues/done-when/01-issue-form.md
- docs/done-when-contract.md
