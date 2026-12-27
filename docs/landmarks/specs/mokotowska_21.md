# Mokotowska 21

## 1. Identity

ul. Mokotowska 21, footprint about x -404 to -382, z 1459 to 1485 (map outline 1647). Built for the night reel's street (F, 2026-12-23: compare the fronts with Street View, make them less pixelly).

1. Yellow brick with red-brown stripes, white stone round every window.
2. A dark rough-stone ground floor with a pink stone arch over the gate and a small shop beside it.
3. Two sets of heavy balconies: stone balusters on brackets below, bowed iron ones above.
4. A pale third floor with dark red panels between the windows, and a bracketed eave.

## 2. Massing

3D check: refs/mokot/3dtiles/mokot_top.png 2026-12-23, with eight views round the street; heights are the LoD2 roofs'.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| House | one outline, 14.2 m | 4 tall storeys, eave 18.9 m over the pavement (LoD2 31.9 m) | fixed: height, eight bays (the photo front had three) |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East | Mokotowska | 90 | refs/mokot/s75/streetview/*_h292.jpg; refs/mokot/s95/streetview/*_h292.jpg; refs/mokot/s75/streetview/*_h250.jpg | yes | the whole street front |
| West | the yard | 270 | none (closed yard; read from the 3D view, h270) | no | plain window rows |
| North | number 23 | 180 | none (party wall) | no | nothing to see |
| South | number 19 | 0 | none (party wall) | no | nothing to see |

Photos of September 2026. Graffiti, flags and real shop names are left out.

## 4. Roof

Low felt roof behind the eave, two chimneys.

## 5. Colour and material

Brick #cf9d58 with stripes #ab6238, stone #d5ccb9, rough base #96785f, gate arch #b98a7c, panels #7a3a30.

## 6. Ground

Stands on the pavement at about 13.0 m. The whole outline collides.

## 7. Night and hours

Night check: refs/mokot_mly/street/map_150477207056560.jpg 2019-12-14, from a car on the street: dark upper walls, lamp light on the lower floors, a few lit windows

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the small shop by the gate | amber | dusk to dawn | kit_shop_pane room |
| flood | the street walls, low | warm | dusk to dawn | kit_flood FLOOD_SOFT (the street lamps on the walls) |

By day and in rain: the relief of the front carries the look; at night a few warm windows and the ground floor lights.

## 8. Detail level and budget

L3, a street the camera drives along. Triangle budget 3500. The flats are homes: `kit_home_window` gives every room its own lamp, curtains, blind or TV.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| house | prism | 23.1 x 13.5 x 18.9 m | map corners | brick | 1 |
| base | _mok_rustic, kit_proud_window | 4.75 m | street | stone | 2 |
| gate | kit_gateway | 2.6 m wide | bay 2 | stone, iron | 2 |
| balconies | kit_balcony_run STONE_BALUSTERS, kit_curved_balcony_run | 3.5 and 6.1 m | bays 2 and 6-7 | stone, iron | 3 |
| third floor | _kquad panels, _mok_brackets | 13.1 to 18.9 m | street | stone | 4 |
