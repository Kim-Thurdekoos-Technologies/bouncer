# Pin engine-grade judge revision and verify live Bouncer trials

## Outcome

Bouncer pins `.github/workflows/ci.yml` to the tested slice 02 judge commit, and live trial PRs prove tampered registers and grade regressions fail while a clean PR passes.

## Done when

- Only `.github/workflows/ci.yml` changes, pinning the tested slice 02 `bouncer-judge` commit SHA.
  `engine_grade_gate::pins_tested_engine_grade_judge_sha`
- Live Bouncer trial PRs with a tampered requirements register or a grade regression both fail `judge / verdict`.
  `engine_grade_gate::trial_pr_rejects_tampered_register_and_regression`
- A clean Bouncer trial PR with an intact register and non-regressing grade passes `judge / verdict`.
  `engine_grade_gate::trial_pr_passes_clean_grade`

## Not in this slice

- Modifying `bouncer-judge` logic or register hashing rules (slices 01 and 02).
- Updating Bouncer's requirements register or grading command code (`issues/whole-engine-grade/`).
- Enforcing multi-builder round checks (D-02) or any AI verdict.

## Read first

- .github/workflows/ci.yml
- docs/adr/0002-judge-repository.md
- docs/adr/0005-builder-identity-and-judge-enforcement.md
- docs/done-when-contract.md
- issues/whole-engine-grade/04-deterministic-grade-report.md
