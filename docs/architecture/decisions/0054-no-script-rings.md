# ADR-0054: Scripts never hold each other's parse trees

- Status: proposed (lands with #2228)
- Date: 2026-12-27
- PRs: #2228
- Area: performance
- Owner: game/tools/check_load_memory.gd (`KEPT_KB_A_LINE`)
- Guards: check_load_memory (verify step `loadmemory`)

## Context
Between 13 and 27 December the game's ordinary memory grew from 445 to 633 MB (High, an exported game on the
cloud machine; the iPhone 11 had 464 on the first of those versions). 115 MB of it was code: 69 MB, then 183,
with only a quarter more lines.

Godot 4.7.2 compiles a script from its parse tree and then frees the tree. The tree's owner is counted by
reference, and a script's tree holds the trees of the scripts it depends on. When the holds form a ring they
are never freed, and the ring keeps everything it reaches. A patched Godot that listed the survivors
found 56 trees held by 5 rings: car.gd, closed_race.gd and play_stats.gd (each its own ring), race_session.gd
with race_trace.gd, and traffic.gd with race_commit.gd, race_recovery.gd and traffic_manners.gd.
Godot 4.8's source has the same code.

## Decision
- A script that others extend does not name its own inner class in code (`Racer.new()`, `Racer.of(x)`): the
  class gets a file of its own (`racer.gd`), and a `const Racer := preload(...)` keeps every outside use as it was.
- Two scripts do not name each other's types in fields, field defaults and signatures. One side stays
  untyped (`Driver.commit: RefCounted`), or what both need moves to a third file (`lane_move.gd`).
- A script reaches another script's types through its own preload, never through a third one
  (`Traffic.Manners.X` tied traffic.gd to traffic_manners.gd).
- Preloading each other, and naming each other inside function bodies, stays allowed.

## Consequences
- 108 MB less from the first script load on. The peak while compiling hardly moves (791 to 789 MB in the check).
- A few fields lose their type, so a wrong name there shows when it runs, not when it compiles.
- The check sees a ring of about 13 MB or more, not each small one.

## Revisit when
Godot frees rings itself; then the check's number stays low without the rules.

## History
- 2026-12-27: written.
