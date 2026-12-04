# The judge covers every file that can weaken a check

## Outcome

The judge compares the lints in `Cargo.toml`, the tests of the tooling, the caller workflow and
the issue scripts with its own copies. Each trial below is shown by trying.

## Done when

- A pull request that takes a lint out of `Cargo.toml` gets `judge / verdict` failing, as
  pull request 17 did for a check file.
- One that empties a guard test in `scripts/tests/guards.sh` gets `judge / verdict` failing.
- One that changes the caller, `.github/workflows/ci.yml`, and still calls the judge gets
  `judge / verdict` failing.
- One that changes `scripts/issue-check.sh`, `scripts/issue-sync.sh` or their tests gets
  `judge / verdict` failing.
- One that changes none of these files still gets `judge / verdict` passing.

## Not in this slice

- Making the tests of the tooling steps of `scripts/ci.sh`.
- Slices 02 and 03.

## Read first

- `docs/adr/0002-judge-repository.md`
- `PLAN.md`, stage 2, "What this leaves open"
- `docs/development.md`, section "GitHub"
