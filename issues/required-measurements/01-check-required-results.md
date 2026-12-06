# Judge supplied results against the required measurements

## Outcome

A caller of bouncer-core gets a verdict for a nonempty set of required IDs and the available measurement results keyed by ID.

## Done when

- With page count, margins and header passing, the verdict holds and names missing type size even if the report includes an unrelated passing result.
  `required_measurements::missing_type_size_holds`
- With no usable results for any required ID, the verdict holds and identifies every missing measurement.
  `required_measurements::empty_report_names_all` `required_measurements::unavailable_results_hold`
- A measured failure and a missing result are reported under their respective IDs, and the verdict clears only when every required measurement passes.
  `required_measurements::distinguishes_failed_from_missing` `required_measurements::failed_limit_holds` `required_measurements::all_required_pass`

## Not in this slice

- PDF tools, reviewer scores, exceptions and workflow transitions.

## Read first

- issues/required-measurements/epic.md
- crates/bouncer-core/src/lib.rs
- AGENTS.md
