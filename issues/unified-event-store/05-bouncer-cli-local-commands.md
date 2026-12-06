# Wire bouncer CLI commands with four exit codes

## Outcome

`bouncer-cli` exposes `start`, `decide`, `counts`, `waiting`, `show`, and offline `stages` with four exit codes, single-line errors, no auto-retry, no telemetry, and no `seed`.

## Done when

- CLI commands exit 0 on success, 1 on refusal, 2 on usage error, and 3 on I/O failure with single-line errors and no auto-retry.
  `bouncer_cli::maps_four_exit_codes_without_stack_traces`
- `start`, `decide`, `counts`, `waiting`, and `show` use `bouncer-store` with explicit retry keys and JSON output, while `stages` runs offline.
  `bouncer_cli::runs_local_workflow_commands`
- No `seed` subcommand or sample workflow ships in the binary, and commands make zero outbound telemetry or network calls.
  `bouncer_cli::excludes_seed_and_disables_telemetry`

## Not in this slice

- HTTP server or browser authentication.
- Proposal-specific CLI subcommands.

## Read first

- issues/unified-event-store/epic.md
- crates/bouncer-cli/src/main.rs
- docs/description/glossary.md
- docs/adr/0004-module-boundaries-and-storage.md
- AGENTS.md
