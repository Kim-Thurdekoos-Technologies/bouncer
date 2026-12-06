# Build native Rust proposal Grader, Review, and Submit

## Outcome

`bouncer-proposal` implements Grader, Read and comment, and Submit natively in Rust: document assembly, branding, TOC and PDF checks, traceable answers, comments, exact-PDF verification, and three-tick submission.

## Decision

On 5 December 2026 Mia chose native Rust proposal tools (Q1), kept P-14 (TOC) and strict P-16, P-23, and P-24 gates, kept advisory P-18 (Q2), and deferred P-13 and P-26.

## Done when

- PDF and DOCX crate licenses are audited against `deny.toml` before adding dependencies.
- Grader builds editable and branded proofs, rejects leaked notes, checks TOC accuracy, and measures PDF limits.
- Matrix answering uses human-over-measurement-over-model precedence and keeps model findings advisory.
- Read and comment maps sections, diffs drafts, batches comments, reminds once when overdue, and accepts volumes independently.
- Submit checks matrix completeness, matches approved PDF bytes, requires three personal ticks, and locks submitted folders.

## Not in this epic

- Schedule figure (P-13) and history bundle (P-26), deferred.
- Core required-measurement verdict (separate required-measurements epic).
- Portal upload automation (F-06) or web proofing screen.

## Open questions for Mia

- When multiple volumes answer one bid-wide matrix row (P-17), should any unmet volume fail the row or require reconciliation?
- What confidence band marks a decision-model answer unsure (P-18), and should a 2-day reading reminder sit apart from bid close?
