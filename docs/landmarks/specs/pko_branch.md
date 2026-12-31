# I Oddział PKO, the first branch on Marszałkowska at Sienkiewicza: spec

Site key `pko_branch` in `game/scripts/landmarks/centre.gd` (`_find_pko_branch`, `_build_pko_branch`).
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

Street-level refit 2026-12-31 from the Mapillary views below. Marszałkowska reads from the teal
shop windows and deep polished granite shelf up to the bronze fins and blue-grey office glass.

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
| west | Marszałkowska | 270 | refs/s1_pkos/street/map_1252939048444585.jpg, refs/s1_pkon/street/map_306359327727718.jpg, refs/s1_pkon/street/map_4063292287080970.jpg, refs/s1_pkom/street/map_1524403214559918.jpg | yes | Café in the first 12 m, recessed double entry in the u 22–33 m bank lobby, poster bays to the south. Blue fascia and red-violet trim below the 0.90 m granite shelf. Two office floors below 17 three-light bays. |
| south | Sienkiewicza | 0 | refs/s1_pkos/street/map_1252939048444585.jpg, refs/s1_pkos/street/map_161810816388196.jpg, refs/s1_pkos/street/map_174413098403366.jpg | yes | Red-brown slabs with visible joints and a column of stair windows. The pink wing has two doors, tall teal windows and its own blue bank fascia. |
| north | the lane to the glass office | 180 | refs/s1_pkon/street/map_391860370392781.jpg, refs/s1_pkon/street/map_339516830967518.jpg | yes | Granite end with stair lights and a glazed café return. The pale wing sits on a granite plinth. |
| east | Plac Młynarskiego, the music garden | 90 | refs/filh_st/street/map_486562962700425.jpg | yes | a glass front from 5.4 to 20 m over a stone storey with openings to the ground |

## 4. Roof

Grey roofs with boxes, fans, roof lights, ducts and felt seams placed from the 3D view (`PKO_*_ROWS`), pale copings round the wings. The courtyard floor is a dark paving cap at ground level.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Granite piers and ends, polished shelf, plinth | #7a4b3f, #8d5e51, #5a3a30 | M_STONE |
| Shop and office joinery, tall piers | #1f4a45 teal, #4a3a34 bronze | M_STONE |
| Glazing | #5f87a3, tall bays #607a8b | M_PAVILION for dark panes, M_PANE for selected rooms, M_GLASS for the top floor |
| Wings | #d2ab98 (photos of 30 November 2026) | M_SKIN + S_PUNCHED |
| Garden front | #8db4b8 | M_GLASS |
| Roofs | #6c7074 | M_STONE |
| Terrace | #8f9190 | M_STONE |
| Green metal edge | #4f7f73 | M_STONE |
| Fascia, accent and blade signs | #1f3f8f, #733d61 and #315b98 | M_STONE. Letters use M_LAMP. |

No new material or shader skin (+0 draw calls).

## 6. Ground

The perimeter collider steps with the granite piers and recessed, closed doors. Each opening and
pier samples the pavement 0.5 m outside its face at both ends. Door thresholds use the higher
sample, window sills are 0.50 m above it and plinths extend 0.30 m below the lower sample.
The courtyard has no street entrance.

## 7. Night and hours

Night check: refs/first_route/street/015.jpg 2026-12-24

Family: office tower

Profile: office_rows with fixed occupied bays, retail panes for the lobby and café.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | BANK POLSKA, KAWA and the corner blades | white to amber | dusk through dawn | `kit_letters` in M_LAMP |
| lobby | café, lobby and roughly a third of the west office bays | warm with some cool office bays | café and lobby dusk through dawn, offices by their hours | `kit_curtain_grid` |
| stairwells | stair windows at each end of the slab | warm | dusk through dawn | `kit_curtain_grid` |

By day and in rain: the tall glass bays mirror the western sky; the wet street shows the blue fascias.

## 8. Detail level and budget

L2, street refit triangle budget of 4000. This exception covers the first 25 seconds at street level.
The refit measures 3,960 triangles; the budget is 4,000 since 2026-12-31 (900 before).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab_walls | granite walls with joints | 56 x 14 m, 34.5 m | u 0..56, v 0..14 | M_STONE | front |
| bays | `kit_curtain_grid`, `kit_proud_block` | 17 bays by 3 panes by 7 rows, 0.45 m bronze fins | west from 11 to 33.4 m | M_PAVILION, M_PANE, M_STONE | tall bays |
| offices | `kit_curtain_grid`, `kit_railing`, `kit_ledge` | 3 × 4 square grids alternate with single recessed openings and rails | west from 5.9 to 11 m | M_PAVILION, M_PANE, M_STONE | office podium |
| ground | `kit_wall`, `kit_curtain_grid`, `kit_door`, `kit_canopy` | raised plinths, 2.4 m doors, 0.9 m per leaf | west, north slab, south wing, garden | M_STONE, M_PAVILION, M_PANE | café, lobby, wing entries and displays |
| fascia and shelf | `kit_ledge`, `kit_letters`, `kit_proud_block` | 0.90 m blue fascia with bold letters, 1.3 m granite shelf | west from 3.70 m, second fascia on south wing | M_STONE, M_LAMP | street signs and polished shelf |
| slab ends | `kit_joints`, `kit_curtain_grid` | jointed courses and eight stair windows per end | north and south at 5.4 m and up | M_STONE, M_PAVILION | stair openings |
| stair | prism | 8.5 x 9 m, to 41 m | u 7..15.5, behind the slab | M_STONE | roof |
| top_floor | curved prism with a metal edge | 46 x 13 m, 4.1 m | behind the terrace | M_GLASS | roof |
| wings | ring walls and roof cap | 56 x 50 m, 25 m | v 14..64 | M_SKIN S_PUNCHED | plain |
| plant | `_roof_rows` | 0.1 to 2.4 m tall | all roofs | M_STONE | roof |
| courtyard | paving cap | 26 x 38 m | u 14..40, v 14..52 | M_STONE | plain |
