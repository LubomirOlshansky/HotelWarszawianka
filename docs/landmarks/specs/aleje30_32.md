# Al. Jerozolimskie 30 and 32: spec

Site key `aleje30_32` in `game/scripts/landmarks/aleje_mid.gd` (`_find_aleje30_32`, `_build_aleje30_32`). Written 2026-12-25 for the way to the quest "Tajny klient". The brown brick pair between Bracka 16 and no. 28 with the milk bar. It replaces the photo front `b164` and the street block 28108685. Unnamed: no card.

## 1. Identity

1. Brown brick between flat piers, grey window surrounds, air conditioners under the sills.
2. An orange plaster attic floor under a low metal roof.
3. The cream panelled first floor of no. 30.
4. The milk bar's parasols behind a white lattice fence.

## 2. Massing

3D check: refs/rj_e/3dtiles/rj_e_top.png 2026-12-25

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| no. 32 at -380, 273 | own outline | eave 20 m, attic, low pitched roof to 26 m | fixed: as no. 28 beside it |
| no. 30 at -345, 260 | own outline with a round stair to the yard | the same section, darker roof | fixed: built with no. 32 |
| no. 28 | own site | the row goes on | not ours: srodmiescie.gd |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Al. Jerozolimskie | 0 | refs/rj_street/N_0348_0302_2026-05-21_03115.jpg, refs/rj_street/N_0338_0299_2026-05-21_53852.jpg | yes | brick floors, cream floor of no. 30, attic, canopy, milk bar |
| north | the yard | 180 | none (closed yard, 3D view only) | no | plain window columns, a balcony stack here and there |

## 4. Roof

Low seamed metal pitches, light on no. 32 and dark on no. 30, chimneys along the ridge.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Brick | #a3846e | M_STONE |
| Attic | #c38c68 | M_STONE |
| Cream | #e6d6a8 | M_STONE |
| Surrounds | #6e5749 | M_STONE |

No new material or draw call.

## 6. Ground

The car stops at the outline; the terrace is `aleje_mid_life.gd`.

## 7. Night and hours

Night check: no night photo (the street sets of May and September 2026 are by day), family default

Family: residential grid

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | home windows, shop glass and small shop names only | none | all night | none, the real house has no facade light |

By day and in rain: the attic glows orange in the evening sun; the blue bar sign shows in the wet pavement.

## 8. Detail level and budget

L2, triangle budget 2750 (`check_mesh_quality.gd`).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | prisms | 68 x 15 m, 20.2 m | both houses | M_STONE | 1 |
| attic | prism and pitches | 3.3 m and 2.4 m | over the gutter | M_STONE | 2 |
| first floor | panels | 4.1 m | no. 30 | M_STONE | 3 |
| bar | shop band and sign | 4.4 m | no. 32 | M_PANE | 4 |
