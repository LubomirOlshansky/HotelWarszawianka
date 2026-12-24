- The car park on Plac Konstytucji is laid out like the real one: two rows of angled bays along the long island, a block of bays at the wide end, the way in from the square between the stone bollards, and it is full of parked cars.

## Backlog
- fixed: F 14 Dec, the MDM car park "looks odd, unclear where you can drive". The lot bake drew the island (way/5477501) as straight rows across it with 9 cars on a plain grey field, and the square's bollards and one parking meter stood in its bays and its entrance. tools/mdm_ground.py now owns the island (ground_skip.json `mdm_island`): its asphalt, 65 cars in angled bays along OpenStreetMap's three aisles, a lot kerb on the tram side; the bollards follow the west kerb and the meters stand at the ends of the bollard line. Guards: verify step `mdmground` (tools/mdm_ground.py --check: the stamp, the paint, the cars on the island, off its aisles and the entrance, none overlapping), the pass in check_post_passes.py, the map-data counts.
- found: the west row's south end lies by the junction of the plac's link road, whose lanes reach the island's kerb there; parked_thin's check (verify step `parkedthin`, CI) flagged 7 cars there (1 in a lane, 1 moved, 5 within 1 m of a lane by the junction). Those bays south of s 54 m stay painted and empty (mdm_ground.py WEST_EMPTY_S).
- found: the lot bake's kerb mouths at the island's three driveways went with its lot (lots.json `lot_entries` 231 to 225); the street kerbs there already leave the openings, so nothing closes, but the corners are square now.
- found: the real island's north tip is an exit on the 3D view; the game's north end stays a dead end (kerbs are drivable).

## Evidence
- Layout from the Google 3D Tiles top view and eight orbits of 14 Dec (local refs/mdm_parking only, never committed).
- lots.json: re-baked from tools/lot_candidates.json; the diff is the island's lot gone and the parked-car indices after it moved by -9 (the 9 old island cars left the list), checked lot by lot.
