# Require three personal ticks and lock submitted bid folders

## Outcome

Recording submission requires all three personal confirmations bound to the upload hashes, marks the bid finished, and refuses normal rebuilds inside submitted folders.

## Done when

- Declaring submission fails whenever any of the three personal confirmations is missing or bound to stale upload hashes.
  `bouncer_proposal::requires_all_three_submission_ticks`
- Completing all three ticks and declaring submission records the terminal submitted event and moves the bid to Finished.
  `bouncer_proposal::records_submitted_bid_in_finished`
- Normal local builds refuse to overwrite a submitted bid folder while still permitting read-only checks.
  `bouncer_proposal::protects_submitted_folder_from_rebuild`

## Not in this slice

- Automated portal submission (F-06, deferred).
- Optional post-submission history bundle (P-26, deferred).

## Read first

- issues/proposal-grader-review-submit/epic.md
- docs/description/feature-catalog.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
