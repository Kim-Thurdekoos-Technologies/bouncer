# Define the frozen engine requirements register

## Outcome

Bouncer reads a versioned, hash-verified requirements register naming automatic, human-sign-off, and deferred engine requirements.

## Done when

- Parsing a valid requirements register produces deterministic requirement records sorted by ID.
  `whole_engine_grade::parses_valid_register`
- Duplicate requirement IDs, missing fields, or an altered register hash return a refusal error.
  `whole_engine_grade::rejects_duplicate_and_tampered_register`
- Deferred second-MVP requirements are marked set aside and never inflate the automatic pass count.
  `whole_engine_grade::separates_deferred_requirements`

## Not in this slice

- Collecting test execution output or checking assertion strength.
- Proposal solicitation matrices.

## Read first

- issues/whole-engine-grade/epic.md
- docs/description/feature-catalog.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
