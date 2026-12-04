# 0001 The foundation

**Status:** Proposed. Written by Claude on 2026-12-04. Mia has not reviewed it.

## Context

Mia asked for the groundwork for Bouncer on 2026-12-04: a Rust workspace, instructions for
agents, a code review procedure built on the question "would you merge this into your
codebase?", and a way to keep tests running while work goes on. An autonomous program is to
build the engine later. Nothing of the engine was built for this record.

## Decision

1. **A Cargo workspace on edition 2024, with the toolchain pinned** in `rust-toolchain.toml`
   (1.100.1). Every machine and GitHub build with the same compiler.
2. **Two crates to start.** `bouncer-core` is pure: no files, no network, no clock.
   `bouncer-cli` is the command. Further crates are added when a part needs the outside
   world, and not before.
3. **Strict lints for the whole workspace.** No `unsafe`, and no `unwrap`, `expect` or
   `panic!` outside tests.
4. **One script lists the checks** (`scripts/ci.sh`), and everything runs that script.
5. **A check result is filed under the git tree hash** of the files it judged. A pass is
   used again for the same tree. A run during which the files changed is void.
6. **A watcher runs the checks in the background** in build directories of its own.
7. **Merge review is a skill** with five verdicts. A finding blocks only when it is shown.
8. **No policy engine, attestation library or agent framework is adopted.** Rego, Cedar,
   sigstore, the in-toto crates, spec-kit, OpenSpec and BMAD were looked at on 2026-12-04
   and left out. The rules of this engine are rows of data handed to checkers, which is not
   the shape those policy languages are for, and an empty repository does not need a spec
   framework. Two ideas are worth borrowing when the verdict file is designed: the in-toto
   statement (a subject named by its hash, with a typed result), and the DSSE rule of
   hashing the exact stored bytes and never a re-serialized copy.

## What follows

- A pass means the same thing on every machine and on GitHub.
- The tree hash does not cover the versions of the installed tools. After a tool upgrade the
  checks are rerun with `--force`.
- The watcher compiles the code a second time. That is the price of never waiting on a lock.
- The engine's own design is open. This record decides nothing about it.
