# The proposal workshop

Read this alongside the behavior catalog when the shape of a screen or the meaning of a decision matters. Three kinds of evidence came out of the workshop: the accepted sketches in `docs/stage-manager-sketches/`, the two built-screen contact sheets in `built-screen/`, and the separate pin-trial prototype kept outside this repository under the white-room split.

## What Mia chose

| Date | Decision and why it matters |
|---|---|
| 2 December 2026 | Of six early sketches, Mia picked the pipeline as the starting view and the inbox for decisions. These showed the appeal of a status overview and a visible explanation of who needs to act. The working arrangements below superseded the original page list. |
| 3 December, scope | “This will be running on my machine first.” Mia wanted her real local tools connected, with stand-ins allowed in tests. Only Mia uses the MVP and receives its reminders. Google sign-in and Google document editing are separate choices. She wanted sign-in restricted to her address and local files for the work. |
| 3 December, tiles | “I don't love the four-box view.” The earlier four milestones and 14 stages, or Pink, Red and Gold review tiles, did not express her simpler proposal flow. Work starts with a go decision made outside the tool and ends when the human has submitted the bid in the portal. |
| 3 December, workflow | Mia described assembling solicitation material, attaching deterministic rules that the writer can only read, consulting facts, writing in her voice, checking the draft, showing the grader’s results, and having the human comment until satisfied. She dropped the proposed exercise of organizing cards and asked for visual alternatives. |
| 3 December, front page | The accepted row has Rules, Draft, Writing check, Grader, Read and comment, and Submit above one table. The large number counts bids. The bid line carries the days to close, the holder and a plain status. “Yeah add a blocked.” Its cause remains visible. Returned bids show at the earlier stage with the reason. One real kind at a time. Finished bids leave the tiles. There is no percentage, extra progress bar or post-submission tile. |
| 3 December, one bid | “Okay I like the last one.” The chosen detail layout has stages down the left, required documents below and the selected stage beside them. Looking back at an earlier stage leaves the bid in place. A named action moves it. Mia can return it or accept a failed check with a recorded reason. The selected bid layout and the selected front page come from different sketches. |
| 3 December, protected rules | “Yes and allow a mechanism to change the rules.” Mia explicitly confirms the rules before drafting and can later state what changed, why and whether to recheck or rewrite. A change returns to Rules and renders old results out of date. The step switches belong on the Rules page. The label “Requirements matrix” is provisional. |
| 3 December, proofing | “Lets proof a pdf.” This replaced reviewing a Word file. Mia pins comments, sends a batch for a single document, or says she is satisfied with that document. On the next draft she sees fresh pages and the prior comments with old and new passages. “Not yet” sends a comment again. When every required document has approval, the bid moves to Submit automatically. |
| 3 December, checks | The first required writing or measurement failure returns the document for revision. A repeat of the same problem waits on Mia. A score or a decision-model answer is advisory. The model’s participation, destination and findings are visible. Only the document sent back is rewritten. |
| 3 December, submission | The screen lists the required upload files and a “You confirm” card. The tool records the human’s word and time. It cannot verify what the operator saw in an external portal. Institutional facts, other people’s answers, portal record tracking and outside reviews have different owners and a later scope. |
| 3 December, privacy | Mia wanted a privacy layer before bid text reaches a model, with an explicit switch for a model she knows is secure. Unmarked destinations require an approved mask. Only Mia grants trust. The architecture evolved toward checks that a worker cannot forge by setting a flag or editing a file. |
| 4 December, updated rules | A decision owed by a person stays on unless that person overrides it. The recommendation to require a recorded reason for this particular override is the author’s interpretation. Proposed rows should feed the requirements matrix under human review. Each row should distinguish solicitation evidence from AI opinion and a summary should give counts. Whether an opinion she keeps also gets graded remained unanswered at the last pause. |
| 4 December, models, appearance and tools | Mia allowed real model calls via locally signed-in Claude or Codex command-line tools for now, and decision models under the privacy rule. This records permission on that date, not an observed send. “Letterhead looks good.” “Screen looks good.” She saw the frame and specimen sheets. She wanted the project to run from a folder containing its tools, replacing the earlier separate-repository idea. |
| 4 December, last state | Round 4 was being prepared. Mia asked for the outline’s missing steps to be added. The final log records her “pause” at about 22:28 UTC, before implementation or a frozen plan for that round. |

