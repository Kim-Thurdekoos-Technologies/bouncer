# Bind secure destination trust to provider, model, and endpoint

## Outcome

Only the configured first administrator can mark an exact provider, model, and endpoint tuple secure, and changing any tuple field immediately expires the trust mark.

## Done when

- Marking a profile secure binds to exact provider, model, and endpoint values and permits unmasked send only on exact match.
  `bouncer_privacy::trusts_exact_destination_tuple`
- Changing the provider, model, or endpoint behind a profile name expires the trust mark and blocks unmasked sends.
  `bouncer_privacy::expires_trust_on_destination_change`
- Any non-first-admin actor, agent step, or runtime flag attempting to set a secure mark is refused.
  `bouncer_privacy::restricts_secure_mark_to_first_admin`

## Not in this slice

- Item-specific mask profiles or previews.
- Screen dialog layouts for managing marks.

## Read first

- issues/privacy-and-model-layer/epic.md
- docs/description/feature-catalog.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
