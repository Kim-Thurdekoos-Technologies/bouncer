# Build shared checking-module primitives in bouncer-core

## Outcome

`bouncer-core` provides hash-bound rule locks, tamper checks, versioned rule changes, human confirmations, non-bypassable human gates, repeat-failure stops, and reasoned hash-bound exceptions for any workflow.

## Decision

On 5 December 2026 Mia restored rule locks (B1–B3) and confirmations (B5) to the shared engine, closed W-09's optional-step bypass of human decisions, and hash-bound all locks, confirmations, and accepted findings (A16).

## Done when

- Rule locks bind to exact content hashes and block execution whenever a locked artifact changes out of band.
- Versioned rule changes record who and why, reopen confirmation, and mark prior check results stale.
- Human decisions cannot be switched off through optional-step toggles and accept only a distinct reasoned override.
- Repeatable checks auto-return on first failure, hold on repeated identical findings, and bind exceptions and confirmations to content hashes.

## Not in this epic

- Reading files from disk or hashing live filesystem paths (handled by callers and `bouncer-store`).
- Required measurement verdict logic (separate required-measurements epic).
- Proposal-specific writing rules, PDF checks, or submission statements.

## Open questions for Mia

- When a rule version increments for recheck, should accepted findings on unchanged rules expire too?
- Should overriding a human decision require the assigned person only, or also allow the item owner?
