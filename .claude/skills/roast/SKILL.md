---
name: roast
description: Run ponytail-review in a fresh context with high effort & no conversation history
context: fork
background: false
disable-model-invocation: true
effort: high
---

Invoke the ponytail-review skill and follow it to review: $ARGUMENTS

If no target is given, review everything on this branch, including
uncommitted work: `git diff $(git merge-base HEAD $(git symbolic-ref --short refs/remotes/origin/HEAD))`,
plus any untracked files listed by `git status --short`.
If `origin/HEAD` isn't set, use the merge base with `main` or `master`, whichever exists.

## Evidence, not assumptions

Every claim in the report rests on something you ran in this session.
Reading the code tells you what it does. To know how much that matters,
you have to measure:

- **Each finding** gets a fifth part, `Evidence:`, naming the command,
  test, query or file read that proves the case, and what it returned.
- **Load and impact** ("normal load", "rare", "nobody uses it", "matches
  the intent") come from numbers: logs or request counts, live data
  (read-only MCP or connector), `git log`/`git blame`, a count of affected
  records. Give the number and where it came from. The load line reads
  `Load: <number> <unit> over <period> (<source>)`, e.g. requests per day
  to the changed endpoints from the logs.
- **A suspected bug** gets reproduced: a failing test or a scratch script
  in the scratchpad, run once. If you can't reproduce it, drop the finding
  or say it is unconfirmed.
- **Side-effect checks** (a generator, a formatter, a build) get run, then
  diffed, then `git restore`d. A file being rewritten is no reason to skip it.
- **Sibling repos** (frontend, other services) next to this one get
  grepped before you guess how they use the change.
- **`Not checked:`** lists only what no tool here can reach, each with the
  reason (no access, would write to production, costs money). Anything
  reachable gets checked instead of listed.

Live systems: read-only, one request at a time, small limits.
