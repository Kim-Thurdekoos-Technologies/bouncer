# Hold work when a required measurement is missing

## Outcome

A workflow can ask Bouncer whether its required measurements passed. The result identifies any required measurement that has no usable result or failed its limit.

## Decision

For proposal feature P-16, Mia answered “no” when asked whether a bid can advance with a required measurement missing. This epic proposes the shared check, using results a caller supplies.

## Done when

- Slice 01 shows that missing type size holds the check even when the other required measurements pass.
- An empty report identifies every required measurement as missing.
- A measured failure and a missing result remain distinguishable in the same verdict.
- When every required measurement passes, this check clears.

## Not in this epic

- Reading a PDF, computing limits or routing a live bid.
- Recording exceptions or grading a software pull request.

## Open questions for Mia

- Which native Rust PDF inspection crate (within `deny.toml` license rules) should supply measurements when the proposal module is connected?
