# Guard protected records and grade non-regression

## Outcome

Full round verification fails if protected requirements or judge files changed without authorization or if the whole-engine grade regressed from the round baseline.

## Done when

- Editing a protected requirements register inside a builder slice prevents full round certification.
  `round_review::blocks_protected_record_edit`
- A full round whose engine grade drops below the baseline fails and names the regressed requirements.
  `round_review::blocks_grade_regression`
- A clean round with intact protected records and non-regressed grade exits with the full-pass code.
  `round_review::clean_round_certifies_full_pass`

## Not in this slice

- Creating or editing the frozen requirements register itself.
- Modifying `bouncer-judge` workflows.

## Read first

- issues/multi-builder-round-review/epic.md
- docs/description/feature-catalog.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
