## Backlog
- found: CI queue 20 Dec evening: 20 jobs run at once (runner limit), 100+ jobs queued up to 2.5 h, 7 runs on old heads of live PRs and 1 run from 7 Dec still sitting in the queue
- fixed: draft pull requests no longer run `verify` (they cannot merge, and their runs delayed the ones that can); marking ready for review starts it

## Roadmap
- ticked: none (tooling)

## Decisions
- none: a workflow condition, not a global architecture record. A skipped `gate` (a draft PR) is never green evidence: drafts cannot merge, and release evidence needs the exact-sha run; marking ready for review starts `verify`. Auto-merge is not enabled on drafts, so nothing merges on a skipped gate.
