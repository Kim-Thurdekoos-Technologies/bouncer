# Lock proposal rule files and guard Draft against edits

## Outcome

`bouncer-proposal` binds Rules confirmation to protected solicitation, matrix, and writing-rule file hashes, blocks Draft on out-of-band edits, and wires reasoned rule changes to recheck or rewrite volumes (`P-08`).

## Done when

- Confirming Rules hashes protected proposal files and refuses Draft entry when any confirmed file changes out of band, naming the changed file.
  `bouncer_proposal::blocks_draft_on_tampered_rule_file`
- Opening a reasoned rule change returns the bid to Rules and marks prior draft check results stale after reconfirmation.
  `bouncer_proposal::routes_rule_change_and_marks_stale`
- Reconfirming changed rules either rechecks existing drafts or queues rewrites according to Mia's recorded choice.
  `bouncer_proposal::applies_recheck_or_rewrite_after_rule_change`

## Not in this slice

- Pure hash-lock primitives in `bouncer-core` (checking-module-core epic).
- Grader or Submit stage checks.

## Read first

- issues/proposal-rules-and-draft/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/feature-catalog.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- AGENTS.md
