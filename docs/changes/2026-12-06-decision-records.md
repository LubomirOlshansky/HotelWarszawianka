## Backlog
- fixed: the why of the code lived in PR bodies, change notes the fold deletes, and project memory; every technical decision now has a record in docs/architecture/decisions/ (19 backfilled, 2026-11-16 to 2026-12-06), indexed in decisions.md and checked by verify step `decisions` (CI asks a PR touching settings, export, CI, tiers or the architecture pages for a record or a "none: why")
- found: decisions before 2026-11-16 are still short rows in decisions.md without consequences or guards (audit C1-C5, activity kit, map by post-passes); turn them into records when one is next changed
- found: decisions that only a project-memory note holds (Codex/Fable model routing, Google imagery never in project files, Street View daily cap) have no record in the repo

## Roadmap
- added: "Every technical decision recorded with its why and its guard (decision records, ADR-0001)"

## Decisions
- ADR-0001
