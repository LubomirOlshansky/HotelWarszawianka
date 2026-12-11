- Nordic Park by the Powiśle rail arch is a real office now: red granite, blue glass, a curved green-glass corner on Al. 3 Maja under a thin white roof, and its tall stair tower.
- The city-line trains have the real ones' long rounded noses now, red cabs with a cream window belt.
- The streets under the Poniatowski and Gdański bridges lost the stray tram crossings and island ends that belonged to the tracks up on the bridge.

## Backlog
- fixed: the plain brown block at Kruczkowskiego 8 that F pinned on the Powiśle viewpoint sheet (site `nordic_park`, spec docs/landmarks/specs/nordic_park.md)
- fixed: F's pin on the Powiśle reel rig ("what is that"): a flat beige half disc on Kruczkowskiego under the Poniatowski arcade. road_smooth.tram_crossings took tram tracks on a bridge deck (`dk`) as a bed on the ground, so 13 ground roads and footways under the Poniatowski and Gdański viaducts got a paved crossing and 12 rounded median noses with their kerbs. Root: tram_crossings reads ground tracks only; drop_deck_crossings repairs a baked map (it runs on every road_smooth pass); guard: `road_smooth --check` fails on any paved crossing by deck tracks with no ground track by it. map counts recorded: tram_xings 129 -> 116, tram_noses 46 -> 34, kerbs 9512 -> 9500.
- found: the straight kerbs and edge lines the 13 deck-crossing footprints cut (under the Poniatowski and Gdański viaducts) stay missing until the next full OSM bake re-runs road_smooth from the unsmoothed map
- fixed: F's "make SKM not so boxy" (Impuls photos): trains.gd KINDS SKiM shape "impuls" (4.2 m sloped nose rounded in plan, roof shoulders, red cab and skirt, cream belt with a yellow line, red doors); check_trains OK (cars up to 151 tris); SKiM car mesh triangles cab 188 -> 194, middle 124 -> 124
- found: docs/landmarks/specs/kruczk_towers.md's sides table has its `view` values for south and north swapped (refs_compare's yaw 0 = seen from the south)
