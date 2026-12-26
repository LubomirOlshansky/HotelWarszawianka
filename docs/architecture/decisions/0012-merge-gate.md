# ADR-0012: A pull request merges on a green `gate` plus the audit thread's GO; threads merge their own

- Status: accepted
- Date: 2026-11-12
- PRs: #665 (CI tiers and the `gate` job); F's yes to self-merge 2026-10-30; audit GO rule (project memory, 2026-11)
- Area: process
- Owner: .github/workflows/verify.yml (`gate`), tools/ci_tier.py, docs/WORKFLOW.md "Merging"
- Guards: `ci_tier.py --check` (every verify step has a CI group); `gate` is not yet a required check in GitHub (F's repo setting, TD-43)

## Context
Many sessions work at once (cloud threads, the Mac, Codex lanes) and main moves hourly. Waiting for
F on every merge stalled the work; merging on judgement alone landed reds. A CI full run is ~27.5
min after sharding, so tiers pick the groups a PR's paths need.

## Decision
- A cloud session merges its own PR once `gate` is green on the PR's head commit and the audit
  thread has said GO: never on red, on a run for an older commit, with open review comments, or
  after a force-push. Green on an older base is fine; merge main only on a real conflict.
- A code fix pushed after GO goes back to the audit.
- Main runs the full set after merges; a red main stops the line until it is fixed or reverted.
- Store submissions, releases, the live site, paid tools and device runs still need F's yes.

## Consequences
- The audit thread is a serial point; its verdict log is long and lives in project memory.
- `local` steps (long autopilot runs, soaks) run only nightly and at the build gate.

## Revisit when
F makes `gate` required in GitHub (then the audit can shrink to judgement calls).

## History
- 2026-10-30: threads may merge their own PRs (F).
- 2026-11-12: `gate` and CI tiers.
- 2026-12-06: written (backfilled).
- 2026-12-22: `gate` runs on `!cancelled()`, not `always()`: an outdated run ends at once and no longer holds the newer one back. Tested: a waiting gate ends as `cancelled`, never `skipped` (GitHub counts skipped as passed). Guard: `ci_tier.py --selftest`, `gate_faults`.
- 2026-12-23: a job runs its steps side by side (`tools/ci_lanes.py`), so a full run is 11 jobs, not 20. The steps are the same. A step that judges real time goes in its `ALONE` list.
