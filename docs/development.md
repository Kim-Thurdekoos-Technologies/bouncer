# Working on Bouncer

This page says how the development setup works and why. The rules an agent must follow are in
[AGENTS.md](../AGENTS.md). This page is the background to them.

Last reviewed 7 December 2026 (UTC).

## The idea

The slow way to build is in turns: write for a while, stop, run the whole suite, wait, read
the result, go on. The waiting is paid again on every turn.

Here the checks never stop running. A watcher sees each change, checks it in the background,
and files the result under the exact state of the files that it judged. Whoever is writing
goes on writing, and the answer is usually there before it is asked for.

## One script, one meaning of "pass"

`scripts/ci.sh` is the only place where the checks are listed.

| Step | Command |
|---|---|
| fmt | `cargo fmt --all --check -- --color never` |
| typos | `typos` |
| clippy | `cargo clippy --workspace --all-targets --locked -- -D warnings` |
| test | `cargo nextest run --workspace --locked --profile ci` |
| doctest | `cargo test --workspace --doc --locked` |
| deny | `cargo deny --offline check bans licenses sources` |
| guards | `scripts/tests/guards.sh` |
| agent | `scripts/tests/agent.sh` |
| stack | `scripts/tests/stack.sh` |
| tree-hash | `scripts/tests/tree-hash.sh` |
| redgreen | `scripts/tests/redgreen.sh` |
| issue-check | `scripts/tests/issue-check.sh` |
| issue-sync | `scripts/tests/issue-sync.sh` |
| issues | `scripts/issue-check.sh` |

The watcher, `just ci`, the pre-push hook and the GitHub workflow all run this file. Every
step runs even when an earlier one fails, so one run shows every problem.

No step may depend on the date or the network. That is why the check for known security
problems (`cargo deny check advisories`) is not in the list: its answer can change while the
code stays the same. It runs on a timer on GitHub, and `just advisories` runs it by hand.

## The tools

`just setup` runs `scripts/setup.sh`. It installs the tools in the table and sets the git
hooks. A tool that is present is not installed a second time, so it is safe to run again.

| Tool | What it is for | Where it comes from |
|---|---|---|
| `cargo-nextest` | Runs the tests. | The crate `cargo-nextest` |
| `cargo-deny` | Holds the dependencies to the rules in `deny.toml`. | The crate `cargo-deny` |
| `cargo-mutants` | Breaks changed lines on purpose, for the merge review. | The crate `cargo-mutants` |
| `cargo-insta` | Tests against a saved known-good output. | The crate `cargo-insta` |
| `cargo-llvm-cov` | Coverage: which lines the tests run. | The crate `cargo-llvm-cov` |
| `typos` | Checks the spelling. | The crate `typos-cli` |
| `just` | Runs the commands in the `justfile`. | The crate `just` |
| `bacon` | Runs a `cargo` command again after each change. | The crate `bacon` |
| `gitleaks` | Scans for secrets. | The package `gitleaks`, through `apt-get` |
| `shellcheck` | Checks shell scripts. | The package `shellcheck`, through `apt-get` |
| `actionlint` | Checks GitHub workflow files. | Release 1.7.12 on GitHub, as a download |

The script installs a crate with `cargo binstall` when that is present, and with
`cargo install --locked` when it is not.

The last three tools are not crates. On Debian and Ubuntu the script installs `gitleaks` and
`shellcheck` with `sudo apt-get`, at the version the system offers. `actionlint` is not a
package there. The script downloads release 1.7.12 for arm64 or x86-64 and puts it in
`/usr/local/bin` only when the SHA-256 of the file is the one written in the script. The two
sums come from the file `actionlint_1.7.12_checksums.txt` in that release. On macOS the script
installs none of the three. It prints the `brew install` command for the ones that are missing
and goes on.

`cargo-insta`, `cargo-llvm-cov`, `gitleaks`, `shellcheck` and `actionlint` are installed, and
nothing runs them yet. None of them is a step in `scripts/ci.sh`.

