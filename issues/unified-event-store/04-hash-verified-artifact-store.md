# Serve recorded item artifacts only when hashes match

## Outcome

`bouncer-store` resolves recorded artifact IDs beneath the item root, checks type and SHA-256 hash on every read, and refuses links, path traversal, or modified bytes.

## Done when

- Reading an artifact by ID returns its bytes only when path stays under the item folder and SHA-256 matches.
  `bouncer_store::serves_artifact_when_hash_matches`
- Modifying a recorded file on disk causes subsequent reads by ID to fail and withhold the bytes.
  `bouncer_store::refuses_modified_artifact_bytes`
- Symlinks, `..` traversal escaping the item folder, missing files, or undeclared file types are refused deterministically.
  `bouncer_store::blocks_path_escape_and_bad_types`

## Not in this slice

- Proposal-specific PDF or DOCX generation.
- Backup and restore of local folders.

## Read first

- issues/unified-event-store/epic.md
- docs/description/feature-catalog.md
- docs/description/glossary.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
