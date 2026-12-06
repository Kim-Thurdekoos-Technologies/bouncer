# Model item lifecycle, parts, and stop states

## Outcome

Items track active, blocked, stopped, and finished states cleanly, allow reasoned cancellation, and advance required and optional parts independently.

## Done when

- Starting an item initializes its pinned version, owner, and independent required and optional parts.
  `workflow_core::starts_item_with_parts`
- Blocked and stopped are distinct states, and canceling an open item requires a non-empty reason.
  `workflow_core::distinguishes_blocked_from_stopped`
- Advancing or returning one required part leaves sibling parts at their own stages intact.
  `workflow_core::moves_parts_independently`

## Not in this slice

- Human wait decisions or reassignment.
- Stage aggregation across multiple parts.

## Read first

- issues/workflow-engine-core/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/feature-catalog.md
- AGENTS.md
