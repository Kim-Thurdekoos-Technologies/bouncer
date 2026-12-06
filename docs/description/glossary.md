# Glossary: one word, one meaning

Written by Antigravity on 5 December 2026 for Stage 4 of [PLAN.md](../../PLAN.md). Stage
Manager used words like "check" in five different ways. Every crate, ADR, and issue file in
Bouncer uses each term below with one exact meaning.

| Term | Exact meaning in Bouncer |
|---|---|
| **Workflow** | A named, versioned definition of stages, steps, allowed transitions, actors, and step marks. An open item stays pinned to the version it started with. |
| **Stage** | One named phase in a workflow's order (for proposals: `Rules`, `Draft`, `Writing check`, `Grader`, `Read and comment`, `Submit`). |
| **Step** | One unit of work inside a stage, marked `setup`, `required`, or `optional`, executed by a deterministic check/tool, a person, or an advisory model. |
| **Item** | One tracked run of a workflow (for proposals: one bid), identified by a stable ID and stored in the unified append-only record. |
| **Part** | An independently tracked unit inside an item (for proposals: one document, required or optional, held at `Rules` until rules are confirmed). The item's displayed stage is the earliest stage of its unfinished required parts. |
| **Rule** | One locked requirement or constraint row with a stable ID, verbatim source quote/location, answerer kind, and weight (`must` or advisory). |
| **Lock** | A named person's hash-bound confirmation of a versioned rule set (or mask). Any change to a locked file invalidates the lock and marks prior results stale. |
| **Check** | A deterministic script or Rust evaluation that examines a part or item and returns a structured result (`pass`, `fail`, or `incomplete` / `did not finish`) with raw evidence. Never an AI model opinion. |
| **Finding** | One specific issue reported by a check or advisory model, carrying a lasting problem ID, target part/revision, and origin (`measurement`, `rule`, `model opinion`, or `person`). |
| **Verdict** | The combined gate outcome for a stage or check set (`clear`, `return`, `block`, or `incomplete`), produced deterministically from rules, measurements, confirmations, and valid exceptions. Missing required data never clears. |
| **Wait** | An open human decision assigned to one named person with a stable wait ID, allowed answers, and its own optional deadline distinct from the item's due date. |
| **Exception** | A named person's reasoned decision to go on past an eligible failed check or accept one specific finding, hash-bound to the exact revision/passage so changes expire it. |
| **Override** | A named person's distinct, reasoned act explicitly waiving a human decision they owe. An optional-step switch can never act as an override. |
| **Artifact** | A step-written or approved file registered by ID, path, and SHA-256 hash; served or accepted only while its bytes on disk match the recorded hash. |
