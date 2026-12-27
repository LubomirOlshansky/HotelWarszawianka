# ADR-0002: Landmark code is flat parts on one shared base, never a deep `extends` chain

- Status: accepted
- Date: 2026-12-06
- PRs: #1411 (replaces the chain of TD-10, 2026-11-15, and its growth to 38 scripts)
- Area: platform
- Owner: game/scripts/landmarks.gd (`PARTS`, `part_scripts()`, `_run`), game/scripts/landmarks/shared.gd
- Guards: verify step `loadmemory` (check_load_memory.gd: landmarks + parts under 350 MB peak, main.tscn under 800 MB); `check_architecture.py` rule 5 (no `extends` chain deeper than 4 scripts or longer than 30,000 lines; every part extends `shared.gd` and is in `PARTS`; no function in two parts; no preload of a part by any game script, since 2026-12-26 also outside `landmarks/`); `worker_main_thread.json` (`part_scripts` main thread only)

## Context
TD-10 split `landmarks.gd` (43,000 lines) into area files as one inheritance ladder, so every
helper stayed reachable without changing call sites. Each later row file joined the ladder; by
2026-12-06 it was 38 scripts and ~170,000 lines deep. Godot keeps the parse tree of every script in
a chain alive until the whole chain compiles, at about 5 KB per source line: loading `main.tscn`
peaked at 1,333 MB and 20.6 s (Godot 4.7.2, Linux). #1348 added 1,345 lines and every Android
phone (A56, Nothing) was killed about 10 s after launch. iOS survived with less headroom.

## Decision
- `landmarks/shared.gd` (extends `common.gd`) holds only what more than one part reads.
- Every area or row file is a part: it extends `shared.gd` and is listed in `landmarks.gd` `PARTS`.
- `landmarks.gd` loads the parts one at a time with `load()` on the main thread at the first
  `Landmarks.new`, caches them, and calls them through `_run(&"fn", [args])`, which hands the shared
  state over and takes it back (packed arrays are moved, never copied).
- Peak after: 214 MB for the landmark code, 582 MB and 7.7 s for `main.tscn`; the city's every
  vertex hashes identical before and after.

## Consequences
- A new row file is a part, never a new link in a chain; a helper two parts need moves to `shared.gd`.
- A call into a part costs a state hand-over; hot loops stay inside one part.
- The prebuilt sectors are built from these scripts and need a re-bake before a store build.

## Revisit when
Godot frees a parent's parse tree after compiling it, or the landmark code moves to data.

## History
- 2026-11-15: TD-10 split into a ladder (no record of load cost).
- 2026-12-06: written (backfilled from #1411's root cause on the Android launch crash).
