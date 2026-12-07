# Hash-lock the frozen requirements register in bouncer-judge

## Outcome

`bouncer-judge` verifies Bouncer's frozen requirements register against its judge-owned hash and rejects missing files, symlinks, altered digests, or unauthorized register edits.

## Done when

- A real requirements register file matching the judge-owned digest passes register verification.
  `engine_grade_gate::accepts_matching_register_hash`
- A missing requirements register or a symlink at the register or any ancestor path fails verification.
  `engine_grade_gate::rejects_missing_or_symlinked_register`
- Any altered hash or unauthorized register edit without a matching judge-side approval update fails verification.
  `engine_grade_gate::rejects_altered_or_unauthorized_register`

## Not in this slice

- Running the whole-engine grade or checking grade regressions (slice 02).
- Defining the register format in Bouncer (`issues/whole-engine-grade/01-frozen-requirements-register.md`).
- Changes in Bouncer; this slice belongs in `bouncer-judge` and Mia closes it by hand.

## Read first

- docs/adr/0005-builder-identity-and-judge-enforcement.md
- docs/adr/0002-judge-repository.md
- issues/whole-engine-grade/01-frozen-requirements-register.md
- issues/whole-engine-grade/epic.md
