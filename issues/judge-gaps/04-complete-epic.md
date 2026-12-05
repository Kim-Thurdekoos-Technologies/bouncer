# Check that an epic files its planned slices together

## Outcome

The private judge compares a new epic's slice paths with the protected list Mia approved for that
plan revision. Builders cannot write the list or approve exceptions.

## Done when

- `judge / verdict` passes a complete new epic and a repair completing an existing partial epic.
- `judge / verdict` fails a new epic when the approved list is absent or empty, or paths differ. It names
  the missing list or differing paths.
- `judge / verdict` accepts a missing path only with Mia's recorded reason and approval bound
  to the repository, PR, epic, tree, plan revision and exact omissions.
- `judge / verdict` rejects a copied exception on another PR or tree, extra omissions and
  approval claimed through the shared builder credential.

## Not in this slice

- Work in Bouncer. The judge owner runs these trials outside this repository. A person closes this issue.

## Read first

- `issues/README.md`
- `docs/adr/0002-judge-repository.md`
