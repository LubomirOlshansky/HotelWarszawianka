- The padel club by Port Czerniakowski looks like the real one: a striped lawn along the tennis hall with a tall hedge, tall poplars and thujas, a see-through glass-and-mesh padel cage under curved floodlights, deckchairs and people watching the game, a timber clubhouse front with its outside stair, and a pale tree-lined car park.

## Backlog
- fixed: WTS DESKA's padel court stood on a flat grey slab that ran into the car park (no lawn, solid blue glass, square lamps), F 2026-12-18
- found: the 3D padel match's venue (venue_deska.gd) still has blue turf and a competition dress; match it to the real charcoal court and garden if F wants
- found: grounds.bin (the ground mix) and the hall's long garden wall were left as they were: the lawn is drawn over the mix, the wall keeps its ribbon windows

## Roadmap
- added: "DESKA padel lawn and car park match the real club (phone check owed)"

## Decisions
- The ground is a stamped post-pass (`tools/deska_ground.py`, tag `deska`; the tag is never `dk`, which is the bridge-deck key) after `varso_lot` and before `barrier_gates`, so it re-applies on every bake and keeps barrier_gates' gate ends.
- `ao.bin` is spliced only inside x 1560-1745, z 1140-1365 from a fresh bake of main's map plus this change; outside the box it equals main. A full cloud bake differs from the Mac's elsewhere (another LoD2), so it was not committed. The store chain re-bakes as usual.
- The deckchairs and visitors are a Places row (`deska_garden`, 0 own draws) instead of landmark geometry; the `deski` budget grows 2900 -> 3100 for the cage, lamps and stair (merged mesh, no new draws).
- The legacy spec `deski.md` is left as it is (S7 sides table needs a street photo per side); the new ground is recorded in `docs/areas/deska.md`.
