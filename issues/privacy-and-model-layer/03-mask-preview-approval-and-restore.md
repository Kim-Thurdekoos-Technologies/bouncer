# Propose, preview, hash-approve, and restore item masks

## Outcome

`bouncer-privacy` proposes editable item masks locally, previews masked text and leaks without sending, binds approval to exact mask hash, and restores placeholders on replies.

## Done when

- Re-running mask propose refuses to overwrite manual alias edits, and preview reports protected leaks without sending.
  `bouncer_privacy::preserves_edits_and_previews_leaks`
- Editing an item's mask invalidates its prior approval, and reusing an approval on another item is refused without altering the original item's approval.
  `bouncer_privacy::binds_mask_approval_to_item_and_hash`
- Untrusted sends block leaked protected words or reused item text in test sentences, mask text safely, restore known placeholders, and reject unknown reply placeholders.
  `bouncer_privacy::masks_sends_and_restores_reply_safely`

## Not in this slice

- Exact fixed-question allowlists or non-retention stops.
- Anonymized reviewer packets (I-04).

## Read first

- issues/privacy-and-model-layer/epic.md
- docs/description/feature-catalog.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
