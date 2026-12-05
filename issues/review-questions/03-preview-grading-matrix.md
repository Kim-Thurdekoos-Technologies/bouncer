# Preview the grading matrix for a slice

## Outcome

A planner sees what question the approved sentence will supply and what observable result would earn a pass.

## Done when

- Each item previews the fixed question “Does the verified evidence establish this criterion?” with the verbatim sentence and separate test selectors.
  `questions::previews_exact_criterion`
- Given planner-supplied scenarios, tools, pass rules and proposed broken cases keyed by item, the preview shows each row and marks missing fields incomplete.
  `questions::previews_matrix_row`
- The preview keeps the approved sentence and ordered selectors from one revision after template edits or a working copy edit to selectors alone.
  `questions::previews_frozen_revision`

## Not in this slice

- Installing a proposed control: the judge owner approves and pins controls separately.
- Accessing private grading instructions, calling a provider or changing runtime decisions.

## Read first

- issues/review-questions/02-render-patterns.md
- docs/done-when-contract.md
- issues/done-when/03-read-contract.md
