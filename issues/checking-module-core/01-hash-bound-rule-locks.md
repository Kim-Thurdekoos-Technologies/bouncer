# Lock workflow rules by exact content hashes

## Outcome

Confirming a rule set records actor, timestamp input, version, and exact artifact hashes, blocking downstream transitions whenever any locked artifact is missing or its hash changes.

## Done when

- Confirming rules binds each protected artifact ID to its exact content hash and increments the active lock version.
  `checking_core::locks_rules_with_content_hashes`
- Attempting to start work before rules are locked returns a deterministic refusal.
  `checking_core::blocks_work_before_rule_lock`
- Presenting a missing locked artifact ID or an altered hash stops the transition and names the changed artifact.
  `checking_core::detects_out_of_band_rule_tamper`

## Not in this slice

- Opening a reasoned rule change after lock.
- Reading files from disk.

## Read first

- issues/checking-module-core/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/glossary.md
- AGENTS.md
