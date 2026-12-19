## Backlog

- fixed: `tools/release.sh` looked for `verify` only as a push on main, so build 21's release branch (the cut 0bfb0f03 plus the cherry-picked calls-soak fix #1701, built off main because main had moved on with unbenched merges) could never pass the CI half of the gate. Off main it now takes the newest workflow_dispatch `verify` run for the exact commit (never a pull_request run, which is tier-limited and tests a merge with main); on main nothing changes. The commit must still be green and the local steps still run.
- found: a release branch needs `gh api -X POST repos/OWNER/REPO/actions/workflows/verify.yml/dispatches -f ref=BRANCH` for its CI run, since `verify` runs on push only for main.

## Decisions

- none: release-branch support in the existing gate, no new pattern
