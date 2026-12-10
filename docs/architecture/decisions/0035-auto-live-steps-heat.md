# ADR-0035: Auto's level steps down in the session only on a steady low rate, back up after calm minutes, and reads the phone's heat

- Status: proposed (lands with the build 20 Thread 5 PR)
- Date: 2026-12-10
- PRs: (this PR)
- Area: performance
- Owner: game/scripts/quality_keep.gd (`_live_frame`, `_live_step`, `_auto_verdict`), game/scripts/thermal.gd
- Guards: check_quality_keep (live steps: steady 12 fps steps down, dips and the settle never do, two calm minutes step up, the lock, heat, manual and held levels untouched), check_stats (quality_change `why`, fps_sample `heat`)

## Context
Auto's level changed only between sessions (the 180 s verdict, `auto_drop`, read at the next launch or a
resume; ADR-0003, ADR-0004). PostHog (build 20, plan rows A1/A2): phones Auto started too high played whole
sessions at 10-20 fps (Redmi 13C at 10 fps for 12.7 min, 4 Dec). F (10 Dec): step down only on a consistent
20 fps or lower, never on a few seconds' drop; consider stepping up; take the heat into account. Android's
ADPF Thermal API (getThermalHeadroom, getCurrentThermalStatus) and Unity's Adaptive Performance both act on
heat before the throttle and restore quality slower than they cut it.

## Decision
- Auto only (a level the player picked is never moved); a held governor (bench, probe, tests) holds it too.
- In play (not the title, not the opening; flying counts), each second's own fps (frames over wall time) goes
  into a 20 s window. Down one level when 16 of the 20 seconds were under 20 fps (26 fps when the phone's heat
  is severe). Nothing is judged for 30 s after any level change.
- Up one level (never above the device's level) after 120 s in a row with at most 2 % of refreshes missed and
  the governor at its top, and never while the phone is hot (moderate or worse). A level stepped up to that
  drops again locks the steps up for the session.
- Live steps last the session; the next launch starts where the session verdict says, and a struggle while the
  phone is hot is not held against it. A resume takes the earned level and clears the live steps.
- Heat: thermal.gd, Android headroom 30 s ahead (0.85 light, 0.95 moderate, 1.0 severe; at most every 10 s,
  as Google requires) and status, the higher wins. iOS and others: unknown, the fps rules alone.
- The image scale follows the level's own (`Tiers.image_scale`, ADR-0003): a step changes the level, nothing else.

## Consequences
- A phone that starts too high reaches a playable level in ~50 s instead of at the next launch.
- `quality_change.why` says live_down, live_up, resume, player or auto; `fps_sample.heat` gives the heat.
- The Java calls cost a little every 10 s on Android; no per-frame cost but a counter.

## Revisit when
Build 21's PostHog shows live steps (how often, on which GPUs, how many lock), or iOS gets a thermal plugin.

## History
- 2026-12-10: written (build 20 Thread 5).
