# Świętokrzyska 30: spec

Site key `swieto30` in `game/scripts/landmarks/first_route.gd` (`_find_swieto30`, `_build_swieto30`). Written 2026-12-24 for the first two minutes of the game: the long block behind the first customer. It replaces the photo fronts `b8230` and `b8231`. Unnamed: no card. The FROGS shop of `chain_stores.json` keeps its place on the same wall line.

## 1. Identity

1. A very long, low slab of flats (110 m) along the north side of Świętokrzyska.
2. Cream panels and dark loggias that change places from floor to floor, each loggia over a red-brown slab.
3. A peach band under the roof.
4. Two floors of shops with fascias in their own colours, running on past the west end.

## 2. Massing

3D check: refs/first_route_b/3dtiles/first_route_b_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| flats at -1276, -100 | 125 x 22 m, 6.5 to 26 m | roof level 28 m over 1737 m2, two short wings to the yard | fixed: 28 m, the wings at the mapped height |
| shop base at -1289, -96 | 131 x 22 m, h 6.5 m | base runs 7 m past the west end | match: 6.5 m |
| yard strip at -1269, -109 | 100 x 10 m, 100 m2, h 6.5 m | a ledge of the base | fixed: inside the base |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Świętokrzyska | 0 | refs/first_route/street/089.jpg, refs/first_route/street/093.jpg, refs/first_route/street/095.jpg | yes | shop glass between pale piers, a ribbon of windows over it, fascias, the panels above through the trees |
| east | Bagno | 90 | refs/first_route/street/085.jpg | no | pale wall with four upper windows, blue café glass at the street corner |
| west | the pavilion's roof | 270 | none (hidden by trees, 3D view h270 only) | no | plain wall, few windows |
| north | the yard | 180 | none (closed yard, 3D view h180 only) | no | window columns |

The shops follow the photos of autumn 2026 from west to east under names of our own: a red awning (KANTYNA), the pizzeria with its long pale awning (NAPOLI Z WOLI), the clinic behind green-tinted frames (VELVET RYJ), the blue-framed café on the corner (JAMNIK).

The loggias' pattern and the peach band are read from the 3D view h000, since the plane trees hide them in every street photo.

## 4. Roof

Flat dark grey with vents, ducts and small boxes in rows (`_roof_plant`), a low pale edge.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Panels | #e9e0c8 | M_STONE |
| Peach band | #e3b78f | M_STONE |
| Loggia slabs | #8c5a49 | M_STONE |
| Shop piers | #cfccc2 | M_STONE |
| Roof | #5b5f66 | M_STONE |

No new material or draw call.

## 6. Ground

The car stops at the shop base (`_collide`). The pavement, hedges and trees are the city's.

## 7. Night and hours

Night check: no night photo (the drive of 28 November does not turn into Świętokrzyska), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | home windows and lit shop glass only | none | all night | none, the real block has no facade light |

By day and in rain: the cream front faces south and stays bright; the wet pavement mirrors the shop windows.

## 8. Detail level and budget

L2, triangle budget 3500 (`check_mesh_quality.gd`). Named exception: a 119 m slab with 84 box balconies.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | prism | 131 x 22 m, 6.5 m | the mapped base | M_STONE | 4 |
| flats | prism | 125 x 22 m, to 28 m | the mapped flats | M_STONE | 1 |
| loggias | kit_loggia and a slab quad | 3.4 x 2.5 m | every second bay, six floors | M_STONE, M_PANE | 2 |
| attic | prism | 1.7 m | 26.3 to 28 m | M_STONE | 3 |
| shops | kit_shop_band, fascias | 3 m | street face | M_PANE, M_STONE | 4 |

## 10. Second look, 2026-12-26

From above the slab is known by its cream balconies laid like bricks, so every loggia is now a closed box over its
brown slab (3276 triangles).
