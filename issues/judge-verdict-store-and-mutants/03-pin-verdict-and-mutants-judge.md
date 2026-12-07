# Pin Bouncer caller workflow for verdict store and mutants

## Outcome

Bouncer's caller workflow pins the tested slice 02 `bouncer-judge` commit SHA carrying verdict persistence and hardened Rust enum mutation checks.

## Done when

- Only `.github/workflows/ci.yml` changes, pinning the tested slice 02 `bouncer-judge` commit SHA verified by the judge pin check.
  `cutover::pins_qualified_judge_sha`

## Not in this slice

- Editing `bouncer-judge` code (slices 01 and 02) or running post-pin live Bouncer trial PRs (slice 04).
- Changing any Bouncer file outside `.github/workflows/ci.yml`.

## Read first

- .github/workflows/ci.yml
- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
- docs/adr/0005-builder-identity-and-judge-enforcement.md
- issues/judge-verdict-store-and-mutants/epic.md
