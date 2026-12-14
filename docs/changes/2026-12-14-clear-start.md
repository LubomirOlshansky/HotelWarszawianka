- A new game starts with the road clear: no car waits stuck behind you, and cars coming up go round your standing car.

## Backlog
- fixed: build 21 test (F 14 Dec), a car stuck right behind the player at the start of a new game. Root cause: the guided start stood between the two lanes of Marszałkowska (1.3-2.0 m from each lane centre), so the cars behind could not go round it; the first fill could also put a car in the lane right behind. Now the start goes onto its road's kerb lane (any start spot), the first fill keeps the lane behind a standing player's car clear (70 m), cars rolling up move over early, and no car moves over into the lane of a standing player's car (a crazy van did and stood half across both lanes). Guard: check_traffic_bodies "clear start" (guided start + 6 main-road spots, 20 s).
- found: a racer-mode car can't move sideways while it stands (side speed follows its speed); one that stops half across two lanes stays there.
