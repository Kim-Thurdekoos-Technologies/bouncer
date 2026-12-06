# Grade the whole engine against frozen requirements

## Outcome

Developers can run a deterministic whole-engine grade against a frozen requirements list that rejects skipped, unclaimed, or assertion-free tests without calling a model.

## Decision

On 5 December 2026 Mia chose both the whole-engine grade (D-01) and multi-builder round review (D-02), dropped the AI plan judge (D-04), and kept GitHub checks strictly deterministic.

## Done when

- A frozen requirements register parses deterministically and rejects changed or duplicate requirement IDs.
- Automated tests claim requirement IDs explicitly, and missing, skipped, or deselected tests yield no credit.
- Assertion-free claiming tests fail the grade instead of passing silently.
- A deterministic grade report separates passed, failed, no-test, human-sign-off, and deferred requirements.

## Not in this epic

- Proposal content grading or solicitation requirements matrices.
- Multi-builder round file ownership checks (separate D-02 epic).
- Any AI model judgment or blocking model check.

## Open questions for Mia

- Should the frozen requirements register live inside `bouncer-judge` or in a protected path of `bouncer` checked by `bouncer-judge`?
- Should human-only requirements require a signed record file in git or a named check on GitHub?
