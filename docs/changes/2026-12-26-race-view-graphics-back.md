- On automatic graphics, a race seen from behind the car no longer leaves the rest of the city on a lower graphics level.

## Backlog
- fixed: a live step down of Auto taken in a race's own camera stayed after the race, and the race's slow seconds counted towards the next launch's level (quality_keep.gd `borrowed`; guard in check_quality_keep.gd)
- found: between #2136 and #2137 the light mesh of the player's car was built twice a frame from behind, with a read-back from the graphics chip each time; a build of c9e63e694 has it (fixed in 946402557)
- found: a race started from the view from above still draws with the ordinary shaders, not the leaner ones of the view from behind

## Evidence
- F, 26 December: an iPhone 16 Pro Max on Auto fell to Medium in the view from behind.
- Nothing is drawn differently and no work is added to a frame but one comparison.
