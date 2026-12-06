# Pin Bouncer caller workflow to the qualified judge revision

## Outcome

Bouncer's caller workflow pins the qualified `bouncer-judge` revision after pre-cutover trials pass, legacy slices settle, and `bouncer-main` enforces up-to-date branches.

## Done when

- Only `.github/workflows/ci.yml` changes, pinning a judge revision with passing pre-cutover records, settled legacy slices, and strict up-to-date `bouncer-main` rules.
  `cutover::pins_qualified_judge_sha`
- Bouncer PR lookup resolves this cutover PR to its approved slice assignment and rejects a mismatched or missing assignment.
  `cutover::bouncer_pr_lookup`

## Not in this slice

- Editing `bouncer-judge` code (`cutover::*` controls are predeclared and checked in slices 01 and 03).
- Post-merge `push` to `main`, stale-base trial PRs, or piloting `required-measurements/01` (slice 05).

## Read first

- .github/workflows/ci.yml
- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
- issues/done-when-activation/03-run-judge-qualification-trials.md
