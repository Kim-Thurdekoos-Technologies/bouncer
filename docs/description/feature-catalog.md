# Bouncer behavior catalog

## Walk one proposal from go to submitted

Mia decides to pursue a bid outside the app. She prepares its local folder, names the documents it needs, and starts it. In **Rules**, the tool makes a requirements matrix from the solicitation and checks that the rows belong to this bid and cite their sources. A model can suggest more rows. The current workflow saves those suggestions alongside the matrix. Mia confirms the rules before the first draft is written. Each required document then moves at its own pace.

**What ran in this audit.** On one made-up proposal with one required document, the command line started the item through the public app. A stand-in model supplied the row suggestions and wrote draft 1. The writing tool passed it at **Writing check**. **Grader** tried to build the Word document and stopped because its document-building library was missing. The item stayed open at Grader, with a blocked document and no submission flag. There was also a visible inconsistency at the first wait. The app showed Draft as the item's stage while the pending decision was still “The rules are right.”

**Where the earlier working path went further.** With the document-building tools available, a recorded run on a made-up proposal built and measured the PDF. The owner accepted that document at **Read and comment**. At **Submit**, the stand-in's text had left content rows unanswered, so the completeness check stopped the bid. The owner gave a reason to continue. The tool rechecked the upload files, recorded the three personal checks, and marked the bid submitted after the owner's declaration. A separate run sent comments back and produced a second draft. These were command and API runs with real workflow execution and selected real tools. They used doubles for model replies, app storage and external services. Portal upload remains Mia's action.

**Where the design continues.** The browser opens a working navigation frame. Pipeline, Waiting and Finished show placeholders. The six tiles, the pages for one bid, the PDF proofing experience and their action buttons are workshop designs. Pinning a PDF comment was exercised separately in a prototype. The first-real-call procedure stops after one made-up Rules prompt and reply, subject to Mia's confirmation. No completed call to a live provider, real portal upload or end-to-end real bid was found.

## Reading the entries

This catalog describes the working files supplied for 4 December 2026 and checked on 5 December UTC. The local Git repository has no commit. The earlier inventory reported as 62 capabilities in eight groups plus 12 wishes was unavailable in the mounted workspace. These are fresh stable IDs. Whether an item is unchanged, changed, added or retired against that inventory awaits the original. Decisions superseded *within this checkout* are identified in their own right.

| Evidence status | What the label means here |
|---|---|
| Works through the app | The behavior crossed a public entry point. An entry says when that evidence is a historical run or when a dependency was doubled. The browser has its own evidence. |
| Works in isolation | A real component or tool was exercised on its own or through a test harness. |
| Implemented but unverified | A connected implementation exists, but execution with the named dependency or under the named condition has not been established. |
| Test model only | The reported outcome depends on simulated behavior, such as invented model output. |
| Design only | An accepted design, sketch or proposed contract describes the behavior. An example gives the intended outcome. |
| Wished/deferred | The idea was requested or placed in a later phase. The entry identifies who proposed it where the records distinguish that. |

The **requirements matrix** in a bid tracks what its solicitation asks for. The **Grader** stage checks that bid's documents. The **build grade** belongs to developers and measures the workflow engine against its own requirements. Suggestions about sharing a capability across workflows are proposals for Bouncer. Mia owns the keep, fix and drop decisions.

**106 entries** cover 86 workflow, proposal, privacy, operations and screen capabilities, seven developer tools and 13 future items. The counts group entries by their primary purpose. An entry about a stage describes what the proposal module asks for. An entry about the shared application describes what can happen in any workflow, such as assigning a decision, resuming after a restart or hiding an item from a caller. Screen entries describe what Mia can actually see or what the workshop specified. A policy question appears where the evidence leaves a choice for Mia.

