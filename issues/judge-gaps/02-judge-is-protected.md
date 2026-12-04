# The judge is itself protected

## Outcome

The repository `bouncer-judge` has a rule set and a check of its own, besides the
organisation's rules, so that the judge cannot be changed unchecked.

## Done when

- A pull request in `bouncer-judge` whose own check fails is reported by GitHub as blocked,
  shown by trying, as pull request 4 showed for `bouncer`.
- A pull request in `bouncer-judge` whose own check passes can be merged, shown by trying.

## Not in this slice

- A pull request in this repository. There is none, so a person closes this issue by hand.
- Deciding what the judge's own check runs. That is a question for Mia in the epic.

## Read first

- `docs/adr/0002-judge-repository.md`
- `PLAN.md`, stages 1 and 2
