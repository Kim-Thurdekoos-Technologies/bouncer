# Report missing company facts during proposal Rules

## Outcome

An optional Rules check inspects the local company fact record against the proposal profile natively in Rust and saves a structured gap report naming missing facts.

## Done when

- With P-07 disabled by default, Rules completes without running the company-facts gap check.
  `bouncer_proposal::keeps_facts_gap_check_off_by_default`
- Enabling P-07 when a required company fact lacks evidence writes a report naming each missing fact.
  `bouncer_proposal::reports_missing_company_facts`
- Missing facts are represented as structured check findings rather than an unhandled nonzero exit crash.
  `bouncer_proposal::handles_missing_facts_cleanly`

## Not in this slice

- Screen for editing the company fact library (F-05, deferred).
- Draft generation prompts.

## Read first

- issues/proposal-rules-and-draft/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/feature-catalog.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- AGENTS.md
