- BUW's corner at Lipowa looks like the real one: concrete and green-framed windows under ivy, an open steel-mesh dome, the 1886-1936 stone portal with its round steps, and the pizzeria's tables under umbrellas.
- Bella Wiślana's quay wall now drops straight into the Vistula, as the real one does; the water meets it in a straight line.

## Backlog
- found: the prebuilt city needs `bake_city.gd` for the three trees moved off the corner (landmark `BUW_TREES_FREE`); the runtime city has it already.
- found: the corner's dome rises only 3.5 m (the lookout deck fixes its floor), flatter than the real hemisphere.
- fixed: the Bella Wiślana quay had a lower walk and a ramp under its wall (F's aerial: one wall into the river); the water climbed the grid's bank at the foot of the wall and of the Patton steps in a wavy line (tools/quay_water.py, SUNKEN `quay_water_*`, check_quay_walls part 2)
- found: OSM's waterfront railing (lines 1494) turns at (215.5, -1081.1), 0.4 m past the deck's corner onto the steps' bottom tread, so its last panel slopes from the deck down to the tread
- found: other built quays still stand on OSM's bank a few metres off the wall (the boulevard north-west to the Old Town: 474 m of railing on a slope); quay_water.py's WALL is one place, not a rule over the map
- found: cost: the quay_water rings add about 78k ground vertices to sector s_0_-3 (+5.5 % bytes, inside the ratchet; draw calls unchanged); an A56 bench at the quay is owed as a phone row (docs/phone-check/21zzpawquay1.md)

## Roadmap
- ticked: "BUW corner rebuilt from Street View (rotunda, portal, Boskajola)"

## Decisions
- none: a post pass and a landmark refit on existing owners (bake_osm chain, map_builder SUNKEN, buw site), no global architecture change
