# Review AI-proposed requirements keeping model-opinion labels

## Outcome

AI-suggested rows stay outside the matrix until reviewed, display solicitation-versus-opinion counts, and let Mia promote a model opinion into a graded row with its label intact.

## Done when

- Unreviewed model suggestions never appear as active rows in the locked requirements matrix.
  `bouncer_proposal::keeps_unreviewed_suggestions_out_of_matrix`
- Review output counts solicitation-backed rows separately from model-opinion rows.
  `bouncer_proposal::counts_solicitation_vs_opinion_rows`
- Explicitly keeping a model-opinion row adds it as a graded requirement while preserving its model-opinion source label.
  `bouncer_proposal::keeps_promoted_opinion_label_visible`

## Not in this slice

- Running live AI providers or privacy masking.
- Extracting solicitation quotes automatically.

## Read first

- issues/proposal-rules-and-draft/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/feature-catalog.md
- docs/description/crosswalk-keep-fix-drop-to-feature-catalog.md
- AGENTS.md
