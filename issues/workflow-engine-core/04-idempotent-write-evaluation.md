# Evaluate idempotent write keys in pure transitions

## Outcome

Pure command evaluation detects identical retry keys as replays, refuses key reuse on different payloads, and never consumes a retry key on refusal.

## Done when

- Replaying an identical state-changing command with the same retry key returns the original outcome as a replay.
  `workflow_core::replays_identical_retry_key`
- Reusing an existing retry key with a different payload returns a conflict refusal without changing state.
  `workflow_core::refuses_conflicting_retry_key`
- A refused command does not consume its retry key so a corrected request is evaluated cleanly.
  `workflow_core::refusal_does_not_consume_retry_key`

## Not in this slice

- Storing retry keys in SQLite.
- Network or CLI argument parsing.

## Read first

- issues/workflow-engine-core/epic.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
