# Build native Rust proposal Grader, Review, and Submit

## Outcome

`bouncer-proposal` builds Grader, Read and comment, and Submit in Rust: proofs, branding, TOC and PDF checks, traceable answers, comments, exact-PDF checks, and three-tick submission.

## Decision

On 5 December 2026 Mia chose native Rust tools (Q1), kept P-14, P-16, P-23, P-24, and advisory P-18 (Q2), and deferred P-13 and P-26. On 6 December 2026 she added pruned, fenced System-One packets for advisory proposal grading.

## Done when

- PDF and DOCX licenses pass `deny.toml` audit first.
- Grader builds editable and branded proofs, rejects leaked notes, checks TOC, and measures PDF limits.
- Matrix answering keeps human-over-measurement-over-model precedence and advisory-only findings.
- Read and comment maps sections, diffs drafts, batches comments, reminds once overdue, and accepts volumes independently.
- Submit checks completeness, matches approved PDF bytes, requires three personal ticks, and locks folders.
- Advisory grading builds pruned, XML-fenced per-row rubric packets and scopes legal choices before calls.

## Not in this epic

- Schedule figure (P-13) and history bundle (P-26), deferred.
- Core required-measurement verdict (required-measurements epic).
- Portal upload (F-06) or web screen.

## Open questions for Mia

- For multi-volume bid-wide rows (P-17), should any unmet volume fail the row or require reconciliation?
- What confidence band marks P-18 unsure, and should a 2-day reminder sit apart from bid close?
