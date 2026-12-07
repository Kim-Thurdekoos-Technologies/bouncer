# Decision records

One short file for each decision that would be hard to undo: a file format, a hash, the order
of who beats whom in a verdict. Not for anything the code already shows.

Name a record `NNNN-short-title.md`, with the next free number.

Each record has four parts: the status, the context, the decision, and what follows from it.
The status is one of:

- **Proposed**: written down, and not yet accepted. Every record an agent writes starts here.
- **Accepted**: Mia said yes. The record names the date.
- **Replaced by NNNN**: a later record took its place. The old record stays.

| Record | Status |
|---|---|
| [0001 The foundation](0001-foundation.md) | Proposed |
| [0002 The judge repository](0002-judge-repository.md) | Accepted on 2026-12-03. Record 0003, accepted on 2026-12-04, adds to its point 4; record 0005, accepted on 2026-12-06 (Pacific time), supersedes the shared-account sandbox token in point 4 |
| [0003 The sandbox token reads runs and issues](0003-token-reads-runs.md) | Accepted on 2026-12-04. Point 1 of record 0005, accepted on 2026-12-06 (Pacific time), supersedes the shared-account sandbox token |
| [0004 Module boundaries, unified storage, and MVP 1 runtime](0004-module-boundaries-and-storage.md) | Proposed |
| [0005 Builder identity, sandbox isolation, and judge enforcement](0005-builder-identity-and-judge-enforcement.md) | Accepted on 2026-12-06 (Pacific time) |
