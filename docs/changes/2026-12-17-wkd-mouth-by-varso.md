- The WKD tunnel mouth under the big car park by Varso stands square to its tracks now: both tracks run in together. And you can no longer drive over the slot's wall by the car park and fall 6 m onto the tracks.

## Backlog
- fixed: F 2026-12-17 (recording, car fell 6.4 m at about -1632, 699): behind the WKD slot's wall face the ground dipped to the floor under the coping slab (rail_cut.gd `at`, WALL_FLAT), so a car sank below the parapet's solid and went through; the map builder also left the parapet off wherever the car park's aisles or the footway ran along the rim (`_cut_by_street` now ignores streets parallel to the wall in the slot). In the slot the ground under the coping is the street's level; the mouths get solid flanks along their roof box (the floor ran on beside the headwall with nothing at its sides). Guards: three WKD spots in check_stuck_spots (new 11th field: a floor the car must not fall under), check_rail_cut step 8 (ground behind the face at the street's level).
- fixed: F 2026-12-17 ("holes in the car park and a crooked tunnel"): OSM ends the northern WKD track 18 m short of the southern one, in the open slot east of Plac Starynkiewicza; the mouth builder averages every track end near it, so the headwall came out 17 m wide and off-square. tools/varso_lot.py v5 runs the short track on to the mouth's line; `varsolot` (verify) fails if a track ends short again.
- found: the slot's cutting walls and ground flaps over the tunnel (TUNNEL_WKD_EAST) were not re-checked from a close view after the track join; the dither "holes" F sees next to the mouth are the occlusion ghost of the blue tower and the mouth's service box when the car is near.
- phone check: none.

## Roadmap
- ticked: "Street by street: Aleje Jerozolimskie from Rondo Czterdziestolatka to Plac Starynkiewicza (WKD slot, Varso car park)"
