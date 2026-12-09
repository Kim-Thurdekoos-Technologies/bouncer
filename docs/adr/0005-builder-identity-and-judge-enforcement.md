# 0005 Builder identity, sandbox isolation, and judge enforcement

**Status:** Accepted on 2026-12-06 (Pacific time), amended on 2026-12-06 (Decisions 1, 2a, and 3)
and on 2026-12-08 (Dual-PAT sandboxes, Split Rulesets, and blocking decision-model CI).
Written by Antigravity on 2026-12-06 (UTC) from Mia's 6 December 2026 decisions (`J1`–`J6`) in
the planning session. Point 1 supersedes the shared-account sandbox token in
[record 0002](0002-judge-repository.md) (point 4) and [record 0003](0003-token-reads-runs.md).

## Context

Records [0002](0002-judge-repository.md) and [0003](0003-token-reads-runs.md) set up `bouncer-judge`
and a narrow sandbox token under Mia's own GitHub account. That arrangement could not stop a
sandboxed builder from merging its own passing PR, could not distinguish Mia's GitHub actions from
the builder's, and left open the judge-hardening slices in `issues/judge-gaps/` (covering protected
files `#35`, judge self-protection `#36`, deleted or loosened tests `#37`, and epic completeness
`#70`–`#71`) and the deterministic slice gate in `issues/done-when/` (`#61`–`#65`). On 6 December
2026 Mia answered six governance and judge questions (`J1`–`J6`) to settle these controls before
Stage 5 Rust product code begins.

## Decision

1. **Dedicated builder account and two-ruleset `bouncer` protection (`J1`).**
   - Run sandboxed builders as the dedicated GitHub account `athurdekoos-bot` with Write access on
     `bouncer` only, while the organization keeps `default_repository_permission = none` and
     `members_can_create_repositories = false` so `athurdekoos-bot` has zero access to
     `bouncer-judge` or other private repositories.
   - Give `athurdekoos-bot` a static fine-grained personal access token scoped to `bouncer` only:
     `contents: write`, `pull_requests: write`, `actions: read`, and `issues: read` (no `workflows`,
     no `bouncer-judge`, no admin rights).
   - Protect `bouncer`'s `main` branch with two GitHub rulesets:
     - `bouncer-main` (zero bypass): requires a pull request, `judge / verdict`, a strict
       up-to-date `main` base, and merge commits only.
     - `bouncer-require-owner-review`: requires one approving code-owner review on the latest push
       with stale-review dismissal, granting pull-request bypass only to repository admins so Mia
       does not deadlock on her own planning PRs while `athurdekoos-bot` cannot bypass either rule.
2. **Local sandbox isolation (`J2`).**
   - Set `ssh.agentForwardingEnabled = false` globally in `sbx`.
   - Apply per-sandbox network deny rules blocking GitHub SSH (`github.com:22`, `*.github.com:22`,
     `ssh.github.com:443`, `**:22`).
   - Use a dedicated signing-only SSH key registered on `athurdekoos-bot` for sandbox commits.
   - Never mount `proj-mgmt` in builder sandboxes, preserving the white-room boundary.
