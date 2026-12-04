- The WKD line beside Varso runs down in its real concrete slot now, with a tunnel mouth at each end, instead of across Aleje Jerozolimskie at street level.
- The car park south of Varso is asphalt with painted bays, not railway gravel.
- The ground south of Złote Tarasy is paved, not railway gravel.
- The car park's entrance bridges cross the whole WKD slot, so you drive in and out without dropping onto the tracks.

## Backlog
- fixed: the WKD tracks by Varso lay at the street's height between the carriageways, with OSM's fences and the zebras on them (the railway cutting was only built west of Żelazna)
- fixed: the car park between Varso and the WKD slot was drawn as railway gravel (landuse=railway), its cars standing on stones
- fixed: railway land with no tracks on it was drawn as gravel map-wide (OSM landuse=railway over stations, car parks and tunnels); a map-wide audit found one more, 24,094 m2 south of Złote Tarasy with three car parks; such land is now paving (tools/varso_lot.py `trackless`), guarded by verify step varsolot
- fixed: the railway cutting's bounds were one box spanning the WKD slot and the cutting west of Żelazna, so the ground between them was drawn in the slot's fine pieces; now one box per region (check_rail_cut step 6)
- fixed: where two WKD tracks run together at the crossover, the slot's floor ran on 23 m out under the parking strip south of it (a side that "saw" the other track counted as inner, the floor unbounded); an inner side's floor now ends at the track it found, and a track on top of this one no longer counts (check_rail_cut step 7)
- fixed: the 10 m grid holds the 7.5 m slot as a 1-7 m dip, which sank the street and parking strip beside it by up to 2 m; the grid is held at the street's 14 m in the slot's box (map_builder.gd GRID_HOLD_BOXES) and the slot is carved by the cutting alone
- fixed: the car park's four lots each turned their bays to their own longest side, so the west lot's crossed the big one's; all four now share one frame along the slot and the parked cars stand in the painted bays (4,908 cars, recorded)
- fixed: tan shards stood along the slot's wall feet under the service bridges, where the bridges' approach fills outranked the slot floor in the ground heights; the floor and the wall's foot now win (check_rail_cut step 8)
- fixed: the car park's two entrance bridges were OSM's 8 m decks over a slot 12 m from rim to rim, so their south ends stood over the floor and a car driving in dropped 7 m onto the tracks; both now span rim to rim with the ways trimmed to meet them, and a west-lot service way that ran on into the slot stops at its rim (tools/varso_lot.py v4 SLOT_BRIDGES, check_rail_cut step 9: no road in the slot's box drives under the street)
- found: the bake ignores OSM's `cutting=yes` on rails (rail_cut.gd needs a hand-set box); the 2026-12-03 audit of the raw OSM found no other sunken line left at street level
- found: the tram median along Aleje Jerozolimskie by Varso is drawn on ballast with sleepers, while today's track there is a concrete slab (Street View, April 2026)

## Roadmap
- added: "Street by street: Aleje Jerozolimskie from Rondo Czterdziestolatka to Plac Starynkiewicza (WKD slot, Varso car park)"