`proptest` and `insta` are crates that tests use. They are not tools, and they are not
dependencies yet, because no code uses them. Each is added with the first test that needs it,
with its reason in that pull request.

At the end the script prints a warning when `commit.gpgsign` is not `true` in git, because
`main` refuses a commit that is not signed. The script changes no signing setting.

## Results are filed under the tree hash

`scripts/tree-hash.sh` prints the git tree hash of the working directory as it is: committed
files, changes that are not committed, and new files that are not ignored. Two directories
with the same hash hold the same files.

Each run writes `.bouncer-dev/ci/<tree>/`:

| File | What it holds |
|---|---|
| `result` | PASS, FAIL or VOID |
| `steps.tsv` | For each step: its name, exit code, seconds and command |
| `<step>.log` | What the step printed |

Three things follow from this.

- **A pass is used again.** When the tree already has a PASS, `scripts/ci.sh` says so and
  runs nothing. With the watcher running, `just ci` and the pre-push hook take about a
  second. `--force` runs everything again.
- **A result cannot be out of date.** It is looked up by the hash of the files as they are
  now. If the files changed, there is no result yet.
- **A run that was overtaken counts for nothing.** The hash is taken at the start and at the
  end. If they differ, the result is VOID.

The hash covers the code, `Cargo.lock` and `rust-toolchain.toml`. It does not cover the
versions of the tools that `just setup` installs. After a tool is upgraded, use
`just ci --force`.

## The watcher

`just watch` runs `scripts/watch.sh`. Every two seconds it takes the tree hash. When the
hash is new it stops any run under way and starts the checks on the new tree.

It builds in directories of its own (`target/watch`, and a build directory of its own
outside the repository). Cargo lets one process at a time use a build directory. Without the
separation, a `cargo` command typed by a person or an agent would wait for the watcher, and
the watcher for it. The price is that the code is compiled twice.

Only one watcher runs in a checkout. A second one stops at once with a message.

It polls and does not listen for file events, because file events do not arrive reliably on
every kind of mount, and a missed event would be a missed check.

To keep it running on a server, start it in `tmux`, or as a systemd user service whose
command is `just watch` in the checkout.

## Agent stop hooks

`.claude/settings.json` registers `.claude/hooks/stop-gate.sh`. When Claude is about to end
its turn, the hook asks `scripts/status.sh --wait 90`. If the checks fail on the files as
they are, Claude is sent back to work with the failing output in front of it.

`.agents/hooks.json` registers `.agents/hooks/stop-gate.sh` for Antigravity (`agy`). That
adapter translates Antigravity's JSON payload and delegates to `.claude/hooks/stop-gate.sh`.
It skips non-normal stops such as `USER_CANCELED` or `ERROR`, and checks `continuationActive`
so it never loops twice.

Both hooks do nothing when no watcher is running, so they cost nothing in a session that is
only a conversation. They send the agent back once and not twice in a row.

## Build speed

- `.cargo/config.toml` puts the intermediate build files outside the repository, in one
  directory for each checkout. Git worktrees then never share or fight over them, and the
  finished binaries still land in `target/`.
- The `dev` profile keeps line numbers for backtraces and drops the rest of the debug
  information, which shortens linking.
- On Linux on arm64 the default linker is the slow part of a build once there is real code.
  `mold` is faster. It is a setting for the machine and not for the repository, because a
  machine without `mold` could not build at all. Put this in `~/.cargo/config.toml`:

  ```toml
  [target.aarch64-unknown-linux-gnu]
  rustflags = ["-C", "link-arg=-fuse-ld=mold"]
  ```

  Use `x86_64-unknown-linux-gnu` on an Intel or AMD machine, though there the default linker
  is already a fast one.

Worth adding later, when there is enough code for them to matter: `sccache` for the first
build in a new worktree, and splitting crates so that less is rebuilt after a change. Not
worth adding now: the Cranelift backend and the parallel compiler front end, which both need
the nightly toolchain.

## Several agents at once

All agents run in one sbx sandbox. Each has a git worktree, a branch and a watcher of its
own. The worktrees are in `.claude/worktrees/`, inside the repository, because that is the
only directory the sandbox shares with the host. That directory is in `.gitignore`, so a
worktree does not change the tree hash of the main checkout.

