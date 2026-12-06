# Stage Manager Behavior Handoff (White-Room Clean)

Prepared on 5 December 2026 from the post-pause Stage Manager behavior audit, reconciled against `docs/description/keep-fix-drop.md`, and updated with Mia's 5 December architectural and scope decisions.

## What is in this folder

- `feature-catalog.md` — 106 observable behaviors (`P-01`–`F-13`), evidence statuses, acceptance examples, suggested shared-engine vs. proposal splits, and open policy questions. Four minor implementation wording slips from the original export were scrubbed (`O-04`, `D-02`, `D-05`, and the container mention in the coverage table) so this copy stays strictly white-room clean.
- `crosswalk-keep-fix-drop-to-feature-catalog.md` — Bidirectional crosswalk mapping all 62 rows (`A1`–`H8`), all 6 upfront questions (`Q1`–`Q6`), and all 12 omitted wishes from the earlier Round 2 inventory to all 106 entries in `feature-catalog.md`, plus Mia's 11 architectural and scope decisions from 5 December 2026.
- `glossary.md` — One-page Stage 4 glossary giving each shared Bouncer term (`workflow`, `stage`, `step`, `item`, `part`, `rule`, `lock`, `check`, `finding`, `verdict`, `wait`, `exception`, `override`, `artifact`) one exact meaning.
- `keep-fix-drop.md` — Earlier Round 2 baseline sheet (62 rows and 6 upfront questions), superseded as the active feature list by `feature-catalog.md` and `crosswalk-keep-fix-drop-to-feature-catalog.md`.
- `workshop/decision-trail.md` — Chronological record of Mia's workshop decisions (2–4 December 2026).
- `workshop/mias-workflow-2026-12-03.md` — Copy of Mia's 3 December workflow dictation (ten spellings normalized for the repository `typos` check; phrasing unchanged).
- `workshop/accepted-outline-2026-12-03.md` — Verbatim copy of the 3 December proposal workflow outline Mia approved.
- `workshop/built-screen/` — Round 3 frame and component-specimen contact sheets (`frame-sheet.png`, `specimen-sheet.png`) that Mia approved on 4 December.

## What stays elsewhere

- **Accepted UI sketches (24 files):** Already tracked in Bouncer at `docs/stage-manager-sketches/`. They were not duplicated here.
- **Stage Manager-only audit files:** `reader-evidence.md`, the three Python check scripts (`checks/`), the ~60 rejected exploration sketches, and the Python/Playwright PDF pinning prototype (`workshop/pin-trial/`) were moved back to the Stage Manager folder to keep Bouncer's white-room boundary intact.
- **Codex session transcript:** `codex-session-01a24455-1b3b-7cb0-946b-17d3f46870f5.md` is kept gitignored in `.bouncer-dev/handoffs/` in the main checkout on Mia's Mac.
