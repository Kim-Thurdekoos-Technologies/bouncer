# Record traceable matrix answers and advisory model findings

## Outcome

Matrix rows store versioned answers with human-over-measurement-over-model precedence, keep model not-applicable claims on mandatory rows open, and keep P-18 decision-model findings strictly advisory.

## Done when

- Human answers override measurements and model answers, measurements override model answers, and human answers stay authoritative after recalculation.
  `bouncer_proposal::enforces_human_measurement_model_precedence`
- A model answer claiming does-not-apply on a mandatory requirement leaves that row open.
  `bouncer_proposal::keeps_model_dna_on_mandatory_row_open`
- Negative or low-confidence P-18 decision-model findings appear for review without ever blocking stage advancement.
  `bouncer_proposal::keeps_decision_model_findings_advisory`

## Not in this slice

- Privacy masking and non-retention transport (separate privacy-and-model-layer epic).
- Pre-submission completeness check.

## Read first

- issues/proposal-grader-review-submit/epic.md
- docs/description/feature-catalog.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
