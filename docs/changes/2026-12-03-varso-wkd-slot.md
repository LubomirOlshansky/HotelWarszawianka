- The WKD line beside Varso runs down in its real concrete slot now, with a tunnel mouth at each end, instead of across Aleje Jerozolimskie at street level.
- The car park south of Varso is asphalt with painted bays, not railway gravel.
- The ground south of Złote Tarasy is paved, not railway gravel.

## Backlog
- fixed: the WKD tracks by Varso lay at the street's height between the carriageways, with OSM's fences and the zebras on them (the railway cutting was only built west of Żelazna)
- fixed: the car park between Varso and the WKD slot was drawn as railway gravel (landuse=railway), its cars standing on stones
- fixed: railway land with no tracks on it was drawn as gravel map-wide (OSM landuse=railway over stations, car parks and tunnels); a map-wide audit found one more, 24,094 m2 south of Złote Tarasy with three car parks; such land is now paving (tools/varso_lot.py `trackless`), guarded by verify step varsolot
- fixed: the railway cutting's bounds were one box spanning the WKD slot and the cutting west of Żelazna, so the ground between them was drawn in the slot's fine pieces; now one box per region (check_rail_cut step 6)
- found: the bake ignores OSM's `cutting=yes` on rails (rail_cut.gd needs a hand-set box); the 2026-12-03 audit of the raw OSM found no other sunken line left at street level
- found: the tram median along Aleje Jerozolimskie by Varso is drawn on ballast with sleepers, while today's track there is a concrete slab (Street View, April 2026)

## Roadmap
- added: "Street by street: Aleje Jerozolimskie from Rondo Czterdziestolatka to Plac Starynkiewicza (WKD slot, Varso car park)"
