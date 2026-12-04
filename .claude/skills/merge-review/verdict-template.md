# Merge review

**Verdict: MERGE | MERGE AFTER FIXES | DO NOT MERGE | SPLIT | CANNOT ASSESS**

Would I merge this into my codebase? One paragraph. For MERGE, say why the codebase is better
with the change. For anything else, say the one thing that decides it.

| | |
|---|---|
| Tree judged | `<tree hash>` |
| Base | `<base>` |
| Evidence | `.bouncer-dev/review/<tree>/` |

## What the change does

Two or three sentences, from the diff and not from the author's description.

## Blocking

One entry for each. None: write "None."

### B1. <the problem in one line>

- **Where:** `path/to/file.rs:123`
- **Set off by:** the input or state
- **What happens:** quoted output where there is any
- **What should happen:**
- **Shown by:** the failing test, the command and its output, or the trace
- **Fix:** what would settle it

## Not blocking

At most five, the most useful first. Each with its file and line.

## There before this change

Problems the change did not cause. They do not count against it.

## What was run

| Check | Result | Raw output |
|---|---|---|
| `scripts/ci.sh` | | `.bouncer-dev/ci/<tree>/` |
| Advisories | | |
| Mutants | caught / missed, the exit code, or "not run" and why | |
| Anything else you ran | | |

## The author's claims

Each claim in the description or the commit messages: confirmed, not confirmed, or wrong.

## Not checked

What this review did not look at, and so says nothing about. Be exact: "performance",
"behavior on macOS", "the two files over 1,000 lines were read in part".

## Candidates that were dropped

How many findings that would have blocked did not survive, and in one line each, why. A
finding raised by two lenses counts once.
