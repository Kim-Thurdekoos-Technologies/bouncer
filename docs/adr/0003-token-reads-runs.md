# 0003 The sandbox token reads runs and issues

**Status:** Accepted on 2026-12-04. The planning session asked Mia whether she accepts the
record as written, and she said "yes". Written by Claude on 2026-12-04. Mia had already made
the change on GitHub on 2026-12-04. What she accepted is this written account of it. It adds
to point 4 of the decision in record 0002.

## Context

Record 0002 gives the builders in the sandbox a narrow token that may write code and open
pull requests. With it, a session in the sandbox could not see the result of `judge / verdict`,
the runs of the job that files issues, or the issues. On 4 December 2026 Mia pasted that
output into the session that built the issue tooling ten times, between 20:43 and 21:06 UTC.
That session proposed to let the token read more. Mia answered "Okay yes lets change this
permission" at about 21:06 UTC, made the change herself on GitHub, and said "done" at about
21:20 UTC.

## Decision

The token also reads the runs of workflows and the issues. It still writes only code and
pull requests. The session asked Mia to set four repository permissions to read-only:
Actions, Issues, Commit statuses, and Checks if the list offered it. Which of them she set,
the session cannot read.

## What follows

The session checked these from the sandbox right after, at about 21:20 UTC, with gh 2.106.0.

- **Reads that work.** `gh run list`, `gh run view --log`, `gh issue list`, and
  `gh run view <id> --json jobs`.
- **Reads still refused.** `gh pr checks` and the REST list of check runs for a commit
  answer "Resource not accessible by personal access token".
- **How to read the verdict.** A result belongs to one commit. `<sha>` is the full hash of
  the commit at the head of the pull request (`git rev-parse HEAD`). Run `gh run list
  --commit <sha> --workflow ci.yml --json databaseId,headSha,status,conclusion`, then
  `gh run view <id> --json jobs`. A short hash gives an empty list and no error. When the
  commit has more than one run, take the newest. Only `judge / verdict` with "completed" and
  "success" is a pass. No run, a run that has not completed, or any other result is not a
  verdict. Tried at about 21:23 UTC, it printed run 47423426196, "completed", "success", for
  d488326 (pull request 38), and run 47423634943 for pull request 39.
- **Writes still refused.** Adding a label to issue 34 answered 403. The repository
  `bouncer-judge` still answers 404.
- **The cost, named to Mia before she chose.** Record 0002 says under "What this stops" that a
  builder "cannot read or write the judge". Now a builder cannot open the judge's files, and
  can read the logs of its runs. The log of run 47423426196 has 699 lines, and 7 of them hold
  the word `bouncer-judge`.

## Not checked

- Whether a builder can now change a check, a workflow file, a setting or a rule. None of
  that was tried again on 4 December 2026. Pushing a workflow file was refused when the
  token was made.
- Whether the token's end date, 3 January 2027, changed.
