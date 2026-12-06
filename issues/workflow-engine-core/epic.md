# Build the pure workflow engine in bouncer-core

## Outcome

`bouncer-core` validates versioned workflows, runs items, parts, and step outcomes, enforces waits, deadlines, and refusals, and exports state tables with zero I/O, AI, or proposal words.

## Decision

On 5 December 2026 Mia approved Stage 5 first, reinstated A19 strict engine boundaries, resolved CQ2 (hold parts at Rules until confirmed), and kept sample workflows strictly inside tests.

## Done when

- Versioned workflow definitions validate cleanly and pin each open item to its starting version.
- Items track independent parts, distinct blocked and stopped states, pure step outcomes, wait deadlines, and earliest unfinished required stage.
- Human waits let assignees decide and owners or assignees hand off using a fixed refusal order without mutating state.
- Workflow and item state machines export deterministic JSON tables and render offline stage outlines.

## Not in this epic

- Rule locks, tamper checks, and reasoned exceptions (checking-module-core epic).
- SQLite storage, external process execution, reminder delivery, or CLI (unified-event-store epic).
- AI model calls, privacy masks, or proposal-specific vocabulary.

## Open questions for Mia

- Should `bouncer-core` ever allow explicit migration of an in-flight item to a newer workflow version, or keep version pinning permanent?
- When an item is canceled or stopped with a reason, should open human waits close automatically in the same transition?
