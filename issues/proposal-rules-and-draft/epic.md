# Build native Rust proposal Rules, Draft, and Writing check

## Outcome

`bouncer-proposal` implements Rules, Draft, and Writing check natively in Rust: bid setup, matrix and quote verification, AI-row review, gap checks, rule locks, writing lint, revisions, and recovery.

## Decision

On 5 December 2026 Mia chose native Rust proposal tools (Q1), kept P-03 (graded AI opinions) and P-07 (missing facts), resolved CQ2 (hold at Rules), and kept proposal words out of `bouncer-core` (A19).

## Done when

- Bid registration validates prerequisites, tracks required volumes, and holds counts at Rules until confirmation.
- Native Rust matrix building, quotation checks, AI-row review (P-03), and optional fact-gap reports (P-07) run without external scripts.
- Rules lock (P-08) binds protected proposal files, blocks Draft on out-of-band edits, and routes reasoned rule changes to recheck or rewrite.
- House and bid writing rules drive native Rust linting, draft revisions, and hash-bound blocked-check recovery.

## Not in this epic

- Grader, PDF/DOCX build, Read and comment, and Submit (proposal-grader-review-submit epic).
- Privacy masking and model transport (privacy-and-model-layer epic).
- Proposal web screen views or shared engine primitives.

## Open questions for Mia

- Should missing company facts reported by P-07 act as advice, a drafting note, or a hold before Rules confirmation?
- Should a retained P-03 model-opinion row allow optional downgrading back to advisory during a later rule change?
