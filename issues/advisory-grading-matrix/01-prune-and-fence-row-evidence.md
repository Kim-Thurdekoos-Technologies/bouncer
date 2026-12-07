# Prune and XML-fence per-row advisory evidence packets

## Outcome

Sanitized, XML-fenced per-row packets distill verified deterministic evidence, omit illegal outcomes, and stop in code without model calls whenever deterministic evidence is missing, truncated, or failing.

## Done when

- Pruning strips CI logs, `Cargo.lock`, unrelated crates, stale commits, and PR chatter, pairing readable names with verbatim criteria, test source, pass rules, observed results, and public mutant diffs or proposed broken cases while excluding private `bouncer-judge` negative controls.
  `advisory_matrix::prunes_and_formats_row_packet`
- Packets fence trusted `<matrix_row>`, `<verified_evidence>`, and `<=500`-word `<grading_rules>` apart from `<untrusted_pr_body>`, omitting illegal outcomes like `established` when a frozen test did not run.
  `advisory_matrix::fences_packet_and_omits_illegal_outcomes`
- Missing, truncated, or failing `done-when` or `whole-engine-grade` evidence stops in deterministic code without calling a model.
  `advisory_matrix::stops_deterministically_on_bad_evidence`

## Not in this slice

- Issuing model calls or mutant triage.
- Priority scores or advisory reports.
- Changing `done-when` or `D-01` collection.

## Read first

- issues/advisory-grading-matrix/epic.md
- docs/done-when-contract.md
- issues/review-questions/03-preview-grading-matrix.md
- issues/whole-engine-grade/epic.md
- issues/done-when/04-collect-evidence.md
