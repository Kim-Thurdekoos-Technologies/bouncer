# 0004 Module boundaries, unified storage, and MVP 1 runtime

**Status:** Accepted on 2026-12-07 (Pacific time). Written by Antigravity on 2026-12-05 from
Mia's 5 December 2026 decisions and formally accepted by Mia on 7 December 2026 before Stage 5
build waves begin (see [docs/adr/README.md](README.md)).

## Context

On 5 December 2026 Mia settled the Stage 4 architecture questions before Bouncer is split into
product epics. Catalog IDs (`P-*`, `I-*`, `W-*`, `A-*`, `O-*`, `D-*`, `F-*`) refer to
[docs/description/feature-catalog.md](../description/feature-catalog.md). Baseline row and
question IDs (`A19`, `Q1`–`Q6`) refer to
[docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md](../description/crosswalk-keep-fix-drop-to-feature-catalog.md)
(which reconciles the historical Round 2 baseline [keep-fix-drop.md](../description/keep-fix-drop.md)).

- **Strict engine boundary (`A19`):** Keep AI, app/screen, external tools, and proposal words
  out of the central engine. Proposals live in their own module.
- **Core proposal tools (`Q1`):** Rewrite core proposal checks, matrices, writing rules,
  measurements, and privacy gating natively in Rust inside Bouncer. Do not rely on external
  Python or shell scripts.
- **Unified record (`Q4`, `Q5`):** Keep one append-only record of every state change, approval,
  and refusal. Keep finished items listed indefinitely until Mia removes or archives them.
- **AI never blocks (`Q2`, dropping `D-04`):** Model answers are advice only. A missing model
  answer routes to a person wait.
- **No fakes outside tests (`Q6`, dropping `O-05`):** Sample workflows stay inside automated
  tests only. No `seed` command ships in the binary.
- **Local Mac threat model (`Q3`):** Record who, when, why, and the exact file hash for human
  acts. Keep agent sandboxes off Mia's personal GitHub token. Document honestly that local
  single-user mode guards against mistakes and sandboxed agents, not hostile programs running
  as Mia's own macOS user.
- **Runtime and MVP 1 interface:** Ship a native Rust binary with embedded SQLite and the
  `bouncer` CLI first. Local HTTP API and web screen layers come in later milestones.

## Decision

1. **Five crate boundaries, added only when a slice needs them.**
   - `bouncer-core` (exists): Pure workflow definitions, version pinning, item and part state
     machines, named human waits, and deterministic refusal rules. Also holds the shared
     checking-module primitives: hash-bound rule locks, tamper detection, versioned rule
     changes, hash-bound confirmations, first-failure return / repeat-failure block, reasoned
     hash-bound exceptions and finding acceptances, and required-measurement or completeness
     verdicts. Zero files, zero sockets, zero clock, zero AI, zero UI, and zero proposal words.
   - `bouncer-store` (Stage 5): Embedded SQLite backing the single append-only event log,
     retry keys, refusal log, and query views. Keeps finished items indefinitely, checks file
     hashes on artifact reads (`A-11`), and supports single-file plus item-folder backup and
     restore (`O-10`). No second progress store exists.
   - `bouncer-privacy` (Stage 6): One native Rust fail-closed privacy and model-safety layer
     (`A-07`–`A-10`, `I-01`–`I-03`, `O-09`, `W-16`). Handles secure `(provider, model,
     endpoint)` trust marks, hash-bound item masks, exact fixed-question hash allowlists,
     non-retention checks with persistent workspace stop, first-real-call dry-run previews, and
     advisory-only model calls.
   - `bouncer-proposal` (Stage 6): Native Rust six-stage proposal workflow and native Rust
     proposal tools (`P-01`–`P-27`, excluding deferred `P-13` schedule figure and `P-26`
     history bundle). Covers matrix building and quote verification, AI-proposed row review
     keeping opinion labels (`P-03`), missing company facts gap report (`P-07`), writing lint,
     editable/proof assembly and letterhead, PDF table-of-contents check (`P-14`), PDF
     measurement (`P-16`), section-to-page mapping and comment batching, exact approved-PDF
     upload verification (`P-23`), three-tick submission confirmation (`P-24`), and read-only
     submitted-folder protection (`P-25`).
   - `bouncer-cli` (exists): Thin `bouncer` command over `bouncer-core` and `bouncer-store`.
     Uses four exit codes (`0` success, `1` domain refusal/failure, `2` usage error, `3`
     unavailable/I/O error), single-line errors with no stack traces, no auto-retry, and no
     `seed` command. Later HTTP API (`bouncer-api`) and web UI crates call the same core and
     store without duplicating workflow or access rules.
2. **State machines export deterministic transition tables.** Every workflow and item state
   machine exports a plain data table so Shape diff checks and tests inspect transitions
   without reading ad-hoc conditionals.
3. **Human decisions are never bypassed by optional-step switches.** Closing `W-09`, only a
   distinct, reasoned override by the waiting person can skip a required human decision. All
   rule locks, confirmations, masks, and accepted findings bind to exact content hashes so any
   change expires them.
4. **License check before adding Rust crates.** `deny.toml` allows only `MIT`, `Apache-2.0`,
   and `Unicode-3.0`, and `bouncer-judge` locks that file. Before a slice adds SQLite,
   PDF/DOCX, or TLS crates, the planner audits transitive licenses and proposes any needed
   permissive OSI license addition (such as `BSD-2-Clause`, `BSD-3-Clause`, `ISC`, or `Zlib`)
   through `bouncer-judge` first. Copyleft (`AGPL`, `GPL`, `LGPL`) stays banned.

## What follows

- Stage 5 builds `bouncer-core`, `bouncer-store`, and `bouncer-cli` alongside the deterministic
  developer checks (`D-01` whole-engine grading and `D-02` multi-builder round checks), with
  zero external services needed locally on macOS or in Linux sandboxes.
- Local backup and restore covers the SQLite database file plus the item workspace folders
  (`O-10`).
- Proposal vocabulary stays strictly outside `bouncer-core`, so a second workflow (`F-01`) and
  later hosted/UI tiers (`F-02`+) layer cleanly on top.
