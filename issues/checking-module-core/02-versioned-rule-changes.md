# Version rule changes and mark prior results stale

## Outcome

Reasoned rule edits record actor, workflow-declared target, and reason, return work for reconfirmation, record recheck-or-rewrite mode, and mark earlier check results stale.

## Done when

- Opening a rule change records actor, workflow-declared changeable target, and non-empty reason, refusing blank reasons or undeclared targets.
  `checking_core::opens_reasoned_rule_change`
- Reconfirming a changed rule set bumps the rule version and marks check results from older versions stale.
  `checking_core::marks_older_check_results_stale`
- Reconfirmation preserves whether existing parts should be rechecked or rewritten.
  `checking_core::records_recheck_or_rewrite_choice`

## Not in this slice

- Initial rule lock creation.
- Proposal-specific rules editing UI.

## Read first

- issues/checking-module-core/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- docs/description/feature-catalog.md
- AGENTS.md
