# 3. The decision model and the guard on what is sent

Part of the review of 3 December 2026. Start with `README.md` in this folder.

Last reviewed: 2026-12-03

Reviewed: `proj-mgmt/glide/` (the command that asks the hosted yes-or-no model), the grader's
model layer `sbirgrade2/dm/`, its privacy layer `sbirgrade2/privacy/`, and the third
calibration in `proj-mgmt/projects/lib/`.

Every probe used made-up text, a stand-in in place of the network, and a made-up key. Nothing
was sent anywhere.

## In short

The guard is careful about the request itself. `"store": false` is added by the tool and checked
again on the exact bytes. Redirects are refused. The address and the model are fixed.

But the caller holds almost every switch. Masking is something the caller asks for and not the
default. Flags, environment variables and a settings file can turn off or fake the record, the
approval and the transport. The mask misses whole classes of private text in its default mode.

On trust in the judge, a question is switched on from the raw share right on its test examples
and not from the confidence bound the code computes. Nothing asks the model a question with a
known answer before use.

"Lines read by me" means I opened the file and confirmed what the cited lines say. "Rerun by me"
means I ran the probe again.

## Findings

### 1. The caller holds the switches that turn the guard off

- **Where:** `glide/src/glidecli/cli.py` 215, 233-236, 458-465. `mask.py` 412-416.
  `sbirgrade2/settings.py` 63-64, 107-108. `dm/engine.py` 113, 615.
- **What is wrong:**
  - Plain `glide decide` sends any text as it is, unless it names a listed term or looks like a
    credential.
  - If `restricted.json` is missing, the restricted check quietly becomes empty.
  - `--no-journal` removes the send record.
  - `--allow-flagged` sends text that looks like a credential. Its help says it needs your go,
    and nothing checks that.
  - The grader runs whatever program its `glide_bin` setting names, which replaces the whole
    guard.
- **Shown:** With no mask profile, a made-up name, address and number were sent as written, with
  exit 0. With `--no-journal`, the journal had the same number of lines before and after a send.
- **Change:** Refuse by default. Text goes out unmasked only to a destination a person has
  marked. A missing registry refuses the send. Remove the two flags from anything an agent can
  run. Fix the path of the sending program. Medium.

### 2. Two environment variables let a local program read the text

- **Where:** `client.py` 47-53.
- **What is wrong:** `HTTPS_PROXY` routes the request through any proxy, and `SSL_CERT_FILE`
  makes Python trust any certificate. Together they let a local listener read the whole text and
  the key, and add a "not stored" header that the reply check would accept. `policy.py` line 9
  says nothing here can be changed by an environment variable.
- **Lines read by me:** line 48 reads "The real transport. Honours the proxy environment
  variables; follows no redirects."
- **Change:** Build the connection with no proxy and a fixed certificate setup that ignores the
  environment. Small.

### 3. With `--mask-profile`, the question goes out unmasked and unchecked

- **Where:** `cli.py` 180-191, 323-326, 357-360.
- **What is wrong:** Only the passage is masked and checked. Private text in the instructions,
  the options or the meaning of "true" leaves as written. The grader's masked path uses this
  flag.
- **Shown:** A made-up name, email and phone number in the instructions were in the bytes sent.
- **Change:** Run the second check over every string of the request on every masked path. Small.

### 4. Classes of private text that survive both passes of the mask

- **Where:** `mask.py` 84, 198-214, 377-407.
- **What is wrong:** These pass both the mask and its second check, in the default mode:
  lower-case names that are also ordinary words, names in another script or in full-width
  letters, numbers written as words, and addresses in lower case. The second check uses mostly
  the same rules as the first, so it cannot catch what the first misses. Only the numbered mode
  refuses letters that are not plain Latin.
- **Shown, rerun by me:**
  ```
  "we spoke to bob baker and mark wood about the plan."     unchanged, no leak reported
  "Иван Петров approved the slip."                          unchanged, no leak in default mode
  "her account number is four four seven two nine one."     unchanged, no leak reported
  "she lives at forty two oak lane, apartment b."           unchanged, no leak reported
  ```
  A capitalised name at the start of a sentence was masked correctly.
- **Change:** Make the numbered mode's refusal of other scripts the default. Add rules for runs
  of number words and for addresses. Make the second check different in kind from the first, for
  example a list of allowed words. Write down that a mask cannot hide meaning. Medium.

### 5. A question is switched on from the raw share, not from the bound

- **Where:** `dm/calibration.py` 292-302 and 354-362. `labelled.py` 22-26.
- **What is wrong:** The smallest allowed set is 40 examples, split 60 to 40, which leaves 16 to
  test on. A question with 16 of 16 right is switched on. The code's own figure says 59 are
  needed to show 95%, and the bound it computes for 16 of 16 is 85.5%. The bound is stored and
  never used to decide.
- **Lines read by me:** line 297 compares `right_among_confident` with the bar.
  `lower_bound_95` appears only in the stored results at line 360. `MIN_EXAMPLES = 40` and
  `TUNE_SHARE = 0.6`.
- **Shown:** `on: True | test confident: 16 right: 16 | lower bound: 0.855 | needed for 95%: 59`.
- **Change:** Switch a question on only when the bound reaches the bar. Or keep two named
  states, "on, evidence weak" and "on", and let only the second decide a verdict in Bouncer.
  Small in code. Large in the labelled examples it then needs.

### 6. The test examples are not kept apart

