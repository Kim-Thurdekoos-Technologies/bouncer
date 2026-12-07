# Verify live diagnostic summary trials on Bouncer

## Outcome

Judge-side verification records confirm live Bouncer trial PRs render concise redacted summaries for clean pass, policy fail, and `scripts/ci.sh` fail.

## Done when

- A clean passing Bouncer trial PR renders a concise `PASS` summary with no raw log dump.
  `judge_summary::verify_clean_pass_trial`
- A policy-failing Bouncer trial PR renders a redacted `FAIL` summary naming the tripped rule without leaking private controls.
  `judge_summary::verify_policy_fail_trial`
- A `scripts/ci.sh`-failing Bouncer trial PR renders a bounded `FAIL` summary with a pruned failure excerpt.
  `judge_summary::verify_ci_fail_trial`

## Not in this slice

- Pinning `.github/workflows/ci.yml` (slice 03) or merging any intentionally failing trial PR.
- Changes in Bouncer; this records post-pin observations in `bouncer-judge` and Mia closes it by hand.

## Read first

- docs/done-when-contract.md
- issues/judge-diagnostic-summaries/epic.md
- issues/judge-diagnostic-summaries/03-pin-summary-judge.md