3. **Expanded protected-file verification in `bouncer-judge` (`J3`, `issues/judge-gaps/01-judge-covers-every-file.md`, `#35`).**
   - Parse-compare `Cargo.toml` instead of byte-matching the full file:
     - Keep root `Cargo.toml` a virtual workspace manifest (allow only `[workspace]` and `[profile]`
       top-level tables; reject `[package]`, `[lints]`, `[lib]`, `[[bin]]`, and root dependency
       tables).
     - Exact-lock `[workspace]` (`resolver`, `members = ["crates/*"]`, no `exclude` or
       `default-members` drift), `[workspace.lints.*]`, `[workspace.package]` (`edition`,
       `rust-version`, `publish`), and the entire `[profile]` section against judge policy (so
       `overflow-checks` and `debug-assertions` cannot be weakened in any profile).
     - Across both root `Cargo.toml` and `crates/*/Cargo.toml`, reject `[patch.*]`, `[replace]`,
       non-member local `path` dependencies, and any extra `Cargo.toml` outside `crates/*`. Normal
       `[workspace.dependencies]` registry additions and member `crates/<name>` path entries remain
       allowed.
     - Require every member crate under `crates/*/Cargo.toml` to inherit `[lints] workspace = true`
       plus `edition.workspace = true`, `rust-version.workspace = true`, and
       `publish.workspace = true`, with no `[profile]` override. Reject manifest flags that disable
       or skip tests, doctests, or targets (`test = false`, `doctest = false`, `autotests = false`,
       `autolib = false`, `autobins = false`, `harness = false` on any target, `required-features`
       on targets, and `[lib] crate-type` omitting `"lib"`/`"rlib"`) unless Mia records a scoped
       exemption in `bouncer-judge`.
   - Exact-compare `.github/CODEOWNERS`, `scripts/issue-check.sh`, `scripts/issue-sync.sh`, and
     `scripts/tests/*.sh` against judge-owned copies alongside the existing protected files. Reject
     symlinks for all protected files and their ancestor directories, and reject unknown extra files
     in `.cargo/`, `.config/`, and `scripts/tests/`. Reject shadow config files repo-wide: any
     `clippy.toml` or `rustfmt.toml` outside the repository root, any `CODEOWNERS` outside
     `.github/CODEOWNERS`, and any `.clippy.toml`, `.rustfmt.toml`, `typos.toml`, `.typos.toml`,
     `.ignore`, or `rust-toolchain` anywhere in the repository.
   - Verify `.github/workflows/ci.yml` against a judge-owned template with a 40-char hex SHA pin.
4. **Judge self-protection and test-deletion detection (`J4`, `issues/judge-gaps/02`–`03`, `#36`–`#37`).**
   - Protect `bouncer-judge` `main` with its own required `self-check` CI workflow and ruleset (`#36`).
   - Compare base against head in `bouncer-judge` to reject deleted or newly `#[ignore]`d Rust
     tests and doctests (`#37`), unless Mia records a scoped exemption in `bouncer-judge`.
5. **GitHub-native and judge-backed slice authorization (`J5`, `issues/done-when/02`–`05`, `#62`–`#65`).**
   - Path classification: planning paths are conforming epic and slice files
     (`issues/<epic>/epic.md`, `issues/<epic>/<NN>-<slug>.md`) and `PLAN.md`. All other repository
     paths (including `docs/`, `AGENTS.md`, manifests, `issues/_templates/*`, `issues/README.md`,
     arbitrary files under `issues/`, scripts, CI workflows, and Rust code) are implementation.
     Reject any PR mixing planning and implementation paths immediately.
   - Planning-only PRs require Mia's protected maintainer approval record in `bouncer-judge` bound
     to the PR's exact final head SHA and changed paths (alongside `bouncer-require-owner-review`).
     Epic-retirement PRs require a closed epic plus Mia's protected retirement approval removing
     exactly that epic's base files while preserving approval and verdict history.
   - On `pull_request` and `merge_group` events for implementation PRs, verify `Closes-slice:` names
     a frozen slice file on `main` whose GitHub issue is `OPEN`, has not already landed on `main`,
     and carries Mia's `approved-to-build` label (unwritable under `issues: read`). Parse
     `Done when` verbatim from `main`. On post-merge `push` to `main`, verify against the immutable
     judge-side approval record captured before merge so concurrent `issue-sync` closure cannot
     race the lookup.
   - Store behavioral negative controls, exceptions, and explicit PR overrides in `bouncer-judge`;
     when Mia records a PR override, it governs over `Closes-slice:` and any mismatch fails.
