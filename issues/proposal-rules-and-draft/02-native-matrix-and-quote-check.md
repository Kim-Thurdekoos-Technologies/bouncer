# Build proposal matrices and verify source quotations in Rust

## Outcome

Native Rust tools merge family, release, and bid rules into one requirements matrix and verify every row's source file hash and verbatim quotation in context.

## Done when

- Merging overlapping family and bid rules emits one traceable requirement naming both sources and preserves explicit exclusions.
  `bouncer_proposal::merges_rule_layers_and_exclusions`
- Altering one word in a row quotation or substituting another bid's source fails matrix or quotation verification.
  `bouncer_proposal::rejects_altered_quote_or_wrong_bid`
- Matrix verification passes only when source hashes match the bid's current files and every quote appears in context.
  `bouncer_proposal::verifies_matrix_provenance_and_quotes`

## Not in this slice

- AI-proposed requirement suggestions.
- Matrix answering or completeness checks at Submit.

## Read first

- issues/proposal-rules-and-draft/epic.md
- docs/description/feature-catalog.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
