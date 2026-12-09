# Bouncer

Bouncer is the name of the whole rewrite of Stage Manager in Rust. Mia said on 3 December 2026:
"Bouncer is going to be a full Rust greenfield rewrite of Stage Manager." She asked for a modular
backend that a UI can be built on. Bouncer is meant to run any workflow, and the proposal is the
first one.

Mia first chose the name, on the same day, for the verification engine alone. That is the part of
Stage Manager's work that is left when the proposal is taken away. It is now one module of
Bouncer, and this page calls it the checking module. Something an AI made goes in, a locked list
of rules is held against it, and it comes out only when the checks that count have passed or a
named person has allowed an exception. [PLAN.md](PLAN.md) plans to build the checking module
first, in a stage that is still a proposal.

Stage 5 is underway: `crates/bouncer-core` holds the completed checking-module primitives and
early workflow-engine slices, `crates/bouncer-store` holds the audited bundled `rusqlite` crate
skeleton, and `crates/bouncer-cli` is the CLI entry point. See [PLAN.md](PLAN.md) and `issues/`
for the remaining Stage 5 and Stage 6 slices.

| File | What it is |
|---|---|
| [PLAN.md](PLAN.md) | The plan for building Bouncer: the stages, in order, and the state of each. |
| [docs/verification-engine-2026-12-03.md](docs/verification-engine-2026-12-03.md) | The description of the checking module: nine parts, 52 subparts, and how each subpart is done today. It does not describe the rest of Bouncer. |
| [docs/ui-design-rules.md](docs/ui-design-rules.md) | Mia's general rules for building a web UI: 24 rules, what Dharhas has asked for, and starting values. A copy. |
| [docs/backend-design-rules.md](docs/backend-design-rules.md) | Mia's general rules for a backend: 34 rules for the API, access and roles, data, agents, and security, and the Nebari software pack. A copy. |
| [docs/stage-manager-sketches/](docs/stage-manager-sketches/README.md) | The sketches of Stage Manager's screen that Mia chose or accepted, as pages and pictures. They show what she liked in the earlier work. Copies. |
| [AGENTS.md](AGENTS.md) | The instructions for any AI agent that works here. |
| [docs/development.md](docs/development.md) | How the development setup works, and why. |
| [docs/adr/](docs/adr/README.md) | Records of decisions that would be hard to undo. |

`HANDOFF.md` and `LOG.md` are the running record. `HANDOFF.md` says where the work stands and what
Mia decided. `LOG.md` says what happened, entry by entry. Both live in `~/dev/bouncer-parent/` on
Mia's Mac (outside both `bouncer/` and `bouncer-judge/`). A clone or a worktree does not have them.

## Start

```sh
just setup    # the tools and the git hooks, once
just watch    # keeps the checks running. Leave it going in its own terminal
just status   # what the checks found for the files as they are now
```

Run these commands in separate terminals for the watcher and status. The Linux sandbox
needs Git, Bash, Rust through `rustup`, `just`, a C compiler, `flock` for the watcher,
and `jq` for the guard and issue tests. To start an agent with `just agent`, the launcher in
`shell-bouncer` expects `tmux`, `nproc`, and `agy` (Antigravity) or `claude`. The
[development guide](docs/development.md#the-tools) lists the tools installed by `just setup`.

## About the copied pages

Three files in `docs/`, and the sketches in `docs/stage-manager-sketches/`, are copies from the
proj-mgmt repository. A copy here does not follow a later change to its original. The sketches
have a page of their own that says where they came from:
[docs/stage-manager-sketches/README.md](docs/stage-manager-sketches/README.md).

### The description of the checking module

The page describes the checking module. It does not describe the whole of Bouncer.

The page is a copy of `proj-mgmt/stage-manager/docs/verification-engine-2026-12-03.md`, made on
3 December 2026. The two files were identical, byte for byte, when the copy was made. The original
stays where it is.

The page was written inside the proj-mgmt repository, in its `stage-manager/` folder. This folder
sits beside proj-mgmt and not inside it, so three things in the page need that context.

- It calls the checking module "the verification engine". The name Bouncer came after it was
  written, and the name now covers the whole rewrite.
- It says that a path with no name before it is "in this folder". That folder is
  `proj-mgmt/stage-manager/`. For example, `tools/plan_done.py` is
  `proj-mgmt/stage-manager/tools/plan_done.py`.
- Every other path it names, such as `sbirgrade2/` and `fsm/bin/test-strength`, is inside
  proj-mgmt.

### The design rules

Mia asked on 3 December 2026 for her UI and API requirements to be brought here from Stage
Manager. Claude copied two files that day:

- `docs/ui-design-rules.md` from `proj-mgmt/stage-manager/docs/ui-design-rules.md`
- `docs/backend-design-rules.md` from `proj-mgmt/stage-manager/docs/backend-design-rules.md`

Stage Manager's own files are copies of `proj-mgmt/docs/ui-design-rules.md` and
`proj-mgmt/docs/backend-design-rules.md`. All three copies of each file were identical, byte for
byte, that day. The originals stay where they are.

The rules are general. They were written for web apps at OpenTeams and not for Bouncer, so four
things in them need that context.

- Bouncer has no screen, no API and no server today. The rules say how to build those parts.
  They do not say that Bouncer gets them. Mia decides that.
- Some rules assume a web app: Postgres, sign-in, a Nebari software pack, React. Nobody has gone
  through the rules to say which ones hold for a command-line tool written in Rust.
- "Here" in the two files means OpenTeams. The apps they name (Lekha, Pustak, OpenTrack) and the
  repositories under `openteams-ai/` and `nebari-dev/` are outside this folder.
- The UI rules say to keep a copy in the project as its own `docs/design.md`, and to change it
  in the same commit as the code. This folder has no `docs/design.md` yet, because there is no
  design to record.
