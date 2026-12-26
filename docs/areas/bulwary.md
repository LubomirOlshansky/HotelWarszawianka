# The left bank's Vistula boulevards: area truth map

Claim: the left bank from Most Śląsko-Dąbrowski (-348,-1542) to Most Poniatowskiego (939,-132), the water to
Wybrzeże Kościuszkowskie with its pavements, 1.5 km. Not here: the Syrenka stretch (bulwar_syrenka.md), the bridges
and Poniatowski's stair towers, the houses behind the street. F, 2026-12-26: "not only the houses but the yards and
everything between them, the roads", "like Karowa". Evidence (local only, never committed): 94 street panoramas of
25 June 2024 and June and August 2026, OpenStreetMap's walls, steps and railings; the 3D Tiles only to look at.
Cameras: A1 -228,-1478; A2 -140,-1385; A3 -60,-1300; B1 45,-1225; B2 190,-1085; C1 300,-985; E1 845,-380;
E2 920,-245, all yaw 100, pitch 38, size 62.

## What the game drew before
From the street to the water one bare grey slope: no quay wall, no seats, no plazas, the ground without any
surface. The bars were plain boxes, the cycle path and the lane red. From the railway bridge to Poniatowski two
paths ran over a grey bank.

## Truth by layer
**(a) Levels and stairs.** Promenade -17.05, low walk -20.3, lowest quay -21.9, river -23.1, street -14.3. Wide
flights to the water, two planted amphitheatres up to the street, seat rows from the footbridge to the fountain;
from the railway bridge to Poniatowski five or six rows along the whole 320 m with cross stairs and wide platforms.
**(b) Edges.** OSM's shore and wall lines. A cobbled slope under the street, then a wall of pale slabs, then field stones.
**(c) Surfaces.** Pale slabs, three plazas with dark bands square to the river, rounded pinkish field stones on both
sides of a plain grey cycle path; the lane is grey too, not red (panoramas of 2024 and 2026).
**(d) Structures.** docs/landmarks/specs/: bulwar_stone, bulwar_solec, bulwary_pawilony, bulwary.
**(e) Furniture.** Rust masts with white sails, slanting white poles, boulders, backless timber benches, bike racks,
orange lifebuoys, containers behind the bars.
**(f) Life.** Umbrellas and tables at the bars, people on the steps, anglers on the southern platforms.
**(g) Night.** Bulbs over the terraces, lit bar fronts, glowing sails.

## Build
`tools/bulwary_ground.py` (a post-pass, joined in the map batch), sites `bulwar_stone_a/b`, `bulwar_solec`,
`barki_solec`, the refit `bulwary_pawilony` and `bulwary_bary`, the place script `bulwary_life.gd`.
