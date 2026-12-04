# A deleted or loosened test is noticed

## Outcome

The judge keeps a ledger of the tests, and `judge / verdict` notices a pull request that deletes
or loosens a test.

## Done when

- A pull request that deletes a test gets `judge / verdict` failing, shown by trying.
- A pull request that loosens a test, for example by marking it `#[ignore]`, gets
  `judge / verdict` failing, shown by trying.
- A pull request that adds a test and removes none still gets `judge / verdict` passing.

## Not in this slice

- Building before Mia answers what the ledger records and who may allow a test to be removed.
- The proof on GitHub that a new test fails on the old code, and the mutants run there.

## Read first

- `docs/adr/0002-judge-repository.md`, "What this does not stop"
- `docs/development.md`, "Red, then green"
- `AGENTS.md`, "The checks are not yours to weaken"
