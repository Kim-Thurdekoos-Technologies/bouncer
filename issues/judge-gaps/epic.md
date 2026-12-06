# Close the gaps in the judge

## Outcome

The judge detects weakened checks, lost tests and missing planned slices. Mia can approve a specific omission.

## Decision

Mia said on 4 December 2026: "lets do [these three rows] as the first issue". She later added: "The slices should be built when the epic is made."

## Done when

- Slice 01 is merged, with each trial shown by trying.
- Slice 02 is done on GitHub, and a person has closed its issue by hand.
- Slice 03 is merged, with each trial shown by trying.
- Slice 04 shows a complete epic passing, a missing slice failing and a scoped exception passing.
- Slice 05 verifies the pinned judge on Bouncer PRs.

## Not in this epic

- Builder changes to `bouncer-judge`. The planning session on the Mac makes them on Mia's word.
- The proof on GitHub that a new test fails on the old code, and the mutants run there.
- Stopping a session that holds Mia's full credential.

## Open questions for Mia

- Does the judge compare all of `Cargo.toml`, or only its lints? Dependencies change in
  ordinary work.
- What does the test ledger record, and who may allow a test to be removed?
- What does the judge's own check run?

Trial note for mixed-PR guard.
