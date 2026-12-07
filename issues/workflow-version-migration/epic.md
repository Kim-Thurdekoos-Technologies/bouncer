# Migrate in-flight items to newer workflow versions

## Outcome

Authorized humans can explicitly migrate an open pinned item to a newer workflow version via validated stage mappings, preserving audit history and re-gating changed checks cleanly.

## Decision

On 7 December 2026 Mia chose permanent version pinning for MVP 1 (`workflow-engine-core/01`) and asked to file this deferred future epic for explicit human-approved in-flight workflow migration.

## Done when

- `bouncer-core` validates stage mappings, re-pins open items with actor and reason, expires affected locks and confirmations, and refuses invalid migrations unchanged.
- `bouncer-store` appends migration events and refusals atomically to the SQLite log with retry-key idempotency and restart recovery.
- `bouncer-cli` provides `migrate --dry-run` with zero writes and `migrate` with four exit codes and single-line errors.

## Not in this epic

- MVP 1 permanent pinning in `workflow-engine-core/01` (deferred past Stage 5 MVP 1).
- Automatic silent migration when a new workflow version is published.
- Proposal-specific migration maps or web UI screens.

## Open questions for Mia

- Should migrating an item require the item owner only, or also consent from open human wait assignees?
- When a newer workflow removes a stage an item already passed, should prior artifacts stay read-only in history or block migration?
