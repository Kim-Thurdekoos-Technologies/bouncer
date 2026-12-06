# Enforce house and bid writing rules with a native Rust linter

## Outcome

`bouncer-proposal` merges house voice rules with bid additions and overrides and runs a deterministic Rust writing linter with stable rule-and-location keys for repeat-failure detection.

## Done when

- A bid with no custom rules uses house rules, while bid-specific banned words and solicitation overrides merge cleanly.
  `bouncer_proposal::merges_house_and_bid_writing_rules`
- The native Rust linter flags draft placeholders, forbidden symbols, leftover tags, and bid-banned words deterministically.
  `bouncer_proposal::lints_draft_deterministically`
- Repeating the same rule at the same location across consecutive drafts produces matching finding keys that hold for Mia.
  `bouncer_proposal::emits_stable_keys_for_repeat_failure`

## Not in this slice

- Calling a model to generate draft prose.
- Resolving blocked checks with exceptions.

## Read first

- issues/proposal-rules-and-draft/epic.md
- docs/description/feature-catalog.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
