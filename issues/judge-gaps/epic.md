# Close the gaps in the judge

## Outcome

A pull request cannot pass `judge / verdict` by weakening a check: through a file the judge does
not compare, through the judge itself, or by losing a test.

## Decision

Mia said on 4 December 2026: "lets do [these three rows] as the first issue". The rows are the
three slices. The orchestrating session proposed their order, and she did not object. That is not
a decision of hers.

## Done when

- Slice 01 is merged, with each trial shown by trying.
- Slice 02 is done on GitHub, and a person has closed its issue by hand.
- Slice 03 is merged, with each trial shown by trying.

## Not in this epic

- Work by a builder. Every slice changes `bouncer-judge`, which builders cannot read. The
  planning session on the Mac does it, on Mia's word.
- The proof on GitHub that a new test fails on the old code, and the mutants run there.
- Stopping a session that holds Mia's full credential.

## Open questions for Mia

- Does the judge compare all of `Cargo.toml`, or only its lints? Dependencies change in
  ordinary work.
- What does the test ledger record, and who may allow a test to be removed?
- What does the judge's own check run?
