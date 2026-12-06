# Check multi-builder build rounds and file ownership

## Outcome

A build lead can check parallel builder slices for file-ownership collisions, protected-record integrity, and full-round grade non-regression with distinct quick and full exit codes.

## Decision

On 5 December 2026 Mia chose both the whole-engine grade (D-01) and multi-builder round review (D-02) as deterministic developer checks alongside `bouncer-judge`.

## Done when

- A round manifest assigns disjoint file paths to parallel slices and rejects unowned or overlapping edits.
- Quick per-slice checks return a distinct partial-success exit code that cannot certify a full round.
- Full round completion runs the full check suite and rejects modified protected records or regressed engine grades.

## Not in this epic

- Single-PR checks already enforced by `scripts/ci.sh` and `bouncer-judge`.
- AI model judging of plan completion (D-04 was dropped).
- Runtime proposal workflows or CLI commands for bids.

## Open questions for Mia

- Where should active round manifests live between slices: in a tracked file or under `.bouncer-dev/`?
- Should the full round check run in GitHub Actions or by the build lead before opening the final round PR?
