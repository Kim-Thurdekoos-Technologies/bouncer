# Prevent optional-step switches from bypassing human gates

## Outcome

Optional-step switches toggle only declared optional non-human steps, while bypassing a human decision requires a distinct reasoned override by the assigned person.

## Done when

- Toggling a declared optional automatic step off skips it and records the reason.
  `checking_core::toggles_optional_automatic_step`
- Attempting to mark a required human decision, required check, or setup step optional or switch it off via step toggles is refused.
  `checking_core::refuses_step_switch_bypass_of_human_gate`
- Only a distinct reasoned override action by the assigned person bypasses an allowed human gate and records who and why.
  `checking_core::requires_distinct_reasoned_human_override`

## Not in this slice

- Workflow definition validation.
- Reasoned exceptions on failed automated checks.

## Read first

- issues/checking-module-core/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/feature-catalog.md
- AGENTS.md
