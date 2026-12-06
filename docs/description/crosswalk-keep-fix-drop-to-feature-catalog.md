# Crosswalk: `keep-fix-drop.md` (62 rows + 12 wishes + 6 questions) to `feature-catalog.md` (106 entries + 8 questions)

Reconciliation prepared on 5 December 2026 and updated with all eleven of Mia's architectural and scope decisions below.

---

## 0. Mia's Architectural & Scope Decisions Recorded in This Review (5 December 2026)

| # | Topic | Decision | Impact on Bouncer & Catalog |
|---|---|---|---|
| 1 | **`A19` · Central engine boundary** | **Strict boundary:** no AI, app/screen, external tools, or proposal words in the central engine; put proposals in their own module. | Reinstates the dropped `A19` invariant alongside `W-01`–`W-17`. Proposal rules, matrices, findings, and masks live strictly in the proposal module. |
| 2 | **`Q1` · Existing proposal tools** | **Rewrite the core proposal tools natively in Rust inside Bouncer** so there are no outside script/tool dependencies. | Reverses `keep-fix-drop.md`'s default assumption ("call as-is"). Replaces external wrappers for core proposal checks, matrices, writing rules, measurements, and privacy gating with native Rust crates in the proposal module. |
| 3 | **`Q4` vs. `A-06` · Record of what happened** | **One unified append-only record:** every state change, approval, and refusal is written once to one source of truth. | Resolves the `Q4` vs. `A-06` contradiction in favor of `Q4` (no split between workflow history and audit log, eliminating dual-store retry reconciliation and `Q5`'s 30-day history expiry risk). |
| 4 | **`Q2` + `H4` / `D-04` · AI blocking & GitHub checks** | **AI never blocks anywhere, and drop `D-04`:** model answers are advice only (no-answer goes to a person wait), and GitHub uses deterministic checks (`bouncer-judge`, `D-01`, `D-02`) plus Mia's manual merge only. | Settles `Q2`, confirms `H4`'s **Drop** recommendation (`D-04` dropped), and closes the open 4 December GitHub AI grading bot ambiguity. |
| 5 | **`Q6` / `O-05` · Made-up things outside tests** | **Strict no-fakes rule:** keep sample workflows strictly inside tests and drop the `seed` command completely. | Drops `O-05` (`seed` and shipped sample workflow) outside automated tests. |
| 6 | **`Q3` · Local Mac threat model** | **Guard against mistakes and sandboxed agents:** record who, when, why, and exact file hash; keep agent sandboxes off Mia's personal token; document honestly that local mode does not defend against hostile programs running as her Mac user. | Settles `Q3` and anchors the single-user local security model before multi-user hosting (`F-02`). |
| 7 | **`CQ2` / `P-02` · Stage during Rules wait** | **Count and show the bid in `Rules`** until `"The rules are right"` is confirmed (hold parts at `Rules` until confirmation succeeds). | Resolves the `P-02` dashboard/stage mismatch bug across tiles (`S-04`), counts (`O-01`), and `Waiting` (`O-02`). |
| 8 | **`W-09` + `B1`–`B3`, `B5`, `A16` · Human gates & hash-bound approvals** | **Shared-engine primitives + close `W-09` loophole (distinct reasoned override only) + hash-bind all rule locks, confirmations, and accepted findings** so changes expire them. | Restores `B1`–`B3` and `B5` as shared-engine capabilities, closes `W-09`'s optional-step bypass, and extends `A-08`'s hash-binding rule to locks, ticks, and accepted findings (`A16`/`W-13`). |
| 9 | **`P-07`, `P-13`, `P-14`, `P-26` · New optional proposal steps** | **Keep `P-14`** (table-of-contents check against PDF proof, fails on mismatch) and **`P-07`** (missing company facts gap report at Rules) in the first Rust proposal MVP; **defer `P-13`** (schedule figure) and **`P-26`** (post-submission worklog bundle). | Scopes the four new optional proposal steps for the native Rust proposal module. |
| 10 | **`I-02`, `I-03`, `I-04`, `O-09` · New privacy & model-safety items** | **Keep `I-02`** (exact fixed-question hash trust), **`I-03`** (non-retention check & persistent privacy stop), and **`O-09`** (first-real-call preview & explicit confirmation) in Bouncer's single native Rust privacy layer; **defer `I-04`** (anonymized reviewer packets) until outside reviewers (`F-04`/`F-07`). | Scopes Bouncer's unified Rust privacy layer for the first MVP. |
| 11 | **`Q5` & `S-01` · Finished items & navigation frame** | **Keep finished bids indefinitely** in the Finished list until Mia explicitly archives/removes them (`Q5`), and **carry forward `S-01`** (browser navigation frame + `Ctrl-K`/`Cmd-K`) as input for the later screen. | Closes `Q5` and accounts for all 10 genuinely new entries in `feature-catalog.md`. |

---

**Sources reconciled:**
- Earlier Round 2 feature sheet (62 rows `A1`–`H8` and 6 upfront questions, all blank): [keep-fix-drop.md](keep-fix-drop.md)
- Earlier Round 2 omitted wishes (`Wish 1`–`Wish 12`, from the Round 2 inventory's `capabilities.md`)
- New post-pause white-room behavior catalog (106 entries `P-01`–`F-13` and 8 closing questions): [feature-catalog.md](feature-catalog.md)
- Mia's 5 December feature decisions (pull requests 96 and 97): `HANDOFF.md` (kept in the main checkout on Mia's Mac)

---

## 1. Reconciliation Summary

Every row, wish, and entry on both sides is accounted for:

| Side | Count | Breakdown |
|---|---:|---|
| **Old baseline** (`keep-fix-drop.md` + Round 2 wishes) | **74 items + 6 questions** | 62 rows (`A1`–`H8`: 35 Keep, 26 Fix, 1 Drop — all unmarked), 12 omitted wishes (`Wish 1`–`Wish 12`), and 6 upfront questions (`Q1`–`Q6`). |
| **New catalog** (`feature-catalog.md`) | **106 entries + 8 questions** | **84** mapped from `A1`–`H8` + **12** mapped 1-to-1 from `Wish 1`–`Wish 12` + **10** genuinely **NEW** entries (`84 + 12 + 10 = 106`), plus 8 closing questions (`CQ1`–`CQ8`). |
| **Mia's 5 December decisions** (`HANDOFF.md` + this review) | **All 6 upfront questions + all 10 new entries + core rules decided** | Earlier 5 Dec (`HANDOFF.md`): `P-03`, `P-16`, `P-23`, `P-24`, `D-01`, `D-02`. Added in this review (11 decisions): `A19`, `Q1`–`Q6`, `CQ2`/`P-02`, `W-09` + `B1`–`B3`/`B5`/`A16`, `P-07`/`P-13`/`P-14`/`P-26`, `I-02`–`I-04`/`O-09`, and `S-01`. |

| New Catalog Group | Total | From `A1`–`H8` | From `Wish 1`–`12` | Genuinely `NEW` |
|---|---:|---:|---:|---:|
| `P-01`–`P-27` (Proposal lifecycle) | 27 | 22 | 0 | 5 |
| `I-01`–`I-04` (Proposal privacy tools) | 4 | 1 | 0 | 3 |
| `W-01`–`W-17` (Workflows, decisions & recovery) | 17 | 17 | 0 | 0 |
| `A-01`–`A-11` (Identity, permissions & privacy) | 11 | 11 | 0 | 0 |
| `O-01`–`O-11` (Finding work & operations) | 11 | 10 | 0 | 1 |
| `S-01`–`S-16` (Screen) | 16 | 15 | 0 | 1 |
| `D-01`–`D-07` (Developer-only tools) | 7 | 7 | 0 | 0 |
| `F-01`–`F-13` (Wishes & deferred work) | 13 | 1 (`F-03` from `H7`) | 12 | 0 |
| **Total** | **106** | **84** | **12** | **10** |

---

## 2. Critical Catches Before Retiring `keep-fix-drop.md`

If Bouncer switches to `feature-catalog.md` as its single feature list without carrying forward these items from `keep-fix-drop.md`, important rules and decisions would quietly disappear:

- **One core architectural rule (`A19`) was absent from `feature-catalog.md` — now reinstated by Mia's decision #1.** Keeping AI, the app, the screen, outside tools, and proposal words out of the central engine has no entry among the 106 catalog IDs and must live explicitly in Bouncer's architecture records.
- **Four of the 6 upfront questions (`Q1`, `Q2`, `Q4`, `Q6`) were absent from `feature-catalog.md`'s 8 closing questions — including a direct contradiction (`Q4` vs. `A-06`).** All six (`Q1`–`Q6`) are now settled in Section 0 above.
- **Four General (`G`) rows narrowed to Proposal (`P`) only (`B1`–`B3`, `B5`) and one new loophole (`W-09`) — now resolved by Mia's decision #8.** Rule locks, tamper checks, rule-change forms, confirmations, and hash-bound accepted findings (`A16`) belong in the shared engine, and ordinary optional-step switches can never turn off a human decision.
- **Other compressed details from `keep-fix-drop.md` to preserve in Bouncer:**
  - **`A6`:** Distinct meanings for `stopped` vs. `blocked`, plus a reasoned action to cancel/stop an item.
  - **`A10`:** A refused decision is judged before recording, writes no state change, and does not consume its retry key.
  - **`A14`:** A blocked item needs a structured reason, a named clearing owner, and late-count eligibility (`O-01` still excludes blocked items with no human wait from late counts).
  - **`E2`:** Fixed deterministic request validation order (host → route → token → scope → rate limit → schema → access → retry key → action refusals).
  - **`E10`:** Enforce "no second progress store" structurally rather than by table-name word search, plus block unsafe migrations.
  - **`F1` / `F2`:** Name the command `bouncer`, use predictable exit codes (0/1/2/3), single-line errors with no stack traces, no auto-retry, and a concise cap on the one-page workflow view.
  - **`H5` / `H8`:** One-command localhost-only startup, explicit AGPL ban, dated security checks, SHA-256 download verification, and non-root containers.

---

## 3. The 6 Upfront Questions (`Q1`–`Q6`) vs. the 8 Closing Questions (`CQ1`–`CQ8`)

For reference, `feature-catalog.md`'s 8 closing questions ([feature-catalog.md](feature-catalog.md#questions-that-change-the-rebuild)) are:
- **CQ1:** Which rules belong to every workflow?
- **CQ2:** While a bid waits for Rules confirmation, should the dashboard count it in Rules or Draft?
- **CQ3:** What evidence does it take to pass a required check or finish a bid?
- **CQ4:** Which rules and documents can be changed after approval?
- **CQ5:** Which actions need a person, and which people can see the work?
- **CQ6:** What evidence of model use may Bouncer retain or display?
- **CQ7:** What must survive restart, upgrade and restore?
- **CQ8:** Which deferred workflow will prove the shared design, and on what host?

| Old Question (`keep-fix-drop.md`) | Relevant New IDs | Overlap in `CQ1`–`CQ8` | Status as of 5 December | Resolution |
|---|---|---|---|---|
| **Q1 · Mia's older tools** (call ~20 tools as-is vs. rewrite?) | `W-03`, `P-04`–`P-07`, `P-10`, `P-12`–`P-16`, `P-18`, `P-19`, `P-22`, `P-23`, `P-25`–`P-27`, `I-01`–`I-04`, `A-08`, `A-09` | **None** | **DECIDED (5 Dec review):** Rewrite core proposal tools natively in Rust inside Bouncer (no outside script/tool dependencies). | Resolved — reversed `keep-fix-drop.md`'s old default. |
| **Q2 · What a model may hold up** (advisory only; no-answer → human wait; `H4`/`D-04`) | `P-16`, `P-17`, `P-18`, `P-22`, `W-16`, `D-04`, `S-12` | **Partial (`CQ3`)** | **DECIDED (5 Dec review):** AI never blocks anywhere (advice only; no-answer goes to a person wait); **drop `D-04`**; GitHub uses deterministic checks (`bouncer-judge`, `D-01`, `D-02`) + Mia's merge only. | Resolved — closes both `Q2` and the 4 Dec GitHub AI grading bot ambiguity. |
| **Q3 · What stands behind "a named person"** (local-machine threat model on your Mac) | `A-01`, `A-02`, `A-06`–`A-08`, `W-04`, `W-11`–`W-13`, `P-08`, `P-24`, `P-25` | **Adjacent (`CQ5`)** | **DECIDED (5 Dec review):** Guard against mistakes and sandboxed agents (who/when/why/hash; agent sandboxes off Mia's token; document local-Mac limit honestly). | Resolved. |
| **Q4 · One record of what happened** (unify workflow history, item events, and audit log) | `A-06`, `O-03`, `W-04`, `W-15`, `O-08` | **None** | **DECIDED (5 Dec review):** One unified append-only record (every state change, approval, and refusal written once to one source of truth). | Resolved — supersedes `A-06`'s split-log recommendation. |
| **Q5 · Finished work** (keep finished items listed past 30-day workflow-service expiry) | `W-06`, `O-01`–`O-03`, `O-08`, `S-06`, `P-25`, `P-26` | **Weak (`CQ7`)** | **DECIDED (5 Dec review):** Finished bids stay listed indefinitely in the unified record until Mia explicitly archives/removes them. | Resolved. |
| **Q6 · Made-up things outside tests** (keep sample in tests only; drop `seed`) | `O-05`, `O-04`, `W-01`, `A-10`, `O-09` | **None** | **DECIDED (5 Dec review):** Strict no-fakes rule — keep sample workflows strictly inside tests and drop `seed` (`O-05`) completely. | Resolved — `O-05` dropped outside tests. |

**Status of the 8 closing questions (`CQ1`–`CQ8`):**
- **Resolved:** `CQ2` (count/show in `Rules` until Rules confirmed), `CQ3` (via `P-16` and `P-24`, plus `Q2`/`D-04`; separate measurement-exception policy still open).
- **Substantially answered:** `CQ1` (strict pure engine via `A19`, with rule locks/confirmations/exceptions as shared primitives via `W-09`/`B1`–`B3`/`B5`/`A16`), `CQ4` (via `P-03`, `P-23`, `W-09`, and hash-bound locks/exceptions; multi-volume answers in `P-17` still open).
- **Still open for later stages:** `CQ5` (multi-user access/reassignment/reviewers), `CQ6` (model-use evidence retention/display), `CQ7` (full backup/restore contract including local bid files), and `CQ8` (which real second workflow proves the shared design and on what host).

---

## 4. All 10 Genuinely New Entries in `feature-catalog.md`

These 10 entries did not appear anywhere in the earlier 62 rows or 12 wishes:

| New ID | Title | Why It Was Absent Before | Status |
|---|---|---|---|
| **P-03** | Propose and review requirements | Added after Round 2; the earlier inventory stated no tool proposed rows. | **Decided 5 Dec — KEEP** ("2. Yes": kept AI opinion counts as graded requirement, source visible as model opinion) |
| **P-07** | Report missing company facts | Optional Rules-stage gaps check from the accepted workflow outline; absent from the earlier 62 rows. | **Decided 5 Dec — KEEP (first Rust MVP)** (missing company facts gap report at Rules) |
| **P-13** | Draw a schedule when the bid needs one | Optional schedule figure from the outline; absent from 62+12. | **Decided 5 Dec — DEFERRED** (until after core 6-stage flow works) |
| **P-14** | Check a contents page against the proof | Optional table-of-contents verification from the outline; absent from 62+12. | **Decided 5 Dec — KEEP (first Rust MVP)** (fails when mismatched against rendered PDF proof) |
| **P-26** | Produce the optional history bundle | Optional post-submission history bundle from the outline; absent from 62+12. | **Decided 5 Dec — DEFERRED** (until after core 6-stage flow works) |
| **I-02** | Trust an exact decision question | Surfaced from privacy tools: content-fingerprint allowlisting of fixed decision questions. | **Decided 5 Dec — KEEP (first MVP)** (in Bouncer's single native Rust privacy layer) |
| **I-03** | Withhold an answer when the destination cannot confirm non-retention | Surfaced from privacy tools: response-side retention check, withholding replies, and persistent workspace stop. | **Decided 5 Dec — KEEP (first MVP)** (in Bouncer's single native Rust privacy layer) |
| **I-04** | Prepare separate, anonymized reviewer packets | Surfaced from grading tools: consistent name aliasing ("Person A"), private lookup table, and contact stripping. | **Decided 5 Dec — DEFERRED** (until outside reviewers in `F-04`/`F-07`) |
| **O-09** | Preview and authorize a first model run | Added after Round 2: isolated first-real-call dry run, empty-stack check, and literal confirmation gate. | **Decided 5 Dec — KEEP (first MVP)** (in Bouncer's single native Rust privacy layer) |
| **S-01** | Find a place by name | Built after Round 2 in the browser frame: top navigation, `Ctrl-K`/`Cmd-K` command palette, routing, and 404 return link. | **Decided 5 Dec — KEEP** (carry forward as input for later Bouncer screen) |

*(Six additional entries appeared in the full prose of the earlier inventory's `capabilities.md` but were invisible in `keep-fix-drop.md`'s 1-line summary table: `P-19`, `I-01`, `O-11`, `S-05`, `S-07`, and `S-16`.)*

---

## 5. Forward Crosswalk: All 62 Rows of `keep-fix-drop.md` (`A1`–`H8`)

### Section A · Moving work through stages (`A1`–`A20`, all Scope G)

| Old ID & Summary | Old State & Rec | Mapped New ID(s) | New Evidence Status | Status Delta & Key Notes |
|---|---|---|---|---|
| **A1** · Workflow definition file & version pinning | Tested; marks & versions Design · **Keep** | **`W-01`**, **`W-17`** *(sec: `W-09`)* | `W-01`, `W-17`, `W-09`: Works in isolation | **Upgraded & split.** Marks and version pinning across restarts now work in isolation (`W-17`). Open: whether to ever allow explicit in-flight migration. |
| **A2** · Start item & run auto steps to first wait | Tested · **Keep** | **`W-02`** *(sec: `W-03`, `P-01`)* | `W-02`, `W-03`, `P-01`: Works through the app | **Confirmed.** Old Keep stands. |
| **A3** · Run outside command as step & record outputs | Tested; file recording Design · **Fix** (3-way status, exit-code map, path+hash) | **`W-03`** *(sec: `A-11`, `O-03`, `P-07`)* | `W-03`: Works through the app; `A-11`: Works in isolation; `P-07`: Impl. unverified | **Upgraded; Fix still needed** for any external command step (core proposal tools move to native Rust per `Q1`). |
| **A4** · Hold at human wait until named person decides | Tested · **Keep** | **`W-04`** *(sec: `O-04`)* | `W-04`, `O-04`: Works through the app | **Confirmed.** Keep explicit refusal-check order in Bouncer. |
| **A5** · Route by answer or hand wait to another person | Tested; handing on Model · **Keep** | **`W-04`**, **`W-05`** | `W-04`: Works through the app; `W-05`: Works in isolation | **Upgraded & split.** Reassignment works in isolation (`W-05`). |
| **A6** · Read current state of one item | Tested; newer fields Model · **Fix** (distinct stopped vs. blocked; add cancel/stop action) | **`O-03`** *(sec: `W-02`, `O-01`, `P-02`)* | `O-03`: Works through the app (sample) / isolation (findings) | **Fix still needed.** Still no action to cancel/stop an item with a reason. `P-02` Rules-vs-Draft bug settled by `CQ2`. |
| **A7** · Count items per stage with totals & timestamp | Tested; waiting/late/finished Model · **Keep** | **`O-01`** *(sec: `W-17`, `S-04`)* | `O-01`: Works through the app; `S-04`: Design only | **Upgraded.** Waiting, late, finished, and occupied retired stages (`W-17`) work through app. |
| **A8** · Filter/list items & open waits oldest first | Model · **Keep** | **`O-02`** *(sec: `S-05`, `S-06`)* | `O-02`: Works through the app; `S-05`/`S-06`: Design only | **Upgraded.** Finished items retained indefinitely per `Q5`. |
| **A9** · Keep history of every move | Model · **Fix** (one record, not three — `Q4`) | **`O-03`** *(sec: `A-06`, `P-26`)* | `O-03`, `A-06`: Works through the app | **DECIDED 5 Dec (`Q4`).** Unified into one append-only record. |
| **A10** · Refuse invalid request and change nothing | Tested for decisions · **Fix** (no state change + one record logs refusal — `Q4`) | **`A-06`** *(sec: `W-04`, `A-03`, `O-07`)* | `A-06`, `W-04`, `O-07`: Works through the app | **DECIDED 5 Dec (`Q4`).** One unified record logs refusals with zero state change; preserve non-consumption of retry key. |
| **A11** · Idempotent retries via retry key | Tested · **Fix** (store keys in one place, not two) | **`W-15`** *(sec: `O-04`)* | `W-15`: Works through the app (hist); `O-04`: Works through the app | **Simplified by `Q4`.** Unified append-only store keeps retry keys in one place. |
| **A12** · Persist waits of weeks & restarts | Tested in part · **Keep** | **`W-06`** *(sec: `W-17`, `O-10`)* | `W-06`, `W-17`: Works in isolation; `O-10`: Design only | **Clarified.** 30-day simulated wait and restart work in isolation; backup restore (`O-10`) stays Design only. |
| **A13** · Independent parts; earliest required stage | Unproven · **Keep** | **`W-08`**, **`P-02`** *(sec: `P-21`)* | `W-08`: Works in isolation; `P-02`: Works through app (1 doc) / isolation (multi) | **Upgraded & split; `CQ2` settled.** Hold parts at `Rules` until Rules confirmed. Open: multi-volume matrix reconciliation (`P-17`). |
| **A14** · Report blocked state, cause & clearing actions | Tested for failed script · **Fix** (name waiting person & allow going late) | **`W-10`**, **`W-14`**, **`P-11`** *(sec: `O-01`, `O-03`, `P-01`, `S-04`)* | `W-10`, `W-14`: Works in isolation; `P-11`: Works through app (hist) / isolation | **Split; Fix confirmed needed.** `O-01` still excludes blocked items with no human wait from `late`. Preserve structured clearing actions. |
| **A15** · Auto-return on first check failure; stop on repeat | Model · **Fix** (checker defines "same problem", not engine — `Q2`) | **`W-10`** *(sec: `P-10`, `P-16`)* | `W-10`: Works in isolation; `P-10`/`P-16`: Works through app (hist loops) | **Upgraded; Fix still needed.** Workflow/checker owns problem identity. Touched by 5 Dec `P-16` decision. |
| **A16** · Reasoned exceptions (send back, go on, accept, rerun) | Model · **Fix** (bind exceptions to exact text/file hash) | **`W-11`–`W-14`**, **`P-11`** *(sec: `S-11`)* | `W-11`–`W-14`: Works in isolation; `P-11`: Works through app (hist) / isolation | **DECIDED 5 Dec (#8).** Shared-engine primitives, hash-bound so changes expire accepted findings. |
| **A17** · Setup / required / optional step marks & switches | Model · **Keep** | **`W-09`** *(sec: `P-07`, `P-13`, `P-14`, `P-18`, `P-26`, `P-27`)* | `W-09`: Works in isolation (override Design only) | **DECIDED 5 Dec — FIX (#8).** Close `W-09` loophole; only a distinct reasoned override can bypass a human decision. |
| **A18** · Due date, late flag & single reminder | Unproven / Model / Design · **Fix** (separate per-wait deadline apart from close date) | **`W-07`**, **`P-27`** *(sec: `W-02`, `O-01`, `O-02`)* | `W-07`, `P-27`: Works in isolation (live send unverified) | **Upgraded & split; Fix still needed.** Still fires only after bid close date; 2-day reading reminder open. |
| **A19** · Zero AI / app / screen / tool coupling in engine | Tested · **Fix** (also keep proposal words out of engine) | **REINSTATED (#1)** *(was absent from catalog; adjacent: `W-01`, `W-16`, `A-10`, `D-07`, `O-08`)* | *(Architectural invariant)* | **DECIDED 5 Dec (#1).** Strict boundary: no AI, app/screen, external tools, or proposal words in the central engine. |
| **A20** · Extensible steps, actions & assignees without engine edits | Unproven · **Keep** | **`D-07`** *(sec: `W-01`)* | `D-07`, `W-01`: Works in isolation | **Upgraded & moved to `D-*`.** Step and action extensions work without touching engine files. |

### Section B · The rules of an item (`B1`–`B5`)

| Old ID & Summary | Old State, Scope & Rec | Mapped New ID(s) | New Evidence Status | Status Delta & Key Notes |
|---|---|---|---|---|
| **B1** · Lock rules with file hashes; no AI writes before lock | Model (G) · **Fix** (write-isolate locked rules, don't just detect edits later) | **`P-08`** *(sec: `P-09`, `S-09`)* | `P-08`: Works through app (first confirm) / isolation (changes) | **DECIDED 5 Dec (#8).** Restored as shared-engine hash-bound lock primitive. |
| **B2** · Notice out-of-band edit to rules file & block | Model (G) · **Keep** | **`P-08`** *(sec: `P-05`)* | `P-08`: Works in isolation | **DECIDED 5 Dec (#8).** Restored as shared-engine tamper check. |
| **B3** · Change rules via one form; mark old results stale | Model (G) · **Fix** (changeable items come from kind definition, not proposal words) | **`P-08`** *(sec: `O-03`, `O-04`, `S-09`)* | `P-08`: Works in isolation; `S-09`: Design only | **DECIDED 5 Dec (#8).** Restored as shared-engine versioned rule-change primitive. |
| **B4** · Requirements matrix: build, verify, answer, precedence | Model / tool built (P) · **Fix** (generalize rows register; bid rows are data — `Q1`, `Q2`) | **`P-04`**, **`P-05`**, **`P-17`**, **`P-22`** *(+ new `P-03`; sec: `P-16`, `S-09`)* | `P-04`, `P-05`: Works through app; `P-17`, `P-22`: Works through app (hist); `P-03`: Test model / Design | **Updated 5 Dec.** `P-03` (kept AI opinion counts as graded), `P-16` (missing measurement blocks), native Rust per `Q1`. Multi-volume reconciliation (`P-17`) still open. |
| **B5** · List human-only confirmations & record ticks | Model (G) · **Fix** (bind ticks to version hash; definition says if missing tick blocks) | **`P-24`** *(sec: `S-15`, `O-04`)* | `P-24`: Works through app (hist) / isolation (bug: finishes with 3 clear ticks) | **DECIDED 5 Dec (`P-23`/`P-24` + #8).** Shared-engine hash-bound confirmations; require all 3 personal ticks before submission. |

### Section C · The proposal workflow (`C1`–`C9`)

| Old ID & Summary | Old State, Scope & Rec | Mapped New ID(s) | New Evidence Status | Status Delta & Key Notes |
|---|---|---|---|---|
| **C1** · Six-stage bid flow (Rules → Submit) | Design (P) · **Keep** | **Decomposed across `P-01`–`P-27`** *(sec: `W-01`)* | Mixed: fresh probe reached Grader; hist wiring ran all 6 stages w/ stand-in model | **Major advance & explosion (1→27).** Core proposal tools rewritten natively in Rust (`Q1`); `P-07` & `P-14` kept, `P-13` & `P-26` deferred. |
| **C2** · Model writes draft (prompt in, text out, no tools) | Design; plumbing Tested (G/P) · **Fix** (specify prompt builder; `Q2` on decline) | **`P-09`**, **`W-16`** *(sec: `P-06`, `O-09`)* | `P-09`: Works through app (plumbing) / Test model (authorship); `W-16`: Test model only | **Advanced.** Prompt composition works; model decline routes to a person wait per `Q2`. |
| **C3** · Run writing check on draft | Design (P) · **Keep** (open: lasting problem ID for `A15`) | **`P-10`**, **`P-06`** *(sec: `W-10`, `P-11`)* | `P-10`: Works through app (pass; hist loop); `P-06`: Works through app | **Advanced.** Native Rust linter in proposal module (`Q1`); same problem = same rule + same place on preceding run. |
| **C4** · Build PDF with letterhead & measure limits | Design (P) · **Fix** (4 separate steps with exit codes, not shell coupling) | **`P-12`**, **`P-15`**, **`P-16`** *(+ new `P-13`, `P-14`)* | `P-12`/`P-15`/`P-16`: Works through app (hist; fresh probe hit missing Word document-building library); `P-16`: bug in isolation | **Updated 5 Dec.** `P-16` (missing measurement blocks), `P-14` kept, `P-13` deferred; core tools rewritten natively in Rust (`Q1`). |
| **C5** · Ask decision model fixed questions (advisory; disclose sends) | Design (G/P) · **Keep** | **`P-18`** *(+ new `I-02`, `I-03`; sec: `S-12`)* | `P-18`: Impl. unverified; `I-02`/`I-03`: Works in isolation; `S-12`: Design only | **Updated 5 Dec.** Advisory only per `Q2` (no-answer routes to person wait); `I-02`/`I-03` kept in native Rust privacy layer. "Unsure" band & `CQ6` open. |
| **C6** · Show check findings for one draft of one document | Model (G/P) · **Fix** (findings belong to checks, not engine) | **`O-03`**, **`P-17`** *(sec: `S-11`, `S-12`)* | `O-03`: Works in isolation (findings); `P-17`: Works through app (hist); UI Design only | **Aligned with `A19`.** Findings belong in proposal/check module, not central engine. |
| **C7** · Read draft, pin comments, send as one batch | Design; store Tested apart (G/P) · **Keep** | **`P-19`**, **`P-20`**, **`P-21`**, **`S-13`**, **`S-14`** | `P-19`–`P-21`: Works through app (hist); `S-13`: Works in isolation (prototype) / Design; `S-14`: Design only | **Advanced on API/workflow; UI still Design.** Fix `P-20`'s unverified older-unsent-note edge case on comment-free new drafts. |
| **C8** · Check upload files, record ticks, mark submitted, read-only | Design (P) · **Keep** | **`P-22`**, **`P-23`**, **`P-24`**, **`P-25`** *(+ new `P-26`; sec: `S-15`, `S-06`)* | `P-22`–`P-25`: Works through app (hist); `P-24` bug in isolation; `P-25` full guard unverified | **Updated 5 Dec.** `P-23` bound to exact approved PDF bytes; `P-24` requires all 3 ticks; `P-26` deferred. |
| **C9** · Serve step-written file by ID only while hash matches | Unproven (G) · **Keep** | **`A-11`** | `A-11`: Works in isolation | **Upgraded & moved to `A-*`.** Modules should declare allowed artifact types beyond the 4 browser formats. |

### Section D · Models and privacy (`D1`–`D5`, all Scope G)

| Old ID & Summary | Old State & Rec | Mapped New ID(s) | New Evidence Status | Status Delta & Key Notes |
|---|---|---|---|---|
| **D1** · Reach any model via named profile (no vendor in step) | Tested apart, stand-in only · **Keep** | **`W-16`** *(sec: `A-10`, `O-09`)* | `W-16`, `O-09`: Test model only | **Unchanged.** Still zero live provider calls; `O-09` kept in native Rust privacy layer. |
| **D2** · Fail-closed privacy gate: secure mark or approved mask | Tested apart · **Fix** (one guard in one place, not 3 tools via env vars) | **`A-09`** *(+ `I-01`–`I-04`; sec: `P-18`, `F-13`)* | `A-09`: Test model only; `I-01`–`I-04`: Works in isolation | **Aligned with `Q1` & #10.** Consolidate into Bouncer's single native Rust privacy layer (`I-02`, `I-03`, `O-09` kept; `I-04` deferred). |
| **D3** · Only first admin marks a model secure | Tested apart · **Keep** | **`A-07`** *(sec: `S-16`, `O-09`)* | `A-07`: Works in isolation; `S-16`: Design only | **Strengthened.** Mark binds to exact `(provider, model, endpoint)`. |
| **D4** · First admin approves bid mask by hash | Tested apart · **Keep** (gold pattern for `A16`, `B1`, `B5`) | **`A-08`** *(sec: `I-01`, `A-09`)* | `A-08`: Works in isolation (UI Design only) | **Adopted broadly (#8).** Pattern extended to rule locks, confirmations, and accepted findings. |
| **D5** · Keep model keys out of every record, log & error | Tested · **Keep** | **`A-10`** | `A-10`: Works in isolation | **Clarified.** Key values stay worker-only; stand-in refused outside tests. |

### Section E · The door, people and the record (`E1`–`E10`, all Scope G)

| Old ID & Summary | Old State & Rec | Mapped New ID(s) | New Evidence Status | Status Delta & Key Notes |
|---|---|---|---|---|
| **E1** · One door, written before code, drift-tested | Tested · **Fix** (remove proposal & build-plan words from interface) | **`O-04`**, **`D-05`** *(sec: `F-08`)* | `O-04`: Works through app; `D-05`: Works in isolation | **Split; Fix still needed.** Keep proposal words and developer build commands out of the generic core interface (`A19`). |
| **E2** · One request check chain & uniform error shape/hint | Tested for 6 checks · **Keep** | **`O-07`** *(sec: `A-03`, `D-05`)* | `O-07`: Works through app | **Confirmed, with omission.** Preserve the fixed 9-step validation chain order in Bouncer. |
| **E3** · Local sign-in via user-readable token file | Tested · **Keep** (`Q3`) | **`A-01`** | `A-01`: Works through app | **Confirmed (`Q3` settled).** Rotates on restart; host-restricted; agent sandboxes kept off Mia's token. |
| **E4** · Google sign-in limited to Mia's address | Design · **Keep** (not needed while local-only) | **`A-02`** *(sec: `F-02`, `F-10`)* | `A-02`: Works in isolation (test issuer); live Google unverified; sign-out Design only | **Upgraded.** Deferred until hosted rollout (`F-02`). |
| **E5** · Scoped API tokens (shown once, hashed) | Tested apart · **Keep** | **`A-05`** *(sec: `O-04`, `F-11`)* | `A-05`: Works through app (hist joined tests) | **Upgraded.** Joined to app and CLI. |
| **E6** · Three roles & one access decision; hidden looks absent | Tested apart · **Fix** (unify role check & wait-assignee check; Mia hasn't ruled on 3 roles) | **`A-03`** *(sec: `W-04`, `F-10`)* | `A-03`: Works through app (hist joined tests) | **Upgraded; Fix still needed.** Unify role and wait-assignee checks; 3 roles still open (`CQ5`). |
| **E7** · Admin grants roles & deactivates people | Tested apart · **Keep** (open: deactivated person's open waits) | **`A-04`** *(sec: `O-04`, `F-11`)* | `A-04`: Works through app (hist joined tests) | **Upgraded.** Open waits of a deactivated person remain open (`CQ5`). |
| **E8** · Immutable audit log committed with each change | Tested apart · **Fix** (unified `Q4` record, tamper-isolated) | **`A-06`** *(sec: `W-15`)* | `A-06`: Works through app | **DECIDED 5 Dec (`Q4`).** Unified append-only record replaces split workflow history + audit log. |
| **E9** · Per-person rate limits & plain unavailable failures | Tested · **Keep** | **`O-07`**, **`O-11`** | `O-07`: Works through app; `O-11`: Works in isolation / Design | **Confirmed.** Keep 64 KiB request-body limit too. |
| **E10** · Keep no second record of progress | Tested · **Fix** (structural guard, not name search; resolve `Q5`) | **`O-08`** *(sec: `O-01`, `W-06`)* | `O-08`: Works through app (hist) | **Simplified by `Q4` & `Q5`.** One unified append-only record eliminates duplicate progress tables and 30-day finished-item expiry. |

### Section F · The command (`F1`–`F2`, all Scope G)

| Old ID & Summary | Old State & Rec | Mapped New ID(s) | New Evidence Status | Status Delta & Key Notes |
|---|---|---|---|---|
| **F1** · CLI for start, decide, counts, whoami; 4 exit codes | Tested · **Fix** (rename command to `bouncer`) | **`O-04`** | `O-04`: Works through app | **Confirmed & expanded; Fix still needed.** Name the CLI `bouncer`; keep 4 exit codes and no-auto-retry rule. |
| **F2** · Planned commands: waiting, stages, seed, people, tokens | Design · **Fix** (drop `seed` per `Q6`; keep rest) | **`O-04`**, **`O-05`**, **`O-06`** *(sec: `A-04`, `A-05`, `O-02`)* | `O-04`, `O-05`: Works through app; `O-06`: Works in isolation | **DECIDED 5 Dec (`Q6`).** Drop `O-05` (`seed` and shipped sample); keep the other commands. |

### Section G · The screen (`G1`–`G3`)

| Old ID & Summary | Old State, Scope & Rec | Mapped New ID(s) | New Evidence Status | Status Delta & Key Notes |
|---|---|---|---|---|
| **G1** · Front page: stage tiles, counts, blocked sign, finished list | Design (G/P) · **Keep** | **`S-04`**, **`S-05`**, **`S-06`** *(+ new `S-01`)* | `S-01`: Works through app (hist empty nav frame); `S-04`–`S-06`: Design only | **Updated 5 Dec.** `S-01` kept; `CQ2` fixes Rules-wait tile; `Q5` keeps Finished list indefinitely. |
| **G2** · Page for one bid + each stage (+ 2 dialogs) | Design (P) · **Keep** | **`S-07`–`S-16`** (10 entries) | `S-07`–`S-12`, `S-14`–`S-16`: Design only; `S-13`: Works in isolation (prototype) / Design | **Decomposed (1→10).** `S-09` reflects `P-03`; `S-15` reflects `P-24`'s 3-tick rule. |
| **G3** · Page rules: 4 states, 1 per pattern, keyboard, phone | Design (G) · **Keep** | **`S-02`**, **`S-03`** *(sec: `S-01`)* | `S-02`: Works through app (frame, hist) / isolation (specimen); `S-03`: isolation / Design | **Advanced.** Frame and specimen approved 4 Dec; Bouncer already carries `docs/ui-design-rules.md`. |

### Section H · Proof, and running it (`H1`–`H8`, all Scope G)

| Old ID & Summary | Old State & Rec | Mapped New ID(s) | New Evidence Status | Status Delta & Comparison to Existing Bouncer Tooling |
|---|---|---|---|---|
| **H1** · Grade code against locked requirements list | Tested · **Fix** (reject assertion-free tests; lock outside builder write reach) | **`D-01`** *(sec: `O-04`)* | `D-01`: Works in isolation (hist full grade) | **DECIDED 5 Dec ("1. Yes": whole-engine grade).** `bouncer-judge` solves external lock isolation; whole-engine grader + assertion-strength check still need issue plans. |
| **H2** · Log each red and green of a test | Tested · **Keep** (already in Bouncer) | **`D-03`** | `D-03`: Works in isolation (hist logs) | **Already in Bouncer** via `just red`, `just green`, and the `redgreen` step in `bouncer-judge`. |
| **H3** · Check a round of work with 7 fixed checks | Tested · **Keep** (done by `bouncer-judge` + `ci.sh`) | **`D-02`**, **`D-05`** | `D-02`, `D-05`: Works in isolation | **DECIDED 5 Dec ("1. Yes": multi-builder round review).** Single-PR checks live in `bouncer-judge`; multi-builder cross-slice ownership & grade non-regression still need issue plans. |
| **H4** · Ask decision model whether plan part is complete | Tested · **Drop** *(only Drop in all 62 rows!)* | **`D-04`** | `D-04`: Works in isolation (hist runs) | **DECIDED 5 Dec — DROPPED.** Confirmed per `Q2`: AI never blocks anywhere; GitHub uses deterministic checks (`bouncer-judge`, `D-01`, `D-02`) plus Mia's manual merge only. |
| **H5** · Run whole stack on one machine, localhost-only (+ sample) | Tested, not on Mac · **Keep** (`Q6` for sample) | **`O-08`** *(sec: `O-05`, `A-01`, `O-11`)* | `O-08`: Works through app (hist) | **Updated 5 Dec.** Sample workflow stays inside tests only (`Q6`). |
| **H6** · Plan backup and restore with runbook | Design · **Fix** (include folder of bid files in backup) | **`O-10`** | `O-10`: Design only | **Unchanged; Fix confirmed** (include bid folders; `CQ7`). |
| **H7** · Carry Nebari pack files, switched off | Tested, files only · **Keep** | **`D-06`** (static pack) + **`F-03`** (live rollout) | `D-06`: Works in isolation / Wished; `F-03`: Wished/deferred | **Cleanly split.** Moving deferred live cluster deployment into `F-03` accounts for the 13th `F` entry. |
| **H8** · Check every dependency before adding; pin downloads | Tested · **Keep** (partly in `deny.toml`) | **`D-06`** *(sec: `O-11`)* | `D-06`: Works in isolation | **Merged with `H7` static checks.** Partly in Bouncer (`deny.toml`, SHA-pinned actions, `zizmor`); keep explicit AGPL ban and SHA-256 download check. |

---

## 6. Wishes Crosswalk: All 12 Original Wishes + `H7` → `F-01`–`F-13`

Zero original wishes were dropped. Every wish from the Round 2 inventory's `capabilities.md` maps 1-to-1, plus `F-03` split from `H7`:

| Old Origin | Old Description | New ID | New Title |
|---|---|---|---|
| **Wish 1** | Second, different workflow on same engine (conference approval, D5.a) | **`F-01`** | Prove a second real workflow |
| **Wish 6** | Hosted box other people can reach, with Google sign-in | **`F-02`** | Invite others to a hosted installation |
| **From `H7`** | Deferred live Nebari cluster rollout (split from static pack check `D-06`) | **`F-03`** | Install the app as a cluster package |
| **Wish 4** | Google Docs for other readers commenting on a draft | **`F-04`** | Let other readers review a Google document |
| **Wish 2** | Screen for fact library and past performance (manual + AI) | **`F-05`** | Maintain facts and past performance through a screen |
| **Wish 3** | Submitting a bid from inside the tool | **`F-06`** | Submit through the app |
| **Wish 5** | Tracking other people's answers, portal record, and outside reviews | **`F-07`** | Track other people's obligations, reviews and portal readiness |
| **Wish 7** | Tool server for AI agents (MCP) over same interface | **`F-08`** | Expose actions to agent clients through MCP |
| **Wish 8** | Dry run of any request that changes something | **`F-09`** | Preview a change without applying it |
| **Wish 9** | Roles taken from an outside sign-in's groups | **`F-10`** | Inherit access from Nebari groups |
| **Wish 10** | Screens for people, roles and tokens | **`F-11`** | Manage people, roles and tokens from the screen |
| **Wish 11** | Model step that uses tools over several turns | **`F-12`** | Allow multi-turn AI work with tools |
| **Wish 12** | Lighter mask keeping public solicitation wording | **`F-13`** | Retain public solicitation words in a lighter mask |

---

## 7. Complete Reverse-Coverage Table: All 106 Entries (`P-01`–`F-13`)

Every entry in [feature-catalog.md](feature-catalog.md) mapped back to its origin (`30` 1:1 matches + `48` splits + `9` merges + `9` moves + `10` genuinely new = **106**).

### Proposals (`P-01`–`P-27`) and Proposal Privacy Tools (`I-01`–`I-04`)

| New ID | Title | Origin | Relation | Decision Status |
|---|---|---|---|---|
| `P-01` | Start after the go decision | `C1` (`A2`, `A17`) | Split | Unmarked (`C1` Keep) |
| `P-02` | Track each required document | `A13` (`C1`) | Split | **Decided 5 Dec** (hold parts at `Rules` until Rules confirmed per `CQ2`) |
| `P-03` | Propose and review requirements | **NEW** | **NEW** | **Decided 5 Dec — KEEP** (kept AI opinion counts as graded) |
| `P-04` | Build this bid's requirements matrix | `B4` | Split | Unmarked (`B4` Fix; native Rust per `Q1`) |
| `P-05` | Verify the matrix and its quotations | `B4` | Split | Unmarked (`B4` Fix; native Rust per `Q1`) |
| `P-06` | Apply house and bid-specific writing rules | `C2`, `C3` | Split | Unmarked (`C2` Fix, `C3` Keep; native Rust per `Q1`) |
| `P-07` | Report missing company facts | **NEW** | **NEW** | **Decided 5 Dec — KEEP (first Rust MVP)** |
| `P-08` | Confirm, change and recheck the rules | `B1`, `B2`, `B3` | Merged | **Decided 5 Dec** (shared-engine hash-bound lock primitive) |
| `P-09` | Write and preserve each revision | `C2` | Split | Unmarked (`C2` Fix) |
| `P-10` | Run a repeatable writing check | `C3` (`A15`) | 1:1 | Unmarked (`C3` Keep, `A15` Fix; native Rust per `Q1`) |
| `P-11` | Resolve a blocked check | `A16` | Split | **Decided 5 Dec** (hash-bound accepted findings per `A16`) |
| `P-12` | Build editable and proof copies | `C4` | Split | Unmarked (`C4` Fix; native Rust per `Q1`) |
| `P-13` | Draw a schedule when the bid needs one | **NEW** | **NEW** | **Decided 5 Dec — DEFERRED** (after core 6-stage flow) |
| `P-14` | Check a contents page against the proof | **NEW** | **NEW** | **Decided 5 Dec — KEEP (first Rust MVP)** (fails on mismatch) |
| `P-15` | Brand the actual upload PDF | `C4` | Split | Unmarked (`C4` Fix; native Rust per `Q1`) |
| `P-16` | Measure required limits and separate the score | `C4` (`A15`, `C5`) | Split | **Decided 5 Dec** (missing required measurement blocks; native Rust per `Q1`) |
| `P-17` | Answer rows with traceable evidence | `B4` | Split | Unmarked (`B4` Fix; multi-volume open) |
| `P-18` | Ask the optional decision model | `C5` | 1:1 | Unmarked (`C5` Keep; advisory only per `Q2`; "Unsure" band open) |
| `P-19` | Locate sections and compare revisions | `C7` | Split | Unmarked (`C7` Keep) |
| `P-20` | Pin comments and send a batch to the next draft | `C7` | Split | Unmarked (`C7` Keep) |
| `P-21` | Accept individual documents | `C7`, `A13` | Split | Unmarked (`C7`/`A13` Keep) |
| `P-22` | Check that every requirement has an answer | `B4`, `C8` | Split | Unmarked (`B4` Fix, `C8` Keep) |
| `P-23` | Recheck the upload set immediately before filing | `C8` | Split | **Decided 5 Dec** (bind upload to exact approved PDF) |
| `P-24` | Record human confirmations and submission | `B5`, `C8` | Merged | **Decided 5 Dec** (shared-engine hash-bound confirmations; require all 3 ticks) |
| `P-25` | Protect the submitted folder | `C8` | Split | Unmarked (`C8` Keep) |
| `P-26` | Produce the optional history bundle | **NEW** | **NEW** | **Decided 5 Dec — DEFERRED** (after core 6-stage flow) |
| `P-27` | Enable reminders for a proposal | `A18` | Split | Unmarked (`A18` Fix) |
| `I-01` | Prepare and preview a bid's mask locally | `D2`, `D4` | Split | Unmarked (`D2` Fix, `D4` Keep; unified Rust privacy layer per `Q1`) |
| `I-02` | Trust an exact decision question | **NEW** | **NEW** | **Decided 5 Dec — KEEP (first MVP)** (unified Rust privacy layer) |
| `I-03` | Withhold an answer when destination cannot confirm non-retention | **NEW** | **NEW** | **Decided 5 Dec — KEEP (first MVP)** (unified Rust privacy layer) |
| `I-04` | Prepare separate, anonymized reviewer packets | **NEW** | **NEW** | **Decided 5 Dec — DEFERRED** (until outside reviewers) |

### Shared Workflows (`W-01`–`W-17`), Access & Privacy (`A-01`–`A-11`), Operations (`O-01`–`O-11`)

| New ID | Title | Origin | Relation | Decision Status |
|---|---|---|---|---|
| `W-01` | Describe a kind of work | `A1` | Split | Unmarked (`A1` Keep) |
| `W-02` | Start and identify an item | `A2` | 1:1 | Unmarked (`A2` Keep) |
| `W-03` | Run a tool and pass its outputs on | `A3` | 1:1 | Unmarked (`A3` Fix) |
| `W-04` | Ask one named person for a decision | `A4`, `A5`, `A10` | Merged | Unmarked (`A4`/`A5` Keep, `A10` Fix) |
| `W-05` | Hand an open decision to someone else | `A5` | Split | Unmarked (`A5` Keep) |
| `W-06` | Keep a wait across time and restarts | `A12` | 1:1 | Unmarked (`A12` Keep) |
| `W-07` | Remind once when a decision is overdue | `A18` | Split | Unmarked (`A18` Fix) |
| `W-08` | Move parts independently | `A13` | Split | Unmarked (`A13` Keep) |
| `W-09` | Choose the steps that run | `A17` | 1:1 | **Decided 5 Dec — FIX** (close loophole; distinct reasoned override only for human decisions) |
| `W-10` | Route a failed required check | `A15` (`A14`) | 1:1 | Unmarked (`A15` Fix) |
| `W-11` | Send work back with a reason | `A16` | Split | **Decided 5 Dec** (shared-engine primitive) |
| `W-12` | Go on past a failed check | `A16` (`A14`) | Split | **Decided 5 Dec** (shared-engine hash-bound primitive) |
| `W-13` | Accept one finding | `A16` | Split | **Decided 5 Dec** (shared-engine hash-bound primitive; expires on change) |
| `W-14` | Retry work after a repair | `A16` (`A14`) | Split | Unmarked (`A16` Fix) |
| `W-15` | Retry a write without doing it twice | `A11` (`E8`) | 1:1 | Unmarked (`A11` Fix; simplified by `Q4`) |
| `W-16` | Run a model step and route its failure | `D1`, `C2` | Merged | Unmarked (`D1` Keep, `C2` Fix; advisory only per `Q2`) |
| `W-17` | Keep an open item on its original workflow | `A1` (`A7`) | Split | Unmarked (`A1` Keep) |
| `A-01` | Local sign-in and identity | `E3` | 1:1 | **Decided 5 Dec** (local-Mac posture per `Q3`) |
| `A-02` | Browser sign-in and sessions | `E4` | 1:1 | Unmarked (`E4` Keep) |
| `A-03` | Limit what each person can see and do | `E6` | 1:1 | Unmarked (`E6` Fix) |
| `A-04` | Grant roles and deactivate a person | `E7` | 1:1 | Unmarked (`E7` Keep) |
| `A-05` | Issue and revoke scoped API tokens | `E5` | 1:1 | Unmarked (`E5` Keep) |
| `A-06` | Audit writes and refusals | `E8` (`A10`) | 1:1 | **Decided 5 Dec** (one unified append-only record per `Q4`, no separate workflow history vs. audit log) |
| `A-07` | Mark an exact model destination secure | `D3` | 1:1 | Unmarked (`D3` Keep) |
| `A-08` | Approve the exact privacy mask for one item | `D4` | 1:1 | Unmarked (`D4` Keep) |
| `A-09` | Mask before sending and restore the reply | `D2` | 1:1 | Unmarked (`D2` Fix; unified Rust privacy layer per `Q1`) |
| `A-10` | Keep model credentials in the model worker | `D5` (`D1`) | 1:1 | Unmarked (`D5` Keep) |
| `A-11` | Read only the recorded file from the item | `C9` | Moved | Unmarked (`C9` Keep) |
| `O-01` | Count open, blocked, waiting and finished work | `A7` | Moved | Unmarked (`A7` Keep) |
| `O-02` | Find an item or the oldest open wait | `A8` | Moved | Unmarked (`A8` Keep) |
| `O-03` | Read item history, steps and evidence | `A6`, `A9`, `A14`, `C6` | Merged | Unmarked (`A6`/`A9`/`A14`/`C6` Fix) |
| `O-04` | Use the same public actions from a terminal or an agent | `F1`, `F2`, `E1` | Merged | Unmarked (`F1`/`F2`/`E1` Fix) |
| `O-05` | Seed and run the sample | `F2`, `H5` | Split | **Decided 5 Dec — DROPPED** (strict no-fakes rule per `Q6`; sample stays inside tests only) |
| `O-06` | Print a readable workflow | `F2` | Split | Unmarked (`F2` Fix) |
| `O-07` | Check availability and diagnose a refused request | `E2`, `E9` | Merged | Unmarked (`E2`/`E9` Keep) |
| `O-08` | Operate locally with separate workers and records | `H5`, `E10` | Merged | Unmarked (`H5` Keep, `E10` Fix) |
| `O-09` | Preview and authorize a first model run | **NEW** | **NEW** | **Decided 5 Dec — KEEP (first MVP)** (unified Rust privacy layer) |
| `O-10` | Restore a waiting item from backup | `H6` | Moved | Unmarked (`H6` Fix) |
| `O-11` | Keep ordinary operation private | `E9` (`A2`, `H8`) | Split | Unmarked (`E9` Keep) |

### Screen (`S-01`–`S-16`), Developer Tools (`D-01`–`D-07`), and Future Scope (`F-01`–`F-13`)

| New ID | Title | Origin | Relation | Decision Status |
|---|---|---|---|---|
| `S-01` | Find a place by name | **NEW** | **NEW** | **Decided 5 Dec — KEEP** (input for later screen) |
| `S-02` | Use the frame by keyboard, on a phone, or in another theme | `G3` | Split | Unmarked (`G3` Keep) |
| `S-03` | Recognize loading, empty results and failure | `G3` | Split | Unmarked (`G3` Keep) |
| `S-04` | See open work by stage | `G1` | Split | Unmarked (`G1` Keep) |
| `S-05` | Find the decisions waiting on me | `G1` (`A8`) | Split | Unmarked (`G1` Keep) |
| `S-06` | Find finished bids | `G1` (`C8`) | Split | **Decided 5 Dec** (finished bids stay listed indefinitely until Mia removes them per `Q5`) |
| `S-07` | Start a bid from the screen | `G2` | Split | Unmarked (`G2` Keep) |
| `S-08` | Inspect a stage without moving a bid | `G2` | Split | Unmarked (`G2` Keep) |
| `S-09` | Inspect and revise a bid's rules on screen | `G2` (`B1`, `B3`, `P-03`) | Split | Unmarked (`G2` Keep; `P-03` part decided 5 Dec) |
| `S-10` | See what the writer is revising | `G2` | Split | Unmarked (`G2` Keep) |
| `S-11` | Resolve a repeated check failure on screen | `G2` (`C6`, `A16`) | Split | Unmarked (`G2` Keep) |
| `S-12` | Read the grader and model-send record | `G2` (`C5`, `C6`) | Split | Unmarked (`G2` Keep) |
| `S-13` | Proof a PDF with accessible pins | `G2`, `C7` | Split | Unmarked (`G2`/`C7` Keep) |
| `S-14` | Revisit earlier comments and decide one document | `G2`, `C7` | Split | Unmarked (`G2`/`C7` Keep) |
| `S-15` | Inspect upload files and attest to submission | `G2` (`B5`, `C8`) | Split | Unmarked (`G2` Keep; `P-24` part decided 5 Dec) |
| `S-16` | See and change which models may receive original text | `G2`, `D3` | Split | Unmarked (`G2`/`D3` Keep) |
| `D-01` | Grade the engine against its frozen requirements | `H1` | Moved | **Decided 5 Dec** (wants whole-engine grade) |
| `D-02` | Check a build round and its ownership | `H3` | Moved | **Decided 5 Dec** (wants multi-builder round review) |
| `D-03` | Keep test-first evidence | `H2` | Moved | Unmarked (`H2` Keep; already in Bouncer) |
| `D-04` | Judge a plan against fixed completion lines | `H4` | Moved | **Decided 5 Dec — DROPPED** (AI never blocks; GitHub uses deterministic checks `bouncer-judge`, `D-01`, `D-02` + Mia's merge only) |
| `D-05` | Check the app contract and its test boundaries | `E1` | Split | Unmarked (`E1` Fix) |
| `D-06` | Qualify dependencies and packaging | `H7`, `H8` | Merged | Unmarked (`H7`/`H8` Keep) |
| `D-07` | Extend execution and replay older work | `A20` (`A12`) | Moved | Unmarked (`A20` Keep) |
| `F-01` | Prove a second real workflow | `Wish 1` | 1:1 | Open (second MVP) |
| `F-02` | Invite others to a hosted installation | `Wish 6` | 1:1 | Open (after local trial) |
| `F-03` | Install the app as a cluster package | `H7` | Split | Unmarked (`H7` Keep; deferred live install) |
| `F-04` | Let other readers review a Google document | `Wish 4` | 1:1 | Open (deferred by Mia) |
| `F-05` | Maintain facts and past performance through a screen | `Wish 2` | 1:1 | Open (deferred by Mia) |
| `F-06` | Submit through the app | `Wish 3` | 1:1 | Open (deferred by Mia) |
| `F-07` | Track other people's obligations, reviews and portal readiness | `Wish 5` | 1:1 | Open (deferred) |
| `F-08` | Expose actions to agent clients through MCP | `Wish 7` | 1:1 | Open (deferred in design) |
| `F-09` | Preview a change without applying it | `Wish 8` | 1:1 | Open (deferred in design) |
| `F-10` | Inherit access from Nebari groups | `Wish 9` | 1:1 | Open (deferred) |
| `F-11` | Manage people, roles and tokens from the screen | `Wish 10` | 1:1 | Open (deferred) |
| `F-12` | Allow multi-turn AI work with tools | `Wish 11` | 1:1 | Open (deferred) |
| `F-13` | Retain public solicitation words in a lighter mask | `Wish 12` | 1:1 | Open (deferred) |
