# Marszałkowska 136: spec

Site key `marsz136` in `game/scripts/landmarks/first_route.gd` (`_find_marsz136`, `_build_marsz136`). Written 2026-12-24 for the first two minutes of the game: the house a new player looks at while waiting to turn left onto Świętokrzyska. It replaces the photo front `b754`. Unnamed: no card.

## 1. Identity

1. The white two-tier portico on Marszałkowska: tall square columns, three bays, a balcony on each tier.
2. A pale stone corner block one storey higher than its wing, with a white balustrade on top.
3. Dark string courses that cut the long Świętokrzyska face into bands of two floors.
4. Claret bank fascia under the portico, a cream café awning around the corner and individual stone shop bays along the wing.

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
| west | Marszałkowska | 270 | refs/m136/map_424611286809344.jpg, refs/m136/t_1197524664632572.jpg, refs/m136/t_841864104701069.jpg | yes | base of two floors, two tiers of three bays between white columns, balconies, two attic floors, balustrade |
| south | Świętokrzyska | 0 | refs/m136/map_1656678141730482.jpg, refs/m136/map_501223629523518.jpg, refs/first_route/day/061.jpg, refs/first_route/day/054.jpg | yes | three window columns in the corner block, nine in the wing, string courses, two balcony columns, three café openings under the corner block, shops on their own axes along the wing |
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

The bank fascia is claret #a02630, the café canvas is cream, the florist canvas is green and the repair sign is yellow. All lettering is built into the merged landmark surface.

## 6. Ground

The car stops at the outline (`_collide`). Shop and house thresholds sample their own pavement. The metro entrance and the pavement before it are the city's. Café furniture and flower buckets sit by the display bays and leave the door paths clear.

| Front | Ground-floor sequence |
| --- | --- |
| Marszałkowska, left to right | Narrow house door in pale stone, blue poster in the left window, Miliardenium across the middle and right bays with a central glazed door and a lit ATM niche in the right bay. Rusticated piers rise from a dark stone plinth. |
| Świętokrzyska corner block | Kawa na Rogu across three openings, with cream canvas, counters, two tables and two chairs, and a menu board. |
| Świętokrzyska wing, west to east | Kwiaty Bez Okazji with green canvas and flower buckets, Szewc i Klucze, No. 136 with its blue enamel plate, Oko w Oko with a projecting spectacles sign, a plain window, Kantor Wymiany Zdań and three stone windows. Low shrubs sit beneath the last two. |

A low course runs above the shop openings and below the original square mezzanine windows.

## 7. Night and hours

Night check: refs/m136/night_2026.jpg 2026-11-28. The drive shows ground-floor pools of warm light at street scale.

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | display glazing in the bank, café and wing shops | warm | dusk to dawn | kit_display_window with M_PAVILION |
| screen | ATM and its recess in the right bank bay | warm surround and cool screen | dusk to dawn | M_PAVILION and M_LAMP |

By day and in rain: the white portico catches the west light in the afternoon; the wet crossing mirrors the red fascias.

## 8. Detail level and budget

L2, triangle budget 3240 (`check_mesh_quality.gd`), measured 3236. The first-turn frontage is an L2 budget exception. The 20% allowance covers individual framed bays, built lettering and a few pavement props.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| corner | prisms | 20 x 12 m, 29.2 m | west end | M_STONE | 2 |
| wing | prism | 35 x 13 m, 27.6 m | east of the corner | M_STONE | 2 |
| portico | columns, slabs, French windows | 12 m wide, 8 to 22 m | west face | M_STONE | 1 |
| balustrade | kit_attic | 1.2 m | the corner's two street faces | M_STONE | 2 |
| courses | kit_ledge | 0.2 m | 8, 15 and 22 m | M_STONE | 3 |
| shops | kit_display_window, kit_shop_awning, kit_letters | about 3 m tall | separate bays in the base | M_STONE, M_PAVILION | 4 |
| low course | kit_ledge | 0.14–0.16 m tall | over the new shops | M_STONE | 4 |
