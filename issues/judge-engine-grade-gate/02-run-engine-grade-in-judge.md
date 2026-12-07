# Run and verify the whole-engine grade in bouncer-judge

## Outcome

`bouncer-judge` runs Bouncer's whole-engine grade on an isolated worker and deterministically fails `judge / verdict` without AI when requirements are unclaimed, skipped, assertion-free, or regressed.

## Done when

- The isolated worker runs the whole-engine grade without judge credentials and binds its grade report to the candidate tree.
  `engine_grade_gate::runs_isolated_grade_with_provenance`
- The privileged verdict job fails `judge / verdict` deterministically without AI when any requirement is unclaimed, skipped, or assertion-free.
  `engine_grade_gate::rejects_unclaimed_skipped_or_assertion_free_requirements`
- A grade regression against the judge-owned baseline fails `judge / verdict` while a non-regressing clean grade passes.
  `engine_grade_gate::blocks_grade_regression_and_passes_clean_grade`

## Not in this slice

- Pinning Bouncer's caller workflow (slice 03) or recording live Bouncer trial PRs (slice 04).
- Calling any AI model or wiring multi-builder round checks (D-02).
- Changes in Bouncer; this slice belongs in `bouncer-judge` and Mia closes it by hand.

## Read first

- docs/adr/0005-builder-identity-and-judge-enforcement.md
- docs/done-when-contract.md
- issues/whole-engine-grade/epic.md
- issues/whole-engine-grade/04-deterministic-grade-report.md
