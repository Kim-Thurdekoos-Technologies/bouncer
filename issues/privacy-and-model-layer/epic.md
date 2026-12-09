# Build unified Rust privacy and advisory model layer

## Outcome

`bouncer-privacy` provides one fail-closed Rust gate for secure marks, hash-bound masks, allowlists, non-retention stops, first-call previews, advisory routing, and stateless typed classifiers.

## Decision

On 5 December 2026 Mia chose native Rust privacy gating (Q1), kept I-02/I-03/O-09, deferred I-04, and kept runtime proposal AI advice non-blocking (Q2). On 6–8 December 2026 she adopted hosted Fastino GLiDE (`fastino/GLiDE`, `glide_ro27`, `store: false`) for classifiers while moving GitHub PR decision-model checks into `bouncer-judge`.

## Done when

- Outbound text passes one fail-closed Rust gate without credential leaks or non-test stand-ins.
- Secure trust binds exact provider, model, and endpoint for first-admin writes only.
- Item masks support local propose, preview, hash-bound approval, leak blocking, and restoration.
- Fixed questions require exact-hash allowlists; unconfirmed non-retention withholds replies and sets persistent workspace stops.
- First-real-call sends preview and require literal confirmation; missing replies route to person waits.
- Stateless classifier calls use typed `noul`/`choice`/`score` schemas, hash-pinned template families, fail-closed parsing, and parallel fan-out.

## Not in this epic

- Anonymized outside-reviewer packets (I-04, deferred).
- Lighter public-solicitation mask exception (F-13, deferred).
- Proposal prompts, matrices, or PDF assembly.

## Open questions for Mia

- Should send receipts store metadata and hashes, or encrypted masked text?
- Which writing-model CLI or API providers should land alongside Fastino GLiDE first?
