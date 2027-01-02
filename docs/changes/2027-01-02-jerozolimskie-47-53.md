- Four houses on Aleje Jerozolimskie now have their own shopfronts, with bowed windows at No. 49 and a warm stone arch at the Hoser house.

## Backlog

- fixed: repeated ground-floor windows and invented leases at Aleje Jerozolimskie 47–53

## Roadmap

- added: "Street by street: Aleje Jerozolimskie 47–53, photo-matched avenue shopfronts and night drive review"

## Evidence

May 2026 photo comparisons at `build/r3a/` show the straight elevation and the two approaches 20 m
from the wall. The angle into the frontage is 35° and the camera is 5 m above the pavement.

| Landmark | Before on the map | After on the map | Added on the map | Flat mesh check |
| --- | ---: | ---: | ---: | ---: |
| No. 47 | 3,509 | 5,561 | 2,052 | 5,561 |
| No. 49 | 2,478 | 4,659 | 2,181 | 4,653 |
| No. 51, Hoser house | 3,170 | 5,886 | 2,716 | 5,886 |
| No. 53 | 4,470 | 6,312 | 1,842 | 6,376 |
| **Total** | **13,627** | **22,418** | **8,791** | **22,476** |

The mesh caps take the larger of the two measured counts per house. Their sum is 22,482 triangles.

### Geometry replaced

Line numbers refer to `game/scripts/landmarks/jerozolimskie.gd` at `2a2506673435`.

| House | Lines | Geometry removed or replaced |
| --- | --- | --- |
| 47 | 739, 777 | The lower north wall and chamfer panel made way for the limestone piers, cut openings and corner door. The north wall's old banding made way for courses that stop at the jambs. |
| 47 | 801–804 | The flat gate and eight equal displays made way for a recessed square entry and the measured glass and door sequence. |
| 49 | 663, 698–704 | The solid lower north wall, continuous ledges, four stock displays and flat gate made way for pale masonry, the recessed passage, shop rooms and individually fitted signs. |
| 49 | 706, 712 | The first-tier stock panes made way for taller three-part casements and curved fan windows. |
| 51 | 856, 877–881 | The solid lower north wall, lowest courses on six shafts and continuous ledge made way for openings, bevelled blocks and shop-specific pale crowns. |
| 51 | 884–886, 892, 900–901 | Rebuilt the groundward parts of the two bay projections, their lowest straight balconies and the first upper window tier. |
| 51 | 906–910 | The flat arch silhouette and four stock displays made way for the ochre vault, its recessed leaves and four tall shop rooms. |
| 53 | 580–581, 601 | The lower north shell and stock courses made way for textured ochre masonry, separate openings and greenish ivory above. |
| 53 | 607–609, 612–616 | The lowest two north balconies were re-centred on the door. The old gate and four evenly spaced displays made way for the dark arched entry and measured FROGS glazing. |
| 53 | 617–618 | Removed PARA and OPTYK and both invented units' fascias and display fronts. Removed the PARA canvas. OPTYK had no canvas. The photo shows one outdoor shop across five bays. |

The change adds no render light, material, surface or node. Existing ring colliders cross each
passage mouth. The photos leave some shop goods and passage backs obscured. The model uses
low-poly props and panelled interior leaves in those areas.
