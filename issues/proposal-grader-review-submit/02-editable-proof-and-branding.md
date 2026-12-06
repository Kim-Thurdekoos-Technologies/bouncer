# Assemble editable DOCX, branded proof PDF, and note guards

## Outcome

Grader assembles draft sections natively in Rust into an editable DOCX and letterheaded proof PDF, checks source text parity, and blocks proofs containing drafting notes.

## Done when

- Building a volume produces editable DOCX and branded PDF proofs whose body text matches source sections.
  `bouncer_proposal::builds_editable_and_branded_proof`
- Any drafting note leaking into the proof PDF fails the build and withholds a reviewable proof.
  `bouncer_proposal::blocks_drafting_note_in_proof_pdf`
- Missing letterhead brand settings stop proof creation before overwriting any upload file.
  `bouncer_proposal::stops_on_missing_brand_settings`

## Not in this slice

- Table-of-contents page checking or PDF measurements.
- Optional schedule figure generation (P-13, deferred).

## Read first

- issues/proposal-grader-review-submit/epic.md
- docs/description/feature-catalog.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
