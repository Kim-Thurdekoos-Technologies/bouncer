# Enable the epic completeness check on Bouncer pull requests

## Outcome

Bouncer calls the tested judge revision from slice 04. Its required verdict checks epic completeness on pull requests.

## Done when

- `git diff --name-only BASE...HEAD` shows only the caller workflow. Its pinned SHA matches
  the private judge revision that passed the slice 04 trials.
- On a Bouncer trial PR, `gh pr checks` shows `judge / verdict` failing for an omitted slice
  and passing after the missing file is added.
- A second trial with the recorded human exception passes. Changing the candidate tree makes
  `judge / verdict` fail until Mia renews the exception or the missing slice is filed.
- On an ordinary PR with no epic changes, `gh pr checks` shows the existing checks still run.

## Not in this slice

- Changing the private judge or merging a failing trial.

## Read first

- `.github/workflows/ci.yml`
- `issues/judge-gaps/04-complete-epic.md`
- `docs/adr/0002-judge-repository.md`
