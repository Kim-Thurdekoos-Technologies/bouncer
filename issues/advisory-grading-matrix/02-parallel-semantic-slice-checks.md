# Run stateless parallel binary semantic slice checks

## Outcome

The harness runs stateless parallel `noul` binary checks on one shared pruned packet, drops unrelated diff hunks up front, and fails closed on unrecognized labels without altering deterministic verdicts.

## Done when

- One stateless round-trip with no cross-row or cross-commit history runs parallel `noul` checks for "Does the verified evidence establish this criterion?", "Does the change stay within `Not in this slice`?", and "Does the PR description match the diff?".
  `advisory_matrix::runs_parallel_stateless_noul_checks`
- Fast parallel binary relevance checks drop unrelated diff hunks before per-row classification runs.
  `advisory_matrix::prunes_unrelated_hunks_in_parallel`
- Typed pure-data outputs from the stateless classifier contract fail closed on unrecognized labels without altering deterministic verdicts.
  `advisory_matrix::fails_closed_on_unrecognized_labels`

## Not in this slice

- Mutant triage labels or human review priority scores.
- Rendering advisory reports or posting PR comments.
- Multi-turn agent loops or conversation history.

## Read first

- issues/advisory-grading-matrix/epic.md
- issues/advisory-grading-matrix/01-prune-and-fence-row-evidence.md
- issues/review-questions/03-preview-grading-matrix.md
- issues/privacy-and-model-layer/04-question-allowlist-and-non-retention.md
