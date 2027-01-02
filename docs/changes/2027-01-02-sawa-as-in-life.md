- DT Sawa on Marszałkowska now looks like the real store from behind the car: one dark glass shop floor under a long canopy, three kinds of glass above it, big posters where they really hang, clipped trees and shoppers. In the evening the shop rooms, the posters and the Christmas lights along the canopy come on.

## Backlog

- fixed: Sawa's front was a row of coloured boards that could stand anywhere. The order of its shops, its glass, posters, entrances and the glass link to Wars follow dated photos of 2024 and 2026 (docs/landmarks/specs/dtc.md).
- fixed: the metro stair by Sawa was cut and walled twice; the metro site owns it alone (`mw_cen_3`), and check_sites guards it.
- fixed: the paving by Sawa faded with the building around the camera; it is part of the city's ground now, with both stairs left open.
- fixed: code that wanted the Patelnia's hollow took the first entry of the list of hollows; it is looked up by name.
- fixed: the granite in front of Sawa was drawn after the ground under it, so a phone shaded that part of the picture twice; it goes first now and the depth test drops the covered ground (`add_tile_covers`, guarded in check_blank_walls).
- found: by day the shop rooms of Sawa look dark at driving angles (street-critic 3 of 5 for the ground floor from 60 to 120 m).
- found: the glass link between Sawa and Wars does not read as a building of its own from the south.
- found: the overhead-wire poles on Sawa's side stand in the cycle lane, seen from the lane beside it.

## Evidence

- Street-critic beside the photos and a separate check for crooked things (pass), by day and at 20:00, on eleven spots behind the car.
- Cost behind the car on those spots: at most 3 draw calls more, and about 30 thousand triangles more (s84: 151 to 154 draws, 1.254 to 1.285 million).
