# Route first check failure back and hold on repeats

## Outcome

Repeatable checks auto-return on a first actionable failure, hold for a named person when the same finding recurs consecutively, and clear comparison on pass.

## Done when

- A first actionable failure on a repeatable check returns the affected part to its configured rework stage.
  `checking_core::returns_part_on_first_failure`
- The same workflow-supplied finding key recurring on the immediately following run holds the part with clearing actions and owner.
  `checking_core::holds_part_on_consecutive_repeat_finding`
- A passing run clears consecutive-failure memory, while immediate-stop checks hold on the very first failure.
  `checking_core::clears_repeat_memory_and_honors_immediate_stop`

## Not in this slice

- Proposal writing linter or PDF measurement rules.
- Resolving a held check via exceptions.

## Read first

- issues/checking-module-core/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/feature-catalog.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- AGENTS.md
