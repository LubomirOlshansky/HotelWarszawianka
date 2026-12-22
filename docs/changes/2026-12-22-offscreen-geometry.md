- The game asks much less of the phone's graphics chip in every frame, and looks the same: it no longer draws most of the houses, trees and streets that are outside the screen.

## Backlog
- fixed: the minimap sent the whole city's streets and parks to the phone every frame (about 230,000 triangles, 12,000 of them near the car)
- fixed: all 3,700 traffic-signal lamps of the city were drawn in every frame, wherever the car was
- fixed: 256 m house and ground tiles and 512 m tree, lamp and dressing batches sent about ten times the triangles the driving view shows
- found: sector 1,-1's houses differ by some 200 triangles with the order the sectors are built in (`check_sector_order.gd -- --sectors=-2_-3,1_-1`), on main before this change too
- found: what is left off screen in Centrum: the Christmas market's 115,000 triangles in one tile, and a crowd batch of 31,000 with 3 % in view

## Decisions
- ADR-0051

## Evidence
Nine fixed cameras, High, summer, clear, no traffic, the prebuilt city, all passes (cloud, 1266x585).
The city's pixels are the same before and after; only the radio's cards differ.

| View (its height) | Draws by day | Triangles by day, thousand | by night |
| --- | --- | --- | --- |
| Centrum, 40 m | 139 to 159 | 1791 to 911 (-49 %) | 1083 to 471 (-57 %) |
| Centrum, 80 m | 160 to 199 | 1953 to 1203 (-38 %) | 1099 to 614 (-44 %) |
| Old Town, 80 m | 144 to 155 | 1112 to 541 (-51 %) | 692 to 254 (-63 %) |
| Spawn, 80 m | 109 to 140 | 1281 to 872 (-32 %) | 849 to 429 (-49 %) |
| River, 80 m | 101 to 117 | 680 to 325 (-52 %) | 463 to 176 (-62 %) |
| River, 220 m | 135 to 196 | 1135 to 778 (-31 %) | 829 to 448 (-46 %) |
| Helicopter over Praga, 150 m | 135 to 170 | 991 to 601 (-39 %) | 703 to 339 (-52 %) |
| Centrum, 220 m | 207 to 306 | 2909 to 2008 (-31 %) | 1748 to 1044 (-40 %) |
| Mokotów, 80 m | 143 to 157 | 787 to 398 (-49 %) | 595 to 260 (-56 %) |

The minimap: `hud.gd` keeps the citywide triangles indexed by 160 m cells and draws one cut round the
car. The index and each next cut are made on a worker (index 0.25 s, a cut 2 to 5 ms on a cloud core);
only a jump of more than 120 m cuts at once. `--exp=wholeminimap` draws the old mesh. This is
`--exp=localminimap` of pull request 1641, on by default now, and moved off the main thread.
