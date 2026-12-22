- The small map costs the phone much less to draw, and looks the same.

## Backlog
- fixed: the minimap sent the whole city's streets and parks to the phone every frame (about 230,000 triangles, 12,000 of them near the car)

## Evidence
`hud.gd` keeps the citywide triangles indexed by 160 m cells and draws one cut round the car. The
index and each next cut are made on a worker (index 0.25 s, a cut 2 to 5 ms on a cloud core); only a
jump of more than 120 m cuts at once. `--exp=wholeminimap` draws the old mesh for a before/after.
This is `--exp=localminimap` of pull request 1641, on by default now, and moved off the main thread.
