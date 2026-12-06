# Bind human confirmations to exact content hashes

## Outcome

Workflows declare required human confirmations that record actor, timestamp input, and target artifact hash, blocking completion when any required tick is missing or stale.

## Done when

- Completing a gated transition fails when any required confirmation tick is absent.
  `checking_core::blocks_when_required_confirmation_missing`
- Changing the bound artifact hash invalidates prior confirmation ticks and re-blocks completion.
  `checking_core::expires_confirmation_on_hash_change`
- Supplying every required confirmation against the current artifact hash clears the gate.
  `checking_core::clears_when_all_confirmations_match_hash`

## Not in this slice

- Proposal-specific submission checkbox wording.
- Persisting confirmations in SQLite.

## Read first

- issues/checking-module-core/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- AGENTS.md
