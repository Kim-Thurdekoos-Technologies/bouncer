# Publish the current Shape diff on a Bouncer pull request

## Outcome

Mia's chosen publisher renders the PR head with the script from slice 03 and updates the comment from slice 01.

## Done when

- After Mia chooses GitHub Actions or the sandbox's `just pr`, open a trial PR with a test source list and changed
  JSON transition. `gh api` finds one marked comment showing the change.
- Push a second transition through that route. `gh api` shows the same comment ID with the new
  diff. A PR with unchanged tables shows "No program changed shape."
- Force generation and posting failures separately. The publisher reports each cause.
  `gh pr checks` still shows a passing `judge / verdict` on an otherwise passing PR.
- For Actions, `zizmor` passes and the writer runs trusted code only. For the sandbox,
  `just pr` still succeeds when posting fails.

## Not in this slice

- Adding engine tables or a merge requirement.

## Read first

- `issues/shape-diff-comment/01-post-or-update.md`
- `issues/shape-diff-comment/03-render-shape-diff.md`
- `scripts/stack.sh`
