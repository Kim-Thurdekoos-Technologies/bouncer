# Generate review questions from slice promises

## Outcome

A planner writes a promise directly or renders it from a template, then previews the question and the tool evidence needed to grade it.

## Decision

Mia chose both authoring paths: “lets do 1 and 2”. The approved sentence supplies the question. Each matrix row says what observation would establish that sentence.

## Done when

- A direct sentence round-trips verbatim with its named tests in the slice form.
- Templates for change, exclusion, failure and reuse generate reproducible rows in that same form.
- A local preview shows one question per promise with its scenario, tool, pass rule and proposed negative control.
- A preview of an approved revision keeps the original sentence after a template changes.

## Not in this epic

- Changing the private judge, its control mapping or the merge rule.
- Rewriting previously approved issues or adding a model call to planning.

## Open questions for Mia

- Which upcoming slice should pilot the matrix with a planner before wider use?
