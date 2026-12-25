# Bracka 16: spec

Site key `bracka16` in `game/scripts/landmarks/aleje_mid.gd` (`_find_bracka16`, `_build_bracka16`). Written 2026-12-25 for the way to the quest "Tajny klient". The corner office house with the openwork globe. It replaces the photo front `b247`. Unnamed: no card.

## 1. Identity

1. The silver openwork globe on the roof's corner.
2. Six white letter boxes one over another on the corner (ORBITA in the game).
3. One white coursed floor, then beige plaster, a white attic with small windows.
4. A long canopy over the avenue's pavement.

## 2. Massing

3D check: refs/rj_e/3dtiles/rj_e_top.png 2026-12-25

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| corner house at -420, 272 | one outline, h 23 m | two wings under red-brown roofs round a lower pale hall | fixed: 22.8 m, the pale hall drawn between the wings |
| globe at -412, 288 | not mapped | a ball of about 5 m on a drum | fixed: built |
| nos. 30 and 32 | own outlines | brown row next door | not ours: the neighbours, dressed by the site aleje30_32 |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Al. Jerozolimskie | 0 | refs/rj_street/N_0393_0312_2026-05-21_75859.jpg | yes | eight bays, coursed white floor, canopy, shops |
| south-west | Bracka and its square | 315 | refs/rj_street/N_0430_0321_2026-05-21_34858.jpg, refs/rj_street/N_0405_0315_2026-05-21_27907.jpg | yes | twelve bays, entrance canopy, the letters on the corner |
| north | the yard | 180 | none (closed yard, 3D view only) | no | plain window columns, a balcony stack here and there |

## 4. Roof

Red-brown edges, the pale hall roof with skylights, small stacks, the globe on its white drum.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Plaster | #cfb9a6 | M_STONE |
| White floor | #efe9dc | M_STONE |
| Roof | #75605a | M_STONE |
| Globe | #c9ced2 | M_STONE |

No new material or draw call.

## 6. Ground

The car stops at the outline; the bus shelter before it is the map's.

## 7. Night and hours

Night check: no night photo (the street sets of May and September 2026 are by day), family default

Family: neon and letters

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | over the Bracka entrance | blue | all night | kit_letters M_NIGHT_LAMP |

By day and in rain: the globe glints in low sun; the canopy's edge shows in the wet pavement.

## 8. Detail level and budget

L2, triangle budget 3800 (`check_mesh_quality.gd`). An exception to the level's range: the openwork globe alone takes 700.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | prisms | 56 x 25 m, 22.8 m | corner | M_STONE | 3 |
| globe | beams, quads | 5.1 m across | roof corner | M_STONE | 1 |
| letters | boxes and kit_letters | 6 x 1.95 m | the cut corner | M_STONE | 2 |
| canopy | box | 22 x 2.7 m | avenue front | M_STONE | 4 |
