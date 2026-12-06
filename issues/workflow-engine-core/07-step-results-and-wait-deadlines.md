# Record automatic step outcomes and wait deadlines

## Outcome

`bouncer-core` evaluates caller-supplied 3-way step outcomes with artifact references (`W-03`) and pure due-date, per-wait deadline, overdue, and once-per-date reminder rules (`W-07`) with zero I/O or clock reads.

## Done when

- A passing step records output artifact references and advances, while a failed or incomplete step holds work blocked with a structured reason.
  `workflow_core::records_three_way_step_outcome`
- Each wait carries an optional deadline distinct from the item due date, and overdue checks evaluate deterministically against a caller-supplied date.
  `workflow_core::evaluates_wait_deadline_and_overdue`
- Enabled reminders emit at most one reminder per waiting person and due date, and blocked items without a human wait never trigger overdue reminders.
  `workflow_core::deduplicates_once_per_date_reminder`

## Not in this slice

- Spawning external processes or reading wall-clock time.
- Sending real reminder messages or persisting notifications.

## Read first

- issues/workflow-engine-core/epic.md
- docs/description/glossary.md
- docs/description/feature-catalog.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- AGENTS.md
