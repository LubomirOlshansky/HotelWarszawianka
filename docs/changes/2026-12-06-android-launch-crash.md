- Fixed: the game crashed a few seconds after launch on every Android phone since 4 December. It also starts faster now.

## Backlog
- fixed: every Android build since #1348 was killed at launch (A56, Nothing Phone): the landmark code was one 38-deep `extends` chain of ~170k lines, and Godot holds every parse tree of a chain at once while it compiles it (main.tscn peaked at 1,333 MB on the desktop, past 4 GB on Android). The 35 area files are now separate parts on `landmarks/shared.gd`, loaded one at a time by `landmarks.gd` (`PARTS`, `part_scripts`, `_run`): main.tscn peaks at 582 MB, landmarks.gd and its parts at 214 MB (916 before), and loads in 8 s instead of 21 s. The built city is byte-identical (whole city and three sectors, 1,460 sites, hashed before and after). Guarded by verify step `loadmemory` (game/tools/check_load_memory.gd, budgets 800 MB and 350 MB) and check_architecture.py rule 5 (no chain deeper than 4 scripts or longer than 30,000 lines; every part on shared.gd and in PARTS; no function in two parts; no part preloaded by the landmark code).
- found: main.tscn still compiles its whole preload set at once (582 MB on the desktop): the next big preload hub (map_builder.gd, main.gd and their preloads) is where the load peak can be cut further.

## Roadmap
- added: "Android: the launch memory peak stays under budget on the A56 and the Nothing Phone (check_load_memory)"

## Decisions
- ADR-0002
