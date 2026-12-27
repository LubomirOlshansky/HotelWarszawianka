- The Vistula boulevards are rebuilt from Most Śląsko-Dąbrowski to Most Poniatowskiego: real quay walls and levels, long rows of steps down to the water, green amphitheatres and the cobbled slope under the street.
- Six bars with their wooden fronts, terraces and umbrellas, kiosks, a red paddle ship, a night barge and the moored boats on Solec.
- Summer on the promenade: people on the steps, anglers, benches, sails on rust masts, bikes, and lamps that light the stone at night.

## Backlog
- fixed: the quay walls showed ragged stone teeth, and pale paving hung down over them
- fixed: lamps never lit the flat stone slabs of modelled places on the boulevards at night
- fixed: the one-way lane from the embankment comes down to the promenade by the pavilions on a ramp between two walls; it ended on the slope
- fixed: slopes, slab ends, leaning rails, deckchairs, counters and planters on the boulevards stop a car
- found: the ground pass for the boulevards (trees, parked cars, lamp pools, paths off the new steps) waits for the next map batch
- found: the red cycle path on Solec ends by the big tree, and the kerbs are kinked where the river road splits by Most Poniatowskiego (map data)
- found: the plaza by Kopernik (`pw_plaza`) has thin even stripes that read as steps; the real one has a few broad uneven bands

## Evidence
Draw calls and triangles (`--probe --prebuilt --quality=high`, lavapipe, 1266x585, all passes), main against this branch with its ground pass:

| view | draw calls | triangles |
| --- | --- | --- |
| pavilions, -170,-1420 | 144 -> 152 | 0.34 -> 0.43 M |
| Skwer Cubryny, 100,-1130 | 142 -> 147 | 0.38 -> 0.43 M |
| Kopernik, 330,-960 | 139 -> 147 | 0.38 -> 0.43 M |
| Solec, 860,-330 | 130 -> 138 | 0.30 -> 0.37 M |

Five sectors are 12 to 35 % heavier on disk, recorded on purpose in tools/sector_weight.json.
