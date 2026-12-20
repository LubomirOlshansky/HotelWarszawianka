- The low yellow-banded kiosk in the lawn beside the Kopernik science centre (Park Odkrywców) is now a proper little park pavilion: a dark plinth, cream piers between glazed bays that glow warm after dusk, a yellow fascia band under a dark overhanging roof. Before, it was a plain tan box with no detail.

## Backlog
- found: GUGiK LoD2 covers small researched uses (kiosk, pavilion, lift head) with a plain box, so `small_buildings.gd` never ran for them; `map_builder.gd` now drops the LoD2 run and keeps the OSM building for the three uses `SMALL_OVER_USES`, 8 to 60 m2. Today that is exactly one building (OSM 10290 at 441,-729). The broader set (30 garages, sheds, annexes, bin shelters under LoD2) was left alone on purpose; it is a separate look decision.
- found: the other two `staircase_or_lift_head` buildings (-1294,742 and 1880,-1848) were already drawn from OSM and now take the same pavilion look; the tiny 1 m2 kiosk 12563 is below the 8 m2 floor and unchanged.

## Roadmap
- ticked: none (small polish of the Bulwary / Park Odkrywców surroundings)
