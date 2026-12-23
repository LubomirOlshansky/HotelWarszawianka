- The low yellow-banded kiosk in the lawn beside the Kopernik science centre (Park Odkrywców) is now a proper little park pavilion: a dark plinth, cream piers between glazed bays that glow warm after dusk, a yellow fascia band under a dark overhanging roof. Before, it was a plain tan box with no detail.

## Backlog
- found: GUGiK LoD2 covers small researched uses (kiosk, pavilion, lift head) with a plain box, so `small_buildings.gd` never ran for them; `map_builder.gd` now drops the LoD2 run and keeps the OSM building for the three uses `SMALL_OVER_USES`, 8 to 60 m2. Today that is exactly one building (OSM 10290 at 441,-729). The broader set (30 garages, sheds, annexes, bin shelters under LoD2) was left alone on purpose; it is a separate look decision.
- found: the other two `staircase_or_lift_head` buildings (-1294,742 and 1880,-1848) were already drawn from OSM and now take the same pavilion look; the tiny 1 m2 kiosk 12563 is below the 8 m2 floor and unchanged.
- decision: Narrow whitelist over the broad rule: keeping every small researched use under LoD2 would redraw 30 buildings (garages, sheds, annexes, bin shelters), a look decision of its own. `SMALL_OVER_USES` (kiosk, pavilion, staircase_or_lift_head, 8 to 60 m2) redraws exactly one today.
- decision: The override lives in `map_builder.gd _build_lod2` (the one place that decides which LoD2 runs stay), not in the bake: `lod2.json` / `keep_osm` and `bake_gugik.py` are unchanged, so no data re-bake and no new derived file.
- decision: Guards: `check_solids` S6 pins the kiosk sector to exactly 1 override dropping exactly 1 LoD2 run (0 would leave the box, 2 would drop a neighbour); `check_drive` `_kiosk_solid` puts a car box on each of the four walls and requires a collider (the pavilion is solid through the same `SmallBuildings.solid` path as every small building).
- decision: Parity: runtime and `--prebuilt` render the same pavilion (sheet); `check_solids` faces 42971 before and after, equal on both paths; no hole (the LoD2 run and the OSM outline are the same footprint, run bounds within the outline + 2 m).
- decision: The sheet is our own render (game camera, HUD included); no Google imagery.
- store chain: Any store build must re-run `bake_sectors.py` then `bake_city.gd` (the prebuilt sectors carry the new pavilion); `tools/export_ios.sh` and `tools/export_android.sh` do this as part of their normal chain.

## Roadmap
- ticked: none (small polish of the Bulwary / Park Odkrywców surroundings)
