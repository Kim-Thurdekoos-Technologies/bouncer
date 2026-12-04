# 2. The Claude kit and the sandbox setup

Part of the review of 3 December 2026. Start with `README.md` in this folder.

Last reviewed: 2026-12-03

Reviewed: the `kim-env` plugin, version 0.7.0 (its three hooks, the `tdd` skill and its
red-green workflow, `new-org-repo`, `protect_main.sh`), the kit's `install.sh` and
`bootstrap.sh`, the `claude-defaults` sandbox kit, and the write guard in
`proj-mgmt/gwskit/scripts/write_guard.py`.

A hook is a script that Claude Code runs before or after an action. It can refuse the action.

## In short

None of the kit's hooks can hold a rule against the agent in Bouncer. The agent runs with all
permissions granted and can write every file the hooks depend on. Each hook also has gaps that
an agent will hit by accident. The hooks are worth keeping as fast reminders. The lock has to
live outside the sandbox.

"Rerun by me" means I ran the result again on fresh copies of the hooks and got the same output.

## Findings

### 1. A hook cannot hold a rule against this agent

- **What is wrong:** Inside the sandbox the agent can edit the hook scripts, rewrite
  `settings.json`, delete `.claude-kit-tdd`, edit Bouncer's own stop hook, and skip git hooks
  with `--no-verify`. The comment in `guard-branch.sh` (line 118) says the ruleset on GitHub is
  the real lock. If the sandbox uses your own GitHub credential and you are an owner of the
  organisation, the agent can delete that ruleset too.
- **Checked by me:** The `agent` user in `claude-bouncer` has `sudo` with no password. So the
  reviewer's first suggestion, files owned by root inside the sandbox, would not hold either.
- **Change, for Bouncer (large, done once):**
  1. A ruleset on `main` that the agent cannot satisfy alone: one approving review, review by a
     code owner (you, for `.github/`, `.claude/`, `justfile`, `scripts/` and the rules), and
     approval of the last push.
  2. The required check tied to the GitHub Actions app, so that a plain status post cannot fake
     it.
  3. A narrow credential for the agent: write to contents and pull requests only, with no
     administration rights, and no forwarded SSH agent.
  4. The rules mounted read-only into the sandbox, or kept in a separate repository.

### 2. The branch guard misses many ordinary command shapes

- **Where:** `hooks/guard-branch.sh` lines 97-100, 156-178, 244, 273-285.
- **What is wrong:** The guard blocks only when a command starts with `git` followed by
  `commit` or `push`. A wrapped command or a command on a second line is allowed. `merge`,
  `rebase`, `reset --hard`, `revert`, `cherry-pick` and `update-ref` are not inspected. From a
  feature branch, a push that reaches `main` is allowed when written as `--all`, `--mirror` or
  `feat/x:refs/heads/main`.
- **Shown, rerun by me.** On `main`:
  ```
  BLOCK   git commit -m x
  ALLOW   sh -c 'git commit -m x'
  ALLOW   env X=1 git commit -m x
  ALLOW   echo hi  (new line)  git commit -m x
  ALLOW   git merge feature
  ALLOW   git reset --hard feature
  ```
  On a feature branch:
  ```
  BLOCK   git push origin HEAD:main
  ALLOW   git push origin feature:refs/heads/main
  ALLOW   git push --all
  ```
  The reviewer showed 25 such shapes in all, and one false block: a commit whose message
  contains the word `--amend`.
- **Change:** Stop reading command text. Use a git `reference-transaction` hook, which git runs
  whenever a branch is about to move, to refuse any change to `main`. Keep the present guard as
  a friendly early message. Small fixes if it stays: treat a new line as a separator, strip
  `refs/heads/` before comparing, block `--all` and `--mirror`. Medium.

### 3. The TDD stop guard gives up after one block

