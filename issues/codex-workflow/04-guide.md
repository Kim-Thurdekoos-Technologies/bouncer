# Document the verified local Codex workflow

## Outcome

A builder can follow the development guide to launch Codex, trust and inspect the project hooks, check the current tree and start a merge review.

## Done when

- From a fresh sbx checkout, follow the guide with `codex --version` and record the version tried. Launch the session and its watcher using the documented commands.
- Use `/hooks` to check trust, then verify an allowed edit and a refused edit in a disposable checkout. The guide states which shell writes the edit guard can see.
- Follow the guide to run `just status` and invoke the shared review with its documented Codex name.

## Not in this slice

- Changing guard behavior, the launcher or the review procedure.

## Read first

- `docs/development.md`
- `AGENTS.md`
- `issues/codex-workflow/01-launch.md`
- `issues/codex-workflow/02-review.md`
- `issues/codex-workflow/03-hooks.md`
