# Allowlist fixed questions by hash and enforce non-retention

## Outcome

Fixed decision questions skip secondary wording checks only on exact content-hash match, and missing non-retention confirmation withholds replies and sets a persistent workspace stop.

## Done when

- Changing one character in a previously allowlisted fixed question expires its exception before sending.
  `bouncer_privacy::expires_fixed_question_on_single_char_edit`
- Decision requests require do-not-store mode, and any reply lacking explicit non-retention confirmation withholds the answer and records a persistent workspace privacy stop.
  `bouncer_privacy::withholds_reply_and_sets_persistent_stop`
- Subsequent runs on a stopped workspace refuse new requests until the owner explicitly clears the stop.
  `bouncer_privacy::blocks_new_requests_until_stop_cleared`

## Not in this slice

- Item-level name and firm masking.
- First-real-call dry-run preview.

## Read first

- issues/privacy-and-model-layer/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/feature-catalog.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- AGENTS.md
