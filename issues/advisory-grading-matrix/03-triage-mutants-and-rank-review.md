# Triage surviving mutants and rank human review priority

## Outcome

Surviving mutants receive discrete `choice` triage labels and non-blocking `score` values rank Mia's review queue, bound to the tested git tree hash without averaging into pass/fail.

## Done when

- Each surviving `cargo-mutants` entry is classified via `choice` as `real_test_gap`, `equivalent_mutant`, or `unreachable_code` from minimal mutant diff context.
  `advisory_matrix::triages_surviving_mutants_with_choice`
- Non-blocking `score` values strictly order rows and PRs for Mia's review queue and reject any attempt to average scores into pass/fail.
  `advisory_matrix::ranks_review_without_pass_fail_averaging`
- Every pure-data triage and priority record binds to the tested git tree hash and rejects attachment to any newer revision.
  `advisory_matrix::binds_triage_records_to_tree_hash`

## Not in this slice

- Running `cargo-mutants` itself or changing deterministic mutation thresholds.
- Rendering advisory tables, PR comments, or outage fallbacks.
- Allowing triage tags or priority scores to pass or block merges.

## Read first

- issues/advisory-grading-matrix/epic.md
- issues/advisory-grading-matrix/01-prune-and-fence-row-evidence.md
- issues/advisory-grading-matrix/02-parallel-semantic-slice-checks.md
- issues/done-when/05-test-strength.md
- docs/done-when-contract.md