`just agent <name> [prompt]` (`scripts/agent.sh`) is the one way to start an agent. It:

- refuses to run outside the sandbox (`IS_SANDBOX` must be 1);
- makes `.claude/worktrees/<name>` on the branch `<name>`, from `origin/main`, or from `main`
  when there is no remote. It makes worktrees one at a time, under a lock;
- starts Claude in the worktree and `scripts/watch.sh` beside it, in the tmux session
  `bouncer-<name>`, with `CARGO_BUILD_JOBS` and `NEXTEST_TEST_THREADS` set to a quarter of
  the cores (`BOUNCER_AGENT_JOBS` changes that). Set `BOUNCER_AGENT_CMD=agy` to launch
  Antigravity instead of Claude; when a prompt is given, `scripts/agent.sh` passes `-i`
  before it so Antigravity starts interactively with that prompt.

`just agents` lists every checkout and fails when the main checkout has changes or is not on
`main`. Its CHECKS column is what each checkout's own `.bouncer-dev/` holds. It is a record
and not a verdict. `just agent-rm <name>` removes a worktree only when it is clean and its
commits are on a remote. It deletes the branch only when `main` holds all of it.

The first time Claude starts in a worktree it asks whether the folder is trusted. Attach to
the session (`tmux attach -t bouncer-<name>`) and answer. The answer covers the repository.

Three guards keep work in the worktrees:

| Guard | What it refuses | What it cannot stop |
|---|---|---|
| `.claude/hooks/worktree-guard.sh` (and `.agents/hooks/worktree-guard.sh` for Antigravity) | An edit by Claude's Edit, Write or NotebookEdit tool, or Antigravity's `edit_file` or `write_file` tool, outside the session's own worktree. | A file written by a shell command. |
| `scripts/guard.sh commit` (pre-commit) | A commit on `main`, and in the sandbox any commit in the main checkout. | `git commit --no-verify`, a fast-forward `git merge`, `git branch -f`. |
| `scripts/guard.sh push` (pre-push) | A push that changes `main` on the remote. | `git push --no-verify`. |

Only branch rules on GitHub cannot be skipped from this machine. They are set. The section
"GitHub" below says what they hold and what they do not.

One more guard is not about worktrees: it keeps agents from filing issues by hand.
`.claude/hooks/issue-guard.sh` refuses a command for Claude's Bash tool that holds `gh issue
create` or `gh issue new`, even as words in text. `.agents/hooks/issue-guard.sh` delegates
Antigravity's `run_command` tool to the same check. Neither can stop a variable in place of
`gh`, `gh api`, a `gh` alias, a script that calls `gh`, or a session started elsewhere.

A session that was started in the main checkout has no worktree. The edit guard lets it
write only to `.bouncer-dev/` there, until its current folder is inside a worktree. The stop
hook judges the checkout a session was started in. It follows a session into a worktree only
when the session was started in the main checkout.

Build directories are per checkout, so agents do not block each other. Results are filed by
tree hash, and each worktree has its own `.bouncer-dev/`. Each worktree costs two build
directories under `~/.cargo/build/`, and nothing removes them.

`scripts/tests/guards.sh` tests the guards and `scripts/tests/agent.sh` tests the launcher.
Both are steps in `scripts/ci.sh`. `scripts/tests/guards.sh` runs every
`scripts/tests/guards-*.sh` suite in sorted order. Each suite runs in its own temporary
repository through `scripts/tests/guard-helpers.sh` and `scripts/tests/lib.sh`, and any
single suite can be run directly:

- `scripts/tests/guards-config.sh` — `.claude/settings.json` and `.agents/` configuration.
- `scripts/tests/guards-git-hooks.sh` — `scripts/guard.sh` and `.githooks/`.
- `scripts/tests/guards-issue.sh` — Claude and Antigravity `issue-guard.sh`.
- `scripts/tests/guards-review.sh` — `review-guard` hooks and `scripts/review-evidence.sh` round caps.
- `scripts/tests/guards-stop-gate.sh` — Claude and Antigravity `stop-gate.sh`.
- `scripts/tests/guards-worktree.sh` — Claude and Antigravity `worktree-guard.sh`.

Parallel sessions add or edit tests in their guard's own `guards-<topic>.sh` file, so
separate changes do not collide on a single file.

## Opening pull requests

Save the PR description outside the checkout or under the ignored `.bouncer-dev/` directory.
Run `just pr --title "Describe the change" --body-file .bouncer-dev/pr-body.md` with that file.
The command (`scripts/stack.sh open`) opens an independent branch against the repository's
default branch, which is `main` in Bouncer. When a change depends on another PR, pass
`--onto <branch>` to name that PR's head branch. `scripts/stack.sh base` prints the target
for a new PR and accepts the same override.

`open` refuses on the default branch and when there are changes that are not committed. It
fetches, and when the branch does not hold `origin/<base>` yet it merges it in with a signed
merge commit. On a conflict it undoes the merge and stops. It never rebases and never
force-pushes. It pushes through the pre-push hook, opens the pull request, and prints
`STACKED #<n> on <base>`. When the branch has an open pull request already it only pushes
and prints `EXISTS #<n> on <base>`, so it is safe to run again.

