# Map PDF sections, batch comments, remind, and accept volumes

## Outcome

Read and comment maps PDF headings, diffs paragraphs across drafts, batches open and unresolved comments cleanly, triggers once-per-date overdue reminders, and accepts volumes independently.

## Done when

- Section mapping and paragraph diffs record revision changes across drafts while handling a first draft without error.
  `bouncer_proposal::maps_pdf_sections_and_diffs_revisions`
- Sending a comment batch includes open and not-yet notes, excludes dealt-with notes, and refuses comments on older drafts.
  `bouncer_proposal::batches_comments_and_refuses_stale_draft`
- Accepting the last required volume advances the bid to Submit automatically while keeping individual acceptances recorded.
  `bouncer_proposal::accepts_volumes_and_advances_to_submit`
- Overdue waits with reminders enabled emit at most one reminder per due date even after restarts.
  `bouncer_proposal::reminds_once_per_overdue_date`

## Not in this slice

- Interactive browser PDF pin viewer.
- Outside Google Docs reviewers (F-04, deferred).

## Read first

- issues/proposal-grader-review-submit/epic.md
- docs/description/feature-catalog.md
- AGENTS.md
