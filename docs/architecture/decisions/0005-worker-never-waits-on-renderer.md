# ADR-0005: Code on the sector streamer's worker never calls into the RenderingServer

- Status: accepted
- Date: 2026-11-28
- PRs: #1165, #1243 (hang diagnostics), #1368 (GPU name read on the main thread)
- Area: city
- Owner: game/scripts/sector_streamer.gd (`_join_worker`), game/tools/worker_main_thread.json
- Guards: verify step `streamrace` (headless prebuilt load path); verify step `architecture` (the static lint: `worker_main_thread.json` lists functions that run on the main thread only); verify step `workerbuild` (a hang test: check_worker_build.gd builds the listed sites, today only the Palace, on a thread while the main thread sleeps; TD-41 widens it); `_join_worker` reports a wait over 30 s (prebuilt) / 120 s (runtime) as `hang` / `stall`

## Context
From #1100 to #1165 the runtime city hung for good whenever the main thread joined the worker
(jump, tow, respawn, quit) while it built a sector reaching the Palace: `_palace_glb` called
`load()` and `Mesh.surface_get_arrays()`, synchronous RenderingServer calls that wait for the main
thread, which was waiting for the worker. It showed up as flaky "EXIT HANG" in CI. #1368 met the
same class again: `GpuQuirks.panels()` read the GPU name from the RenderingServer on the worker.

## Decision
Anything reachable from `build_sector` must not load resources, read mesh arrays or ask the
RenderingServer anything. Read it on the main thread at setup, cache it, serve the cache, and add
the site or function to the worker check.

## Consequences
- A new landmark using a .glb or any engine resource needs a warm-up on the main thread.
- Phones load prebuilt sectors and are not exposed; the Mac and CI runtime city are.
- Headless prebuilt runs (CI, checks) load sectors on the main thread (2026-12-07): Godot 4.7.2's
  dummy renderer allocates mesh and MultiMesh RIDs with an unlocked `RID_Owner`, so a worker's
  `instantiate()` raced the main thread freeing the old sector's nodes and reused live slots
  ("unimplemented base type" in drift-quest). The real renderers' mesh owner is thread-safe, so phones
  and rendered runs keep the worker. Guard: verify step `streamrace` (check_stream_race.gd).

## Revisit when
The engine documents thread-safe mesh reads, or the runtime city build moves off threads.

## History
- 2026-11-28: Palace hang fixed (#1165).
- 2026-11-30: `_join_worker` reports hangs (#1243).
- 2026-12-05: GPU name moved to the main thread (#1368).
- 2026-12-06: written (backfilled).
- 2026-12-07: headless prebuilt loads moved to the main thread (streamer race, drift-quest red on main).