6. **Rollout order, developer checks, and first Stage 5 pilot (`J6`).**
   - Finish all pre-Stage-5 judge and slice-gate prerequisites before starting general Stage 5
     Rust product code: `issues/judge-gaps/` (`#35`–`#37`, `#70`–`#71`), `issues/done-when/`
     (`#61`–`#65`), and the separate slice-gate activation epic (planned separately for wiring,
     qualification trials, and the caller-workflow cutover pin).
   - Use `issues/required-measurements/01-check-required-results.md` (`#115`) as the first Stage 5
     Rust pilot slice to verify the enabled deterministic slice gate end-to-end before broader
     Stage 5 implementation proceeds.
   - Wire `D-01` (whole-engine grade) and `D-02` (multi-builder round review) from
     [docs/description/feature-catalog.md](../description/feature-catalog.md) during Stage 5,
     keeping `D-01`'s frozen requirements register in `bouncer`, hash-locked by `bouncer-judge`.

## What follows

- A sandboxed builder cannot merge its own unapproved PR (any non-admin merge requires Mia's
  approving code-owner review on the latest push), cannot set `approved-to-build`, cannot replay a
  closed slice, cannot read `bouncer-judge`, cannot weaken lints, profiles, `CODEOWNERS`, scripts,
  tests, or `ci.yml`, and cannot reach GitHub over forwarded SSH agent keys.
- Point 1 supersedes the shared-account sandbox token in
  [record 0002](0002-judge-repository.md) (point 4) and [record 0003](0003-token-reads-runs.md),
  and follow-up PRs align (as refined by `## Amendment (2026-12-06, Decisions 1, 2a, and 3)`
  for the follow-up split and locked-file/strict-base items below):
  - [docs/done-when-contract.md](../done-when-contract.md) (points 4, 5, 6, 13, and 14),
    [issues/README.md](../../issues/README.md), and [docs/development.md](../development.md)
    (GitHub rules, protected files, `approved-to-build`, and path classification),
  - [AGENTS.md](../../AGENTS.md) in its own dedicated PR,
  - `.github/CODEOWNERS` in its own dedicated PR, and
  - a separate planning-only PR aligning affected `issues/judge-gaps/`, `issues/done-when/`, and
    `issues/whole-engine-grade/` files with the accepted record.

## Amendment (2026-12-06, Decisions 1, 2a, and 3)

On 6 December 2026 Mia approved three refinements over points 1, 3, and 5 above:

1. **Native GitHub approvals (Decision 1).** Retire judge-side per-PR approval commits for
   planning PRs, closed-epic retirements, and new epics (at least one slice). Those PRs rely on
   GitHub's native `bouncer-require-owner-review` gate. Rare product overrides without a slice are
   authorized natively by an `@athurdekoos` `APPROVED` review on the exact head SHA containing
   `Override-slice: <reason>` (or verified maintainer commits with `Override-slice: <reason>`).
2. **Non-strict `bouncer-main` status checks (Decision 2a).** Set
   `strict_required_status_checks_policy = false` on `bouncer-main` (native GitHub merge queues
   are unavailable on private GitHub Team repos) and rely on disjoint waves plus post-merge
   `push` to `main` checks, while keeping stale-review dismissal on `bouncer-require-owner-review`.
3. **Two-lane workflow and unlocked test/sync scripts (Decision 3).** Apply the strict
   `Done when` slice contract (`approved-to-build`, `Closes-slice:`, `cargo-mutants`) only to the
   product lane (`crates/`, `Cargo.toml`, `Cargo.lock`, `*.rs`), and use a lightweight coherent
   governance lane for docs, ADRs, hooks, workflows, and scripts (never mixed with product or
   planning files). Unlock `scripts/tests/*`, `scripts/issue-sync.sh`, and
   `scripts/project-board-sync.sh` in `bouncer-judge` so script fixes ship with tests in one PR.

## Amendment (2026-12-08, Dual-PAT sandboxes, Split Rulesets, and Blocking Decision-Model CI)

On 8 December 2026 (Pacific time) Mia approved four architectural refinements over points 1 and 2
and over the 5 December non-blocking AI rule:

