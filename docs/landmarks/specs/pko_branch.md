# I Oddział PKO, the first branch on Marszałkowska at Sienkiewicza: spec

Site key `pko_branch` in `game/scripts/landmarks.gd` (`_find_pko_branch`, `_build_pko_branch`).
Written 2026-11-09 from F's street photo (polska-org.pl, the granite front seen from the
south-west) and a Google aerial of the block. Unnamed: no card, not on the picking grid. The
bank's name is a parody (BANK POLSKA), never the real one.

## 1. Identity

A 1990s bank block: a dark red-brown polished-granite slab on Marszałkowska, nine floors, whose
tall glass bays run in one stroke over an 11 m base, a curved glass top floor set back above; behind
it paler plain wings round an open paved courtyard. What the game had before: about 26 overlapping
OpenStreetMap parts, a LoD2 courtyard drawn as hollow walls with no roof, and two generated fronts
(a brick "Rotunda block" in `data/street_blocks/index.json` and `data/photo_fronts.json`).

Refit 2026-12-24 for the first two minutes of the game: 17 proud piers instead of 23 flush bays, the two square-windowed office floors, the curved top floor behind its terrace, plant on every roof.

## 2. Massing

Frame: u along Marszałkowska towards Sienkiewicza (south), v east, origin (-984, -30), u axis (0.337, 0.941). Heights above the lowest ground under the zone.

3D check: refs/first_route_a/3dtiles/first_route_a_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| slab, u 0..56, v 0..14 | parts of 34 m at -970, 0 and -975, -3 | a dark slab with a grey terrace behind the edge | match: 34.5 m |
| top floor, u 0.6..46.5 | parts of 38 m at -962, -9 and -968, -6 | glass that bows away from the street to the south, green metal edge | fixed: a curved ring to 38.6 m |
| stair tops at -949, 3 and -960, -26 | 40 m, 9 x 9 m | boxes on the top floor's roof | fixed: roof plant |
| wings round the court | 24 to 25.5 m | pale wings, flat grey roofs with plant | match: 25 m |
| east wing, u 14..40, v 52..64 | 28 m at -923, -24 | one storey higher | match: 28.5 m |
| south-east corner box | not mapped | a dark glass box on the wing | fixed: `PKO_CORNER` |

The zone is the frame's box grown 3-4 m: every part, LoD2 run and generated front whose centre lies inside is replaced.

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Marszałkowska | 270 | refs/first_route/day/036.jpg, refs/first_route/day/038.jpg | yes | 17 bays of three panes between dark piers, two office floors of square windows, shop floor, blue fascias |
| south | Sienkiewicza | 0 | refs/first_route/day/033.jpg, refs/mlynarskiego/n1.jpg | yes | red-brown granite panels with joints, small stair windows; the pink wing behind stands on a 4.4 m granite ground floor with tall windows |
| north | the lane to the glass office | 180 | refs/first_route/day/039.jpg | no | the same granite end, the long pale wing |
| east | Plac Młynarskiego, the music garden | 90 | refs/filh_st/street/map_486562962700425.jpg | yes | a glass front from 5.4 to 20 m over a stone storey with openings to the ground |

## 4. Roof

Grey roofs with boxes, fans, roof lights, ducts and felt seams placed from the 3D view (`PKO_*_ROWS`), pale copings round the wings. The courtyard floor is a dark paving cap at ground level.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Granite ends, cornice | #5a3830 | M_STONE |
| Glass bays, top floor | #5f87a3 and darker | M_GLASS |
| Wings | #d2ab98 (photos of 30 November 2026) | M_SKIN + S_PUNCHED |
| Garden front | #8db4b8 | M_GLASS |
| Wings' ground floor | #5a3830 | M_STONE |
| Roofs | #6c7074 | M_STONE |
| Terrace | #8f9190 | M_STONE |
| Green metal edge | #4f7f73 | M_STONE |
| Fascias | #1f4f8f | M_STONE |

No new material or shader skin (+0 draw calls).

## 6. Ground

The car stops at the slab and wing walls (one collider over the whole block). The courtyard is closed on the map side: no way in.

## 7. Night and hours

Night check: refs/first_route/street/015.jpg 2026-12-24

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | the two blue fascias | cool white | all night | `signs` BANK POLSKA |

By day and in rain: the tall glass bays mirror the western sky; the wet street shows the blue fascias.

## 8. Detail level and budget

L2, triangle budget of 900 (built: 744) (`check_mesh_quality.gd`).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab_walls | granite walls with joints | 56 x 14 m, 34.5 m | u 0..56, v 0..14 | M_STONE | front |
| bays | 17 glass panes and 18 piers | 3.3 m, 11.6 to 33.4 m | west face | M_GLASS, M_STONE | front |
| offices | square windows, granite bands | two floors from 5.3 m | west face | M_PANE | front |
| shops | kit_shop_band, fascias, sign | 3.4 m | west face | M_PANE | sign |
| stair | prism | 8.5 x 9 m, to 41 m | u 7..15.5, behind the slab | M_STONE | roof |
| top_floor | curved prism with a metal edge | 46 x 13 m, 4.1 m | behind the terrace | M_GLASS | roof |
| wings | ring walls and roof cap | 56 x 50 m, 25 m | v 14..64 | M_SKIN S_PUNCHED | plain |
| plant | `_roof_rows` | 0.1 to 2.4 m tall | all roofs | M_STONE | roof |
| courtyard | paving cap | 26 x 38 m | u 14..40, v 14..52 | M_STONE | plain |
