# Bouncer feature catalog for Mia’s review

**106 catalog entries compared with 36 cards. No card covers a whole catalog entry.**
The board covers parts of three developer tools. A fourth tool already exists in part in this repository.
The list below removes those pieces from the proposed work and keeps the remaining decisions beside their IDs.

The comparison used the outcomes, acceptance checks and exclusions on all six epics and 30 slices visible on 5 December 2026 UTC. Every card concerned work on Bouncer itself. For example, a passing test on a software change cannot tell a proposal author whether a bid meets its page limit. [Bouncer board, project 11](https://github.com/orgs/Kim-Thurdekoos-Technologies/projects/11)

Use an ID to mark **keep**, **fix** with your change, or **drop**. An unanswered question stays open.
This is a Stage 4 review. The order below follows the build plan. Stages 5 and 6 and the order within them are proposals.
The six names from Rules to Submit describe the life of a bid *within* Stage 6. [Build plan](../../PLAN.md#the-stages)

## Developer tools · review alongside Stages 2 and 3

These four entries belong together for review alongside the foundation and agent kit. The plan leaves the GitHub grading matrix unassigned to a build stage. Mia chose “Both the whole-engine grade and the multi-builder round review.” The local red/green commands are already in the checkout.

| ID | Removed from the request | Mia’s decision or open question |
|---|---|---|
| D-01 | The slice judge already has cards to freeze named tests and require every one to run and pass. [#61](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/61), [#64](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/64) | **Keep the whole-engine grade.** The catalog proposes tracking which tests claim each frozen product requirement, which requirements are deferred and which need human sign-off. In its example a skipped claiming test leaves its requirement open. [Earlier slice-gate decision](../../PLAN.md#a-grading-matrix-that-github-runs-as-a-check) |
| D-02 | The board already covers protecting judge files, binding changes to approved slices and enforcing worktree guards. [#35](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/35), [#62](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/62), [#90](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/90) | **Keep a review across several builders in one round.** The old tool checked file ownership, ran limited checks during the round and reviewed the full round when all builders finished. Which of those checks should the round reviewer require? |
| D-03 | Bouncer already records a named test failing and then passing on a changed tree. The board’s test-strength check asks a different question about whether a test catches a broken change. [Local red/green command](../../scripts/redgreen.sh), [#65](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/65) | Does a reviewer need one report combining the existing records across slices and identifying missing cycles? |
| D-04 | Remove judging frozen completion lines for one software slice. The board covers the original sentence, named evidence, an answer for each line, changed evidence on retry and the all-yes merge rule. [#60](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/60), [#63](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/63), [#66](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/66), [#67](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/67), [#68](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/68) | Would you use a separate review of a **whole plan**? The epic excludes grading epic prose. If you want this wider review, does its reader need confidence for each line beyond yes, no or unsure? |

Three other board comparisons matter when reading the product list.

- Shape compares changes to workflow tables on a PR. W-01 loads a workflow and O-06 shows an operator the full current workflow. [#54](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/54)
- The private tracker reports where a model changed a **merge** verdict and what judgments cost. P-18 and S-12 let Mia see an advisory finding about a **bid** and where its text went. [#83](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/83)
- The planner’s grading matrix asks how to prove a software slice. P-03, P-04, P-17 and P-22 follow a solicitation requirement from its source to its answer. [#92](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/92), [#95](https://github.com/Kim-Thurdekoos-Technologies/bouncer/issues/95)

## Stage 4 · Decisions to review first

| When it matters | Open questions for Mia | Decisions and suggested starting points |
|---|---|---|
| First usable Bouncer | Which actions must work from the terminal on day one? Does the first local bid also need the screen or API? Which existing tools and runner should it use? (W-01, W-03, O-04, O-08, S-01) | Choose a real bid action to try first. Use the existing command name, `bouncer`. Mia chose her own machine and local tools in the earlier workshop. The rewrite’s runner and first interface are open. |
| Before a person’s decision can be skipped | Which checks can a person waive, what expires when the file or rules change, and what must the person record to override their own required decision? (W-09, W-12, W-13, P-08, P-11) | Preserve the workshop choice that only the person who owes a decision can override it. Record the scope and reason. A reason for this particular override is a recommendation. |
| Before bid text leaves the machine | What masking strength is enough, which fixed questions qualify for a narrow exception, and who can inspect or retain the actual text sent? What may an outside reviewer see? (A-07–A-10, I-01–I-04, S-12) | Show destination, time, affected documents and mask status. Leave retention of the text itself for an explicit choice. The earlier workshop put trust decisions with Mia. |
| Rules | Where should a bid appear before its rules are confirmed? Does a fact gap block drafting? (P-02, P-03, P-07, S-04, S-09) | Mia decided that an AI opinion she explicitly keeps becomes a graded requirement. Keep its origin visible. We suggest showing the bid in Rules while it awaits confirmation. |
| Grader | What happens if an enabled contents check finds the wrong page? Who resolves conflicting answers from two volumes? May a person ever waive a missing measurement? (P-14, P-16, P-17) | Mia decided a bid cannot advance on a missing required measurement. The reviewer score stays advisory. We suggest showing both volumes’ evidence to the person resolving a row. |
| Read and comment | If a passage disappears, how should a reviewer carry its comment forward? Does a reminder run from the start of the wait or the bid’s closing date? (P-20, P-27, W-07, S-14) | Keep the old comment on its original draft and let Mia choose its new location. Use a reading deadline distinct from the bid close. |
| Submit | Can a mandatory row answered “not met” go through? (P-21–P-24, S-15) | We read Mia’s “sure” as accepting both recommendations. The upload must match the exact PDF she approved, and all three personal confirmations are required before recording submission. We suggest showing unanswered and unmet rows separately. |
| After submission or machine loss | When should a submitted bid leave the open list if its history bundle still runs? Who can rebuild it, how long should it remain findable, and which files must restore with its decisions? (P-25, P-26, O-10, S-06) | Record submission immediately. Try a scratch restore with the exact proof, rules, approvals and comments. Decide retention and rebuild authority separately. |

## Stage 5 · Proposed checking module

Each row from here on has an acceptance case outside the board. These are candidates to keep, fix or drop. A proposal can exercise a shared check without making the six bid stages part of every workflow.

| ID | Remaining behavior to review |
|---|---|
| W-09 | Show prerequisites, required steps and optional switches for an item. Changing a human decision to “optional” and then switching it off must still leave it due unless its assignee explicitly overrides it. |
| W-10 | Let the workflow identify the same problem on consecutive checks. A first writing failure returns the volume for revision. A repeated one waits for Mia. Final completeness can hold on its first failure. |
| W-11 | Send one part or an item back to an allowed stage with a reason. Keep the earlier move in history. |
| W-12 | Let an authorized person go on past an eligible failed check with a reason. Decide which failures permit that exception. |
| W-13 | Accept one identified finding. Other open findings on that volume and on other volumes retain their force. Decide when the acceptance expires. |
| W-14 | After repair, retry the blocked step at its current stage. Preserve the failed attempt and refuse a retry of an active step or a pending human decision. |
| A-06 | Record successful changes and refusals with their actor and target. A refused decision leaves the item where it was. Decide who may read the record and for how long. |
| A-11 | Open a recorded artifact by ID only for an authorized reader. Withhold a replacement file if its path or contents no longer match the recorded artifact. |

## Stage 6 · Proposed first local workflow

### Shared workflow, access and operations

| ID | Remaining behavior to review |
|---|---|
| W-01 | Load named, versioned workflows with ordered stages, permitted moves, actors and a purpose for each step. A bad definition identifies the offending stage or step. |
| W-02 | Start an item of a visible kind, name its owner and return an ID that leads to its current state, even if automatic work is still running. |
| W-03 | Run a configured tool, carry its outputs to the next step and report what stopped it. The workflow must distinguish a useful report of missing facts from a tool that could not run. |
| W-04 | Hold work for a named person and an allowed answer. A stale answer or an answer from someone else leaves the decision open. |
| W-06 | Preserve the same open decision through a long wait and a worker restart. |
| W-07 | For each overdue item, send one optional reminder per waiting person per due date, including across restarts. A handover lets the new assignee receive a reminder. Record a failed attempt without sending again automatically. A queued notice establishes no delivery. |
| W-08 | Move required parts independently. The proposal reports the earliest unfinished required volume. Other kinds may need a different rule. |
| W-15 | Repeat a keyed change after a lost reply or an audit write failure and get one move and one audit event. Refuse a different request using the same key. |
| W-16 | Run a bounded model step. Record its result for the next step and give the owner the allowed choices after a refusal or failure. |
| W-17 | Keep open items on the definition they started with, including across restarts. New items use the newer stages. Decide whether anyone can explicitly migrate a live item. |
| A-01 | Identify the local operator and renew local credentials on restart. The earlier workshop’s first proposal user was Mia. |
| A-02 | If the browser ships, restrict sign-in to the permitted identity and verify its session before a change. Decide what signing out revokes. Live Google sign-in was unverified. |
| A-03 | Apply item visibility and action permissions across every client. A hidden item looks absent. A role alone cannot answer someone else’s wait. Define within-kind privacy before admitting others. |
| A-07 | Only Mia can mark an exact provider, model and destination trusted for original proposal text. Changing the destination invalidates the mark. |
| A-08 | Approve a previewed mask for one bid. A different bid or changed mask needs its own approval. |
| A-09 | Before sending masked input to an untrusted destination, check the mask and approval and require the provider to accept a separate test sentence. Refuse a bid passage used as that test. Restore reply labels locally. An exposed term or unknown label stops the operation. The handoff used a test model. |
| A-10 | Let the model worker obtain the needed credential. A missing key identifies the missing setting. Its value stays out of normal results and logs. |
| O-01 | Count open, blocked, waiting and finished items. Show empty stages and older stages with live items. Decide when a blocked bid also counts as late. |
| O-02 | Filter visible items and list a person’s open waits oldest first, including across pages. The proposal front page shows one real workflow kind at a time. |
| O-03 | Read an item’s moves, reasons, timings and reports. Findings identify the relevant part and draft. Decide what the reader can learn about a model send. |
| O-04 | Give each chosen client the same authorized actions and refusals. At the terminal, use `bouncer`, allow an exact wait to be selected, and report the result to scripts. |
| O-05 | Keep a repeatable fictional sample isolated from real bids. Does Mia want a separate demo installation, or should the sample live only in tests? The earlier Bouncer sheet proposed tests only. |
| O-06 | Render the whole workflow or one stage in execution order, with its actors, choices and outcomes. Detect when a saved copy is out of date. |
| O-07 | Show whether the application and its runner are reachable. If a request fails, give the caller its reason, a request reference and any retry delay. |
| O-08 | Run on Mia’s machine with access to her local tools and files. After a restart there is one authoritative state for the item. The choice of runner and stores is open. |
| O-09 | Preview the synthetic prompt and destination for the first trial. Require a model profile Mia has marked secure and her confirmation. If the isolated installation already holds an item, refuse to start the workers. Otherwise run one step and stop. The handoff used a test provider. |
| O-10 | Before the first real bid, restore a waiting item and its associated records onto an empty installation. Decide which local files must be in the backup. The handoff describes a design. |
| O-11 | Keep telemetry off and use explicit destinations. The app setting was tested in isolation. Each outside tool and provider needs its own evidence. |
| D-05 | For the clients Mia chooses, detect drift between the public contract and its implementation. Keep ordinary tests offline and exercise real proposal tools separately on synthetic bids. |
| D-06 | Qualify and pin runtime dependencies. Try the chosen runner with a decision from the wrong person. Existing license checks are in place. Review cluster packaging with F-03. |
| D-07 | Add a step or action without editing the shared runner. Replay a saved history after an upgrade. Decide which older versions an extension must support. |

### The proposal, from the go decision to filing

| Bid stage | ID | Remaining behavior to review |
|---|---|---|
| Setup | P-01 | After an external go decision, register the bid and its local folder. Name a missing prerequisite at the stage that needs it and let the same bid resume. |
| Setup | P-02 | Give each volume its own draft, stage and wait. In the accepted workshop design, a supplied volume skips only drafting. The initial bid display could say Draft while confirmation still waited in Rules. |
| Before a model send | I-01 | Prepare and preview a bid’s mask locally, show ambiguous aliases and preserve Mia’s edits when proposing it again. |
| Rules | P-03 | Review suggested rows before adding them to the matrix. An AI opinion Mia explicitly keeps becomes a graded requirement and retains its opinion label. Show counts for cited rows and opinions. |
| Rules | P-04 | Combine family, release and bid requirements. Merge overlaps with both sources and keep exclusions traceable. |
| Rules | P-05 | Independently verify that the matrix belongs to the bid’s current files and that each row quotes its source in context. A changed quotation fails. |
| Rules | P-06 | Give the writer the house voice and guidance. Apply shared writing checks plus the bid’s additions and overrides. |
| Rules | P-07 | Optionally report missing company facts. Distinguish finding a gap from failing to run the fact tool. |
| Rules | P-08 | Confirm a protected rule version before drafting. Record a reasoned change, mark older results stale and let Mia choose rechecking or rewriting. Decide when unexpected changes must be detected. |
| Draft | P-09 | Save each revision with its volume and selected feedback. Use the confirmed matrix, writing brief and available facts. Full factual grounding and notes for missing facts were design goals. |
| Writing check | P-10 | Run the same writing checks on each draft. Return the first actionable failure to the writer and wait for Mia on the same consecutive finding. |
| Writing check and Grader | P-11 | Rerun after a correction, return a volume, go on with a reason or accept one eligible finding. Accepting one of two findings leaves the other open. |
| Grader | P-12 | Build an editable Word file and a proof PDF. The workshop called for an explicit check that the text matches and that drafting notes stay out of the PDF. |
| Grader | P-13 | Offer schedule generation as an optional switch for bids that need a schedule. |
| Grader | P-14 | Offer an optional check that contents entries match the rendered pages. Decide where an unresolved mismatch should hold the volume. |
| Grader | P-15 | Apply the bid’s letterhead before measuring and reviewing the upload copy. Missing branding settings stop the build before replacement. |
| Grader | P-16 | Measure required page, type, margin and header limits locally. Identify a missing required measurement and withhold clearance for the affected volume. Report a measured failure separately. The reviewer score stays advisory. |
| Grader | P-17 | Attribute each row answer to the person, measurement or model and its matrix version. Preserve human precedence. Decide how to resolve answers drawn from different volumes. |
| Grader | P-18 | Optionally ask the decision model about a volume and show confidence. Its negative answer is advisory. Failing to complete an enabled step can still hold work. Decide what counts as “unsure.” |
| Grader | I-02 | Exempt only the reviewed, fingerprinted text of an eligible fixed question from its secondary text check. Edited wording gets checked again. Bid-specific input still passes through masking. |
| Grader | I-03 | Withhold an answer if the reply lacks the required non-retention confirmation. Stop further requests and identify any already in flight. The original request has already reached the service. |
| Grader | I-04 | Prepare a separate anonymized packet for a reviewer. Keep its alias map private. Decide whether amounts and other identifying details may remain. |
| Read and comment | P-19 | Map sections to proof pages and compare paragraphs with the previous revision. A first draft shows that there is no earlier version to compare. |
| Read and comment | P-20 | Attach pins and general notes to a particular draft. Batch the selected volume’s feedback and earlier notes marked “Not yet.” Decide what happens to older unsent notes. |
| Read and comment | P-21 | Record who accepted each required volume, its draft and the exact PDF Mia reviewed. The last required approval opens Submit automatically. |
| Read and comment | P-27 | Let Mia opt into one reminder for an overdue decision. Distinguish queuing from actual delivery. Decide when the reading wait becomes overdue. |
| Submit | P-22 | Before checking upload files, check each current matrix row for usable evidence. Show unanswered, unmet and overruled rows separately. |
| Submit | P-23 | Verify the expected upload set, text, branding, notes and format. An upload PDF passes this check only when its bytes match the PDF Mia approved for that volume. |
| Submit | P-24 | Mia confirms she opened every file, the portal figures match the cost volume and every upload appears in the portal. Record her submission declaration only when all three are confirmed. |
| After filing | P-25 | Refuse an ordinary rebuild of a submitted folder and permit read-only checks. Decide who, if anyone, can authorize a rebuild. |
| After filing | P-26 | Optionally build a chronological history bundle and coverage manifest from permitted local sources. Ordinary item history is available independently. |

### Screen, if chosen for the first Bouncer workflow

The earlier workshop approved the frame and selected sketches. Its Pipeline, Waiting and Finished pages showed placeholders. The pin prototype ran separately. These rows describe what a person would be able to do in a working Bouncer screen.

| ID | Remaining behavior to review |
|---|---|
| S-01 | Find Pipeline, Waiting and Finished by name through navigation or keyboard search. |
| S-02 | Navigate by keyboard or phone, restore focus after closing controls, honor reduced motion and remember the selected theme. |
| S-03 | Distinguish loading, empty, failed and loaded pages. Offer retry after an error and explain a block next to the affected work. |
| S-04 | Show six tiles counting bids, with holder, time to close and reason for a block or return. Show document readiness in the table. |
| S-05 | Open the exact decision waiting on Mia. Should Waiting be a filtered table or a separate inbox? |
| S-06 | Find submitted bids by name under Finished. Decide how to show a bid whose optional history bundle is still running or has failed. |
| S-07 | Start a bid from its real folder and settings and surface missing setup when needed. The start dialog and pasted-path interaction were proposals. |
| S-08 | Inspect a past stage as it stood. Browsing leaves the bid where it is. A named action on the selected document moves it. |
| S-09 | Inspect the six Rules cards and review proposed rows. Show which AI opinions Mia kept for grading. Confirm or amend the rules and identify results from the older version. |
| S-16 | Before sending original text, show the actual destination and Mia’s trust mark, including when it became stale. Decide where these controls open. |
| S-10 | See the active draft’s feedback, findings, read-only inputs, missing facts, writing destination and masking status. |
| S-11 | Show fixed, outstanding and accepted findings on a volume. On a repeated failure, show Mia’s choices and retain her reason for going on. |
| S-12 | Read the measurements, row answers and advisory model findings. Show which missing required measurement holds the affected volume. Show the documents sent or omitted, destination, time and masking. |
| S-13 | Pin comments by mouse or keyboard on text or a figure and recover them on that PDF revision. Support general notes and page-specific findings. |
| S-14 | Compare old and revised passages, mark comments “Dealt with” or “Not yet,” then return or approve the selected volume. |
| S-15 | Inspect each upload PDF and its match to the approved proof. Record Mia’s submission only after all three personal confirmations. A folder button that copies a path remains a proposed interaction. |

## Later or conditional work

Placement here is a suggestion for review. Another user, a hosted installation and a second business workflow each introduce a different decision. Mia’s earlier workshop explicitly placed the facts screen and in-app submission in its second MVP. The Bouncer plan has yet to assign releases to these ideas.

| Condition | ID | Remaining behavior or decision |
|---|---|---|
| Second workflow | F-01 | Choose a second real workflow to exercise the same engine. Conference approval is a candidate. Which workflow would prove reuse? |
| Later proposal work | F-04 | Invite reviewers to a Google Doc. Attach returned comments to the right local revision. Which copy governs review? |
| Later proposal work | F-05 | Maintain facts and past performance through a screen. Review the source of an AI-suggested fact before reuse. Who approves it? |
| Later proposal work | F-06 | Submit approved files through a portal connector. A failed upload leaves the bid open. Which portal and receipt count? |
| Later proposal work | F-07 | Track outside obligations, sent requests, deadlines, review and portal readiness. May Bouncer contact anyone or only record what Mia did? |
| After the local trial and Mia’s go | F-02 | Invite named people to a hosted installation and restore their pending work. Which host, people and budget? |
| Another decision-maker | W-05 | Transfer the same open wait to an active replacement. The previous assignee loses the ability to answer. |
| More users | A-04 | Grant roles and deactivate a person so existing sessions and tokens lose access. Who takes their open decisions? |
| A delegated client | A-05 | Issue only permitted, expiring token scopes. Revocation applies on the next request. Move this earlier if the first client needs delegated access. |
| Browser administration | F-11 | Inspect people, change roles and revoke tokens from the screen. Who may administer them? |
| Cluster choice | F-03 | Install a package with a working route, identity and persistent state on Nebari. Is a cluster needed? |
| Hosted identity choice | F-10 | Inherit permissions from Nebari groups and remove them when group membership ends. Which groups and revocation timing? |
| Agent clients | F-08 | Expose authorized product actions through MCP. Which operations should an agent discover and invoke? |
| Action previews | F-09 | Preview a proposed move without changing the item, history or reminders. How should uncertain outside effects appear? |
| Model tools | F-12 | Permit selected tools across several model turns. Who chooses the tools, spending limit and stop conditions? |
| If ordinary masking makes drafts unusable | F-13 | Keep approved public solicitation phrases visible while still masking adjacent private bid text. Who can approve the exception? |

## Sources for the next comparison

The supplied reader packet is `bouncer-reader-handoff/feature-catalog.md`, SHA-256 `ad245e05f08dd7f53613efae299087e25a1d93543413746546fdc873d43f4fab`. Its 106 IDs lead to the original examples and evidence grades. The workshop’s `decision-trail.md`, `accepted-outline-2026-12-03.md` and `mias-workflow-2026-12-03.md` distinguish Mia’s choices from suggestions. The older Bouncer sheet has 62 rows and a different ID scheme. Its marks remain Mia’s to make. [Earlier keep/fix/drop sheet](keep-fix-drop.md)

To refresh the board side, run `gh project item-list 11 --owner Kim-Thurdekoos-Technologies --limit 500 --format json` and compare each card’s outcome and exclusions against the catalog example. The reviewed epics were #34, #54, #60, #83, #87 and #92.
