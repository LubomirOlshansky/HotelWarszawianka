## Backlog
- fixed: the why of the code lived in PR bodies, change notes the fold deletes, and project memory; every technical decision now has a record in docs/architecture/decisions/ (19 backfilled, 2026-11-16 to 2026-12-06), indexed in decisions.md and checked by verify step `decisions` (CI asks a PR touching settings, export, CI, tiers or the architecture pages for a record or a "none: why")
- found: decisions before 2026-11-16 are still short rows in decisions.md without consequences or guards (audit C1-C5, activity kit, map by post-passes); turn them into records when one is next changed
- found: `tools/release.sh` bakes the prebuilt city once with the default walls look (panels) and then runs `export_android.sh --skip-city`, so a release from it ships Android with panels instead of the typed look ADR-0017 calls for (Codex Astra review); needs a typed bake or a stamp check before packaging Android
- found: decisions that only a project-memory note holds (Codex/Fable model routing, Google imagery never in project files, Street View daily cap) have no record in the repo

## Roadmap
- added: "Every technical decision recorded with its why and its guard (decision records, ADR-0001)"

## Decisions
- ADR-0001
