# Build unified Rust privacy and advisory model layer

## Outcome

`bouncer-privacy` provides one native Rust fail-closed privacy gate with secure destination marks, hash-bound masks, fixed-question allowlists, non-retention stops, first-call previews, and advisory-only model calls.

## Decision

On 5 December 2026 Mia chose native Rust privacy gating (Q1), kept I-02, I-03, and O-09, deferred I-04 until outside reviewers, and ruled that AI never blocks anywhere (Q2).

## Done when

- All outbound model text passes through one fail-closed Rust gate without leaking model credentials or accepting stand-ins outside tests.
- Secure destination trust binds to exact provider, model, and endpoint and is writable only by the first administrator.
- Item privacy masks support local propose, preview, hash-bound approval, leak blocking, and placeholder restoration.
- Fixed decision questions require exact hash allowlists, and unconfirmed non-retention withholds replies and sets a persistent workspace stop.
- First-real-call sends preview first and require literal confirmation, and missing replies route to a person wait.

## Not in this epic

- Anonymized outside-reviewer packets (I-04, deferred).
- Lighter public-solicitation mask exception (F-13, deferred).
- Proposal prompts, matrices, or PDF assembly.

## Open questions for Mia

- Should send receipts store metadata and hashes only, or an encrypted copy of masked text?
- Which live CLI or API providers should be configured first alongside Claude Code and Codex?
