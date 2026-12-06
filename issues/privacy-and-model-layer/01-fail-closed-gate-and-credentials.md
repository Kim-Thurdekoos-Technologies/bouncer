# Enforce one fail-closed privacy gate and secret isolation

## Outcome

`bouncer-privacy` routes every outbound model request through a single fail-closed gate, keeps model keys out of logs and records, and refuses stand-ins outside tests.

## Done when

- Sending to an unmarked destination without a valid approved mask is refused before any network or process call.
  `bouncer_privacy::refuses_unmarked_unmasked_send`
- Model API secrets never appear in step results, event logs, or error messages.
  `bouncer_privacy::redacts_model_credentials_everywhere`
- Stand-in test providers are rejected outside test builds, and missing required credentials refuse sends without outbound traffic while naming the unset setting.
  `bouncer_privacy::rejects_test_provider_and_missing_key`

## Not in this slice

- Mask editing, preview, or placeholder restoration.
- Fixed-question hash allowlists or non-retention stops.

## Read first

- issues/privacy-and-model-layer/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/feature-catalog.md
- AGENTS.md
