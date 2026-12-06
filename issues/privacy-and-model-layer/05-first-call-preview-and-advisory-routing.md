# Gate first model calls and route declines to a person wait

## Outcome

First-real-call runs preview prompts without sending and require confirmation on an empty store, while model answers stay advisory and missing replies route to a person wait.

## Done when

- First-real-call preview shows prompt, destination, and hash without sending, and sending refuses non-empty stores, unmarked profiles, or missing literal confirmation.
  `bouncer_privacy::gates_first_real_call_with_preview`
- Negative or low-confidence model advice records an advisory finding and advances without blocking or opening a wait.
  `bouncer_privacy::keeps_negative_advice_non_blocking`
- A model decline or permanent timeout routes to a human wait instead of blocking progress silently.
  `bouncer_privacy::routes_model_decline_to_human_wait`
- Successful model steps record provider, model, token counts, masking status, and output artifact hash.
  `bouncer_privacy::records_model_step_receipt`

## Not in this slice

- Proposal-specific writer or decision-model prompts.
- Multi-turn tool-using model steps (F-12).

## Read first

- issues/privacy-and-model-layer/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/feature-catalog.md
- AGENTS.md
