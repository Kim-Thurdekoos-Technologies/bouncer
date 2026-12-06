# Persist unified append-only event log in bouncer-store

## Outcome

`bouncer-store` writes every state change, approval, refusal, and retry key atomically to one append-only SQLite log while blocking edits, deletes, and duplicate progress tables.

## Done when

- Accepted transitions and refused commands commit to one append-only SQLite event log with actor, time, target, and refusal code.
  `bouncer_store::appends_moves_and_refusals_atomically`
- Replaying an identical retry key returns the original result, reusing it for a different command fails, and refused commands mutate nothing without consuming their key.
  `bouncer_store::enforces_retry_key_idempotency`
- Attempting to update or delete committed log rows is rejected by database constraints or triggers.
  `bouncer_store::forbids_event_log_mutation`
- A schema guard test fails if a migration adds a second independent item-stage progress table.
  `bouncer_store::rejects_duplicate_progress_store`

## Not in this slice

- Query projections for counts and waiting lists.
- Artifact file reads or CLI subcommands.

## Read first

- issues/unified-event-store/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/glossary.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- AGENTS.md
