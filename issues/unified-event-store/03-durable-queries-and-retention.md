# Project counts, waits, and indefinite finished history

## Outcome

Derived SQLite views compute stage counts, oldest-first waiting lists, and full item history across restarts while retaining finished items indefinitely.

## Done when

- Closing and reopening the store restores an open wait, its history, and its pinned workflow version identically.
  `bouncer_store::restores_open_wait_after_restart`
- Stage counts include zero-count and occupied retired stages, exclude finished and stopped items from open totals, and exclude waitless blocks from late.
  `bouncer_store::computes_counts_and_late_waits`
- Waiting lists order open decisions oldest first, and finished items vanish from Waiting while staying queryable under Finished indefinitely.
  `bouncer_store::retains_finished_items_indefinitely`

## Not in this slice

- Hash-verified file artifact serving.
- Terminal CLI command wiring.

## Read first

- issues/unified-event-store/epic.md
- docs/description/feature-catalog.md
- docs/description/glossary.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
