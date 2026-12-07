# Validate and apply workflow migrations in bouncer-core

## Outcome

`bouncer-core` validates version-to-version stage mappings and applies explicit human-approved migrations to open items, re-pinning versions and expiring affected locks and confirmations without mutating state on refusal.

## Done when

- Validating a migration plan requires a newer target version and complete stage mappings, rejecting unknown stages, downgrades, or unmapped open parts deterministically.
  `workflow_migration::validates_migration_plan_mappings`
- Applying an explicit human-approved migration records actor and reason, re-pins the open item to the target version, and expires invalidated rule locks and confirmations.
  `workflow_migration::applies_approved_migration_and_expires_locks`
- Unapproved requests, blank reasons, wrong actors, or non-open items return a deterministic refusal without mutating item state.
  `workflow_migration::refuses_invalid_migration_without_mutation`

## Not in this slice

- Persisting migration events or retry keys in `bouncer-store`.
- CLI preview (`--dry-run`) or execution commands in `bouncer-cli`.
- Automatic migration on workflow publish or proposal-specific mappings.

## Read first

- issues/workflow-version-migration/epic.md
- issues/workflow-engine-core/01-workflow-definitions-and-pinning.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/glossary.md
- AGENTS.md
