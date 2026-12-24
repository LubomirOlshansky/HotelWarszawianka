---
name: area-pass
description: Rebuilds one whole place of Around Warsaw (a station forecourt, a square, a terminus, a car park and its frontage, 80-250 m across) from the 3D Tiles view, Street View and photos instead of what the bake drew - levels and stairs, edges and fences, surfaces and kerbs, structures, furniture, life (people, taxis, parked cars) and night - with tools/area_pass.py's inventory and slop flags, a truth map in docs/areas/, a model consilium on the target, and drive tests. Use when asked to make a place nice, unslop an area, rebuild a forecourt or square, or "do what we did at Centralna" somewhere.
---

# Area pass: a whole place, not one building or one street

The middle scale between **model-from-photos** (one building, shape from 3D Tiles) and
**street-pass** (one street block, lanes, markings, objects by the kerb). Nothing else owns the
places between: forecourts, terminals, plazas, stairs and levels, car parks, the furniture on them
and the people who use them. That is where F sees slop (F, 2026-12-03: "make some area nice, not a
sloppy generated one"). Pilots: **Warszawa Centralna** (#1276, #1281, #1310, #1353; record
docs/areas/centralna.md) and **Plac Piłsudskiego** (#1294, docs/areas/plac_pilsudskiego.md).

## Steps

| # | Step | Tool | Who | Output |
| --- | --- | --- | --- | --- |
| 0 | **Claim**: name, centre and radius in game metres, slug; check open PRs and the other threads' areas and Codex rows | `gh api .../pulls`, list threads | thread | a line in the thread and docs/areas/SLUG.md's header |
| 1 | **Inventory** from the baked map (run the bake chain first), ids kept | `python3 -I tools/area_pass.py --at=X,Z --r=R --dump` and `--map` | Haiku (`Explore`) or thread | the table, the ASCII plan |
| 2 | **Evidence** (local only, `refs/SLUG/`, never committed or posted) | 3D Tiles `tools/tiles3d/render.mjs` top + orbits (Cesium ion first), `tools/streetview_fetch.py` along the walkable lines (cap 300/day), Mapillary/Panoramax newest, F's own photos | thread | refs/SLUG/ |
| 3 | **Before shots**: the same `--cams` you will shoot after with (write the line into the record), day and night, `--prebuilt` | `--cams=NAME:X,,Z,YAW,PITCH,SIZE+...` (every field given; an empty pitch is refused) | thread | shots/SLUG/before |
| 4 | **Truth map** `docs/areas/SLUG.md` (template docs/areas/README.md): by layer (a) levels and stairs, (b) edges (every line: what it really is, from which photo), (c) surfaces and kerbs with colours, (d) structures, (e) furniture, (f) life, (g) night; each item KEEP / TYPE / REMOVE / ADD with its evidence and date | the template | Opus | the spec |
| 5 | **Slop flags** A1-A5 in the circle; each one is closed by the truth map or a build step | `tools/area_pass.py --at=X,Z --r=R --check` | thread | flag list |
| 6 | **Target and consilium**: before building the ground, one target image or critique from two models on the same before shot and a real aerial (Opus and a fresh `art-director` run that hasn't seen the first list; Codex, via skill `codex` with `-i` images, only on F's word), merged into one fix list. Codex gets only our own game shots and photos F posted in the thread (Centralna: F's aerial, 2026-12-03); Google 3D Tiles and Street View images stay in refs/ and are described in words instead | `art-director` | Opus merges | consilium notes in /mnt/project-files/SLUG/ |
| 7 | **F's look**: before/after sheet of the ground or the plan; F's words go into the record | post the sheet | thread | |
| 8 | **PR 1, edges and traps**: line verdicts by id (street-pass `places` row in docs/streets/streets.json, `--apply` writes `road_objects.json`): REPLACE a wall that traps the car, TYPE every guessed line | `tools/street_pass.py --apply` | Sonnet applies, Opus decides | PR |
| 9 | **PR 2, ground**: one idempotent area pass script `tools/SLUG_ground.py` (`--apply`, `--check`, a VERSION stamp, raising on an older stamp) run in the bake chain before bake_lights: surfaces re-kinded and toned (`tone` key, honoured by map_builder.gd on surfaces, carriage, roads, paths), kerbs, bays, masts; counts recorded in check_map_data.py and the archive's "Map data" together | the bake chain | Opus | PR |
| 10 | **PR 3, place and life**: structures and furniture in one merged mesh per site; people and vehicles as their own script registered with its owner (docs/architecture/extending.md; Centralna: `centralna_taxis.gd`, `centralna_north.gd` and a check); night elements per docs/architecture/graphics.md ("Night-only light") | gameplay-dev / object-modeler (Sonnet), Opus accepts | PR |
| 11 | **Drive tests**: every trap the pass removed gets a `check_stuck_spots.gd` line that fails on the old map (put the old verdict or line back for one runtime run) and passes on both paths; start lines in an aisle, not between parked cars, and end them before the next real obstacle | `godot --headless --path game --fixed-fps 60 --script res://tools/check_stuck_spots.gd [-- --prebuilt]` | thread | PR (may ride with PR 1) |
| 12 | **Verify and record**: verify set, after shots at the step-3 cameras, before/after sheet, bench before/after where geometry or draw calls changed (`--probe --at=X,Z`), `--check` flags closed or explained in the record, phone check file `docs/phone-check/<id>.md` | `tools/verify.sh` | thread | the record's "Done" section |

Each PR has its change note (docs/changes/) and needs the audit thread's GO before the merge.

## Rules

1. **Shape and layout from the 3D view and photos, never from OSM alone.** OSM gives ids and
   rough positions; the top view, Street View and photos say what a thing is.
2. **Integrate, don't paste** (F, 2026-12-03, on the first ground: "not integrated, this square
   grey surrounded by brown"). Match the real place's contrast: measure the brightness steps of the
   real aerial (Centralna's real asphalt-to-paving step was ~35 levels, ours ~215 before the fix)
   and tone neighbours toward each other; no hard colour seam where the real ground is continuous.
3. **No repeated props where the real place has none** (F: "why do we have the same things on the
   parkings"): billboards and generated signs keep out of car parks (eggs.gd blocks the cells a
   car park touches, through the index's `lots` key) and never stack (3×3 cells round each board).
4. **Every line gets a real type or goes**; every stair connects two walkable levels with an open
   foot and top (flag A1); real stair wells and balustrades stay solid.
5. **Driving first**: kerbs and islands drivable, thin things soft; only buildings, heavy walls,
   balustrades round drops, bridge edges and water stop the car. A car park must have a way out at
   every driveway (flags A3, A4; the drive tests prove it).
6. **Life is part of done**: a pass that leaves the place empty is not finished.
7. **Overrides by stable id or by a stamped pass script**, so a re-bake keeps the work. Derived map
   files are never committed; the streamed index lacks sector-only keys (add an index key, as
   `lots`, when a runtime system needs one).
8. **Budget**: at most +1 draw call per area for the place mesh; bench before/after.
9. **Models wisely**: Opus plans, decides and accepts; Sonnet applies specs; Haiku dumps and counts;
   Codex and Fable as in CLAUDE.md "Model routing".
10. **3D Tiles have a budget**: 1,000 sessions a month for the whole project, one per run of `render.mjs`; no new renders before
    1 January 2027. Reuse saved views first, then one run per place (skill `model-from-photos`, Gates).
11. **Photos stay local** (refs/); Google imagery never leaves the working copy; brands as parodies.

## Commands that the pilots needed

```zsh
python3 -I tools/area_pass.py --at=-1420,610 --r=70 --check    # flags in the circle
python3 -I tools/area_pass.py --at=-1410,628 --r=30 --map       # ASCII plan of solids, stairs, parked cars
# the bake chain after a ground change (Xvfb on :77 in the cloud)
python3 -I tools/SLUG_ground.py --apply && python3 -I tools/bake_lights.py game/map \
  && python3 -I tools/bake_park_details.py && python3 -I tools/bake_street_details.py \
  && python3 -I tools/bake_sectors.py \
  && DISPLAY=:77 godot --path game --resolution 320x180 --script res://tools/bake_city.gd \
  && python3 -I tools/check_map_data.py
# before/after at fixed cameras, prebuilt city
godot --path game --resolution 1600x740 -- --nosave --prebuilt --nohud --time=day --shots=240 \
  --cams="n:-1440,,530,0,40,110+e:-1400,,580,90,40,110" --out=$PWD/shots/SLUG/after
```

A camera's position is where it looks at; a tall building between the camera and the place hides
it, so pick yaws from the `--map` plan and the overview before shooting the sheet.
