# Separate quick slice checks from full round passes

## Outcome

Quick slice checks verify ownership and red-to-green records with a distinct partial exit code, while full mode requires every slice complete plus the full suite.

## Done when

- A clean quick check exits with a distinct partial-success code rather than the full-round pass code.
  `round_review::quick_mode_returns_partial_exit_code`
- Missing or pass-only red-to-green evidence fails the round check.
  `round_review::rejects_missing_redgreen_evidence`
- Full round mode fails if any declared slice is incomplete or missing.
  `round_review::full_mode_requires_all_slices`

## Not in this slice

- Protected-record hash verification.
- Engine grade comparison against the round baseline.

## Read first

- issues/multi-builder-round-review/epic.md
- scripts/redgreen.sh
- docs/description/feature-catalog.md
- AGENTS.md
