# Export state-machine tables and readable stage outlines

## Outcome

Every workflow and item state machine exports a deterministic JSON transition table for Shape diff checks and renders a plain-text stage outline offline.

## Done when

- Exporting workflow and item transition tables across distinct input insertion orders yields byte-identical JSON.
  `workflow_core::exports_deterministic_state_table`
- Rendering a workflow or single stage prints ordered steps, actors, marks, branches, and owner actions offline.
  `workflow_core::renders_readable_stage_outline`
- Comparing a rendered outline against a changed workflow definition detects drift deterministically.
  `workflow_core::detects_stage_outline_drift`

## Not in this slice

- Posting Shape diff comments on GitHub pull requests.
- CLI flags for printing outlines.

## Read first

- issues/workflow-engine-core/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/feature-catalog.md
- AGENTS.md
