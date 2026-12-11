- Railway: behind the Powiśle club the outer tracks keep their sleepers; where the ground falls away the track no longer sinks into the grass.

## Backlog
- fixed: railway: rail beds (map_builder.gd `_build_rail_beds` -> `_strip`) were draped in pieces up to 10 m long with heights only at their ends, while the drawn ground is the 10 m grid's two triangles a cell. Where the grid falls 1-3 m within a cell (Powiśle, x 370-400, z -45..-25, east of the platform tip) the pieces sagged under it and the ground covered the sleepers (F's reel pins, 10-11 Dec). A bed piece whose grid bends more than 0.12 m away from its straight line (RAIL_GRID_BENT, `_grid_bent`) now takes the grid cells' exact drape, as footways do; flat pieces keep the cheap quads. Cost, from two bakes of the same head (the fix off and on): the prebuilt sectors 221.5 -> 222.4 MB, 18 sectors heavier, the most s_3_-4 (Praga rail yard) +18 %, s_4_-4 +9 %, s_0_-1 +5 %, s_2_-2 +5 %, s_1_-1 +3 %, the rest under 4 %; node and piece counts unchanged, no new materials or draw calls; bake time 951 -> 962 s (+1 %). tools/sector_weight.json is main's record plus only these 18 sectors' deltas, so other PRs' drift (s_-3_-2 already +9 % on main) stays out of it
- added: check_drape pass 3 outside the cutting: track beds 476 -> 16 m2 and track gravel 2,933 -> 343 m2 under the ground (rails 6 m2 either way), gated under 400 m2 each (RAIL_CITY_ALLOWED)
- found: the earlier note "(357, -26) is the mapped ballast surface 207 over the beds" was only half of it: the grass ground covered the beds too; the surface was never the lever

## Roadmap
- added: "Railway: track beds follow the ground everywhere (docs/design/rail-network.md step 2)"

## Decisions
- none: a draping rule inside map_builder.gd's strips; the owner is unchanged
