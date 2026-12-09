# The deterministic contract between Bouncer and its judge

`judge / verdict` (Ruleset A, zero bypass) is strictly deterministic and never calls an AI model.
On GitHub, branch rules enforce a pull request, signed merge commits, and `bouncer-judge`
(`judge / verdict`), while Mia merges by hand. Planned deterministic checks (including the
consolidated D-01 whole-engine requirements grade in `bouncer-judge#44`) also run without AI
verdicts. This contract defines the deterministic slice form, protected assignment binding,
isolated evidence collection, and test-strength verification. On 8 December 2026 Mia added a
separate Admin-bypassable blocking ruleset (Ruleset B in
[ADR 0005](adr/0005-builder-identity-and-judge-enforcement.md)) for Fastino GLiDE per-category PR
Check Runs (`decision-model / *`, tracked in `bouncer-judge#78`–`#82`), running strictly after
deterministic checks pass without weakening `judge / verdict`.

## What the planner writes

1. Write the epic and every slice before implementing the first one. Mia's merge freezes the
   plan. Amend a promise or its evidence in a separate planning PR. Record which approval it
   supersedes. An existing verdict belongs to the approval under which it was issued.
2. Aim for one to three observable outcomes per slice, within the existing limit of five.
   Write one plain sentence per bullet. Put its exact test names on a two-space indented line
   below it, each in backticks. Use a runner-qualified name wherever names would be ambiguous.
   Keep routine CI steps out of the list.
3. Read the bullet text verbatim as the criterion. Parse the test names separately. Reject a
   missing sentence, empty section, missing selector or unrecognized line before any evidence
   run begins. The judge owns the parser.

For example, the selector here is illustrative.

    ## Done when

    - If the server exposes a route missing from the document, the route check fails.
      `routes::rejects_undocumented_route`

## Which contract governs a change

4. Bind repository and PR number in the product lane (`crates/`, `Cargo.toml`, `Cargo.lock`,
   `*.rs`) to one approved slice path (`approved-to-build` on `main`, identified by
   `Closes-slice:`) and the exact planning commit on `main`. Capture the slice file digest, item
   positions, sentence digests, and selectors outside builder write access (`athurdekoos-bot`
   cannot set `approved-to-build`). Rare product overrides without a slice are authorized natively
   via an `@athurdekoos` `APPROVED` review on the exact head SHA containing
   `Override-slice: <reason>` (or verified maintainer commits with `Override-slice: <reason>`).
   Reject any conflicting or unapproved product request.
5. Require strict slice assignment and `Done when` evidence only for the product lane
   (`crates/`, `Cargo.toml`, `Cargo.lock`, `*.rs`). Planning-only PRs (`issues/<epic>/*.md`,
   `PLAN.md`, optionally with `docs/`), closed-epic retirements removing a closed epic's base
   files, and coherent governance/docs/tooling PRs (`docs/`, `AGENTS.md`, `.claude/`, `.agents/`,
   `scripts/`, `.github/`, `issues/README.md`) use CI, locked-file checks, and GitHub's native
   `bouncer-require-owner-review` gate instead of per-PR approval commits in `bouncer-judge`.
   Validate actual changed paths: forbid mixing `product` with `planning` or `governance`, or
   mixing `planning` with non-`docs/` governance/tooling files.
6. Classify each constituent PR separately on `pull_request` and on post-merge `push` to `main`.
   Because native GitHub merge queues are unavailable on private GitHub Team repositories,
   `bouncer-main` uses non-strict up-to-date status checks
   (`strict_required_status_checks_policy = false`) and relies on disjoint builder waves plus
   post-merge `push` to `main` checks (while `bouncer-require-owner-review` dismisses stale reviews on new pushes). On `push` to `main`,
   verify each merged product change against its captured assignment or override, and keep
   verdicts bound to the exact head SHA and candidate tree so PR description edits cannot alter
   the criteria.

## Evidence for one item

7. Run the frozen selectors on a clean checkout of the candidate. Record each exact test
   that actually ran, its source at that revision, result and raw output. A missing, skipped,
   ambiguous or failing test fails the item deterministically. Bound collection per stream and
   per item while reading it. Oversized or truncated output stays incomplete and never passes.
8. On disposable copies, change the relevant behavior and rerun the same tests. For each
   named test, record at least one relevant change that built and reached a failing assertion
   in that test. A compile error, timeout, missing test or failure in another test earns no
   credit. Keep the original candidate intact.
9. For scripts, documents and fixed CI checks, predeclare a behavioral negative control and
   its expected failed assertion in a judge-owned, versioned mapping from test selector to
   control. Pin that mapping at planning approval. For example, remove a
   required heading from a disposable document and observe the named check reject that
   document for the missing heading. The judge owns the control operation and runner.
   A CI step needs a specific observable assertion. If the judge has no supported way to
   exercise a promised failure, resolve that at planning time. At runtime an unsupported
   item stays incomplete. A generic nonzero exit proves too little.

## Isolation, verdicts and rollout (deterministic only)

10. Run PR code on a separate disposable worker without judge credentials, private negative
    controls, or write access to verdict storage. A trusted collector binds the evidence to the
    run, candidate tree, assignment and item. The collector observes each test and assertion
    outside the candidate process and reads source from the immutable candidate tree.
    Worker-authored text alone earns no credit. The privileged verdict job verifies provenance
    and expected test identities and never executes PR code.
11. Log only the public item, status, test names and attempt count in places builders can read,
    including downloadable artifacts, so private negative-control internals do not leak.
12. Every approved item clears only when all frozen selectors pass on the clean candidate and
    each named test catches a relevant mutation or pinned behavioral negative control. An
    incomplete item, missing test, failed control, or judge outage fails closed and never
    passes. No AI model is called in `judge / verdict`; earlier model-blocking, retry, rollout,
    and model-impact issues (`#66` to `#69` and `#83` to `#86`) were closed on 5 December 2026.
13. Store assignments, runs, and verdicts on the judge side keyed by approval, criterion,
    selected tests, tested tree, and judge configuration (including pinned control version),
    with commit and run IDs kept for audit.
14. At activation-planning time (in a separate activation epic after slices `01` to `05`),
    freeze a judge-owned trial list with IDs and expected outcomes. Require code-checked
    passing trial records (tree, judge revision, configuration, expected and actual outcome)
    before enabling the slice gate on Bouncer's caller workflow. Inventory active legacy slices
    so each finishes under its original rules or receives an approved prospective amendment
    before cutover. On actual GitHub runners, verify: event-to-PR resolution, protected
    assignment and verdict storage, and worker isolation. Verify wrong-slice rejection,
    isolated public logs, relevant-break detection, passing candidate, missing test, build
    failure, and fail-closed judge outages. Also verify rejecting an inaccurate same-run
    result, rejecting a planning approval for an earlier head, PR and post-merge (`push` to
    `main`) lookup on Bouncer, and mixed merge-group evaluation on a queue-enabled fixture
    running the same judge revision (`stale-base blocking on Bouncer` was retired by Mia's
    6 December 2026 Decision 2a — non-strict `bouncer-main`, see point 6).
