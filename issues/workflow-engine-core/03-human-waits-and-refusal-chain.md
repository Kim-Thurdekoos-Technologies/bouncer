# Enforce named human waits and deterministic refusals

## Outcome

Human waits let only the assigned person decide, let the owner or assignee hand off, apply a fixed refusal order, and leave state untouched when refused.

## Done when

- Answering an open wait as its assigned person records the chosen outcome and advances to the mapped next stage.
  `workflow_core::assignee_decides_open_wait`
- Wrong-person, stale, duplicate, or blank-reason decisions fail in a fixed refusal order without mutating state.
  `workflow_core::refuses_invalid_decision_without_mutation`
- The owner or current assignee can hand off an open wait preserving wait ID, while closed waits, unknown targets, self-handoff, or old-assignee answers fail.
  `workflow_core::reassigns_open_wait`

## Not in this slice

- Persisting waits across restarts in SQLite.
- Retry-key replay semantics.

## Read first

- issues/workflow-engine-core/epic.md
- docs/description/feature-catalog.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- AGENTS.md
