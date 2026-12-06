# Harden multi-agent worktree guards and hooks

## Outcome

Multi-agent launcher, worktree guards, and git hooks fail closed on macOS and Linux, verify pushed commits, and are backed by strict shell tests.

## Decision

On 5 December 2026 Mia approved running the deferred multi-agent tooling review before building Bouncer. Four blind reviewers returned MERGE AFTER FIXES with nine confirmed defects.

## Done when

- Worktree edit guards resolve paths portably on macOS, fail closed on deleted `CLAUDE_PROJECT_DIR` or APFS case variants, and pass strengthened guard tests.
- Watcher checks detect missing `flock` instead of reporting an active watcher, and stop-gate tests prove allow and block paths.
- The launcher validates inputs and worktree ancestry before mutating git state, and worktree sessions run trusted hooks and scripts from the main checkout.
- Pre-push verifies pushed commit SHAs, and guard and launcher scripts fail closed on unborn HEAD or git errors.

## Not in this epic

- Antigravity launcher support or `.agents` hook wiring.
- Changes to judge-protected files or `bouncer-judge` workflows.
- Container or sandbox network rules.

## Open questions for Mia

- Should worktree builders on macOS stay allowed with case-insensitive path canonicalization, or run only inside case-sensitive Linux sandboxes?
- Should the launcher stop fetching `origin/main` automatically when reopening an existing local worktree branch?
