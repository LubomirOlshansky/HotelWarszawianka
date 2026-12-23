## Backlog
- found: the running and cycling clubs, city bikes, e-scooters, mopeds and motorbikes are plain boxes close up; `--film-riders` draws round figures with a real stride and pedal stroke in reels
- found: the Pędzik couriers, the Kukuryźnik scooters and the walkers are still boxes in a reel

## Evidence
Videos only: without the flag no mesh, material or node of it is made, so players' frames do not change
(`check_packs`, `check_city_life`), and every export leaves its three scripts out (`check_shader_budget`).
The game's own shader is untouched: the stride is added to a copy of `actor.gdshader` at run time.
Close-ups: `xvfb-run -a godot --path game --resolution 2400x1000 --script res://tools/film_riders_sheet.gd -- --out=DIR`
