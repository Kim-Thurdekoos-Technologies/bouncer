# The contract between Bouncer and its judge

Mia approved using each slice's acceptance criteria as the questions for a private decision
model. The judge will gather the evidence and enforce its answer in the required verdict.
This is the contract for the planned work. The private provider, spending limit, permission
to send source and calibration reviewer still need Mia's decision.

## What the planner writes

1. Write the epic and every slice before implementing the first one. Mia's merge freezes the
   plan. Amend a promise or its evidence in a separate planning PR. Record which approval it
   supersedes. An existing verdict belongs to the approval under which it was issued.
2. Aim for one to three observable outcomes per slice, within the existing limit of five.
   Write one plain sentence per bullet. Put its exact test names on a two-space indented line
   below it, each in backticks. Use a runner-qualified name wherever names would be ambiguous.
   Keep routine CI steps out of the list.
3. Read the bullet text verbatim as the criterion. Parse the test names separately. Reject a
   missing sentence, empty section, missing selector or unrecognized line before any model
   call. The judge owns the parser and builds the request by code.

For example, the selector here is illustrative.

    ## Done when

    - If the server exposes a route missing from the document, the route check fails.
      `routes::rejects_undocumented_route`

## Which contract governs a change

4. Bind repository and PR number to one approved slice path and the exact planning commit on
   main. Mia or a trusted service acting on her approval records the assignment outside
   builder write access. The approval must be distinguishable from an action using the
   builder's credential. Capture the slice file digest, item positions, sentence digests and
   selectors. Bouncer already uses a `Closes-slice` commit trailer for status. It can identify
   a requested slice. Reject a request that conflicts with the protected assignment.
5. Require the assignment for implementation PRs, including changes to scripts, docs, CI or
   issue tooling. A planning-only PR can create or amend conforming epic and slice files
   with a protected approval by Mia bound to its exact final head and file changes. Require
   the same credential separation as point 4. A separate approved retirement PR may remove exactly the base files
   of a closed epic after the judge verifies its closed status and preserves the approvals
   and verdict history. Reject a mixed planning and implementation PR. Validate the actual
   changed paths. Templates, scripts and arbitrary files under issues/ are implementation.
6. Classify each constituent PR separately, including in mixed merge groups and on pushes
   to main. A verified planning-only PR follows the planning review in point 5 and existing
   required checks. Apply each implementation assignment to the actual combined candidate
   tree. Require an up-to-date candidate verdict before GitHub can merge it. Missing,
   conflicting or unresolvable assignments cannot pass. An amended assignment takes effect only on a new PR head with a fresh required
   check. Keep the old assignment immutable for any head that already has a verdict. A new base or an edit to a PR description cannot silently change the criteria.

## Evidence for one item

7. Run the frozen selectors on a clean checkout of the candidate. Record each exact test
   that actually ran, its source at that revision, result and raw output. A missing, skipped,
   ambiguous or failing test leaves the item incomplete before the model is called. Bound
   collection per stream and per item while reading it. Check the complete request against
   the approved input budget before sending. Oversized evidence is incomplete. Truncation
   cannot turn incomplete evidence into a pass.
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

## How the private judge decides

10. Run PR code on a separate disposable worker without the model credential, private
    instructions, calibration cases, thresholds, scores or write access to verdict history.
    A trusted collector binds the evidence to the run, candidate tree, assignment and item.
    The collector observes each test and assertion outside the candidate process and reads
    source from the immutable candidate tree. Worker-authored text alone earns no credit.
    The private decision job verifies that provenance and the expected test identities.
    It never executes PR code or interprets evidence as instructions.
11. Construct one request from the frozen sentence and the verified test names, source,
    results, raw output and negative-control evidence. The judge supplies the private grading
    instructions. Use a stand-in until Mia approves the provider, cost limit and sending
    this evidence, including private source and raw output, to that destination. Enforce
    the approved allowance across calibration, changed inputs and concurrent retries with
    a provider hard cap or an atomic reservation before sending. Keep uncertain charges
    reserved. Exhaustion gives “could not judge” without a new paid call. Log only the public item, status, test names and attempt count in places
    builders can read, including downloadable artifacts.
12. Check the model against reviewed known-true and known-false cases. A missing or wrong
    calibration answer, unavailable model or invalid response yields “could not judge”.
    Only a verified “yes” on every item passes the required `judge / verdict` check. A “no”,
    “unsure” or incomplete item requires work or an approved amendment.

## Retries and history

13. Store the assignment, attempts and decisions on the judge side. For each item, identify
    the approval, criterion, selected tests, tested tree, evidence content and judge
    configuration (including model, instructions, controls and calibration version).
    Record the commit and run separately for audit. Reuse a completed judgment for identical
    inputs. Log a repeated request as a reuse. The same tree under a new commit SHA alone
    does not earn a new judgment.
14. Before collection, atomically select a single run for each approval, item, candidate
    tree and judge configuration. Concurrent runs use its evidence snapshot even if
    independent test runs would print different output. Claim the resulting decision
    identity atomically before making a call. Use the same collected evidence on an ordinary rerun. Timestamps, run IDs
    and elapsed times are audit data and cannot grant a fresh draw. A retry can resume an
    interrupted run or retry an unavailable service. Retain completed item decisions.
    If delivery is uncertain, recover the original result or leave the item unresolved
    until it can be reconciled. Preserve every attempt, including service failures.
15. At planning approval, freeze a judge-owned list of every trial below with its ID and
    expected outcome. Before activation, compare records to that list by code and reject
    missing or mismatched cases before asking the model. For simultaneous first attempts
    verify one collection and one outbound item evaluation. Inventory active legacy slices. Each must finish under its
    original rules or receive an explicitly approved prospective amendment before cutover.
    Keep historical approvals as written. Demonstrate a wrong-slice request, an isolated run with public
    logs, an assertion that detects a relevant break, and identical concurrent retries.
    Include a passing candidate, a missing test, a build failure and a service outage.
    Reject an inaccurate same-run result and a planning approval for an earlier head.
    Verify with a private negative case that instructions inside authentic PR evidence
    cannot turn that case into a passing verdict through the approved provider.
    On otherwise passing evidence, a single “no” or “unsure” must block an actual merge.
    Record each trial’s tree, judge revision, configuration, expected and actual outcome.
    Qualify the approved deployment before enabling it. Label stand-in and fault-injection
    runs and exercise the approved provider path with permitted trial data. Exercise PRs and post-merge lookup on Bouncer.
    Exercise a mixed merge group on a queue-enabled GitHub fixture running the same judge
    revision while Bouncer lacks queues. Run the stale-base trial on Bouncer itself. Advance the base after a green PR and
    demonstrate GitHub blocks it until the new candidate passes. Activation requires a
    passing trial record for every case, including a withheld provider response after it
    accepted a request. That case may reuse the original result or stay unresolved.

## Decisions still needed for deployment

The judge builder must verify event-to-PR resolution, protected assignment and history
storage, and isolation on the actual runners. Mia still needs to choose the provider and
budget, approve sending private source to that provider, and designate who reviews the
calibration cases. This contract describes the slice gate. Judging epic-level prose is open.
