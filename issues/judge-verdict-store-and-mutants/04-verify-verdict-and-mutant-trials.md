# Verify live failing Rust and replay trials on Bouncer

## Outcome

Judge verification records prove weak Rust test rejection, verdict-store replay rejection, and clean passing Rust execution on live disposable Bouncer PRs.

## Done when

- A disposable Bouncer PR with a weak assertion-free Rust test fails `judge / verdict` on live GitHub runners without leaking mutation patches.
  `judge_mutants::verify_live_weak_rust_pr_fails`
- A disposable Bouncer PR replaying a slice recorded in `verdicts.json` fails `judge / verdict` even before its GitHub issue closes.
  `judge_verdicts::verify_live_replay_pr_fails`
- A disposable Bouncer PR with a strong Rust test passes clean execution and mutation checks on live GitHub runners without recording into `verdicts.json`.
  `judge_verdicts::verify_live_passing_rust_pr_passes`

## Not in this slice

- Merging any failing or disposable trial PR, or changing `bouncer-judge` code after slice 03.
- Changes in Bouncer; this records post-pin observations in `bouncer-judge` and Mia closes it by hand.

## Read first

- docs/done-when-contract.md
- issues/done-when-activation/05-verify-bouncer-cutover-and-pilot.md
- issues/judge-verdict-store-and-mutants/epic.md
- issues/judge-verdict-store-and-mutants/03-pin-verdict-and-mutants-judge.md
