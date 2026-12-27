- Where a street gains or loses a lane, the painted lines now run straight through and only the lane that opens or closes starts or ends. About 380 places across the city, for example on Aleje Jerozolimskie, Prosta and Wał Miedzeszyński.
- Cars follow the painted lanes there instead of hopping sideways.
- Kerbs that stood out in the road or inside a tram bed are back at the edge of the asphalt, for example on Prosta and Królewska.

## Backlog
- fixed: Prosta (-2059, 205), the kerb ran inside the tram bed, 1.5 m from the asphalt
- fixed: the taper passes of 14 November widened asphalt and left the old kerb standing in it (about 640 stretches, 7.4 km); `tools/road_layers.py --check` now fails on a kerb off the edge of its road
- fixed: `check_bike_riders` hung on random traffic (a queue on the street, a second bike close behind); it clears the street first
- fixed: `check_race_planner` judged the first race in Low traffic by one draw of the town's cars (both maps go over the limit on some draws); it takes the middle of three
- fixed: 34 yellow kerb lines were missing at bus stops, because `snap_props.py` `in_lane` took the ground past a street's end for its lane
- fixed: `check_kebabulo_race` asked for no car driven through on one lucky draw of Low traffic
- fixed: `check_race_bench` (Independence, quick set) held one race in Busy traffic against one other race, which fails by luck: over 24 draws from Tamka Janusz alone takes 124 to 308 s, and a random pair is over the 40 % limit 17 times in 100 on the old map and 29 on the new. It now holds the race against the span of his times alone over four draws. The rival is as fast as before: alone 189 s on average (182 on the old map), with a player 152 s (151)
- found: on both maps one of those extra races (`halina/ladder/tamka/heavy-s1/none`) has the game move the stuck rival in the player's view once; the full set is where that is counted
- found: in Low traffic Kebabulo drives through a car in 16 of 20 draws on the old map and 15 of 20 on the new one, mostly on Nowy Świat about 16 s after the start
- found: `check_walk` baseline recorded again, since the lanes are sampled up to 1.6 m aside: 2307 -> 2308 cells; the biggest change is a dip of 0.27 m that is now 0.50 m on Aleja Solidarności (-1000, -1380); four lanes on Nowy Zjazd and Błońska keep their old line, a drop of up to 1.2 m lies beside them (`LEDGES`)
- found: 127 lane changes the pass leaves as they were (`python3 -I tools/lane_lines.py --list`): 52 where OSM's two directions lie on top of each other, 46 with no lane lines, Karowa with its hand-made double line, 28 others

## Evidence
Whole city, old map and new map:

| | old | new |
| --- | --- | --- |
| sideways jumps in the lane lines | 157 | 54 |
| lines broken off beside their continuation at a lane change | 137 | 91 |
| lanes that go on but jump more than 1 m between two graph edges | 510 | 126 |
| places with two or more kinds of drawing fault | 120 | 89 |
| kerb stretches off the edge of their road (at least 0.7 m) | 637 | 0 |

Cloud probe, prebuilt city, High, 1266x585, no traffic: the 3D view draws the same.

| | old | new |
| --- | --- | --- |
| Wał Miedzeszyński (1552, -64), main + shadow pass | 42 + 24 draws, 0.41 M triangles | 42 + 24 draws, 0.41 M triangles |
| Aleje Jerozolimskie (-740, 436), main + shadow pass | 59 + 34 draws, 0.69 M triangles | 59 + 34 draws, 0.69 M triangles |
