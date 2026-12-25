# Al. Jerozolimskie 42: spec

Site key `aleje42` in `game/scripts/landmarks/aleje_mid.gd` (`_find_aleje42`, `_build_aleje42`). Written 2026-12-25 for the way to the quest "Tajny klient". The 1950s block of 160 m from the Rotunda's square to Krucza. It replaces the photo front `b170`. Unnamed: no card.

## 1. Identity

1. Two-storey loggias behind square columns, in groups of five bays, under a deep cornice.
2. A set-back pale attic floor with round windows behind a terrace rail.
3. A dark granite shop floor, restaurant tables at the west end.
4. The big hoarding on the roof's west corner (KEBAB FM 87,3 in the game).

## 2. Massing

3D check: refs/rj_w/3dtiles/rj_w_top.png 2026-12-25

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| avenue block at -640, 360 | one outline, h 25 m | five storeys to 19 m, set-back attic to 25 m | fixed: two tiers and an attic 1.25 m behind |
| wing at -730, 356 | own outline | the same heights along the side street | fixed: built with the block |
| corner house at -552, 340 | own outline, 27 m | higher, open columns | not ours: the neighbour, dressed by the site krucza51 |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Al. Jerozolimskie | 0 | refs/rj_street/N_0642_0387_2026-05-21_26525.jpg, refs/rj_street/N_0705_0411_2026-05-21_17413.jpg | yes | granite shops, two plain floors, loggia groups, cornice, attic |
| west | the Rotunda's square | 270 | refs/rj_street/N_0743_0424_2026-05-21_99228.jpg | yes | corner columns, window columns, iron balconies |
| north | the yard | 180 | none (closed yard, 3D view only) | no | plain window columns, a balcony stack here and there |

## 4. Roof

Dark tar with party walls every 16 m, chimney stacks, stair hatches, vents, the hoarding on steel legs.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Stone | #ddd0b6 | M_STONE |
| Columns, courses, attic | #ece4d2 | M_STONE |
| Granite | #55555a | M_STONE |
| Roof | #5d6068 | M_STONE |

No new material or draw call.

## 6. Ground

The car stops at the outline (`_collide`). Parked cars, tables and hedges are the place script `aleje_mid_life.gd`.

## 7. Night and hours

Night check: no night photo (the street sets of May and September 2026 are by day), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | home windows, shop glass and small shop names only | none | all night | none, the real house has no facade light |

By day and in rain: the afternoon sun draws the loggias' shadows; the wet pavement mirrors the shop glass.

## 8. Detail level and budget

L2, triangle budget 11900 (`check_mesh_quality.gd`). An exception to the level's range: one site carries a whole street block of 160 m, merged in the shared material, no draw call of its own.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| blocks | prisms | 160 x 13 m, 25.2 m | avenue and side street | M_STONE | 1 |
| loggias | cut ring, columns, rails | 1.15 m deep, 12 to 18.3 m | avenue front | M_STONE | 1 |
| attic | set-back prism, discs | 6.2 m tall | over the cornice | M_STONE | 2 |
| shops | kit_shop_band, fascias | 4.9 m | ground floor | M_PANE | 3 |
| hoarding | box and kit_letters | 30 x 4.6 m | roof, west end | M_STONE | 4 |
