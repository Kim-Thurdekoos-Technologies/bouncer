# Verify PDF contents pages and measure required limits

## Outcome

Native Rust PDF inspection checks contents-page numbers against rendered headings (P-14) and extracts page count, type size, margins, and header measurements for P-16.

## Done when

- Moving a heading onto another page causes the P-14 contents check to fail and report the mismatched page number.
  `bouncer_proposal::fails_on_mismatched_toc_page_number`
- A volume with no contents page skips the contents check cleanly without failing.
  `bouncer_proposal::skips_toc_check_when_absent`
- Native PDF extraction measures page count, type size, margins, and header, flagging failed limits for rework and holding on any missing required limit.
  `bouncer_proposal::measures_pdf_limits_and_holds_missing`

## Not in this slice

- Core required-measurement verdict logic (separate required-measurements epic).
- Decision-model scoring or content review.

## Read first

- issues/proposal-grader-review-submit/epic.md
- docs/description/feature-catalog.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- AGENTS.md
