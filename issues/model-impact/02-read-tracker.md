# Show changed verdicts from private decision history

## Outcome

Mia can list changed verdicts directly from private judge receipts without filing an issue or recording each run again.

## Done when

- The private judge command `judge impact list` automatically shows one row per qualifying candidate gate, grouping blocking items by their PR, approval and decision even in a mixed merge group.
  `impact::lists_only_changed_gates`
- Concurrent retries, a new commit for the same decision inputs and replay after restart yield one row, while distinct qualifying gate decisions remain separate.
  `impact::replays_without_duplicates`
- Reading the list makes no provider calls or history writes and exposes no tracker entries in builder-visible output.
  `impact::private_read_only_view`

## Not in this slice

- A second event log, raw grading material in the view or human confirmation to create an entry.
- Work in Bouncer. The judge owner implements this in bouncer-judge and a person closes this issue.

## Read first

- docs/done-when-contract.md
- issues/model-impact/01-compare-verdicts.md
