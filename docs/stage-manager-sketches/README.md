# Sketches of Stage Manager that Mia liked

These are sketches of the screen of Stage Manager, the project Bouncer came out of. Mia chose or
accepted each one on 2 or 3 December 2026. She asked on 3 December 2026 for them to be saved
here, so that the next agent knows what she liked in the earlier work.

**They show her taste. They are not a design for Bouncer.** Bouncer has no screen, and nothing
here says that it gets one. If a task asks for a screen, start from these and from
[../ui-design-rules.md](../ui-design-rules.md), and show her options before you build.

Each sketch is one HTML page and a picture of it. A page needs no other file: its fonts are
inside it. Open the picture first. Every bid and every person in the sketches is made up.

Last reviewed: 2026-12-03

## What she accepted

These fixed the structure of Stage Manager's screen. Her words are quoted as Stage Manager's
`HANDOFF.md` records them.

| Sketch | What it shows | Her words |
|---|---|---|
| `tiles/G2-six-stages-blocked` | The front page. One tile for each of the six stages, with the count of bids in it and each bid named under it, above one table of every open bid. A blocked bid has its own mark and says what is missing. | "Okay that works", to the six tiles as they were put to her. "Yeah add a blocked", for the mark. |
| `tool/tool-3-side` | The page for one bid, option 3 of three. The stages run down the left, the required documents sit under them, and the work fills the rest. It has three pictures: `-front`, `-check` and `-read`. | "Okay I like the last one", said of the three options. |
| `tool/tool-3-side-rules-confirm` | The Rules page before she confirms: six cards and the button "The rules are right". | "okayall look good", after she opened the pictures. |
| `tool/tool-3-side-rules-change` | The form "Change the rules": what changes, why, and what happens to the current draft. | "okayall look good" |
| `tool/tool-3-side-draft` | The Draft page: what the draft answers, the other documents, what the AI was given, and the facts still missing. | "yes all look good" |
| `tool/tool-3-side-wcheck` | The Writing check page: the problems, what ran, and the two choices when a bid is blocked at the check. | "yes all look good" |
| `tool/tool-3-side-grader` | The Grader page: what was sent to the decision model, the score, the measurements, the rows of the matrix, and the model's answers. | "yes all look good" |
| `tool/tool-3-side-pdf` | The Read and comment page: the PDF with her pins, the findings on the page, and the comments of the draft before. | "Looks good to me" |
| `tool/tool-3-side-submit` | The Submit page: the files to upload, the last checks, the card "You confirm", and the button "I have submitted it". | "yes all look good" |

## What she picked first, and what replaced it

| Sketch | What it shows | What happened |
|---|---|---|
| `first-round/3-pipeline` | Six large counts across the top, one for each stage, above a plain table of every open item. | She picked it on 2 December 2026 as the front page: "I like your idea." The tiles of G2 replaced it the next day and kept its idea. |
| `first-round/2-inbox` | A list of what waits on you, beside one item and what the AI and the scripts did before it reached you. | She picked it on 2 December 2026 for deciding. Whether it is built was still open in Stage Manager on 3 December 2026. |

## What the sketches have in common

This list is Claude's reading of the pictures and of Stage Manager's design. Mia has not
reviewed it.

- **Who has it is always shown.** A person is amber, the AI is violet, a script is black, and a
  decision model has a mark of its own. The same colour means the same thing on every page.
- **A status is said in plain words:** "Waits on you", "With the AI", "At the decision model",
  "Blocked". Under it, one line says what is happening and why.
- **A blocked item says what is missing.** A bid that went back says why it went back.
- **The page shows what the scripts measured and what the model answered,** and it keeps them
  apart. A check that she let through carries her reason and the date.
- **The page says what was sent to a model,** and what was not.
- **A count is a large plain number.** There is no percentage and no chart.
- **The look is quiet:** a white ground, thin borders, one sans-serif font, and a dark button
  for the main action.

## What she said no to

Stage Manager keeps the sketches she did not choose. They were not copied. Two of her reasons
are on record: "I don't love the four-box view." and "We didn't use the pink and red reviewers
last time so I don't want to use the reviewers."

## Where these came from

The files are copies from `proj-mgmt/stage-manager/docs/ui-options/`, made by Claude on
3 December 2026. Each one was identical to its original, byte for byte, when the copy was made.
The folders `tiles/` and `tool/` have the same names there. The two files in `first-round/` sit
at the top of `ui-options/` there. The originals stay where they are.

Three things in the sketches need context.

- The seven stage pages were drawn with an earlier sidebar label, "Open items". G2 is newer and
  says Pipeline, Waiting and Finished.
- G2 and the Read and comment page say "checklist" where Stage Manager's design says
  "Requirements matrix". Mia has not chosen between the two words.
- Where a sketch differs from the design rules in font, colour or size, Stage Manager let the
  rules win.

Mia's decisions about the screen, with her words, are in the tables under "What Mia decided,
and when" in `proj-mgmt/stage-manager/HANDOFF.md`. The design that followed is
`proj-mgmt/stage-manager/docs/design.md`.
