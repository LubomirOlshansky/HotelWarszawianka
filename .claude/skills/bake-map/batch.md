# Joining several map changes into one batch

What the joins of 24 Dec 2026 really ran (PR #2033 and the batch after it). One branch, one bake, one CI run, one audit read.
Times are for a 4-core cloud container.

## 1. Join the code (minutes)

1. `python3 -I tools/map_pack.py check` (an old `terrain.json` makes `barriertiers` red only in CI).
2. Merge each branch, or copy a place's `tools/SLUG_ground.py` and its hooks. In a conflict:
   - keep main's file whole for `centrum.json`, `lots.json`, `ao.bin`, `lights.bin`, `water.bin`, `turn_gaps`, `race_cuts.json`, `park_details.json`, `street_details.json`. They are made again below;
   - keep both sides in the lists (`bake_osm.py`, `check_post_passes.py`, `check_map_data.py`, `landmarks.gd`, `crowds.gd`, `check_sites.gd`, `check_mesh_quality.gd`, `pipelines.md`);
   - `road_objects.json`, `photo_fronts.json`, `lot_candidates.json`, `site_retired.json`: join by id, not by line.
3. Every ground pass has a row in `check_post_passes.py` `passes()`, before `road_layers`, `barrier_tiers` and `barrier_gates`.

## 2. Lay the map again (about 4 min)

1. Take main's `centrum.json`. Never go on from a map that already has the batch's passes when a pass has changed.
2. Run every pass of `passes(map_dir)` in its order, and again until a round changes nothing (2 to 3 rounds).
3. Compare the counts: main plus each place's own numbers must add up exactly. Write the sum in `EXPECTED` with one line per place.

## 3. Derived files (about 4 min, in this order; the ones on one line can run together)

1. `lots.json` from `tools/lot_candidates.json` (`bake_lots.select` and `apply_rules`; no raw OSM needed).
2. `bake_ao.py game/map`, `bake_water.py game/map`, `bake_lights.py game/map`.
3. `bake_park_details.py`, `bake_street_details.py`, `bake_turn_gaps.py`, `godot --headless --path game --import`.
4. `race_cuts.py --classify` (any other flag cuts everything again).
5. `bake_sectors.py`.

## 4. Check before the long bake (about 3 min, three at a time)

`check_map_data`, `check_lots`, `parked_thin --check`, `check_streets`, `check_roads`, `road_smooth --check`, `road_layers --check`,
`road_profiles --check`, `barrier_tiers --check`, `check_tree_paths`, `corner_rules_test`, `check_architecture`, `check_spec`.
Each of these found a real fault in the first two batches, or would have saved a CI run. Fix, then go back to step 2.

## 5. The full bake (about 20 min)

`xvfb-run -a -s "-screen 0 1280x720x24" godot --path game --resolution 320x180 --script res://tools/bake_city.gd`, then
`check_sector_weight.py`. Meanwhile, headless: `check_mesh_quality` in three parts, `check_sites`, `check_place_scripts`.
Never `tools/verify.sh` during the bake without `NW_NO_SETUP=1`: it starts a second bake over the first.

After the bake and before the push: `godot --headless --path game --script res://tools/check_walk.gd` (about 3 min, never with `--fixed-fps`). It reads fresh
sectors and the baked city, and it was the one red map job of the first batch: a road from `road_profiles.py` was over the 0.10 m limit in ten cells. When a
new profile row means it, `-- --record` writes the new cells to `tools/check_walk_baseline.json`: read what it adds before committing.

## Traps

- `road_profiles.py` laid every old profile again when its table got a new row, and put a wall into a lane 2.6 km away. Fixed in #2033: each row has its own stamp, and the `roadprofiles` step checks it.
- A painted line that ends at a crossing must stop 2.4 m before its middle (`smooth`: lines under zebras).
- A parked car by a junction within 1 m of a lane is refused (`parked_thin`: JN). Use `parked_thin.lane_gaps` in the pass.
- A new tree beside a bridge: `check_roads` C9 looks at the crown, not the trunk.
- A pass must return early when its place isn't in the map (`corner_rules_test` bakes a small box).
- A pass that puts its trees or cars last moves everyone's row numbers. Put yours before `deska_ground`'s trees and `varso_lot`'s cars.
- A surface of kind `grass` has no style and draws as sand. A lawn is kind `garden` with a tone.
- A rule can be younger than a branch (`check_place_scripts` LOW_SOLID, 23 Dec): run the place checks after the join even when the branch was green.
- When a place reaches main on its own while the batch is open, its rows arrive twice (`landmarks.gd`, `bake_sectors.py`).
- Close the batch before the bake. A pass that comes later goes into the next one. When the next batch is ready while this one is still in CI, send the batches after it as one pull request.

## What a place hands over

`tools/SLUG_ground.py` with `apply(out)` and `--check`, its hooks as a patch, the counts it adds, its box, and no `centrum.json`. The houses go in a PR of their own.
