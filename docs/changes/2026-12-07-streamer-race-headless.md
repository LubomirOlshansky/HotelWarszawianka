- Behind the scenes: the automatic test runs no longer trip over a loading race that only exists without a screen.

## Backlog
- fixed: main's `drift-quest` run (CI shard smoke long 2/2) failed on "unimplemented base type encountered in renderer scene cull", and earlier on "Parameter m is null". Root cause: Godot 4.7.2's headless (dummy) renderer keeps meshes in an `RID_Owner` without a lock, so the streamer's worker instantiating a prebuilt sector raced the main thread freeing the previous sector's nodes and got live slots reused. Headless prebuilt runs now load sectors on the main thread through the usual adding queue; rendered runs and phones keep the worker (the real renderer's mesh owner is thread-safe). Found with Codex gpt-6.2-astra (gdb on the engine), reviewed by Opus
- found: #1435's prebuilt abort in `_drop_task` only shifted the timing; the race is older
- new check: verify step `streamrace` (check_stream_race.gd, smoke shard) jumps across town, unloads and reloads real sectors and compares every live ArrayMesh with the renderer; it failed 3 of 3 on main
- fixed: main.gd was over its 7,448-line band after #1436 (7,460), so `architecture` was red on main too; the bench's system wiring moves unchanged from main.gd `_make_stats` to bench.gd `wire` (main.gd 7,389), so this PR's gate can go green before #1434 lands
- fixed: `trafficbodies` red on main since #1435 (its landing map stand-in had no `shore_distance`); the same hunk as #1434, so they merge cleanly

## Decisions
- ADR-0005: updated with the headless main-thread load path and its guard