`just stack` (`scripts/stack.sh list`) prints open pull requests from non-bot authors, each stack from the
bottom to the top. `scripts/tests/stack.sh` tests all of this with a stand-in for `gh` and a
local remote. It is a step in `scripts/ci.sh`.

## Red, then green

Every behavior comes with a test that fails when the behavior is broken. `scripts/redgreen.sh`
lets a builder record that a new test was seen failing before the code was written, and
passing after it.

- `just red <test> <file>` runs that one test and records a red when exactly one test ran and
  it failed. `<test>` is the whole name that `cargo nextest list` prints after the binary,
  such as `tests::adds`. `<file>` is the file that holds the test.
- `just green <test>` runs it again and adds a green when it passes now.
- `scripts/redgreen.sh list` prints each recorded test as `red only` or `red then green`.

**It is an aid and a record for the builder. It is not a lock and it is not proof.** The
record is in `.bouncer-dev/redgreen/`, which the builder can write, and the tool runs whatever
`cargo` is first on PATH. A reviewer who must know runs the test.

It refuses the two ways this usually goes wrong, with a message and exit code 1:

- **A red that is not red.** The test passes already, no test of that name ran, more than one
  test ran, or the build failed before any test ran. A mistyped name runs no test, and that
  is never a red or a green. A compile error is not a red: add just enough code for the test
  to compile and fail, then run `just red` again.
- **A green from a changed test.** At red the tool keeps the SHA-256 of `<file>` and the tree
  hash. It refuses a green when the file has another SHA-256 now, and names both. It refuses
  when the tree hash is the same as at red, because then nothing was changed.

The SHA-256 is of the whole file. Keep a new test in a file that the fix does not touch, such
as a file in the crate's `tests/` folder. A test in the same file as the code it tests cannot
be made green, because the fix changes the file.

The test runs as in `scripts/ci.sh`, with the filter `test(=<name>)`. The tool decides from
the exit code of `cargo nextest` (0 passed, 100 a test failed, 4 no test ran, 101 the build
failed) and from the counts in the JUnit report that the `ci` profile writes. It never reads
the printed summary, and it refuses any outcome it does not know.

`scripts/tests/redgreen.sh` tests the tool with a stand-in for `cargo` in the required
`redgreen` CI step. That step exercises the helper. A reviewer still needs to verify a
particular change’s red/green evidence against the old and new code.

## Issue files

`just issue-check` (`scripts/issue-check.sh [DIR]`) checks the form of the issue files in
`issues/`: one folder for each epic, each with `epic.md` and at most 10 slices
named `01-<slug>.md` and so on. A finished epic's folder is removed after its issue is closed.
Each file must have the fixed headings, a short unique title and short text, and every "Done
when" item of a slice names a test, a command or a check in backticks. The full form is in
[issues/README.md](../issues/README.md). The limits are constants at the top of the script. It
prints one line for each problem, then PASS or FAIL. With no folder named and no `issues/`
folder, it passes. A named folder that is not there fails.

