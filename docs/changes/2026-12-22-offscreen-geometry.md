- The game asks much less of the phone's graphics chip in every frame, and looks the same: it no longer draws most of the houses, trees and streets that are outside the screen.

## Backlog
- fixed: the minimap sent the whole city's streets and parks to the phone every frame (about 230,000 triangles, 12,000 of them near the car)
- fixed: all 3,700 traffic-signal lamps of the city were drawn in every frame, wherever the car was
- fixed: 256 m house and ground tiles and 512 m tree, lamp and dressing batches sent about ten times the triangles the driving view shows

## Decisions
- ADR-0051

## Evidence
MEASURED

The minimap: `hud.gd` keeps the citywide triangles indexed by 160 m cells and draws one cut round the
car. The index and each next cut are made on a worker (index 0.25 s, a cut 2 to 5 ms on a cloud core);
only a jump of more than 120 m cuts at once. `--exp=wholeminimap` draws the old mesh. This is
`--exp=localminimap` of pull request 1641, on by default now, and moved off the main thread.