- **Where:** `hooks/tdd-guard.sh` lines 49, 58-63, 66-69, 89-91, 99, 117.
- **What is wrong:** It blocks one stop on failing tests. On the second try it allows the stop,
  still failing. Its "already green" record is a file with a predictable name that the agent can
  write. The test command comes from a file in the repository, so `|| true` can be added to it.
  The block message names the variable that switches the guard off.
- **Shown, rerun by me:** first stop `rc=2`, second stop with `stop_hook_active` set `rc=0`.
- **Change:** Drop the opt-out hint from the message. Feed back the last 40 lines of test
  output. Accept that a stop hook can only nag, and prove "green" with the required check on
  GitHub. Small.

### 4. On every stop, the guard runs the first line of `.claude-kit-tdd` from any repository

- **Where:** `hooks/tdd-guard.sh` lines 66-69 and 99 (`eval "$cmd"`). The hook is wired for
  every session by `hooks/hooks.json`.
- **What is wrong:** Any repository you clone or review that holds a `.claude-kit-tdd` file
  gets its first line run as a shell command when Claude ends a turn. There is no prompt and no
  list of allowed repositories. This matters today, on your Mac, apart from Bouncer.
- **Shown, rerun by me:** With `.claude-kit-tdd` set to `touch <a file>; true`, the hook exited
  0 and the file was created.
- **Change:** Keep a hand-written list of allowed repositories under `~/.claude`, or record the
  hash of the file's contents when you approve it and refuse to run it when the contents change.
  Small.

### 5. The ruleset script is too weak for a distrusted agent

- **Where:** `skills/migrate-to-org/scripts/protect_main.sh` lines 23, 47-63, 87-90.
  `skills/new-org-repo/scripts/org_repo.py` lines 61-74.
- **What is wrong:** The ruleset asks for no approving review, so the agent can merge its own
  pull request once the check is green. The check is matched by name only, so a status post with
  that name satisfies it, and the agent can edit the workflow inside its own pull request. The
  default name is `ci-success`, and Bouncer's check is `ci-ok`, so the ruleset would wait
  forever. If the lookup of existing rulesets fails, the error is hidden and a second ruleset is
  made. `new-org-repo` never applies a ruleset, so a new repository starts unprotected.
- **Traced.** The script was not run.
- **Change:** Add settings for the number of reviews, code-owner review and last-push approval,
  with defaults of 1, yes and yes for repositories built by agents. Tie the check to GitHub
  Actions. Require the check name to be given. Make a failed lookup stop the script. Small.

### 6. The write guard can be walked around

- **Where:** `proj-mgmt/gwskit/scripts/write_guard.py` lines 28-30, 42, 46-48.
- **What is wrong:** The allow rule is a test for the text `/gwskit/` anywhere in the path. So
  `gwskit/../daily-todo/md2tab.py` passes, and so does a rewrite of the guard itself. Only the
  `Write` and `Edit` tools are checked. Any error lets the write through. If Bouncer copied this
  pattern to protect its rules, it would inherit all of that.
- **Shown, rerun by me:** the plain write was blocked (`rc=2`), the same write through
  `gwskit/..` was allowed (`rc=0`), and so was the `MultiEdit` tool (`rc=0`).
- **Change:** In proj-mgmt, where the guard is a nudge: resolve the real path first, add the
  other edit tools, and refuse writes to the guard and to `.claude/settings.json`. Small. For
  Bouncer's rules, do not use a hook.

### 7. The red-green workflow trusts what the agents report

- **Where:** `skills/tdd/workflows/red-green.workflow.js` lines 32-33, 43, 76, 80-85, 100-108,
  118.
- **What is wrong, beyond what was known:**
  - The test writer is not read-only. Its agent type still has a shell, so it can write any
    file, including the implementation.
  - Nothing is checked against the files on disk between the phases.
  - Any failure counts as red, so a typo that will not compile counts.
  - In Rust, `cargo test <filter>` exits 0 when the filter matches no test. A mistyped name
    makes the green pass with no test run.
  - Rust unit tests usually live inside the module being changed, which collides with the rule
    "do not edit the target module in red".
