# Check matrix completeness and exact approved PDF upload bytes

## Outcome

Submit halts on any unanswered mandatory requirement and re-verifies upload files read-only against the exact SHA-256 bytes of each accepted proof PDF.

## Done when

- An unanswered mandatory row or unusable evidence halts Submit immediately, while a reasoned not-met answer satisfies completeness.
  `bouncer_proposal::verifies_matrix_completeness_before_upload`
- Extra upload files or any byte change from the exact approved proof PDF fail the read-only upload check.
  `bouncer_proposal::enforces_exact_approved_pdf_bytes`
- The pre-submission upload check never modifies or replaces files inside the upload directory.
  `bouncer_proposal::keeps_upload_recheck_read_only`

## Not in this slice

- Recording the three personal submission confirmations.
- Post-submission read-only folder lock.

## Read first

- issues/proposal-grader-review-submit/epic.md
- docs/description/feature-catalog.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- AGENTS.md
