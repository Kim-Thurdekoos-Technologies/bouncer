# Render recurring promises from four planning templates

## Outcome

The templates take named fields for change (state, event, result), exclusion (included, excluded, output), failure (fault, cause, outcome) and reuse (operation, identity, result).

## Done when

- A versioned example for each pattern fixes its inputs, expected sentence and selectors, including “A second publish updates the comment text and preserves the original ID.”
  `questions::renders_four_patterns`
- Repeated local renders of the same fields produce byte-identical output.
  `questions::repeats_pattern_output`
- An unknown pattern, missing field or unrecognized field fails with no generated item.
  `questions::rejects_invalid_pattern`

## Not in this slice

- Automatically extracting fields from prose or contacting a model.
- Adding a runtime parser or a new issue-file format.

## Read first

- issues/review-questions/01-print-direct-promise.md
- issues/done-when/07-retry-history.md
- issues/shape-diff-comment/01-post-or-update.md
- https://github.com/NASA-SW-VnV/fret
- https://github.com/cucumber/gherkin