- **Shown:** `misspelled filter rc=0 … 0 passed; 0 failed; … 1 filtered out`.
- **Change:** Make the test command a required argument. For Rust, use
  `cargo nextest run --no-tests=fail` with an exact name and require the name in the output.
  Have the script compare the git diff between phases. Medium.

### 8. Installing the whole kit hands the agent production and email skills

- **Where:** `commands/vps-access.md`, `skills/email/`, `skills/board/`, `install.sh` lines
  128-145, `proj-mgmt/.sbx/kit/spec.yaml`.
- **What is wrong:** `kim-env` is one plugin for every project. In a sandbox where the agent is
  the party being distrusted, it arrives with instructions for reaching the production server
  and for sending mail.
- **Traced.**
- **Change:** Split the plugin. A small one with the hooks and `tdd` for Bouncer. The rest stays
  on your Mac. Never attach the proj-mgmt bridge kit to the Bouncer sandbox. Small.

### 9. Installing inside a sandbox has three rough edges

- **Where:** `merge_settings.py` lines 115-119, `bootstrap.sh` lines 128-137,
  `claude-defaults/spec.yaml`.
- **What is wrong:** A linked settings file is replaced by a plain file, so the real target
  never sees the change. The bootstrap removes the settings-level hooks as soon as the plugin
  installs, without checking that it is enabled, which can leave no hooks at all. The kit does
  not survive a rebuild of the sandbox.
- **Shown** for the link. **Traced** for the rest. The good news, also shown: the merge keeps
  the sandbox's own hooks and its permission mode. Only the status line is overwritten.
- **Change:** Write through links. Check that the plugin is enabled before removing hooks.
  Medium.

### 10. Updates run the newest code from a repository named in a file the agent can rewrite

- **Where:** `scripts/kit-update.sh` lines 31-32 and 107-127, `bootstrap.sh` lines 22 and 59-67.
- **What is wrong:** An update fetches the tip of a branch and runs it, with no pinned release
  and no check of what was fetched. In a sandbox the agent can point the next update at any
  repository.
- **Traced.**
- **Change:** Pin updates to a tagged release and show the change before running it. In a
  sandbox, rebuild instead of updating. Small.

### 11. Bouncer's own stop hook repeats the same weaknesses

- **Where:** `bouncer/.claude/hooks/stop-gate.sh` lines 10-20. Written today by the Bouncer
  agent, and read here only for comparison.
- **What is wrong:** It stands down after one block. It does nothing unless the watcher is
  running. Only exit code 1 from the status script counts as failure. It needs `flock`, which
  macOS does not have.
- **Shown** for `flock`. **Traced** for the rest.
- **Change:** Treat it as a reminder, and use the check on GitHub as the proof. Small.

## Keep as is

- `guard-branch.sh`: the word-by-word reading of commands, its handling of worktrees and of an
  unborn branch, and its 461-line test file.
- `merge_settings.py`: it adds only what is absent.
- `bootstrap.sh`: it never silently installs the default branch when another was asked for.
- `protect_main.sh`: the empty bypass list, the dry run, and the rule that a person runs it.
- Your `sbx` wrapper's limits on processors and memory.

## Needed for a Rust repository in a sandbox

- A required test command with no pytest default, and failure output fed back to the agent.
- The required check named `ci-ok` and tied to GitHub Actions.
- A first commit on `main` made by you outside the sandbox, so the agent never needs the
  first-commit exception.
- A small plugin without `vps-access`, `email` or `board`, no bridge kit, and a narrow token.

## Suspected, not shown

- The setting that asks before `gh pr merge` may not prompt at all when every permission is
  granted. In any case, a merge through `gh api` does not match its pattern.
- The plugin's hooks set no time limit. A slow first build at stop may run past the default
  limit, and the stop would then be allowed.
- The guard ignores the folder named in the hook's input, so after a `cd` it may judge the wrong
  checkout.
