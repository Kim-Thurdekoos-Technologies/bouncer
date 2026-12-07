# Pin summary judge revision and verify Bouncer trial PRs

## Outcome

`.github/workflows/ci.yml` pins the tested slice 02 `bouncer-judge` SHA, and live Bouncer trial PRs confirm concise redacted summaries for clean pass, policy fail, and `scripts/ci.sh` fail.

## Done when

- Only `.github/workflows/ci.yml` changes, pinning the exact 40-character `bouncer-judge` commit SHA that passed slice 02 checks.
  `judge_summary::pins_tested_judge_sha`
- A clean passing Bouncer trial PR renders a concise `PASS` diagnostic summary with no raw log dump.
  `judge_summary::trial_clean_pass_summary`
- A policy-failing Bouncer trial PR renders a redacted `FAIL` summary naming the tripped rule and expected-vs-observed delta without leaking private controls.
  `judge_summary::trial_policy_fail_summary`
- A `scripts/ci.sh`-failing Bouncer trial PR renders a bounded `FAIL` summary with a pruned failure excerpt.
  `judge_summary::trial_ci_fail_summary`

## Not in this slice

- Editing `bouncer-judge` summary schema or workflow scripts (slices 01 and 02).
- Merging any intentionally failing trial pull request into `main`.

## Read first

- .github/workflows/ci.yml
- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
- docs/adr/0005-builder-identity-and-judge-enforcement.md
