# Verify round manifests and slice file ownership

## Outcome

A round manifest declares each builder slice's allowed paths, and the checker refuses overlapping ownership or edits outside a slice's assigned paths.

## Done when

- Two slices claiming the same file or overlapping path prefix fail manifest validation.
  `round_review::rejects_overlapping_slice_ownership`
- A slice diff touching a file outside its declared paths fails the ownership check and names the file.
  `round_review::rejects_unowned_file_change`
- A slice modifying only its declared paths passes ownership verification.
  `round_review::accepts_owned_file_changes`

## Not in this slice

- Quick-versus-full round exit codes.
- Whole-engine grade non-regression checks.

## Read first

- issues/multi-builder-round-review/epic.md
- docs/description/feature-catalog.md
- AGENTS.md