Mia's merge of a planning PR lets `scripts/issue-sync.sh` file or update the GitHub issues
from `main` (and add `no-file` or status comments). GitHub Project board 11 adds newly created
issues via its own GitHub-side board automation (currently defaulting to `Todo` until Mia sets
a `Needs Review` default column on Project 11). On 5 December 2026 Mia chose a two-step gate:
builders start work only on a slice on `main` that Mia has moved to `Ready` on Project 11 or
labeled `approved-to-build` (note: sandbox builders with repository-only tokens read labels
via `gh issue list` per [ADR 0003](adr/0003-token-reads-runs.md), so applying
`approved-to-build` guarantees visibility from `claude-bouncer`). Mia manages Project 11
columns (`Needs Review` → `Ready` → `In Progress` → `In Review` → `Done`), gate/status labels
(`approved-to-build`, `blocked-on-mia`), and workstream grouping labels (`stage-3-tooling`,
`stage-5-core`, `stage-6-proposal`, `dev-tools`); builders never edit issues or labels.
Builders post progress in their implementation PRs. A commit trailer naming the slice
(`Closes-slice: <path>`) lets `scripts/issue-sync.sh` link the PR and close the issue once the
commit reaches `main` (prefer merge commits over squash merges for PRs carrying `Closes-slice:`
until squash-merge closing is verified). An optional `Slice-note:` supplies a short progress
update.

To diagnose a filing or status problem, open the **issues** workflow, select a run and read
the **File the issues** step. Its summary gives create, update, label, close and status
counts. On a refused run, read the first error. A skipped read is recorded in the log. An operator can preview the
next reconciliation from **Actions → issues → Run workflow** on `main` with `dry_run` enabled
(the default). After correcting a file through a PR, the push to `main` triggers another run.
The organization needs the Epic and Task issue types for creation. The sync script checks
them even in a dry run. See the [issue guide](../issues/README.md) for file identity, status comments and recovery.

The current merge check validates issue **form**. Planning-only PRs (including new epics with
at least one slice) and closed-epic retirements use GitHub's native `bouncer-require-owner-review`
gate (no judge-side approval commit required). Binding product PRs to frozen criteria,
collecting isolated deterministic evidence, and checking test strength are defined in the
[Done when contract](done-when-contract.md). AI never blocks a merge (decided by Mia on 5 December 2026).
Today's workflow logs contain the CI checks and issue-sync results.

## Merge review

`/merge-review` in Claude Code, discovered via `.agents/skills.json` in Antigravity, or the
file `.claude/skills/merge-review/SKILL.md` for any other agent or a person. Antigravity
reads the single copy in `.claude/skills/` and uses the fallback in `SKILL.md` for the
`merge-lens` and `merge-refuter` subagent instructions in `.claude/agents/`.

`scripts/review-evidence.sh` collects what the review rests on, in
`.bouncer-dev/review/<tree>/`: the diff, the result of the checks, the advisories check when
a dependency changed, and a mutants run when Rust source changed. The mutants run breaks each
changed line on purpose and reports any break that no test noticed.

The review then reads the change through four lenses in separate subagents, tries to knock
down each finding in another subagent, and gives one of five verdicts: MERGE, MERGE AFTER
FIXES, DO NOT MERGE, SPLIT or CANNOT ASSESS.

## GitHub

Bouncer is a private repository. Three checked-in workflows run on GitHub-hosted ARM64 Linux runners.

