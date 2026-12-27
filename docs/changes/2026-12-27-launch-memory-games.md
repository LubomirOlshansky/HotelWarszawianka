## Backlog
- fixed: the launch memory check (`loadmemory`) had 9 MB left under its 800 MB on main. The chair race, the drift stadium, the beer pong and THE TAPCZAN's room now load their code on the first visit, and `main.gd` preloads `map_builder.gd` first, because the peak is that chain compiling beside whatever was preloaded before it. `check_architecture.py` rule 5 now follows every chain of preloads from the start, so a scene may preload its own pieces but the start can't reach them
- found: the boat race, Promo Mode, the wedding and the rave still compile with the start (TD-55)

## Evidence
| `check_load_memory` on the cloud machine | before | after |
| --- | --- | --- |
| main.tscn after the landmark parts | 791 MB | 777 MB |
| main.tscn alone, as a launch (only the order counts there) | 705 MB | 698 MB |
| scripts compiled with the start | 421 (289,087 lines) | 401 (274,662 lines) |

The first visit now compiles the game: about 220 ms for the chair race and 170 ms for the stadium on the cloud machine, once per run.
