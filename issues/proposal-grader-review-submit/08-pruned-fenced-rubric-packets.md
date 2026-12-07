# Build pruned, fenced System-One rubric packets per row

## Outcome

`bouncer-proposal` prunes row evidence, builds XML-fenced rubric packets, skips decided rows, scopes choices before calls, and runs parallel advisory checks via `bouncer-privacy` for roll-up.

## Done when

- Pruning strips unrelated volumes, boilerplate, stale drafts, and persuasive prose, replacing opaque IDs or hashes with readable row and section names.
  `bouncer_proposal::prunes_row_evidence`
- Packets fence `<untrusted_draft>` from `<matrix_row>`, `<verified_evidence>`, and `<grading_rules>`, with verbatim locked quotes, pass rules beside measurements, and <=500-word row-type rubrics defining outcomes.
  `bouncer_proposal::builds_fenced_packet`
- Measured rows skip model calls, while mandatory rows drop `does_not_apply` up front via hash-pinned row-kind templates.
  `bouncer_proposal::scopes_row_choices`
- Parallel 0-1 binary `noul`, `choice`, and `score` checks run via `bouncer-privacy`, returning pure-data advisory findings for roll-up.
  `bouncer_proposal::runs_parallel_checks`

## Not in this slice

- Classifier transport, masking, and non-retention (privacy-and-model-layer epic).
- Answer precedence and P-18 storage (slice 04).

## Read first

- issues/proposal-grader-review-submit/epic.md
- issues/proposal-grader-review-submit/04-traceable-answers-and-advisory-model.md
- issues/privacy-and-model-layer/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