Mia’s dictation and follow-up are preserved in full. The original accepted outline also travels with this packet. Its opening “Nothing here is built” describes its date of writing. [Mia’s own words](mias-workflow-2026-12-03.md) · [Accepted outline from 3 December](accepted-outline-2026-12-03.md)

## The accepted design in execution order

The outline received “all look good” on 3 December. This table preserves its intended order. The behavior catalog distinguishes the implemented calls and their evidence.

| Stage | Inputs, activities and human boundary |
|---|---|
| Before Rules | Make the go decision, give a name, local folder and closing date. Mia saves the solicitation files locally. Setup also includes the document list, per-bid settings, fact-library entry, topic limits and an approved mask when an unmarked model will receive text. An item may start early and wait at the first stage needing something missing. |
| Rules | Propose rows from the solicitation. Make the matrix, verify it belongs to the bid and check each row's source. Attach shared and bid-specific writing rules. Optionally check facts still missing. Mia reviews and confirms. The later source/opinion review is an addition to this outline. |
| Draft | For each AI-written document, use the confirmed rules, facts, writing voice, previous draft, comments and findings. Leave an explicit note where a fact is absent. A supplied document skips Draft only in the agreed design. |
| Writing check | Find draft words, leftover tags and banned symbols. Pass moves on. First failure sends findings to the writer. The same problem on consecutive runs waits for a human. |
| Grader | Assemble sections. Optionally draw a schedule. Build Word and PDF, apply letterhead, check text fidelity and remove internal notes. Optionally check the contents page. Measure page count, font, margins and header. Answer each matrix row. Optionally ask a decision model. A failed required measurement follows the writing-check failure rule. The score and decision answers are findings. |
| Read and comment | Map sections to pages, compare versions, read the PDF, pin comments or write a general note. Send that document back or approve it. A reminder to Mia can run if enabled and allowed. The bid’s displayed stage is the earliest stage of its required documents. |
| Submit | Check that every matrix row has an answer, then build and verify the accepted files. Mia checks the files and portal facts, uploads them herself and records submission. Optional history generation follows. |

## Accepted pictures

Each link opens a local file delivered with this record. An HTML page with the same base name accompanies every stage image. The original files are unmodified.

| Picture | What to take from it |
|---|---|
| [Six tiles and the open table](../../stage-manager-sketches/tiles/G2-six-stages-blocked.png) | Approved front page, including an empty stage, a block, a return and a person wait. The earliest-required-document rule takes precedence over the inconsistent fictional Grader example. |
| [Navigable option 3](../../stage-manager-sketches/tool/tool-3-side.html) | Approved **detail** structure. Select a bid or a stage to see the side list. Its board-style front screen, conference examples and older navigation labels belong to the exploration. |
| [Confirm Rules](../../stage-manager-sketches/tool/tool-3-side-rules-confirm.png) · [Change Rules](../../stage-manager-sketches/tool/tool-3-side-rules-change.png) | Six cards, confirmation, versioning and a change with a reason. “Pull” means read locally saved files. The decision-model step was later settled as optional. |
| [Draft](../../stage-manager-sketches/tool/tool-3-side-draft.png) | Which comments this document answers, which documents are untouched and what text the writer received. |
| [Writing check](../../stage-manager-sketches/tool/tool-3-side-wcheck.png) | Fixed versus repeated findings, the document affected and the two ways to resolve a repeat failure. |
| [Grader](../../stage-manager-sketches/tool/tool-3-side-grader.png) | Measurements, accepted failure with its reason, unmet requirements, confidence and the disclosure record. |
| [Read and comment](../../stage-manager-sketches/tool/tool-3-side-pdf.png) | PDF, document tabs, pin, page-specific findings and comparison with the prior draft. Approving applies to the open document. |
| [Submit](../../stage-manager-sketches/tool/tool-3-side-submit.png) | File list, final measurements, portal attestation and “I have submitted it”. The accepted outline adds matrix completeness as the first check here. |

