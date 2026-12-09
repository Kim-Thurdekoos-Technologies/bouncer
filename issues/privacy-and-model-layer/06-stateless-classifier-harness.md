# Add stateless typed classifier harness

## Outcome

`bouncer-privacy` adds a stateless System-One classifier (backed by Fastino GLiDE) for `bouncer-proposal` with typed `noul`, `choice`, and `score` replies, pinned templates, and parallel fan-out.

## Done when

- Single-judgment calls carry zero conversation or retry history across rows, revisions, or commits.
  `bouncer_privacy::keeps_classifier_calls_stateless`
- Typed pure-data `noul` (0-1 binary), discrete `choice`, and `score` calls fail closed on unknown labels, out-of-range values, or malformed replies without recording a pass or advancing state.
  `bouncer_privacy::rejects_invalid_classifier_replies`
- Hash-pinned per-row-type template families match `I-02` allowlists and narrow legal choices by phase and row kind before sending, omitting illegal options.
  `bouncer_privacy::pins_and_narrows_row_templates`
- Orthogonal questions fan out in parallel over one shared masked packet in one round-trip, keeping scores and replies advisory and never averaged into blocking pass/fail.
  `bouncer_privacy::fans_out_advisory_questions`

## Not in this slice

- Proposal prompts or GitHub CI decision-model checks (owned standalone by `bouncer-judge`).
- Blocking AI checks or multi-turn loops.

## Read first

- issues/privacy-and-model-layer/epic.md
- issues/privacy-and-model-layer/04-question-allowlist-and-non-retention.md
- issues/privacy-and-model-layer/05-first-call-preview-and-advisory-routing.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
