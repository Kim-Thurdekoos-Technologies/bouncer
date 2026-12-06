# The proposal workflow, on one page

Written on 3 December 2026 for Mia to correct, before any tool is changed. The six stages are
hers. The order of the steps inside a stage, and which tool runs at each step, were my placement.
**Mia accepted the page the same day: "all look good".** Nothing here is built.

A **mark** says how firm a step is. **Set up** must exist before the stage that needs it.
**Required** must run and pass. **Optional** is switched on or off for the bid.

## Before the first stage

The go decision is made outside the tool. "New bid" then asks for a name, the bid's folder and
the closing date.

| Set up | Needed before |
|---|---|
| The solicitation's files, saved by Mia in the bid's folder | Rules |
| The bid's settings file: its documents, its header, its switches | Rules |
| The bid's entry in the fact library | Rules |
| The grader's data for the topic: the page limit, the header, the topic's requirements | Grader |
| The privacy mask, approved by Mia. Only when a model in use is not marked secure. | That model's first send |

## 1. Rules

| # | Step | Done by | Tool | Mark |
|---|---|---|---|---|
| 1 | Read the solicitation and propose the rows of the requirements matrix | AI | The model that writes | Required |
| 2 | Make the matrix and check it: it was made for this bid, and every row names where it comes from | Script | The checklist scripts, after their rewrite | Required |
| 3 | Attach the writing rules: the shared part and this bid's part | Script | `writing_rules.json`, split in two | Required |
| 4 | Ask the fact library which facts are missing | Script | `factlib gaps` | Optional |
| 5 | Check the rules and press "The rules are right" | Mia | | Required |

Her button makes version 1 of the rules. The AI writes nothing before it.

## 2. Draft, for each document

| # | Step | Done by | Tool | Mark |
|---|---|---|---|---|
| 1 | Write the draft from the rules, the facts, the draft before, her comments and the grader's findings. Leave a note where a fact is missing. | AI | The model that writes, with the voice rules in its prompt | Required |

The tool moves the document on when the draft is written.

## 3. Writing check

| # | Step | Done by | Tool | Mark |
|---|---|---|---|---|
| 1 | Look for draft words, tags left in the text and banned symbols | Script | `check_writing.py`, which runs `voice lint` | Required |

A pass moves the document on. The first failure sends it back to Draft with the list of
problems. The same problem a second time stops the bid, and it waits on Mia.

## 4. Grader

| # | Step | Done by | Tool | Mark |
|---|---|---|---|---|
| 1 | Put the sections together into one text | Script | `assemble.py` | Required |
| 2 | Draw the schedule | Script | `draw_schedule.py` | Optional |
| 3 | Build the Word file and the PDF | Script | `make_publish.py`, `build_local.sh`, LibreOffice | Required |
| 4 | Put the letterhead on the PDF | Script | `brand_pdf.py`, after its change | Required |
| 5 | Check that the built file has the same text, and that no note is left in the PDF | Script | `compare_docx_text.py`, `check_pdf_has_no_notes.py` | Required |
| 6 | Check the contents page, for a document that has one | Script | `section_pages.py`, `check_toc_pages.py` | Optional |
| 7 | Measure the pages, the font size, the margins and the header | Script | `sbirgrade2`, sending nothing | Required |
| 8 | Answer each row of the requirements matrix against the draft | AI, and Mia where she chooses | A model Mia marked secure, or the mask | Required |
| 9 | Ask the decision model its questions | Decision model | `sbirgrade2`, through `glide` | Optional |

A failed measurement in step 7 is treated like a failed writing check. The score and the
decision model's answers never stop a bid.

## 5. Read and comment, for each document

| # | Step | Done by | Tool | Mark |
|---|---|---|---|---|
| 1 | Work out which section is on which page, and what changed since the draft before | Script | `section_pages.py`, `compare_paragraphs.py` | Required |
| 2 | Read the PDF and pin comments. Then press "Send N comments to the AI" or "I am satisfied with this document". | Mia | | Required |
| 3 | Remind Mia when her reading is overdue | Script | `notify` | Optional |

Sending comments returns that one document to Draft. When the last required document has her
word, the bid moves to Submit by itself.

## 6. Submit

| # | Step | Done by | Tool | Mark |
|---|---|---|---|---|
| 1 | Check that every row of the requirements matrix has an answer | Script | The checklist scripts | Required |
| 2 | Build the files to upload and check them: each is the draft she accepted, with the letterhead, no note, and the pages, font and margins measured again | Script | `make_submission.sh` | Required |
| 3 | Tick the three things only she can confirm, upload the files in the portal, and press "I have submitted it" | Mia | | Required |
| 4 | Build the history log of the bid | Script | `worklog` | Optional |

The bid then leaves the tiles and is listed under Finished.

## What I placed myself, and she accepted

1. **Building the PDF sits inside Grader,** as steps 1 to 6. Her telling has no build stage, and
   the grader needs a PDF to measure.
2. **Step 8 of Grader is the least settled.** Something has to answer each row of the
   requirements matrix, or step 1 of Submit can never pass. Format rows are answered by the
   measurements. Content rows need a reader: a model she marked secure, or Mia herself in the
   list of rows. No tool of hers does this for a new bid today. She accepted the step and did
   not choose between the two readers, so my reading is both: the model answers, and she can
   answer or change any row herself.
3. **The decision model is optional to start with.** The sketch of the Rules page shows it as
   required.
4. **The check that the matrix is complete sits at the start of Submit,** and not in Grader.
5. **Every document goes through stages 2 to 5,** including one Mia supplies herself, which only
   skips Draft.
