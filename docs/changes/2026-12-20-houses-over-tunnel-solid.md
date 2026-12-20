- Fixed: the car no longer drives into the houses by Plac Zamkowy and gets stuck in them; their walls are solid again.

## Backlog
- fixed: three houses west of Plac Zamkowy (about -740, -1395) had no walls to hit: the bake left every wall over the W-Z tunnel open
- found: a wall stays open if a tunnel lane is under it in plan only; `lod2_open` is now limited to tunnels within a bus's height of the ground (`_tube_near_surface`)
- found: map_builder.gd `_open_wall` tests a long OSM wall's middle only, so a lane under a wall's middle still opens the whole wall (a surface lane through a house is a mapping fault, not tested here)

## Roadmap
- ticked: none

## Evidence
`check_stuck_spots` has three new lines driving west into the houses from the square (a keep-out box inside each); two of the three fail on the old map. `lod2_open` went from 343 to 155 circles (the dropped 188 lie over tunnels 4.8 m or more under the ground); the PT-45 spots drive the W-Z tunnel lanes through the same stretch and pass.
