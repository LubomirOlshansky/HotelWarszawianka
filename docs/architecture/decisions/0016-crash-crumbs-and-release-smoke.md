# ADR-0016: A release crash or hang reports where it was through crumbs; a nightly smoke runs the release engine

- Status: accepted
- Date: 2026-11-30
- PRs: #1243 (crumbs and hang reports), #1248 (nightly release smoke)
- Area: platform
- Owner: game/scripts/play_stats.gd (`session_end`, `hang`, `stall`), game/scripts/sector_streamer.gd (`_join_worker`), .github/workflows/release-smoke.yml
- Guards: the nightly release smoke (a player's launch and an autopilot drive on the release engine; a planted null typed call is caught); check_stats

## Context
Testers' builds stay on the release engine with no error trap (decisions.md, TD-14). A release
crash reached PostHog as `crashed_before` with no context, and a worker join could wait forever.
The engine's own file log flushes only on an error, so it loses the lines before a crash.

## Decision
- A lost session's `session_end` carries crumbs: activity, district, vehicle, sector, worker
  sector, venue, and `hang`.
- `_join_worker` reports after 30 s (prebuilt) / 120 s (runtime) and writes `hang` into the stats
  checkpoint at once; a wait that ends sends `stall`. The thread is never abandoned.
- A nightly job runs the game on the release engine and fails on a crash.

## Consequences
- The smoke is headless Linux: crashes in the renderer, Metal or Adreno shaders are not covered
  (the device benches and phone checks are).
- A hang during the quit join after a clean session end is only in the log.

## Revisit when
A crash reporter for Godot on iOS/Android can be added without slowing testers' builds.

## History
- 2026-11-30: architecture audit C1/C2 wave 1. 2026-12-06: written (backfilled).
