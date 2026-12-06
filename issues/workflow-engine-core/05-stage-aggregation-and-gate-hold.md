# Compute earliest required stage and initial gate hold

## Outcome

Item stage aggregation reports the earliest unfinished required part, holds parts at an initial shared gate until confirmed, and joins before completion.

## Done when

- While an initial shared confirmation wait is open, the item and its parts report the gate stage rather than the next stage.
  `workflow_core::holds_stage_until_initial_gate_confirmed`
- When required parts sit in different stages, the item reports the earliest unfinished required stage.
  `workflow_core::reports_earliest_required_part_stage`
- When all required parts finish, the item enters its join stage and unfinished optional parts stop without blocking.
  `workflow_core::joins_required_parts_and_stops_optional`

## Not in this slice

- Proposal-specific stage labels or volume lists.
- Persistent count queries over SQLite.

## Read first

- issues/workflow-engine-core/epic.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- docs/description/glossary.md
- AGENTS.md
