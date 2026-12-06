# Compose draft revisions and wire blocked-check recovery

## Outcome

After Rules lock, `bouncer-proposal` composes writer briefs, preserves every volume draft revision, and wires rerun, reasoned send-back and go-on, and hash-bound finding acceptance.

## Done when

- Revising one volume increments its draft number, preserves earlier text for comparison, and leaves sibling volumes untouched.
  `bouncer_proposal::preserves_per_volume_draft_revisions`
- Writer brief assembly incorporates locked matrix, writing brief, selected comment batch, and relevant prior findings.
  `bouncer_proposal::assembles_writer_brief_from_locked_inputs`
- Accepting one writing finding unblocks only that finding on that volume, and editing the draft expires that hash-bound acceptance.
  `bouncer_proposal::binds_accepted_writing_finding_to_draft_hash`
- Blocked writing checks wire rerun after repair and reasoned send-back or go-on while refusing blank reasons.
  `bouncer_proposal::wires_rerun_send_back_and_go_on_with_reasons`

## Not in this slice

- PDF or DOCX assembly and measurement.
- Proposal Rules file locking and tamper checks.

## Read first

- issues/proposal-rules-and-draft/epic.md
- docs/description/feature-catalog.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
