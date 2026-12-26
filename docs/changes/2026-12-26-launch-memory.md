## Backlog
- fixed: the launch memory check (`loadmemory`) stood at its limit on main (800 to 801 of 800 MB). Seven small scripts preloaded whole landmark parts (`centre.gd`, `river.gd`, `jarmark.gd`, `wiecha_swieta.gd`) for a few constants, so the parts were compiled with the start again; five side scenes were too. Now 779 MB, and `check_architecture.py` rule 5 fails when any game script preloads a part or one of those scenes
- found: the start still compiles every other activity's code (TD-55)

## Decisions
- ADR-0002

## Evidence
| | before | after |
| --- | --- | --- |
| `check_load_memory`: main.tscn after the parts | 801 MB | 779 MB |
| main.tscn alone, as a launch | 733 MB | 703 MB |
| scripts compiled with the start | 444 (315,629 lines) | 420 (282,783 lines) |

The first opening of a side scene now compiles it: 100 to 240 ms on the cloud machine, once per run.
