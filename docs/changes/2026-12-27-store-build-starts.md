## Backlog
- fixed: a store build of main since #2193 could not start: main.gd preloads toilet_run.gd, that toilet_crew.gd, that cast_models.gd, and the export left cast_models.gd out as film-only; the editor has the file, so no check saw it. The file ships now, and check_credits fails when anything that ships needs a file the export leaves out
- fixed: the film-only still_reel_rally.gd, match_show.gd, match_ultras.gd and match_bear.gd no longer ship

## Evidence
`godot --headless --path game --export-pack "Linux release smoke" X.pck`, then the pack run with `--main-pack`: before, `Preload file "res://scripts/cast_models.gd" does not exist` and `Failed to load script "res://scripts/main.gd"`; after, main.gd compiles and stops only at the city, which this pack had none of. The new check on the old presets: 6 problems.
