# Verify live engine-grade judge trials on Bouncer

## Outcome

Judge-side verification records confirm live Bouncer trial PRs reject tampered registers and grade regressions while passing a clean PR.

## Done when

- A live Bouncer trial PR with a tampered requirements register fails `judge / verdict` and is recorded in `bouncer-judge`.
  `engine_grade_gate::verify_tampered_register_trial`
- A live Bouncer trial PR with a whole-engine grade regression fails `judge / verdict` and is recorded in `bouncer-judge`.
  `engine_grade_gate::verify_grade_regression_trial`
- A clean Bouncer trial PR with an intact register and non-regressing grade passes `judge / verdict`.
  `engine_grade_gate::verify_clean_grade_trial`

## Not in this slice

- Pinning `.github/workflows/ci.yml` (slice 03) or merging any intentionally failing trial PR.
- Changes in Bouncer; this records post-pin observations in `bouncer-judge` and Mia closes it by hand.

## Read first

- docs/done-when-contract.md
- issues/judge-engine-grade-gate/epic.md
- issues/judge-engine-grade-gate/03-pin-engine-grade-judge.md
- issues/whole-engine-grade/04-deterministic-grade-report.md
