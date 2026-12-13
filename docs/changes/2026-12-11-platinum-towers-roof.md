- The two white Platinum Towers by the Browary car meet have one closed roof now: no more loose wall fins standing above the glass bays, and the corners close up.

## Backlog
- fixed: F's pin at the street meet (11 Dec): the Platinum Towers' 80 m cores stood 3 m under their four 1 m wall strips (OSM parts at 83 m), so the strips read as loose fins and the chamfered corners were open; the cores are lifted to 83 m by `tools/roof_parts.py` (run in bake_osm after building_heights, guarded in `check_map_data.py`)
- found: the real towers show a low rim round a lower terrace (3D Tiles top view, LoD2 roofs at 82/80 m with an 86/85 m top deck); a rim and the deck would be a modelled roof, not a flush slab
- found: other strip-over-core parts exist (a group near x -1960, z -430 and another near x -1655, z 90) and were left alone: they need their own look first

## Roadmap
- ticked: "Map: office towers at the Browary meet read as closed buildings"
