## Backlog
- fixed: a pull request that only registers a new check (new lines in tools/ci_steps.txt, new case arms in tools/verify.sh) no longer runs the full CI tier; it keeps its other paths' tier and runs its new map steps in a shard of their own
- fixed: `.claude/...` paths were classified `full` (ci_tier stripped the leading dot)
- fixed: `gate` passed when the tier asked for map checks and they were skipped (unpublished map pack)
- fixed: decision records only for the global architecture; a decision path without a record is a reminder, not a failure

## Decisions
- ADR-0001