Use Pipeline, Waiting and Finished in the outer navigation even where a stage sketch shows “Open items”. The design rules define the final font, contrast, controls and colors. A red blocked label in a sketch is a structural indication. In the built specimen the issue has a warning treatment and a text label. The approved structure does not make the sample counts, confidence thresholds, placeholder names or rendered PDF text policy.

## How the alternatives developed

- The first six options were Board, Inbox, Pipeline, Call board, Terminal and Run view. The two options Mia chose (Inbox and Pipeline) are preserved in [first-round sketches](../../stage-manager-sketches/README.md); the four unchosen sketches stay outside this repository.
- One to four concurrent bids made percentages and a 14-stage strip less valuable. Four boxes, separate reviews and “what needs you” were compared, followed by a compact row or lanes of larger components. No named review tile or extra bar made the final row (rejected exploration sketches stay outside this repository).
- A separate retrospective favored showing decisions that had waited, unsent questions, missing setup, readiness of each volume, current copy and review dates. The reviewers favored the needs-first view. Those votes informed the demos. Mia chose a six-stage pipeline with a blocked mark. The private source history stays with its owner.
- Three ways to see a single flow explored lanes, a track and a board. Later clickable options compared lanes, tiles with tabs and the side-list detail. Earlier screens sometimes show conference approvals, a Word review, a “Learn” stage or other people’s obligations. Each is historical evidence of an option.
- The working app later had a placeholder within a usable desktop and phone frame. The specimen separately demonstrated buttons, dialogs, marks, tables, errors, empty and loading states. Mia approved the foundations on 4 December. [Built frame](built-screen/frame-sheet.png) · [Component specimen](built-screen/specimen-sheet.png)

## What was left to decide

Waiting as a person-specific table filter, the start and model dialogs, copying a path for a folder and the confidence band for “Unsure” were author proposals. Mia had not chosen between “Requirements matrix” and “checklist”. She accepted the per-row answer step without selecting a sole reader for content rows. Her later human review of proposed requirements further raises whether keeping an opinion should require a graded answer. Her wish for Google Docs, a facts and past-performance screen and in-app submission belonged to a later MVP. A lighter mask for public solicitation words remained a possible future exception.

## Try the separate pin prototype

The prototype uses a made-up two-page PDF. It keeps pins in the test server’s memory and starts a fresh server for each test. A reload exercises persistence within that server’s lifetime. It does not exercise the app database, authorization, restored backups, revised drafts or the integrated proofing page. The trial files are original copies. The Python file has a new name so that keeping this handoff inside a source tree does not add another test to normal discovery.

With Python, pytest, Python Playwright (the historical trial used 1.64.1), Playwright’s Chromium and a local copy of the JavaScript package pdfjs-dist 6.5.438 available, the reference command below ran from the external Stage Manager workshop folder (the `pin-trial/` files are not in this repository). Set `SM_PDFJS_DIST` to that installed package directory. The tests serve their own page on loopback. The references do not depend on the original source tree.

```sh
SM_TRIALS=1 python -m pytest -q -rs pin-trial/pin_behaviors.py
```

Four cases check that a mouse selection, a mouse pin on a diagram, a keyboard-selected phrase and a keyboard-chosen point can receive a comment and be found again after reload. A fifth control demonstrates what the underlying viewer’s own highlight editor retains. The prototype files (`pin-trial/pin_behaviors.py`, `pin-trial/notes.html`, `pin-trial/made-up.pdf`) stay outside this repository under the white-room split.