- **Where:** `calibration.py` 334, 345-347, 370. `labelled.py` 53-61, 129-132.
- **What is wrong:** The thresholds are meant to be chosen on the tuning examples only. The
  choice also uses how the test examples behave across repeats. Whoever writes the labelled
  lines can choose which examples go into the test part. Only exact duplicates are caught.
- **Shown:** One test example that wobbled between repeats moved the chosen threshold from 0.8
  to 0.85.
- **Change:** Take the spread from the tuning part only. Place examples by a key a person sets.
  Add a check for near-copies across the two parts. Let a person seal the test part by hash
  before tuning. Medium.

### 7. The model pin passes when the reply names no model

- **Where:** `policy.py` 284. `engine.py` 711, 733-738. `calibration.py` 561-569.
  `questions.py` 293.
- **What is wrong:** If the service leaves out the model's name, or always repeats the fixed
  name that `glide` sends, no change is ever seen. A calibration whose replies named no model is
  recorded with an empty model id and counts as on.
- **Lines read by me:** `policy.py` returns `body.get("model")` unchecked. `questions.py` line
  293 checks the model only `if on and doc.get("model_id")`.
- **Shown:** `entry signed with an empty model id -> on: True`.
- **Change:** Treat a missing model id as a refusal. Since the name is not a true fingerprint,
  use finding 8 as the model's identity. Small.

### 8. Nothing asks a known answer before use

- **Where:** `cli.py` 424-442. `engine.py` 563-572.
- **What is wrong:** Bouncer's design asks for known-true and known-false cases before each
  use. Here the only check before a run is a privacy check. It asks which colour a bicycle is,
  about a sentence that says red, and it passes if the model says blue.
- **Lines read by me:** lines 433-442 add two checks, and both look only at the retention
  header.
- **Shown:** With a stand-in that answered "blue" at 0.99, `doctor --live` exited 0.
- **Change:** Before each run, ask a small fixed set of known cases for each question in use,
  with made-up text. Turn the question off if any comes back wrong or unsure. Medium.

### 9. The send record is written after the send

- **Where:** `cli.py` 115-142. `journal.py` 41-45. `client.py` 149-155.
- **What is wrong:** If the journal cannot be written, the text has already left and nothing
  records it. A timeout crashes with an exit code that is not documented. A request retried
  after a busy reply is sent up to three times and recorded once. The grader does better: it
  logs before it sends.
- **Lines read by me:** `client.decide(...)` is called at line 120 and `log(...)` after it, at
  lines 123, 130 and 135.
- **Shown:** `request left the machine: True` with no journal line, and `times sent: 3`.
- **Change:** Write one record before each attempt, with a hash of the bytes and the attempt
  number. If the write fails, do not send. Then write the outcome. Small.

### 10. A repeated retention header is reduced to its last value

- **Where:** `client.py` 53. `policy.py` 262-263.
- **What is wrong:** If a reply carries both "stored" and "not-stored", only the last is
  checked.
- **Shown.**
- **Change:** Read every value. Accept exactly one, and only an allowed one. Small.

### 11. The guard hook is easy to get round

- **Where:** `glide/scripts/fastino_guard.py` 21-23, 54-66.
- **What is wrong:** It matches the literal host name only, and only for three tools. Any path
  with `/glide/` in it is allowed.
- **Shown:** A plain `curl` was blocked. The host name split in two, a script saved as `.txt`
  and then run, and a notebook edit were all allowed.
- **Change:** Treat the hook as a reminder. The real guard is the network: allow traffic to the
  host from the one sending process only. Medium.

### 12. The approval, its check and the test send can all be supplied by the caller

- **Where:** `bidprivacy.py` 479-507, 519-536, 606-624, 733-734, 858-864.
- **What is wrong:** The approval can be written by a script. Setting the approval check to the
  command `true` produces "confirmed by check". The test-text step is satisfied by a command
  that sends nothing. `--secure` is the caller's own word and returns the text unmasked. These
  are the pieces that Bouncer's "mark on the destination" needs, and today each one is a
  statement the caller makes about itself.
- **Shown.**
- **Change:** Do the test send inside the sender. Fix the approval check in the program. Make
  "secure" a property of a named destination, held where the agent cannot write. Medium to
  large. This is the subpart no tool has built yet.

## Keep as is

- `"store": false` added by the tool, with the exact bytes checked again.
- The fixed address and model, the refusal of redirects, and the check of the key's first
  letters.
- Reports that give kinds and counts and never the text.
- The journal's fixed list of fields.
- The numbered mask with its way back.
- In the grader: the send logged before it goes, the privacy stop that lasts until the owner
  clears it, and the budget counted before anything starts.
- In calibration: an entry is void when the question, the labelled set or the model changes.
  The reversed order of options. The arithmetic of the bound.

## Needed for reuse in Bouncer

- One list of destinations, refused by default, with the person's mark held where the agent
  cannot write.
- A send record written before each attempt.
- A connection that ignores proxy and certificate variables.
- Known-answer checks before each use.
- One calibration module. The grader's is the best base.
- One mask: the numbered mode, applied to the passage and the question alike.
- The client rewritten in Rust. It is about 160 lines.

## Suspected, not shown

- The grader's name guard only knows names found in the document itself, so a name from
  elsewhere may pass.
- The grader holds a lock around its send record that can wait 60 seconds, which would stall
  every sending thread if the database were busy.
