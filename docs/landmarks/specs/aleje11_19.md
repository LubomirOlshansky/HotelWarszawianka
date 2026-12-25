# Al. Jerozolimskie 11/19: spec

Site key `aleje11_19` in `game/scripts/landmarks/aleje_mid.gd` (`_find_aleje11_19`, `_build_aleje11_19`). Written 2026-12-25 for the way to the quest "Tajny klient". The long block between Krucza and Bracka. It replaces the photo front `30241325`. Its two wings, on Krucza and Bracka, are houses 434 and 436 of the street set `nowogrodzka` (2026-12-25, #2087). Unnamed: no card.

## 1. Identity

1. Four stacks of three balconies on a flat khaki yellow front of five floors, a nearly blank storey over them.
2. Glazed studios on the roof, one over every stack and one in the middle.
3. A white canopy along the whole front over the shops.
4. A wall-high poster at each end.

## 2. Massing

3D check: refs/rj_e/3dtiles/rj_e_top.png 2026-12-25

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| avenue block at -445, 352 | one outline with 1 to 2 m steps, h 25 m | one flat front, 26.6 m, five roof studios | fixed: one plane before the mapped steps, studios built |
| wings on Krucza and Bracka | two outlines | one step lower | not ours: built by the street set `nowogrodzka` |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | Al. Jerozolimskie | 180 | refs/rj_street/S_0448_0332_2026-05-21_16882.jpg, refs/rj_street/S_0401_0316_2026-05-21_55515.jpg, refs/rj_street/S_0488_0346_2026-05-21_38172.jpg | yes | five floors, balcony stacks, studios, canopy, shops, posters |
| west | Krucza | 270 | none (narrow street, 3D view only) | no | window columns |
| east | Bracka | 90 | none (narrow street, 3D view only) | no | window columns, balconies |
| south | the yard | 0 | none (closed yard, 3D view only) | no | plain window columns, a balcony stack here and there |

## 4. Roof

Dark tar, the five studios, party walls and chimneys.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Plaster | #cbb98f | M_STONE |
| Lines and canopy | #efe6cb | M_STONE |
| Foot | #a89c84 | M_STONE |

No new material or draw call.

## 6. Ground

The car stops at the outlines; the drugstore keeps its wall sign from chain_stores.json.

## 7. Night and hours

Night check: no night photo (the street sets of May and September 2026 are by day), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | home windows, shop glass and small shop names only | none | all night | none, the real house has no facade light |

By day and in rain: the studios catch the sun over a shaded front; the red awning shows in the wet pavement.

## 8. Detail level and budget

L2, triangle budget 9500 (`check_mesh_quality.gd`). An exception to the level's range: one site carries a whole street block of 105 m, merged in the shared material, no draw call of its own.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | prisms and a front plane | 105 x 14 m, 26.6 m | avenue | M_STONE | 1 |
| balconies | kit_balcony_run | 2.4 x 1.1 m | four stacks | M_STONE | 1 |
| studios | prisms, glazing | 11.6 x 9 x 3 m | roof | M_PANE | 2 |
| canopy | box | 105 x 3.4 m | over the shops | M_STONE | 3 |
| posters | boxes and letters | 8 x 20 m, 6.4 x 20 m | both ends | M_STONE | 4 |
