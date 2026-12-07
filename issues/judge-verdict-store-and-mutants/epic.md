# Persist judge verdicts and harden Rust mutation checks

## Outcome

`bouncer-judge` records verified merged-slice verdicts, reports unviable enum mutants cleanly without leaking patches, pins Bouncer's workflow, and passes live Rust trials.

## Decision

After the 6 December 2026 `#115` pilot (`PR #205`), Mia filed this follow-up on 7 December 2026. She chose an automated post-merge `verdicts.json` workflow for slice 01 and fail-closed custom-enum checks for slice 02.

## Done when

- Slice 01 runs an automated post-merge judge workflow that records verified merged-slice verdicts in `actions/slice-gate/policy/verdicts.json` and blocks pre-merge replays from that store.
- Slice 02 reports zero viable custom-enum mutants fail-closed with per-selector counts and no patch leaks.
- Slice 03 pins `.github/workflows/ci.yml` to the tested slice 02 `bouncer-judge` SHA.
- Slice 04 records live Bouncer trials for weak Rust tests, store replay, and passing Rust code.

## Not in this epic

- Calling AI models in `judge / verdict`.
- Replacing `bouncer-judge` diagnostic summaries, pipeline layering, or merge-queue epics.
- Implementing Stage 5 Rust product crates.

## Open questions for Mia

- How should the automated post-merge workflow authenticate to `bouncer-judge`: a scoped GitHub App or a dedicated fine-grained PAT?
- How should `verdicts.json` updates land under `bouncer-judge` branch protection: an auto-opened PR or a dedicated verdicts branch/storage?