| Workflow | When it runs | What to inspect |
|---|---|---|
| [ci.yml](../.github/workflows/ci.yml) | Pull requests, pushes to `main`, merge groups | The pinned judge checks 12 locked paths, `Cargo.toml` lints/profiles, and the `ci.yml` template, enforces two-lane PR classification, and runs `scripts/ci.sh` in `judge / checks`. The parallel `judge / workflows` job runs zizmor. Both must pass for `judge / verdict` to pass. |
| [advisories.yml](../.github/workflows/advisories.yml) | Daily at 06:17 UTC, manually, and on pushes to `main` changing a Cargo manifest, `Cargo.lock` or `deny.toml` | The `advisories` job runs `cargo deny check advisories`. |
| [issues.yml](../.github/workflows/issues.yml) | Pushes to `main`, selected PR and issue events, and manual runs | The `file` job checks out full `main` history and reconciles GitHub issues. It skips fork PRs, Dependabot-triggered runs and manual runs on other refs. |

CI and advisories request read-only contents. Issue sync reads contents and pull requests and
can write issues. Its token is scoped to the workflow. Sandbox builders run as `athurdekoos-bot`
with the narrow token described in [ADR 0005](adr/0005-builder-identity-and-judge-enforcement.md)
(superseding [ADR 0003](adr/0003-token-reads-runs.md)).

[Dependabot](../.github/dependabot.yml) checks weekly for crate and action updates with a
seven-day cooldown. The [PR template](../.github/pull_request_template.md) asks for the tree
hash, the CI result and the merge review verdict.

The following settings reflect Mia's 6 December 2026 decisions
([ADR 0005](adr/0005-builder-identity-and-judge-enforcement.md)).

- **Branch rules.** Two rulesets protect `main`: `bouncer-main` (zero bypass) requires a PR,
  signed merge commits only, and `judge / verdict` with non-strict up-to-date status checks;
  `bouncer-require-owner-review` requires one approving `@athurdekoos` code-owner review on
  the latest push with stale-review dismissal (admin PR-review bypass only; `athurdekoos-bot`
  cannot bypass either rule). `CODEOWNERS` names `@athurdekoos` for all paths.
- **Two-lane `judge / verdict` and locked files.** Product PRs (`crates/`, `Cargo.toml`,
  `Cargo.lock`, `*.rs`) follow the strict `Done when` slice contract (`approved-to-build` +
  `Closes-slice:` + `cargo-mutants`), with rare product overrides authorized natively by an
  `@athurdekoos` `APPROVED` review on the exact head SHA containing `Override-slice: <reason>`.
  Planning-only PRs, closed-epic retirements, and coherent governance/docs/tooling PRs use CI,
  locked-file checks, and `bouncer-require-owner-review` (no judge-side approval commits). The 12
  locked paths are `.cargo/`, `.config/`, `.github/CODEOWNERS`, `_typos.toml`, `clippy.toml`,
  `deny.toml`, `rust-toolchain.toml`, `rustfmt.toml`, `scripts/ci.sh`, `scripts/issue-check.sh`,
  `scripts/status.sh`, and `scripts/tree-hash.sh`, plus `Cargo.toml` lints/profiles and the
  `ci.yml` template (`scripts/tests/*`, `scripts/issue-sync.sh`, and
  `scripts/project-board-sync.sh` are unlocked).
- **Merging.** Mia merges PRs by hand using merge commits only (`squash` and `rebase` are off,
  and GitHub deletes merged branches).
- **Actions.** The repository requires SHA pins for actions and allows GitHub-owned actions,
  `taiki-e/install-action`, and `Swatinem/rust-cache`. The CI caller also pins the organization's
  reusable judge workflow. Changes to a protected check follow the
  [judge rollout procedure](https://github.com/Kim-Thurdekoos-Technologies/bouncer-judge#who-may-change-it).

The token in the sandbox can read runs and issues since 4 December 2026 (record 0003). To
read the verdict, take the full hash of the head of the pull request (`git rev-parse HEAD`; a
short hash gives an empty list and no error). Run `gh run list --commit <sha> --workflow ci.yml`
and `gh run view <id> --json jobs` on the newest run. Only `judge / verdict` with "completed"
and "success" is a pass. No run, a run not completed, or any other result is not a verdict.

Automatic PR review by Claude remains an open advisory tooling choice. The checked-in
workflows run deterministic checks only, and the planned [judge contract](done-when-contract.md)
is deterministic only; AI never blocks a merge. The repository has no merge queue rule. Code
security and secret scanning were disabled at the time of this review.
