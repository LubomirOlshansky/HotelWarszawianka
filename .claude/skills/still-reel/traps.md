# Before a place is pushed: what the first twelve places tripped over

Collected on 24 December 2026 from their threads. Each cost at least one CI round or a wrong picture. Run what fits your change; all of it is minutes.

## Any new house or place script

- A nameless building, or a bigger one than before, needs its box in `SITE_AREAS` of `tools/bake_sectors.py`; without it the mesh check passes and the game shows nothing.
- Two mapped houses can share one scanned roof (LoD2): then the old house stands through the new one. An L or U outline does the same. Look at the joined picture from two sides.
- `check_mesh_quality.gd -- --site=KEY` takes a minute, the whole check 15.
- `python3 -I tools/check_spec.py --changed=origin/main`: touching an old spec, even one line, makes it need its sides table, 3D check and night section.
- `check_colliders.gd -- --through --sectors=i,j`: new towers without a wall to hit, walls that hang over a slope.
- A solid lower than about 0.9 m lifts the car onto it and it sticks: make it tall whatever is drawn, and leave a car's length between solids.
- `python3 -I tools/check_sector_weight.py` after a whole bake.
- `M_GLASS_ROOF` and `M_PAVILION` ignore your colour by day; `M_GLASS` lights whole panes at dusk; a lit strip needs 7 cm off its wall.

## The ground pass (`tools/SLUG_ground.py`, for the map batch)

- Main's `centrum.json` plus your pass must give your map. Never merge that file by hand.
- Trees and parked cars are named by row number in `lots.json`: only append, replace only your own rows at their old place, and never delete a row of
  `trees3d` (set its `tree_edits` row to `[index]`). Otherwise 43 cars vanish or giant trees grow elsewhere.
- Run twice, the pass must change nothing the second time: `python3 -I tools/check_post_passes.py`. Two passes that both append to one list can't both hold: put rows back where they were.
- `python3 -I tools/map_pack.py check` first; an old pack makes `barriertiers` stale in CI only.
- After the map file is written: `road_layers.py`, `barrier_tiers.py --force`, `barrier_gates.py --force`, `bake_lots.py` (without raw OpenStreetMap data: its `apply_rules` on `tools/lot_candidates.json`), `bake_street_details.py`, `bake_park_details.py`,
  `bake_turn_gaps.py`, `race_cuts.py --classify` (never without the flag: that is the long full recut), then `check_lots.py`, `check_tree_paths.py`, `check_map_data.py`.
- Roads, kerbs or paths moved: also the verify steps `roadtruth`, `trafficbodies`, `cornerrules`, `delivery`, `racecuts`.
- A plain `bake_lights.py` changes thousands of pixels far away: keep only those of your place.

## Pictures

- Google's 3D view was years out of date at half of the places (squares, car parks, new houses). Shapes from it, ground from street photos of the last two years.
- A nice house by eye is not a checked one: F found St Florian's windows wrong on a place that had been handed over.
- Never start `tools/verify.sh` while a bake runs: it starts a second one that wipes the first.
- Without a Vulkan driver the game falls back to GLES3 without failing; such pictures don't count (the log says `gles3`).
- Weekend dates leave offices dark; `--time=night` alone is 01:30 and empty, add `--clock=21:30`.
