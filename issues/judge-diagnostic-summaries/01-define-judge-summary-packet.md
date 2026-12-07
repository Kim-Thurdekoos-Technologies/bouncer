# Define deterministic judge diagnostic summary packet

## Outcome

`bouncer-judge` defines and validates a bounded deterministic diagnostic summary packet covering status codes, tripped rules, deltas, and fenced untrusted metadata, with zero private control leakage.

## Done when

- Packet validation enforces explicit `PASS`, `FAIL`, `INCOMPLETE`, and `VOID` definitions, tripped rule ID, human-readable paths or symbols, and expected-vs-observed delta.
  `judge_summary::validates_packet_schema_fields`
- Untrusted PR metadata is fenced deterministically, and identical inputs render identical byte-for-byte packets.
  `judge_summary::fences_untrusted_metadata_deterministically`
- Oversized packets or missing required fields fail schema validation closed instead of passing.
  `judge_summary::rejects_unbounded_or_incomplete_packets`
- Schema checks reject any packet containing private negative-control internals, mutation patches, or judge secret markers.
  `judge_summary::rejects_private_control_leakage`

## Not in this slice

- Wiring `judge.yml` to prune check logs or publish Step Summaries (slice 02) or pinning Bouncer (slice 03).
- Implementing in Bouncer. This slice belongs in `bouncer-judge` and closes by hand.

## Read first

- docs/done-when-contract.md
- docs/adr/0002-judge-repository.md
- docs/adr/0005-builder-identity-and-judge-enforcement.md
