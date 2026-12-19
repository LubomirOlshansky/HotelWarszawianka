# Release gate accepts a release branch's CI run

- **Visible:** nothing for players; build 21 can be signed from a release branch.
- **Fixed:** `tools/release.sh` only looked for `verify` as a push on main, so a release branch
  (the build 21 cut 0bfb0f03 plus the cherry-picked calls-soak fix #1701, built off main because
  main had moved on with unbenched merges) could never pass the CI half of the gate. Off main it now
  takes the newest workflow_dispatch `verify` run for the exact commit (never a pull_request run,
  which is tier-limited and tests a merge with main); on main nothing changes. The commit must still be green, and the local steps still run.
- **Found:** a release branch needs `gh api -X POST repos/.../actions/workflows/verify.yml/dispatches -f ref=BRANCH`
  for its CI run, since `verify` runs on push only for main.
- **Roadmap:** release process, store builds.
