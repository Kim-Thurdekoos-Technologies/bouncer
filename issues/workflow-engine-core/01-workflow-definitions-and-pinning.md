# Validate versioned workflow definitions and pinning

## Outcome

`bouncer-core` loads immutable workflow definitions with ordered stages, step marks, and transitions, rejects malformed graphs, and pins every open item to its starting version.

## Done when

- Loading a valid multi-stage workflow preserves stage order, step marks (`setup`, `required`, `optional`), actors, and purpose metadata.
  `workflow_core::loads_valid_definition`
- Duplicate step IDs, unknown transition targets, or missing stage names return a deterministic validation error.
  `workflow_core::rejects_malformed_definition`
- Publishing a newer revision gives new items the new stages while open items keep their original revision and choices.
  `workflow_core::pins_open_item_to_starting_version`

## Not in this slice

- Executing items, parts, or human decisions.
- Reading workflow definitions from files on disk.

## Read first

- issues/workflow-engine-core/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/glossary.md
- crates/bouncer-core/src/lib.rs
- AGENTS.md
