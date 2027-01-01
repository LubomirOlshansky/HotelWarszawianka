- The game takes less memory while it starts, so phones with little memory have more room.

## Backlog
- fixed: launch memory stood at 796 of 800 MB with about ten pull requests still to merge

## Evidence
Every script `main.gd` names in a `preload` is held, parse tree and all, until the last one is compiled. `hud.gd`
(9,955 lines) is made once and named nowhere else, so it is now read on a thread beside the map's index, after the game's
scene is in. `check_load_memory`: `main.tscn` 796 MB before, 761 after. The same load without the landmark parts, as on a
phone: 659 MB after; while the index, the far city and the HUD load together it stands at 417 MB.

Nine checks took the HUD's script from `main.gd` (`Main.Hud`) and now name it themselves.
