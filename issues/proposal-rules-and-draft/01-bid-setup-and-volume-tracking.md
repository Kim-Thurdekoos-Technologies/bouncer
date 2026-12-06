# Register bids and track required volumes from Rules

## Outcome

`bouncer-proposal` registers a bid with folder and optional due date, checks prerequisite settings, tracks independent volumes, and holds bid stage at Rules until rules lock.

## Done when

- Starting a bid with missing settings leaves it open and blocked with a clear reason until supplied and retried.
  `bouncer_proposal::blocks_missing_bid_setup_and_recovers`
- Naming required volumes holds the bid stage at Rules until Rules confirmation succeeds.
  `bouncer_proposal::holds_bid_at_rules_until_confirmed`
- Accepting one required volume keeps it accepted while another required volume returns for rework.
  `bouncer_proposal::tracks_independent_required_volumes`

## Not in this slice

- Requirements matrix generation or quotation verification.
- Writing rules or draft revision history.

## Read first

- issues/proposal-rules-and-draft/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/feature-catalog.md
- AGENTS.md
