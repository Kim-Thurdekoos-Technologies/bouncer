# Pin Bouncer caller workflow to the engine-grade judge revision

## Outcome

Bouncer's `.github/workflows/ci.yml` pins the tested slice 02 `bouncer-judge` commit SHA without changing any other file.

## Done when

- Only `.github/workflows/ci.yml` changes, pinning the tested slice 02 `bouncer-judge` commit SHA verified by the judge pin check.
  `cutover::pins_qualified_judge_sha`

## Not in this slice

- Modifying `bouncer-judge` logic or register hashing rules (slices 01 and 02).
- Running live post-pin Bouncer trial PRs (slice 04) or editing `issues/whole-engine-grade/`.
- Enforcing multi-builder round checks (D-02) or any AI verdict.

## Read first

- .github/workflows/ci.yml
- docs/adr/0002-judge-repository.md
- docs/adr/0005-builder-identity-and-judge-enforcement.md
- docs/done-when-contract.md
- issues/judge-engine-grade-gate/epic.md
