# Marszałkowska 136: spec

Site key `marsz136` in `game/scripts/landmarks/first_route.gd` (`_find_marsz136`, `_build_marsz136`). Written 2026-12-24 for the first two minutes of the game: the house a new player looks at while waiting to turn left onto Świętokrzyska. It replaces the photo front `b754`. Unnamed: no card.

## 1. Identity

1. The white two-tier portico on Marszałkowska: tall square columns, three bays, a balcony on each tier.
2. A pale stone corner block one storey higher than its wing, with a white balustrade on top.
3. Dark string courses that cut the long Świętokrzyska face into bands of two floors.
4. Shops with red fascias in a two-storey base.

## 2. Massing

3D check: refs/first_route_b/3dtiles/first_route_b_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| corner block at -1032, -180 | part of one outline, h 27.4 m | roof level 30 m over 132 m2 | fixed: split off the wing at the mapped corners, 29.2 m and a 1.2 m balustrade |
| wing at -1008, -183 | the rest of that outline, h 27.4 m | roof level 29 m over 539 m2 with its parapet | fixed: 27.6 m and a 0.5 m parapet |
| portico at -1040, -177 | a 1.2 m step in the west face | white columns before a recess, over the base | fixed: base to 8 m, slabs at 15 and 22 m, columns between |
| house to the north at -1051, -228 | 71 x 20 m, h 27.4 m | a second portico block, lower link to ours | not ours: Marszałkowska 138 keeps its photo front |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Marszałkowska | 270 | refs/first_route/day/065.jpg, refs/first_route/day/064.jpg | yes | base of two floors, two tiers of three bays between white columns, balconies, two attic floors, balustrade |
| south | Świętokrzyska | 0 | refs/first_route/day/061.jpg, refs/first_route/day/054.jpg | yes | three window columns in the corner block, nine in the wing, string courses, two balcony columns, red shop fascias, three shopfronts under the corner block (KAWA over the middle one) |
| east | the neighbour's yard | 90 | none (closed yard, 3D view h090 only) | no | plain window columns |
| north | the yard | 180 | none (closed yard, 3D view h180 only) | no | plain window columns, party wall on the corner block |

## 4. Roof

Flat grey, chimney blocks and small vents down the middle on both levels (`_roof_plant`).

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Stone | #d8d3c6 | M_STONE |
| Base | #c6bfaf | M_STONE |
| Portico | #efece2 | M_STONE |
| String courses | #8f8a7c | M_STONE |
| Roof | #686a6b | M_STONE |

No new material or draw call.

## 6. Ground

The car stops at the outline (`_collide`). The metro entrance and the pavement before it are the city's.

## 7. Night and hours

Night check: no night photo (the drive of 28 November passes on the far side in the dark), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | home windows and shop glass only | none | all night | none, the real house has no facade light |

By day and in rain: the white portico catches the west light in the afternoon; the wet crossing mirrors the red fascias.

## 8. Detail level and budget

L2, triangle budget 2700 (`check_mesh_quality.gd`).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| corner | prisms | 20 x 12 m, 29.2 m | west end | M_STONE | 2 |
| wing | prism | 35 x 13 m, 27.6 m | east of the corner | M_STONE | 2 |
| portico | columns, slabs, French windows | 12 m wide, 8 to 22 m | west face | M_STONE | 1 |
| balustrade | kit_attic | 1.2 m | the corner's two street faces | M_STONE | 2 |
| courses | kit_ledge | 0.2 m | 8, 15 and 22 m | M_STONE | 3 |
| shops | kit_shop_band, kit_shopfront | 3 m | the base | M_PANE | 4 |
