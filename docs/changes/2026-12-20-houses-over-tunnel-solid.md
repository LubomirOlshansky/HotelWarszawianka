- Fixed: the car no longer drives into the houses by Plac Zamkowy and gets stuck in them; their walls are solid again.

## Backlog
- fixed: three houses west of Plac Zamkowy (about -740, -1395) had no walls to hit: the bake left every wall over the W-Z tunnel open
- found: a wall stays open if a tunnel lane is under it in plan only; `lod2_open` is now limited to tunnels within a bus's height of the ground (`_tube_near_surface`)
- found: map_builder.gd `_open_wall` tests a long OSM wall's middle only, so a lane under a wall's middle still opens the whole wall (a surface lane through a house is a mapping fault, not tested here)

## Roadmap
- ticked: none

## Decisions
- none: a fix's own choice (which tunnel lanes open a wall); no cross-system rule

## Evidence
`lod2_open` went from 343 to 155 circles (baseline for the next bake: main's list minus 188, none added; a Mac re-bake must give the same 155 plus the 13 far-east circles the cloud's map pack lacks). The 188 are three groups, all over a tunnel 6.4 m or more under the ground:
- 99 at Zamkowy, x -842..-733 (about 100 m of houses over the W-Z tunnel; floor 8 m or more down);
- 45 at x 177..232, z -1037..-987: Pawilon Tańca over the Wisłostrada tube (floor 6.4 m down);
- 44 at x 292..357, z -927..-860: the Copernicus area over the Wisłostrada tube (floor 6.9 m down).

`check_stuck_spots` runs a car on each tube's floor under each group (W-Z west, Wisłostrada under Pawilon Tańca, under the Copernicus area) and drives at the walls from the surface (3 houses by the square, 20 more walls along the three stretches, a keep-out outline inside each building).
