# Build pruned XML advisory packets from frozen PR evidence

## Outcome

A deterministic builder packs frozen diffs, `Done when` criteria, and public evidence into a bounded, sanitized XML packet while dropping noise and fencing untrusted PR prose.

## Done when

- Building a packet drops `Cargo.lock`, generated noise, and private negative controls and enforces strict byte bounds.
  `advisory_lane::prunes_noise_controls_and_size`
- Untrusted PR prose is XML-escaped and fenced inside tagged data blocks so embedded tags cannot alter packet structure.
  `advisory_lane::fences_untrusted_pr_prose`
- Identical frozen trees, approved `Done when` criteria, and public evidence produce byte-identical XML packets without clock or network access.
  `advisory_lane::builds_deterministic_xml_packet`

## Not in this slice

- Calling AI models or evaluating advisory checks (slice 02).
- Wiring GitHub Actions workflows or PR output (slice 03).
- Reading judge secrets or private negative-control internals.

## Read first

- issues/judge-advisory-review-lane/epic.md
- docs/done-when-contract.md
- issues/privacy-and-model-layer/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