| Find a behavior | Stable IDs |
|---|---|
| [Follow the proposal](#from-a-solicitation-to-a-finished-proposal) | P-01–P-27 |
| [Inspect the proposal privacy tools](#proposal-privacy-tools) | I-01–I-04 |
| [Define, run and recover workflows](#workflow-definitions-decisions-and-recovery) | W-01–W-17 |
| [Control access and disclosure](#identity-permission-and-privacy) | A-01–A-11 |
| [Find work and operate the application](#finding-work-and-operating-the-application) | O-01–O-11 |
| [Use the screen](#using-the-screen) | S-01–S-16 |
| [Verify the build](#developer-only-tools) | D-01–D-07 |
| [Review future scope](#wishes-and-deferred-work) | F-01–F-13 |

## From a solicitation to a finished proposal

The proposal kit builds the matrix, produces the documents and prepares the upload set. Voice supplies the writing brief and its local linter (P-06, P-10). The optional fact library supplies a gaps report (P-07). The proposal grader, sbirgrade2, can measure a PDF locally, and its separate decision-model path uses GLiDE for privacy checks and delivery (P-16, P-18, I-01–I-04). Notify handles the reminder and Worklog produces the optional post-submission record (P-26, P-27). These tool names identify the integrations a builder would need to replace or reconnect.

### P-01 · Start after the go decision

**Works through the app.** Once Mia decides outside the app to pursue a bid, she starts a proposal with a title, an existing local bid folder and an optional due date. She saves the solicitation herself. Rules checks for the bid settings, document list settings and solicitation layer. A missing prerequisite leaves an open, blocked bid with a reason. **Design only** for separate setup entries for the company fact record, topic-specific grader data and a mask when an untrusted model will be used.

**Acceptance.** Start without document settings. Supply them and run again on the same bid.

**Suggested split.** Share start and recoverable setup checks. The proposal module names the three existing inputs and when each future prerequisite becomes necessary.

### P-02 · Track each required document

**Works through the app** for one proposal document. **Works in isolation** for several documents moving independently. The document list names each volume and whether it is required. Each has its own stage, draft and wait. The bid takes the earliest unfinished required stage. Once all required documents are accepted it enters Submit, and any unfinished optional document stops where it is. In the reader run, naming the documents made the bid summary say Draft while its Rules confirmation still waited. **Design only** for a supplied document skipping Draft alone.

**Acceptance.** A cost volume accepted on draft 1 stays accepted while the plan returns to draft 2.

**Suggested split.** Share independent work and completion across required parts. Proposals supply the volumes. Mia can decide which stage to show during the initial Rules wait.

### P-03 · Propose and review requirements

**Test model only** for reading local solicitation material and writing suggested rows beside the matrix. **Design only** for Mia's later decision to feed those suggestions into the matrix after human review. Each suggested rule should say whether it comes from the solicitation or expresses the model's opinion, with counts to aid review.

**Acceptance.** Of 29 suggestions, 28 cite the solicitation and one needs a decision as an opinion. Today a suggestion in the model's reply alone creates no matrix row.

**Suggested split.** Share proposals, source labels and human review. Proposal rules determine what constitutes a valid citation. Mia still needs to decide whether an opinion can become mandatory.

### P-04 · Build this bid's requirements matrix

**Works through the app.** At Rules, the tool combines reusable family rules, release rules, bid-specific entries and the saved source files. It produces the matrix, an exportable table, exclusions, an outline and a manifest recording the inputs and outputs. Rows carry an identifier, an ask, its source and applicability.

**Acceptance.** Two overlapping source entries become one requirement with both sources. An explicitly excluded entry remains traceable.

**Suggested split.** Proposals own the layers, merging and row vocabulary. A reusable evidence register could store identifiers, relationships and provenance.

### P-05 · Verify the matrix and its quotations

**Works through the app** for successful checks and **works in isolation** for refusals. Two independent results show whether the matrix was built for this bid's current files and whether each row quotes its source in context. A changed source or fabricated quotation prevents a successful check. Passing establishes provenance, without judging the meaning or completeness of the requirements.

**Acceptance.** Change one word in a quotation or substitute another bid's output. The corresponding check reports a failure with supporting detail.

**Suggested split.** Share file identity and check results. Proposal tools define valid source layers and quotation matching.

### P-06 · Apply house and bid-specific writing rules

**Works through the app.** Rules attaches the shared writing rules and a house voice brief. Drafting uses the brief and guidance. The writing checker combines the shared checks with any bid-specific additions or overrides. A bid with no custom writing rules uses the shared set.

**Acceptance.** A project adds a retired product name to its banned words. The checker flags it along with a draft placeholder covered by a shared rule.

**Suggested split.** Each workflow can supply its own writing profile. Proposals supply the solicitation-specific exceptions.

### P-07 · Report missing company facts

**Implemented but unverified** end to end. An optional Rules step asks a local fact library for gaps against a proposal profile and saves its report. It starts off. The copied command could not launch in this reader environment. The tool's own convention can return a nonzero status when facts are missing, which matters when it is run as a step.

**Acceptance.** Enable the check on a bid whose required company fact lacks evidence. The intended report names the missing fact.

**Suggested split.** Make the fact library an optional proposal integration. Mia can decide whether detected gaps are advice, a drafting note or a block.

### P-08 · Confirm, change and recheck the rules

**Works through the app** for first confirmation. **Works in isolation** for changes and drift detection. The owner's confirmation records who, when, a version and the identities of the protected files. A reasoned change sends the bid back to Rules. Reconfirming can recheck existing drafts or send them for rewriting. Results based on an older version can be identified. An unrecorded edit to a protected file stops its document at the next Draft guard. The design calls for broader checks around every step.

**Acceptance.** Change a confirmed writing file outside the action. The document names the changed file and waits for a rule change or restoration and retry.

**Suggested split.** Share versioned approval and rework. Proposals choose protected files. Mia can settle which changes must be detected immediately.

### P-09 · Write and preserve each revision

**Works through the app** for composing instructions, numbering drafts and saving current and previous text. **Test model only** for authorship. Once Rules is confirmed, the writer receives the current matrix, house guidance, available earlier text, the selected comment batch and relevant check reports. The result becomes that volume's new draft and starts Writing check. Full grounding in company facts and meaningful notes for missing facts remain **design only**.

**Acceptance.** Sending feedback on the plan produces plan draft 2, preserves draft 1 for comparison and leaves the cost volume alone.

**Suggested split.** Share revision history and selection of feedback. The proposal module controls the writer's brief and permitted factual sources.

### P-10 · Run a repeatable writing check

**Works through the app** for a pass. A historical proposal test reproduced the failure loop with a stand-in draft. The checker runs fixed tests for draft words, forbidden symbols, leftover tags and the features of house voice that its linter can measure. A pass advances the volume to Grader. A first actionable failure returns it to Draft with a list. The same rule at the same place in the same document on the immediately preceding run stops it for Mia.

**Acceptance.** Two consecutive drafts retain the same disallowed word at the same location. Draft 2 waits in Writing check.

**Suggested split.** Share the retry-and-escalate behavior. A proposal checker decides which rules and locations identify the same problem.

### P-11 · Resolve a blocked check

**Works through the app** for a recorded override in historical proposal wiring. **Works in isolation** for the distinct recovery actions. Mia can rerun after a correction, send back with a reason, go on with a reason, or accept one identified problem with a reason. Accepting that problem carries forward on the bid. Other open problems continue to block. History attributes the move to Mia.

**Acceptance.** Accept one of two findings on the plan. The second still blocks it, and a similar finding on a different volume remains open.

**Suggested split.** Share authorization, reasons and history. Each workflow specifies which checks allow an exception.

### P-12 · Build editable and proof copies

**Works through the app** in historical one-document wiring. The current reader run stopped when the Word builder could not load its document library, before it rendered a PDF. Grader assembles sections and builds an editable Word file and a local PDF. The local build compares source and Word text, checks that drafting notes have become comments where appropriate, and checks that the PDF carries no drafting notes. **Design only** for exposing text parity as its own required stage step.

**Acceptance.** A drafting note visible in the PDF fails the check and leaves no successful proof for review.

**Suggested split.** Share artifact records and gate results. Proposal tooling owns assembly, file formats and note handling.

### P-13 · Draw a schedule when the bid needs one

**Implemented but unverified** for a schedule generated by the underlying build when its settings call for one. **Design only** for the owner-facing independent switch that Mia accepted.

**Acceptance.** A bid requiring a schedule includes the figure on build. For a bid without that requirement, the intended step can be switched off and displayed as off.

**Suggested split.** Keep the schedule generator with proposals. Share optional steps and their visible state.

### P-14 · Check a contents page against the proof

**Implemented but unverified** inside the conditional build and final-file check. **Design only** for the separate optional step. The tool maps headings to rendered pages, fills the contents, then compares. The build can print a warning about a mismatch.

**Acceptance.** A heading moves from page 4 to 5. The old page number is reported, while a volume without contents needs no contents check.

**Suggested split.** Allow a document workflow to attach its own navigation check. Mia can choose where an unresolved mismatch must block.

### P-15 · Brand the actual upload PDF

**Works through the app** in historical wiring. The build applies the bid's letterhead, fonts and title to the local proof and creates each named upload file. Measurement and review use the branded copy. Mia approved the appearance of the letterhead.

**Acceptance.** The branded copy contains the letterhead typeface and the plain build does not. Missing brand settings stop creation before replacing an upload file.

**Suggested split.** Share artifact roles such as editable, proof and final. Proposals define the letterhead, names and submission format.

### P-16 · Measure required limits and separate the score

**Works through the app** in historical proposal wiring. A local measurement run checks page count, type size, margins and header. The tool can also report page numbers, monochrome graphics and whether the PDF is unlocked. A reported failure of a required limit follows the same rework cycle as Writing check. A local-only run can supply measurements with no reviewer score. **Test model only** for a low score advancing with all required limits passing. **Works in isolation** for an empty measurement list, which can pass.

**Acceptance.** A reported type size below the minimum sends the volume back. A missing type-size result can pass instead.

**Suggested split.** Share measured value, limit and gate result. Proposals define units and limits. Mia can decide how absent or inconclusive measurements count.

### P-17 · Answer rows with traceable evidence

**Works through the app** historically for linking measured format answers and leaving missing answers open. **Test model only** for interpreting content. A measurement can answer a mapped format row. A reader can answer supported content rows. Mia can answer any named row, recording who, when and a note. A person's answer takes precedence, then measurement, then model. Answers belong to a particular matrix version.

**Acceptance.** The reader marks a row met. Mia records not met. Her answer replaces the model’s entry for that row. A later automatic recalculation can record the model's answer beside hers again. Hers still counts. A model's “does not apply” on a mandatory row stays open.

**Suggested split.** Share attributed answers and precedence. Proposals own row types and what evidence qualifies. Multi-volume reconciliation needs a decision because the outputs feed one bid-wide set of answers.

### P-18 · Ask the optional decision model

**Implemented but unverified** for the real service. The workflow can ask a decision model questions about one volume when the optional step is enabled and privacy permits. The model gives findings with confidence. A negative or unsure finding is advisory. A failure of the enabled step itself can hold the run. The decision-model route requests no storage and a fresh run after approval. The local measurement step cannot enable this send.

**Acceptance.** A model answering “no” about feasibility gives Mia a finding. A refused privacy check produces no send and leaves the step unresolved.

**Suggested split.** Share advisory findings and privacy policy. Proposals own the questions. Mia can choose the confidence range displayed as unsure.

### P-19 · Locate sections and compare revisions

**Works through the app** in historical wiring for the results of the page-mapping and comparison steps. The reader gets the sections in the branded PDF and what changed by paragraph against the previous draft. Without an earlier draft, the comparison reports that it could not run and the step can proceed. **Design only** for the full side-by-side review presentation.

**Acceptance.** A paragraph changes in the second draft. The comparison records the difference without treating it as a failed check.

**Suggested split.** Reuse revision comparison and page anchors for document workflows. Proposals select the proof and headings.

### P-20 · Pin comments and send a batch to the next draft

**Works through the app** for adding and sending comments historically through its public interface. Mia can attach words, a page location, section or a general note to the current draft. Sending records a batch of her open notes and earlier comments marked “Not yet”, then returns this document to Draft. The current selection can include an older unsent note if the new draft has no comments. That edge is implemented but unverified. “Dealt with” excludes a previous comment from the next batch. Only the author can remove her unsent note. **Design only** for the complete bid page with the prior and revised passage beside each pin.

**Acceptance.** Two notes on draft 1 reach the draft 2 instructions with their sections. A fresh comment against an older draft is refused.

**Suggested split.** Share versioned feedback, batching and retries. Use PDF locations for this workflow. Mia can decide how to match a passage after a substantial rewrite.

### P-21 · Accept individual documents

**Works through the app** in historical proposal wiring. When reading a volume, the owner can accept this draft or send comments back. The last required acceptance starts Submit automatically. The tool records the person, document, draft and time.

**Acceptance.** Accept the technical plan while cost is still in review. The bid stays in review until cost is accepted, with no second whole-bid approval.

**Suggested split.** Share completion across required parts. Each workflow supplies its approval words and authorized reader.

### P-22 · Check that every requirement has an answer

**Works through the app** in historical wiring and **works in isolation** on the copied checklist tool. On entry to Submit, the tool verifies the current matrix and its answers. It reports open, overruled and unmet rows. An unanswered mandatory row or unusable evidence stops the bid immediately. A reasoned “not met” can be a valid answer. Mia can answer the rows and rerun, or record why she will go on.

**Acceptance.** The test writer supplies no usable content answers. Submit stops before checking the upload files. On a different bid with every row answered, it advances even with a “not met” finding.

**Suggested split.** Share completeness checks and auditable exceptions. Proposals own the evidence rules.

### P-23 · Recheck the upload set immediately before filing

**Works through the app** in historical wiring. After completeness, the upload check rereads the existing files, checking the expected set, body text against the built copy, title, branding, notes, render and format. It reports failure or incomplete if an applicable check could not run. It writes no replacement upload file. The implemented comparison uses the build on disk. No independent frozen identity for the exact PDF Mia accepted was proved.

**Acceptance.** An extra PDF or a branded file with the wrong words fails.

**Suggested split.** Share read-only final verification. Proposals define the upload set. Mia can decide whether acceptance must bind to the exact bytes she saw.

### P-24 · Record human confirmations and submission

**Works through the app** in historical wiring for the normal path. Mia records whether she opened every file, whether figures typed into the portal match the cost volume and whether the portal shows every upload. She performs the external upload herself. Her final declaration marks the bid submitted and finishes it, subject to any enabled history step. **Works in isolation** for recording submission with all three ticks still clear. The chosen workflow calls for all three first.

**Acceptance.** The finishing declaration records her decision. It supplies no portal receipt. The isolated final decision also finishes with three unticked boxes.

**Suggested split.** Share human attestations and a terminal declaration. Proposals own the three statements. Mia can decide whether the declaration must enforce them or allow a recorded exception.

### P-25 · Protect the submitted folder

**Works through the app** historically for writing the submitted flag. **Works in isolation** for refusing a normal rebuild. The full scope of the guard remains **implemented but unverified** here. The proposal kit refuses ordinary rebuilds of a submitted bid, rejects unsafe write locations, and still allows read-only checks. An explicit rebuild option exists in the underlying tools. This protects cooperating tools and cannot prevent an outside program changing the files.

**Acceptance.** Running the normal local build on a copied submitted bid refuses to rewrite it.

**Suggested split.** Share a finished-item policy. Proposals define which local outputs are guarded. Mia can decide who, if anyone, may authorize rebuilding after submission.

### P-26 · Produce the optional history bundle

**Works in isolation** for the local history builder. **Implemented but unverified** as a live proposal integration. If enabled, the post-submission step uses a bid-specific profile and previously collected source records to build chronological events, a coverage manifest and a readable log. Off by default, it has no bearing on the ordinary event history a running bid already exposes.

**Acceptance.** Two synthetic records become one ordered log, and validation flags a malformed event added afterwards.

**Suggested split.** Share an optional final report. Each workflow names its allowed local sources and retention policy.

### P-27 · Enable reminders for a proposal

**Works in isolation** with a recording notifier. The optional reminder belongs to the bid and starts off. Once its due date passes, it contacts the person then being waited on, or waits until there is such a person. A queued delivery counts as sent. The same date produces no second reminder after a restart. A failed attempt is recorded. A real first reminder needs Mia's go and has no delivery proof in this checkout.

**Acceptance.** A bid becomes overdue before Read and comment. On reaching the human wait it records one reminder.

**Suggested split.** Share the deadline and the once-per-date delivery rule. Proposals currently permit Mia as the only recipient. The workshop also considered a reminder after two days of reading. Mia would need to choose how that relates to the bid closing date.

## Proposal privacy tools

### I-01 · Prepare and preview a bid's mask locally

**Works in isolation** in the privacy tool. Before approval, Mia can supply lists of people and their aliases, firms and their roles, terms and restricted words. The tool proposes an editable bid-specific profile. A local preview shows masked text, replacements, ambiguous aliases and what its check would still refuse. Nothing is sent by proposing or previewing.

**Acceptance.** Mia corrects a firm's alias. Running “propose” again refuses to overwrite her edit. She previews the revised profile before approving it under A-08.

**Suggested split.** Share the private preview and review process. Each workflow defines which names, roles and terms it must protect.

### I-02 · Trust an exact decision question

**Works in isolation** for preparing a list of fixed questions and showing the names and count to the reviewer. The local decision tool can exempt an exact named question from its secondary text check when that question's content fingerprint is in the approved profile. **Implemented but unverified in this audit** for withholding the live request after a question changes. Its bid-specific input still goes through the mask. A changed question goes through normal checks. The design records one grading question whose ratings derive from the bid and cannot be preapproved as fixed text.

**Acceptance.** Change a character in a previously approved question containing protected wording. Its exception expires and the tool can refuse the request before sending.

**Suggested split.** Share strictly scoped approval of fixed question templates. The proposal grader chooses eligible questions. Mia decides which may receive an exception.

### I-03 · Withhold an answer when the destination cannot confirm non-retention

**Works in isolation** with a recording test transport. The decision client requires a do-not-store request and checks the service's reply for confirmation. A missing or contrary confirmation withholds the answer. The grader records a privacy stop and stops starting new requests, including on a later run of that workspace until the owner clears the stop. Requests already in flight are counted.

**Acceptance.** A service answers a grading question without confirming its retention policy. The answer is withheld and no new question starts. The request has already reached the decision service at that point.

**Suggested split.** Share the stop and operator recovery policy. Each destination needs its own verified way to report retention. No real service receipt was observed.

### I-04 · Prepare separate, anonymized reviewer packets

**Works in isolation** in the copied grader. For reviewer material, multiple forms of a person's name receive a consistent alias within the volume and run. A private lookup table lets the owner identify the person. Email and phone details are replaced. Amounts can remain in reviewer text unless additional masking is requested. This is a separate tool behavior from the item mask in A-09. The historical proposal wiring ran local measurements with reviewer sends disabled.

**Acceptance.** A full name and a surname both appear as “Person A” in the appropriate reviewer packet. The owner alone needs the lookup table.

**Suggested split.** Use role-specific disclosure policies per audience. Mia would need to settle what financial or identifying material an actual reviewer could receive.

## Workflow definitions, decisions and recovery

### W-01 · Describe a kind of work

**Works in isolation.** A workflow author gives a kind its name, version, ordered stages, steps and transitions. Each step declares who or what does the work and one sentence explaining why. A definition can describe a sample or a real kind. Two different synthetic workflows ran side by side without changing the engine. Reordering a definition changed the order of stages and steps in a new run. Loading a bad definition identifies the stage or step to fix.

**Acceptance.** Define a two-stage sample with a check and a human choice. Both appear in order. Reuse a step ID across the stages and loading fails.

**Suggested split.** Bouncer could own validation, versioned definitions and discovery. The proposal module supplies its vocabulary, six stages, checks and outcomes.

### W-02 · Start and identify an item

**Works through the app.** A member starts an item of a visible kind with a title, optional due date, links, work folder and optional-step choices. The signed-in person becomes its owner. The caller gets an ID and current state. The command waits a bounded time for work to settle and reports ongoing work if the time expires.

**Acceptance.** Start a sample with a due date. The first script runs and the returned ID leads back to the same item waiting on its owner. An unknown kind is refused.

**Suggested split.** Share identity, metadata and starts. A bid supplies the solicitation folder and closing date. Decide which starting inputs are mandatory per workflow.

### W-03 · Run a tool and pass its outputs on

**Works through the app.** An automatic step runs its configured command in sequence, records its result, and can pass output file references to the next step. The owner sees the exit status, recorded output references or a reason work stopped. An unknown command, a failed process or an unreadable report holds work at that step.

**Acceptance.** A sample check exits successfully and opens Review. Remove its configured command and the item remains blocked with a message identifying the missing command.

**Suggested split.** Share sequencing, path-based input and output, and failure reporting. The proposal module owns the particular checkers, their arguments and report formats.

### W-04 · Ask one named person for a decision

**Works through the app.** When work reaches a person, the item names the assignee, question, allowed outcomes and any required reason. An outcome chooses the next stage. A role read from item settings must resolve when a definition explicitly loads its people. The owner can fix a missing assignment and retry. A stale, duplicate or wrong-person answer changes nothing.

**Acceptance.** Answer yes as the assigned reviewer and the sample finishes. Another signed-in member answering the same open question receives a wrong-person refusal and the item remains at Review.

**Suggested split.** Share waits, role resolution and outcomes. The proposal chooses who confirms rules, accepts each document and records submission. Its first operator is Mia.

### W-05 · Hand an open decision to someone else

**Works in isolation.** The owner or current assignee names an active replacement. The same wait now belongs to that person and its history names the change. Reassigning a closed wait, an unknown person or the current assignee is refused.

**Acceptance.** Transfer an open review from Reader A to Reader B. Its ID stays the same. A subsequent answer from A fails.

**Suggested split.** Share reassignment if Bouncer supports multiple people. Mia would need to expand the single-person proposal policy before using it with another real reviewer.

### W-06 · Keep a wait across time and restarts

**Works in isolation.** The operator can stop and restart a workflow worker during a long human wait. The same item, stage, open wait and earlier history return. The runner replays recorded actions and timers so a restart can continue without repeating completed work.

**Acceptance.** Advance a test review by 30 days and accept it. In a separate run restart the worker while waiting, read back the same wait and history, then decide.

**Suggested split.** Share durable waits, time-zone interpretation and recovery. Proposal due dates are data. Decide how long Bouncer must retain completed histories.

### W-07 · Remind once when a decision is overdue

**Works in isolation.** For an enabled reminder the due date ends in the configured time zone. Once an overdue item waits on a person, the notifier receives one request per distinct waiting person for that due date. A queued notice counts as sent. Failure is recorded with no automatic second send. Actual delivery to Mia is implemented but unverified.

**Acceptance.** Move time past the due date, let the notifier queue a notice, restart the worker and advance another week. The captured notice count stays at one. Turning the reminder off yields zero.

**Suggested split.** Share scheduling and delivery receipts. The proposal workflow permits only Mia as recipient and needs her go before a first real reminder. Decide the deadline, channel and opt-in for each workflow.

### W-08 · Move parts independently

**Works in isolation.** A kind can name parts from the definition or item settings. Each part can draft, fail, wait, be revised and finish separately. The item reports the earliest outstanding part stage. A missing document list can hold the item. Shared stages run for the item as a whole.

**Acceptance.** Let one required volume reach review while a second repeats its check. The bid stays at the check, and sending only the second volume back leaves the first volume's wait intact.

**Suggested split.** Share independent part state and aggregation where needed. Proposal volumes and their join before Submit are module rules. Decide which optional parts should delay completion in another workflow.

### W-09 · Choose the steps that run

**Works in isolation.** The owner can enable or disable optional steps when starting an item or later, or change required and optional marks on that item. A required step cannot be switched straight off. Setup entries check for a prerequisite file, hold until it exists, and have no switch. The reason for a switch can travel in history.

**Acceptance.** Turn off an optional review and see it skipped in the record. Turning off a required check fails. The current two-action route can make a human decision optional and then turn it off.

**Suggested split.** Share item-local switches and prerequisite checks. For proposals Mia chose to protect human decisions except by her override. The distinct override behavior is design only.

### W-10 · Route a failed required check

**Works in isolation.** A check can name an earlier stage to redo or demand an immediate stop. When a repeatable check fails, the first failure returns the affected work. A problem with the same rule and place on the immediately preceding run of that check stops the loop for a person. A passing run clears that comparison.

**Acceptance.** A check flags the same heading in two consecutive drafts. The first result sends the document back. The second holds it with options for Mia. A final completeness check can stop on its first failure.

**Suggested split.** Share the routing and consecutive-failure memory. The proposal workflow defines the rule/place identifiers, automatic return to Draft and the final stop. Decide if other kinds use the same comparison.

### W-11 · Send work back with a reason

**Works in isolation.** The owner chooses a valid earlier stage and a reason for the whole item or a single part. Earlier shared setup can pull other unfinished parts back. From the shared submission stage a return to Draft reopens all documents. Later, unknown or blank-reason requests are refused.

**Acceptance.** Send one active document back to its drafting stage with a reason. It starts a new pass and history records the reason. Try the same action without a reason and nothing moves.

**Suggested split.** Share reasoned backward transitions. The proposal workflow defines the scope of a return to shared Rules or from Submit. A Bouncer author would specify which earlier stages are legal.

### W-12 · Go on past a failed check

**Works in isolation.** Where a blocked check offers this action, the owner can give a reason and proceed without rerunning the check. The move records who accepted the risk and why. A missing prerequisite or another block that does not offer this action remains in place.

**Acceptance.** With a failed check, give a reason and observe a move with that reason and no second check run. Attempt the same on an unblocked item and the command refuses.

**Suggested split.** Share the action and audit trail. The proposal module chooses which gates permit it. Mia would set exceptions for other kinds.

### W-13 · Accept one finding

**Works in isolation.** The owner identifies one problem and gives a reason for accepting it on this item. That problem records who accepted it and when. A blocked part passes only once every open problem on its blocking run is accepted. An unknown or already accepted problem is refused.

**Acceptance.** Accept one of two problems on document A. A stays held. Accept the second and A goes on while a blocked document B remains held.

**Suggested split.** Share scoped acceptance and provenance. Proposal checkers define the findings. Mia decides which findings a person may accept in another workflow.

### W-14 · Retry work after a repair

**Works in isolation.** The owner can retry a block after fixing its cause, or request a runnable step at its current stage for an item or part. A setup block rechecks for the missing file. The action refuses a person decision, the wrong stage or an already-running step.

**Acceptance.** Remove a named script and observe a hold. Restore it and run again. The recorded failed attempt remains visible and the next valid step becomes available.

**Suggested split.** Share explicit retry and recovery. Proposal workers define which files or settings need repair. Each new kind supplies operator-facing failure messages.

### W-15 · Retry a write without doing it twice

**Works through the app (historical joined test).** A client supplies a unique request key when starting an item or changing state. Repeating the identical write with that key returns the current resource and a replay indication. Reusing it for a different request fails. A retry can reconcile a committed workflow decision with a failed audit transaction.

**Acceptance.** Simulate a database commit failure after the engine takes a decision. Retry the same decision with its key. There is one move and one completed audit event.

**Suggested split.** Share retry semantics for all clients and workflows. Keep proposal-specific side effects, such as writing a comment batch, independently safe to retry.

### W-16 · Run a model step and route its failure

**Test model only.** A step selects a profile, reads its specified files, obtains one reply and writes the result inside the item folder. The worker can return file identity, provider, model, input/output token counts and whether masking was reported. A busy or timed-out call can retry. A permanent refusal blocks for repair. A model that declines opens a human wait. The four implemented, live-unverified choices are the signed-in Claude command, the Anthropic API, an OpenAI-compatible local or hosted endpoint, and a configured tool that calls a model. The shipped writing and reading profiles use the Claude command. Mia also authorized the Codex command. A dedicated Codex adapter is absent.

**Acceptance.** With a stand-in that declines, the owner receives the step's allowed choices. With a missing profile the item reports the configuration problem. A successful test reply becomes a file reference the next step can use.

**Suggested split.** Share bounded model steps, receipts and failure routing. The proposal module owns prompts and outputs. Mia chose local signed-in command-line tools for proposal AI and permits decision models. The available adapters and the policy are distinct.


### W-17 · Keep an open item on its original workflow

**Works in isolation.** When an author introduces a new revision of the same workflow, a new item gets its new stages and choices. An open item keeps the revision it started with, even after the worker restarts. A cross-version count includes an old stage while any open item is still there.

**Acceptance.** Keep a request waiting on “accept original”. Publish a revision with a replacement stage and start a second request. Both waits appear, each with its own choice. Finish the older request using its original choice. Its retired stage disappears from the open counts.

**Suggested split.** Share definition pinning, discovery of the current version and reporting across revisions. The proposal module defines its own changes to stage names and branches. Mia can decide if Bouncer should ever permit an explicit migration of work already in progress.

## Identity, permission and privacy

### A-01 · Local sign-in and identity

**Works through the app.** A local operator names the first administrator in settings. Each app start makes a replacement local credential readable only by that operating-system user. The command can identify its person, address, token scopes and roles. Local mode restricts the allowed host. An unrecognized token cannot read protected data.

**Acceptance.** Restart in local mode and identify the new credential as the configured person. The earlier credential fails on the next request.

**Suggested split.** Share explicit bootstrap identity and credential rotation. Mia is the sole allowed proposal user. Decide who can bootstrap another installation.

### A-02 · Browser sign-in and sessions

**Works in isolation.** An allowed user completes a browser sign-in begun in the same browser. The app verifies the issuer, signature, audience, freshness, request binding and verified address before granting a session. A change made with the session cookie must originate from the app's own address. A proxy-supplied identity grants no access. Live Google sign-in is implemented but unverified.

**Acceptance.** Complete sign-in against a test issuer and read your identity. A different issuer, an expired token, an unverified address, or a change using the cookie from another site is refused.

**Suggested split.** Share sign-in and request verification. The proposal configuration admits Mia alone. Browser sign-out is design only. Decide when it expires one session or all sessions.

### A-03 · Limit what each person can see and do

**Works through the app (historical joined tests).** All clients use the same permissions. A viewer reads, a member may act on permitted kinds, and a global administrator manages records. The effective role comes from the person's own and local group grants. A role alone cannot answer someone else's wait. Lists filter hidden records. A hidden item looks absent, and a visible forbidden action is refused.

**Acceptance.** A member allowed to see only kind A receives the same missing-item response for a kind B item and a nonexistent item. A viewer can read a visible item and cannot start one.

**Suggested split.** Share visibility and action checks. Role labels and membership by kind already extend beyond the single-user proposal setup. Decide which work is private within a kind in a multi-user Bouncer.

### A-04 · Grant roles and deactivate a person

**Works through the app (historical joined tests).** An administrator can list people, replace a person's grant for specified kinds or deactivate a person. A new sign-in has no automatic grant. Deactivation removes access on the next request for both sessions and tokens. Other people see only relevant grants and their own address. Existing work can still name a deactivated assignee.

**Acceptance.** Deactivate a synthetic member holding a browser session and an API token. Both fail on their next request. Changing the configured first administrator's protected role through an ordinary grant is refused.

**Suggested split.** Share account administration, offboarding and redacted directory listings. Actual proposal use remains single-person. Decide who inherits outstanding decisions when a person leaves.

### A-05 · Issue and revoke scoped API tokens

**Works through the app (historical joined tests).** A person can issue a named token with an expiry and read or act scopes no wider than the credential that issued it. The secret is shown once. Lists expose token metadata. Revoked, expired or deactivated-owner tokens stop working. Administrators can see others' tokens. An agent acts as its token's person.

**Acceptance.** Issue a read-scoped token and fetch a visible item. Try a write or mint a token with a scope the caller lacks. Both fail. Revoke it and its next read fails too.

**Suggested split.** Share delegated credentials for people and automation. Proposal model credentials have a separate purpose and owner. Mia decides when another workflow may delegate actions to an agent.

### A-06 · Audit writes and refusals

**Works through the app.** An administrator can inspect newest-first action records showing actor, client, request ID, target, outcome and refusal code when known. Accepted changes and their audit records commit together in the app's records. The log rejects edits and deletions. Item movement has its own history.

**Acceptance.** A second person's refused decision leaves the item at Review. An administrator can retrieve the refused event through the API and match it to the stored record.

**Suggested split.** Share an immutable audit trail distinct from workflow history. Decide retention and who may read it when other workflows or administrators are introduced.

### A-07 · Mark an exact model destination secure

**Works in isolation.** The configured first administrator can mark a worker-reported profile secure. It starts untrusted. The mark applies only to that provider, model and destination address. A changed destination requires a new mark. The worker reads the effective mark for each call. The intended confirmation warns that every bid's unmasked text could reach this destination.

**Acceptance.** Mark a reported profile, then change the model behind its familiar name. A synthetic call without a valid mask is refused. Another administrator cannot apply the mark.

**Suggested split.** Share destination-bound trust. Mia alone sets proposal marks, and neither an agent step nor a flag may grant one. Decide whether future workflows share these installation-wide marks. The confirmation dialog is design only.

### A-08 · Approve the exact privacy mask for one item

**Works in isolation.** Mia reviews the preview for one bid and gives approval for the precise mask profile. The app stores the approver and fingerprint. A missing, changed or different item's mask cannot reuse that approval. The screen that combines the preview and approval is design only.

**Acceptance.** Approve mask A for one synthetic bid, edit the mask file, and request a send through an untrusted destination. No bid text is sent until the new mask is approved.

**Suggested split.** Share an item-bound approval with invalidation when its input changes. Proposals supplies its mask and preview. Mia decides the acceptable masking strength.

### A-09 · Mask before sending and restore the reply

**Test model only.** For an untrusted destination the worker checks current approval, runs the privacy gate, and requires the provider to accept a separate test sentence before sending masked input. For writing, it restores placeholders in the reply locally. Invalid approval, leaked protected words, a reused bid passage as the test, or an unknown reply placeholder stops the operation. An approved secure destination can receive original text.

**Acceptance.** A synthetic provider receives replacement labels and no protected words. Its reply comes back with local names restored. Change the mask during approval checking and the bid text must be withheld.

**Suggested split.** Share the send decision and fail-closed behavior. Proposals provides the masking vocabulary and uses its decision tool with storage disabled. Real retention settings remain Mia's decision to verify for each destination.

### A-10 · Keep model credentials in the model worker

**Works in isolation.** An operator assigns a profile a credential source or selects a local signed-in command. The worker reports the destination identity and whether a key is present. Missing required credentials block the step. Key values stay out of normal API responses, step inputs and outputs, and worker messages. A stand-in provider is refused outside test mode.

**Acceptance.** Configure a test profile requiring an unset key. The step names the missing setting without sending input. With a synthetic secret, its value cannot appear in the result or worker log.

**Suggested split.** Share secret handling separately from user API tokens. Proposal AI currently selects the local signed-in command and the decision-tool profile. Decide which providers and ambient local settings are allowed.

### A-11 · Read only the recorded file from the item

**Works in isolation.** A reader asks for an output by its recorded ID. The app checks the resolved location, type and fingerprint, then serves Markdown, JSON, plain text or PDF. The item folder must be beneath the configured work root. Escaping links, modified content, disappeared files and unsupported types are refused.

**Acceptance.** Read a PDF whose hash matches the check. Replace its bytes at the same path and request the same ID. The read fails and the replacement is withheld.

**Suggested split.** Share scoped artifact access by ID. Proposal upload packages may contain formats outside the four browser-readable formats. Decide the allowed types per module.

## Finding work and operating the application

### O-01 · Count open, blocked, waiting and finished work

**Works through the app.** An operator selects a kind and gets every stage in definition order, including zero counts, plus the open total, blocked, waiting, late and finished figures and an as-of time. Blocked items count at their stage. Finished and stopped items leave the open total. The contract allows counts to lag an item change by up to five seconds. An occupied stage from an older revision still appears (W-17). Late counts include open items with an outstanding human wait after the end of their due date. A blocked item with no human wait is excluded from the late count.

**Acceptance.** Finish one of four open samples. A count requested after that change shows three open and one more finished. A sum that disagrees with the reported total makes the command report an error.

**Suggested split.** Share counts and freshness indicators. Proposal tiles display six stages. Decide retention for finished items and whether new kinds count optional parts or whole items.

### O-02 · Find an item or the oldest open wait

**Works through the app.** A reader filters visible items by kind, stage, status, assignee, blocked or late. Item results are newest started first. The waiting list orders open decisions oldest first and can narrow to a person or the caller. Lists continue across pages, honor permissions again, and refuse stale or mismatched cursors.

**Acceptance.** Ask what waits on me across the visible kinds. Two open decisions appear oldest first, with question, item and stage. A finished item is absent from the waiting list and still appears when listing finished items.

**Suggested split.** Share queries and filtering. The proposal workflow uses them for open bids and Finished. Decide whether cross-workflow views should combine all visible kinds.

### O-03 · Read item history, steps and evidence

**Works through the app (sample history and steps), works in isolation (part-specific findings).** A reader opens an item to see its current stage, running or blocked state and decision options. History identifies the cause, person or step and time of moves. Latest step records include result, timing, output files and rule freshness where applicable. Findings can be requested for a part and draft.

**Acceptance.** After a send-back, history retains the earlier move and its reason. The latest check result can link to its recorded report. A finished sample remains readable while its history is retained.

**Suggested split.** Share item and event views. The proposal workflow adds rules versions and findings per draft. Decide which model receipt fields and sent-text evidence users are allowed to inspect.

### O-04 · Use the same public actions from a terminal or an agent

**Works through the app.** Terminal users have nine operational subcommands (`start`, `decide`, `counts`, `waiting`, `whoami`, `people`, `tokens`, `seed`, and `stages`) plus a tenth developer-only `grade` subcommand. Only stages and grade work offline. The online commands, programmatic client and intended screen use the same public operations. Start and decide accept retry keys, bounded waits and machine-readable output. Help lists the expected arguments. The seven extra named terminal actions cover sending back, going on, accepting a finding, switching or rerunning a step, reassigning a wait and changing rules. Row answers, confirmations and comments have API actions.

**Acceptance.** Run the sample from the terminal and read the item over the API. The two report the same ID and owner. Select a wait explicitly when an item has more than one matching open decision.

**Suggested split.** Share a public contract, help and predictable exit behavior. Proposal action words can differ by stage. Decide the public command name and which further actions need terminal shortcuts.

### O-05 · Seed and run the sample

**Works through the app.** An operator on a new installation can seed five visibly made-up items, with due dates, waits, a return and completed work, then start and finish another sample through the ordinary workflow. Seeding checks the definition's sample flag and skips existing seed titles on a subsequent run.

**Acceptance.** Seed the sample twice. The second invocation starts zero new seed items. Attempt to seed the real proposal kind and the command refuses before starting anything.

**Suggested split.** Share sample isolation and repeatable demo setup. The proposal workflow is a real kind and must never receive seed records. Mia decides which examples ship with Bouncer.

### O-06 · Print a readable workflow

**Works in isolation.** A reader selects a workflow or one stage and gets an offline page in execution order, with the actor, purpose and marks for each step, branches, blocks and owner actions. A maintainer can generate the page or check whether a saved copy matches. A workflow naming an unavailable step is refused.

**Acceptance.** Render just Review for the sample and see the question, permitted decisions and what each does. Compare a generated page to a changed definition and detect the stale copy.

**Suggested split.** Share the renderer and drift check. Proposals supplies its step meanings and its outline. A person's assessment of whether the proposal page is understandable remains open.

### O-07 · Check availability and diagnose a refused request

**Works through the app.** An operator can ask whether the API is answering and whether it reaches the engine. Health remains readable while the engine is down. Dependent requests report service unavailable. Clients receive a stable error code, hint and request reference, and can read the error-code list. Per-person throttling tells the caller when to retry.

**Acceptance.** Stop the test engine while the app is up. Health reports unreachable and a count request receives 503. Start the engine and the same app returns reachable and zero counts. Exceed a test request limit and receive a retry delay.

**Suggested split.** Share diagnostics and request limits. The proposal workflow adds reasons such as an unapproved mask. Decide whether limits should span multiple app instances.

### O-08 · Operate locally with separate workers and records

**Works through the app (historical sample stack).** The operator starts the local workflow service, app and database. The workflow service owns item state. The app separately stores people, permissions, approvals, comments and audit records. Workers can run beside installed tools on the same machine. The engine's own inspection screen is opt-in because it allows local actions without the app's permission check.

**Acceptance.** Start a clean sample installation, then stop the ordinary services retaining their data. When using the opt-in engine screen, stop that profile explicitly as well. An app database migration adding a duplicate item-stage table fails a developer check.

**Suggested split.** Share local operations and a single owner of workflow state. The proposal module needs access to its tools and files from the same path. Decide installation and exposure policy for each future host.

### O-09 · Preview and authorize a first model run

**Test model only.** An operator can preview the exact first made-up prompt, its destination and fingerprint. The run checks prerequisites, starts isolated local workers, requires a securely marked profile for this first-run path and asks for the literal confirmation to send. It records the first model step's result and stops its workers, leaving the stack up. If its isolated stack already contains an item, it refuses to start workers that might resume it without consent. Normal model handling may retry a transient failure. Live first-provider delivery is implemented but unverified.

**Acceptance.** Preview a made-up solicitation and stop before confirmation. No bid text is sent. With a test provider, an unmarked profile or missing confirmation prevents the first item from being sent.

**Suggested split.** Share preview and explicit operator consent if Bouncer needs a provider trial. The sample text and Rules step belong to proposals. Mia permits specified command-line providers and decision models, and controls actual trust marks.

### O-10 · Restore a waiting item from backup

**Design only.** Before the first real bid, an operator is meant to back up both databases and prove that restoring to an empty server returns a waiting item and its records. A runbook for backup, restore and host operation is specified. Workflow replay on a running service covers a different failure.

**Acceptance.** After a scratch restore, open the previously waiting item and verify the same unanswered decision and the corresponding application records. This is a proposed acceptance check.

**Suggested split.** Share recovery objectives. The proposal workflow has linked local bid files, which raise a separate restore question. Mia decides backup scope, retention and recovery targets.

### O-11 · Keep ordinary operation private

**Works in isolation (app telemetry switch), design only (system-wide assurance).** Operators expect the app to contact configured services only. User-provided links are carried as references. The app disables its framework's telemetry even when inherited environment settings enable it. A local model command may add its own behavior depending on its account and settings.

**Acceptance.** Start the app with framework telemetry requested in the test environment. Telemetry stays disabled. For a real provider, separately establish its actual destination and retention before marking it secure.

**Suggested split.** Share the no-telemetry default and explicit integration settings. Proposals keeps its source files local. Mia decides which independent tool and provider behavior is acceptable.

## Using the screen

Mia approved the appearance of the working frame and its demonstration controls. She also approved sketches for operating a bid. The current frame has three named destinations. Opening any of them shows a placeholder. The following entries distinguish operations available elsewhere in the application from their proposed appearance on screen.

### S-01 · Find a place by name

**Works through the app (historical browser check).** Mia can use the top navigation, a phone drawer, or Ctrl-K (Cmd-K on Mac) to find Pipeline, Waiting and Finished. Choosing a place changes the address, history and selected link. An unknown address offers a route back.

**Acceptance.** Search for Finished and press Enter to open its placeholder. Search for a nonsense name to see that no place matches.

**Suggested split.** Share navigation, search, focus and address handling. Supply destination labels per workflow. Whether Waiting needs its own destination is still Mia’s choice.

### S-02 · Use the frame by keyboard, on a phone, or in another theme

**Works through the app** for the frame in historical browser checks. Mia can skip to content, see focus, dismiss an overlay with Escape, use a phone drawer and cycle among system, light and dark. A stored theme applies before the first paint. **Works in isolation** for the specimen’s bottom sheet, keyboard calendar and form controls.

**Acceptance.** Choose dark, reload at phone width and press Escape after opening navigation. The page stays dark and focus returns to the opener.

**Suggested split.** Share the frame, theme preference, labelled controls and reduced-motion behavior across workflows. The proposal chooses its own labels.

### S-03 · Recognize loading, empty results and failure

**Works in isolation** for shared specimen controls. **Design only** for complete workflow pages in their loading, empty, error and loaded states. When Mia asks for data, a page-shaped placeholder indicates loading. An empty result names the next useful action. An error offers retry, a field explains a bad value, a persistent banner describes a block and a brief confirmation acknowledges success. Running steps give their start time.

**Acceptance.** A failed list request offers “Try again”. A successful list with zero finished bids shows the empty state.

**Suggested split.** Share these states and the accessible feedback controls. Define the empty-state action and the words for each workflow.

### S-04 · See open work by stage

**Design only** for the data-backed dashboard. Mia selects one real proposal kind. A mark on each of six ordered tiles identifies who performs that stage’s steps (person, AI, script or decision model). Each tile counts bids and names them with time to close, who currently holds each bid and what happened. A summary counts open, finished, person waits, decision-model work and blocks. A table adds document readiness. The earliest stage of any required document determines the bid’s tile. A block stays in its stage with its cause. A return shows in the earlier stage with its reason.

**Acceptance.** If Technical is being rewritten and Cost awaits reading, one bid counts in Draft. Closing it removes it from all six tiles.

**Suggested split.** Share counting, ownership and visible explanations. The proposal supplies its six labels, closing date and document rule. Other workflows need their own aggregation rule.

### S-05 · Find the decisions waiting on me

**Design only** for the populated Waiting view. The proposed behavior is to filter the open table to the signed-in person and show how long each decision has waited. Opening a row takes Mia to its decision on the item.

**Acceptance.** A draft awaiting her review appears there. A bid currently with a script stays in Pipeline.

**Suggested split.** Share assignment filtering with other workflows. Mia has yet to settle whether Waiting should be this filter or a separate decision inbox.

### S-06 · Find finished bids

**Design only** for the populated Finished page. The design removes the bid from the open views and keeps it available by name under Finished. Mia’s portal-submission declaration triggers a submitted mark. If optional history collection is enabled, the workflow can still be running after that declaration. Receipt, award and lessons are outside the proposal’s agreed scope.

**Acceptance.** With history collection off, the completed bid appears under Finished and leaves the Submit count. With history on, a submitting user can distinguish her recorded declaration from completion of the remaining work.

**Suggested split.** Share a list of finished items. Each workflow defines its terminal event and the information worth displaying after it.

### S-07 · Start a bid from the screen

**Design only** for the start dialog. After the go decision, Mia enters a name, picks a real kind, pastes the local folder path, sets the close and selects optional work. The list of documents comes from the bid’s own settings. The new bid enters Rules. Missing setup can block it at the stage that needs it.

**Acceptance.** A bid with the solicitation in place but no grader limits can be registered. The Grader stage should explain the missing limits.

**Suggested split.** Share a workflow-supplied start form. Proposal start fields include its folder and closing date. The particular dialog and pasted-path interaction were proposed.

### S-08 · Inspect a stage without moving a bid

**Design only** for the bid workspace. When Mia opens a bid, the header gives days left, current stage, documents ready and score if available. The side lists the go decision, stages, required documents, history and a reasoned return action. Selecting a past stage shows it as it ended. The action band addresses the open document and says who can act.

**Acceptance.** Browse the Writing check while reading a later draft. Its earlier result opens, and the bid stays in Read and comment.

**Suggested split.** Share the inspector and explicit action band. Proposals provide document and grader fields. A workflow defines which historical view it can reconstruct.

### S-09 · Inspect and revise a bid’s rules on screen

**Design only** for the six cards and edit form. Mia sees solicitation files, required documents, the fact library, the requirements matrix, step switches and writing checks. Confirmation lets drafting start. A later change records the reason and her choice to check or rewrite the draft, returns the bid for confirmation, and labels previous results out of date. The accepted follow-up adds a human review of AI-proposed rows, source versus opinion labels, and counts.

**Acceptance.** After amending a page limit, Mia can see that an earlier pass used the old limit.

**Suggested split.** Share version review and reconfirmation. Proposals define the cards. Mia still needs to settle how a retained AI-opinion row affects grading.

### S-10 · See what the writer is revising

**Design only** for the Draft page. Opening the active document shows the draft and its target version, comments and findings being answered, read-only inputs, missing facts, the writing destination and whether its text was masked. Other documents show their own readiness.

**Acceptance.** Send back Technical with three notes. Its next draft shows the three notes and its start time. Cost remains approved, and another document awaiting Mia can still be opened.

**Suggested split.** Share run and input summaries. Let proposals name voice rules, missing facts, document relations and the material safe to display.

### S-11 · Resolve a repeated check failure on screen

**Design only** for the Writing check page. It lists fixed, outstanding and accepted findings by document, place and rule, with the run time and rules used. A repeated failure stops for Mia. She can send it back or give a reason to go on. The accepted problem remains visible with that reason on later views.

**Acceptance.** If the same table symbol fails on consecutive drafts, the page offers both actions. A blank override reason leaves the bid stopped.

**Suggested split.** Share finding histories and reasoned actions. A workflow defines the identity of the same problem and which failures can be accepted.

### S-12 · Read the grader and model-send record

**Design only** for the Grader page. Mia sees the measured pages, type, margins and header, requirements answered and unmet, score if available, and each decision-model question, response and confidence. While a draft is at the decision model, the screen says so. Afterward, its send record identifies documents included and omitted, destination, time and masking. Findings reappear on the relevant PDF page.

**Acceptance.** A low-confidence answer remains available for review. It cannot alone stop the bid. A required margin failure can.

**Suggested split.** Share finding and disclosure views. Proposals define measurements and scoring. The “Unsure” confidence band and access to a copy of the sent text were design choices to confirm.

### S-13 · Proof a PDF with accessible pins

**Works in isolation** for a historical synthetic prototype that placed a comment on words or a blank spot and restored it after reload, by mouse or keyboard. **Design only** for the integrated proofing page. Mia picks a document, pages or zooms its letterheaded PDF, downloads it if needed, pins notes by section, adds a general note and reads findings relevant to that page.

**Acceptance.** Pin “Increase the label size” on a figure with no text. After reload, the note should still point to that figure in that draft.

**Suggested split.** Share a version-aware review surface and accessible anchors. Proposals provide PDF rendering, sections and grader findings.

### S-14 · Revisit earlier comments and decide one document

**Design only** for the full comparison and action band on screen. A new draft opens with clean pages. Alongside it Mia sees each prior comment with its earlier and current passage. She marks it “Dealt with” or “Not yet”, then sends the pending batch or approves the open document. The last required approval advances the bid.

**Acceptance.** A “Not yet” comment on Technical goes back with its new comments. An old pin never silently lands on page 3 of the changed draft.

**Suggested split.** Share disposition and revision comparison. Let workflows define what constitutes approval and which material reopens.

### S-15 · Inspect upload files and attest to submission

**Design only** for the Submit page. Mia sees the accepted files, page counts, completed matrix and final checks. She opens a PDF, checks the portal herself, ticks the “You confirm” items and records that she submitted. The proposed folder button displays a copyable path.

**Acceptance.** Four files listed as uploaded when five are due leaves the portal checkbox for Mia. A successful measurement cannot tick it for her.

**Suggested split.** Share file inspection and timestamped human attestations. Proposals supply the required files and portal-specific questions. The folder interaction remains a proposal.

### S-16 · See and change which models may receive original text

**Design only** for the model dialog proposed for the command menu and steps that send text. It would show the profile, current destination and Mia’s secure mark, including when a prior mark is stale. Mia alone can make the human decision about trust.

**Acceptance.** If a profile changes destination, an old mark must not silently permit unmasked bid text to the replacement.

**Suggested split.** Share administration of model trust only where AI is used. Apply proposal-specific mask approval per bid. Mia has yet to choose the dialog’s access points.

## Developer-only tools

### D-01 · Grade the engine against its frozen requirements

**Works in isolation.** A builder runs the product-requirements grader. Each automatic check names its claiming tests. All must pass. No claiming tests yields “no test”, a skip or deselection prevents credit, and human-only checks need a named person's sign-off. A second-MVP check is set aside. These are grades of the engine and its build, separate from a proposal score.

**Acceptance.** Skip one test claiming a requirement. The check loses credit. A passing unrelated test cannot sign off an independent reader's understanding of the workflow.

**Suggested split.** This is a candidate rebuild verification tool. Proposals needs its own, separate content grader. Mia owns the requirements and sign-offs.

### D-02 · Check a build round and its ownership

**Works in isolation (historical check run).** A build lead checks changed-file ownership, protected records, safety scans and red-to-green test records. During a round a quick check runs the slice and record checks. After the last builder returns the full check runs the suite and engine grade. The quick result cannot certify a completed round.

**Acceptance.** A clean quick slice returns a distinct partial-success exit code rather than the full-round pass code. A changed protected matrix prevents a full round from passing.

**Suggested split.** This verifies the builder's work. Proposal operators never need it to move a bid. Mia decides whether Bouncer adopts this development process.

### D-03 · Keep test-first evidence

**Works in isolation (historical logs).** A builder records the failing test before implementation and the successful run afterward. The tool timestamps the green and merges separate slice records for review. The round check can flag missing or misleading evidence.

**Acceptance.** A slice with a recorded failing assertion and its later passing case has a traceable cycle. A passed-only record does not establish a red-before-green cycle.

**Suggested split.** This is optional Bouncer development history. It belongs outside both workflow state and proposal artifacts. Mia decides which development records to preserve.

### D-04 · Judge a plan against fixed completion lines

**Works in isolation (historical runs).** A build lead freezes the plan's completion lines, supplies raw check evidence and obtains per-line confidence. Missing evidence, changed frozen lines, a no or an unsure leave work open. The assessment has its own cases and threshold, distinct from the fixed product requirements and the proposal grader.

**Acceptance.** Change a frozen completion line after a poor result. The checker reports the discrepancy. Supply new test evidence against the original line to request another judgment.

**Suggested split.** This is a development acceptance process. Mia decides whether Bouncer needs an equivalent and controls changes to the cases and bar.

### D-05 · Check the app contract and its test boundaries

**Works in isolation.** A maintainer changes the public contract first and regenerates client and server types. Tests compare routes, operations, errors and documentation with it. The ordinary suite uses made-up data and forbids outside network connections. An opt-in wiring suite runs the actual proposal tools with synthetic bids and a stand-in model.

**Acceptance.** Change a public route without its documented operation and the contract check reports drift. A run that skips tool wiring cannot certify tool integration.

**Suggested split.** Share contract and interface checks if Bouncer has multiple clients. Proposal integration tests belong with that module. Decide which environments must pass before release.

### D-06 · Qualify dependencies and packaging

**Works in isolation (static packaging tests), wished/deferred (deployment).** Maintainers evaluate dependencies, pin the selected releases, try framework behavior and maintain an experimental deployable package. The cluster integration is off by default. A future hosted rollout needs Mia's go. A historical framework trial demonstrated that the chosen runner could validate human decisions at execution time.

**Acceptance.** Inspect a default package and find cluster exposure disabled. A compatibility trial must show a wrong assignee is refused before it can qualify a runner.

**Suggested split.** This is platform-maintainer work. A proposal author need not provision infrastructure. Mia decides whether another host, cluster integration or cloud service ever enters scope.

### D-07 · Extend execution and replay older work

**Works in isolation.** A maintainer can introduce a step behavior or a named action for a workflow without changing the shared runner. The new behavior participates in normal checks, recorded moves and replay. The tests also replay selected histories saved by an older interpreter.

**Acceptance.** Add a synthetic step that routes an item back on failure, exercise it, and replay the recorded run. A separate synthetic action refuses the wrong person and leaves the item alone. The existing engine files are identical before and after adding either extension.

**Suggested split.** Share extension and compatibility checks. Specific steps and allowed actions can ship with each workflow. Mia decides how Bouncer admits extensions and which prior versions a release must support.

## Wishes and deferred work

These IDs come from the surviving plans and decisions. A future acceptance example describes something to evaluate if Mia chooses that work. It does not report a shipped feature.

### F-01 · Prove a second real workflow

**Wished/deferred by Mia to the second MVP.** An organizer would start a conference approval, wait for its owner and see a recorded approval or refusal on the same engine as proposals.

**Acceptance.** Enable a conference definition and complete an approval while an existing bid continues at its own stage.

**Suggested split.** Share execution, permissions and history. Let the conference workflow supply decisions and terminology. Two synthetic kinds already ran on the shared engine (W-01). The real second workflow for Bouncer is Mia’s choice.

### F-02 · Invite others to a hosted installation

**Wished/deferred until after Mia tries the first MVP locally and gives the go.** A host would provision a machine and configure Google sign-in. An allowed person could reach their work, restart safely and restore a backup.

**Acceptance.** After a restart the allowed account sees its pending bid. An uninvited account gets no access.

**Suggested split.** Share deployment, sign-in and recovery. Provision proposal tools on the host for that workflow. Mia chooses the host, people, identity and budget.

### F-03 · Install the app as a cluster package

**Wished/deferred.** Packaging files exist. A cluster operator’s live installation on Nebari, its public route and its identity integration remain future work.

**Acceptance.** Given an enabled package and authorized cluster, an operator can reach the app through the intended name and restart it with its waiting item intact.

**Suggested split.** Share the package across workflows. Select storage and tools per module. Mia decides whether Bouncer needs a cluster deployment at all.

### F-04 · Let other readers review a Google document

**Wished/deferred by Mia.** A proposal manager could invite another reader to a Google Doc, associate their returned comments with a particular draft and see what awaits resolution.

**Acceptance.** A reader’s comment on a superseded draft remains attached to that draft until someone resolves it or brings it forward.

**Suggested split.** A shared review connector could serve several workflows. Proposals supply the relation to the locally accepted document. Access, synchronization and source of truth need a decision.

### F-05 · Maintain facts and past performance through a screen

**Wished/deferred by Mia.** A fact owner would enter facts manually or have AI propose them and review their sources. The current proposal design only asks the existing fact library about gaps.

**Acceptance.** An AI suggestion for a missing reference remains identifiable for human review before reuse in a proposal.

**Suggested split.** Separate a reusable evidence library from proposal-specific categories. Mia decides the review and publication rules.

### F-06 · Submit through the app

**Wished/deferred by Mia.** A proposal manager would ask the application to transmit the selected, approved files to the portal and receive an actual submission outcome. Today’s intended operator uploads them separately and records her own confirmation.

**Acceptance.** A failed portal upload keeps the bid open and identifies the affected file.

**Suggested split.** Share delivery results and retry handling. Each portal needs its own connector. Mia decides approval, credentials and what proves submission.

### F-07 · Track other people’s obligations, reviews and portal readiness

**Wished/deferred.** A proposal manager could record what was requested, who owes it, whether the request was sent, when it is due, whether reviews occurred and what portal setup is outstanding. The first MVP leaves external facts for Mia to attest.

**Acceptance.** A question saved as a draft still shows as unsent. An overdue external review remains visible until addressed.

**Suggested split.** Share assignment and due dates. Proposals define portal milestones and review types. Mia decides whom Bouncer may contact.

### F-08 · Expose actions to agent clients through MCP

**Wished/deferred** in the design. MCP is a protocol by which an agent can discover and call tools. The proposed interface would call the same authorized operations as other clients and receive their errors.

**Acceptance.** A read-only agent can list its visible items. Its attempt to approve one receives a refusal.

**Suggested split.** Share the protocol adapter. Publish only each workflow’s available actions. Mia decides timing and which actions to expose.

### F-09 · Preview a change without applying it

**Wished/deferred** in the design. A caller could submit a proposed change as a dry run and see validation and predicted effects before deciding whether to act.

**Acceptance.** Preview sending a document back to Draft. The current stage, audit of completed actions and reminder schedule are still unchanged afterward.

**Suggested split.** Share the preview convention. Each workflow describes its expected effects. Mia must decide how to represent external outcomes that cannot be predicted.

### F-10 · Inherit access from Nebari groups

**Wished/deferred.** A hosted user’s groups would determine application permissions at sign-in or access time. Local roles already form the first access model.

**Acceptance.** Removing an applicable upstream group removes its inherited privilege without an old local copy continuing to grant it.

**Suggested split.** Share group-to-role resolution, with each module naming its actions. Mia decides trusted groups, precedence and revocation timing.

### F-11 · Manage people, roles and tokens from the screen

**Wished/deferred.** An administrator would inspect a person, change access or revoke an agent token from a browser and see the result. The first MVP specifies commands and API operations for administration.

**Acceptance.** Revoke one token, then confirm a request made with that token is refused.

**Suggested split.** Share the administration surface. Workflows supply resource-specific privileges only if needed. Mia decides who may use the controls.

### F-12 · Allow multi-turn AI work with tools

**Wished/deferred.** A workflow author could authorize a model step to call selected tools over several turns before recording its result. The first proposal design asks for one writing response per AI activity.

**Acceptance.** A writer permitted to look up a fact can ask for it, receive the answer and finish its response. A tool outside the allowed set is refused.

**Suggested split.** Share controlled model execution. Scope tools, spending and disclosures to the workflow. Mia must choose the permissions and stop conditions.

### F-13 · Retain public solicitation words in a lighter mask

**Wished/deferred** as an open design option if the available masking strength makes writing unusable. Mia could explicitly permit government wording to survive masking while sensitive bid material remains concealed.

**Acceptance.** An approved solicitation phrase survives in a preview. A private bid detail beside it stays masked.

**Suggested split.** A shared privacy layer could support named policies. The proposal module would identify the source material. Mia decides whether this exception is appropriate and who can approve it.

The design also records a board view, saved views and live editing as outside its plans. The early inbox, colored review stages, a lessons tile and Word-file comments were explored or superseded. These are historical scope decisions. The surviving evidence does not identify any item retired from the missing inventory.

## Areas inspected and gaps in coverage

| Area | What this reader could establish |
|---|---|
| Proposal execution | Traced all six stages, their inputs, outputs, decisions and four default-off steps. Compared the active workflow with the accepted outline, copied tools, a fresh one-document run and the earlier six-stage wiring record. The prepared folder is part of the starting condition. A new real solicitation has not been taken through the entire process. |
| Reusable workflows | Checked starts, ordered steps, multiple kinds, per-document progress, long waits, rework, reasoned exceptions, replay, reporting and command behavior. A synthetic second kind ran on the same engine. A second real business workflow remains deferred. |
| Authority and integrations | Inspected access, sign-in, audit, safe file reads, human approvals, privacy masks, model selection, decision-model findings and notifications. Test doubles exercised important refusals. No live identity issuer, actual provider response, verified provider retention, delivered reminder or portal receipt was observed in this reading. |
| Screen and workshops | Checked the application frame, current placeholders, component examples, workshop decisions and revisions, accepted stage layouts, earlier alternatives, and the independent PDF pinning trial. The frame builds. The dated captures supply visual evidence. Integrated business-page, proofing of an actual bid PDF and cross-draft pin behavior remain unverified. |
| Operations and developer evidence | Inspected sample startup, local workers, recovery, health, migrations, packaging, planned restore, build grading and historical runs. Targeted suites and the new reader checks were run. The earlier full grade, containerized quick start and browser passes are historical. One combined test run exposed order-dependent test state. A live deployment, restore or complete run on Mia’s own machine was outside the observed coverage. |

The older tool reviews also considered project timelines, standalone workflow drawings, Slack-side scheduling and Google document or spreadsheet publishing. Those tools explain earlier designs. They were outside the active six-stage proposal run. Real bid material, credentials, outside repositories and private bid history were outside this audit. The prior capability inventory was unavailable, so the difference between those earlier IDs and these entries remains unknown.

## Questions that change the rebuild

| Decision for Mia | Why the answer changes behavior |
|---|---|
| Which rules belong to every workflow? | A proposal aggregates its earliest required document, allows a return to Draft and finishes after submission. A conference approval could have just one decision and no documents. The shared model needs to express both. |
| While a bid waits for Rules confirmation, should the dashboard count it in Rules or Draft? | On the observed run, the pending decision and the reported stage differed. The answer affects counts, Waiting and the place that opens from the front page. |
| What evidence does it take to pass a required check or finish a bid? | A missing required measurement could pass locally. The isolated submission decision could finish with all three personal confirmations clear. A visible refusal, a recorded exception and an unconditional declaration produce different audit records. |
| Which rules and documents can be changed after approval? | Mia already decided that human decisions need protection and that a human reviews AI-proposed rules. Still open are the exact override, whether a retained opinion is graded, how several volumes contribute evidence to one row, and whether final upload must match the exact approved PDF. |
| Which actions need a person, and which people can see the work? | Stage Manager assumes Mia alone for proposals, secure marks and reminders. A modular app with other owners needs policy for reassignment, access within a kind, trusted destinations, outside reviewers and notification recipients. |
| What evidence of model use may Bouncer retain or display? | The workshop asks when a document goes to a decision model, where it went, whether it was masked and what came back. Storing a copy of sent text, choosing its readers and setting retention have consequences beyond a receipt or a count. |
| What must survive restart, upgrade and restore? | Waits and recorded moves can survive worker restart. Recovering the exact proofs, rule versions, comments, approvals and audit records after losing a machine requires a broader restore contract. |
| Which deferred workflow will prove the shared design, and on what host? | A sample demonstrated execution. Selecting a real second workflow, its people and tools, and whether it runs locally or on a shared host determines what Bouncer must support next. |