1. **Three-plane workspace and dual single-repo PATs for `athurdekoos-bot` (amends points 1 and 2).**
   - Strategic coordinator sessions run on Mia's Mac in `~/dev/bouncer-parent/` (holding
     `HANDOFF.md` and `LOG.md` outside both git repositories) above `bouncer/` and `bouncer-judge/`.
   - Reuse `athurdekoos-bot` across both repositories with two strictly separate single-repo
     fine-grained PATs stored mode `0600` outside git in `~/.config/bouncer-sandboxes/` and injected
     per-sandbox via `sbx`:
     - `shell-bouncer` (initially provisioned as `agy-bouncer`, mounts `~/dev/bouncer-parent/bouncer/`
       only): scoped strictly to `bouncer` (`contents: write`, `pull_requests: write`,
       `actions: read`, `issues: read`; `workflows: write` OFF; `bouncer-judge` returns HTTP `404`).
     - `shell-bouncer-judge` (initially provisioned as `agy-bouncer-judge`, mounts
       `~/dev/bouncer-parent/bouncer-judge/` only): scoped strictly to `bouncer-judge`
       (`contents: write`, `pull_requests: write`, `workflows: write`, `actions: read`,
       `issues: read`; `bouncer` returns HTTP `404`).
   - Each sandbox runs Antigravity (`agy`) autonomously inside `sbx` with its own container-generated
     signing-only SSH key registered on `athurdekoos-bot`, `ssh.agentForwardingEnabled = false`,
     `--static-mcp none`, `--skills off`, per-sandbox network deny rules blocking GitHub SSH/port 22,
     `ssh.github.com:443`, `api.cloudflare.com`, and Gmail mail ports, and single-repo workspace
     isolation (Mia lifted the formal white-room restriction on 8 December 2026; builder sandboxes
     still mount only their own repository).
2. **Zero-approval admin-only merge lock trial (refines point 1).**
   - Trial replacing mandatory code-owner approval clicks with a dedicated Admin-bypassable `update`
     restriction ruleset on `main` (`0` required approvals) on `bouncer-judge` first
     (`bouncer-judge-admin-merge-only` alongside zero-bypass `bouncer-judge-main`). This blocks
     `athurdekoos-bot` from merging passing PRs while giving `@athurdekoos` a one-click merge. Roll
     to `bouncer` only after Mia confirms the one-click merge experience on `bouncer-judge`.
3. **PyTorch/NumPy-style blocking decision-model CI under Split Rulesets.**
   - Supersedes the 5 December "AI never blocks anywhere" rule for GitHub pull request checks.
   - `bouncer-judge` emits 4 transparent, per-category GitHub Check Runs backed by hosted Fastino
     GLiDE (`fastino/GLiDE`, serving ID `glide_ro27`, `store: false`, `X-Fastino-Data-Retention`
     exit-5 stop; `promise-match`, `scope-discipline`, `pr-description-match`, `mutant-triage`)
     strictly after deterministic checks pass (`judge / verdict`, `deterministic / *`).
   - Enforced on `main` through **Split Rulesets**:
     - **Ruleset A (zero-bypass):** deterministic checks (`judge / verdict` / `deterministic / *`)
       remain strictly non-bypassable.
     - **Ruleset B (Admin-bypassable):** per-category decision-model checks (`decision-model / *`)
       block merges immediately for builders, while `@athurdekoos` alone can override a false
       positive or model outage without weakening deterministic rules.
4. **Tailored `bouncer-judge` builder and eval kit.**
   - `bouncer-judge` uses native GitHub Issues (`gh issue list --label ready`, reconciled under
     `bouncer-judge#29`–`#82`), a minimal parallel worktree/guard/PR kit (`just check`, `just agent`,
     `just pr`), and a local fixture-repo plus live Fastino GLiDE calibration eval runner
     (`just eval`). Live `FASTINO_API_KEY` keys stay container-only outside git in
     `~/.config/bouncer-judge/eval.env` (mode `0600`, guarded by `gitleaks`; Mia declined a separate
     spend cap on 8 December 2026).
