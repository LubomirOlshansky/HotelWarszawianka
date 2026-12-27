# Mokotowska 14

## 1. Identity

ul. Mokotowska 14, footprint about x -378 to -341, z 1481 to 1513 (map outline 5579). Built for the night reel's street (F, 2026-12-23: compare the fronts with Street View, make them less pixelly).

1. The tallest brown house on the street, its north end and balconies under thick creeper.
2. Two stacks of bowed stone balconies between flat pilasters, each under a low pediment.
3. A long balcony across the whole front over the first floor.
4. A huge blank beige fire wall over the garden, creeper on its street end.

## 2. Massing

3D check: refs/mokot/3dtiles/mokot_top.png 2026-12-23, with eight views round the street; heights are the LoD2 roofs'.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| House | one outline, 27.4 m | 8 levels, parapet 33.4 m over the pavement (LoD2 46.5 m) | fixed: height |
| Yard notches | in the outline | same | match: kept |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | Mokotowska | 270 | refs/mokot/s95/streetview/*_h112.jpg; refs/mokotup/s95/streetview/*_h112.jpg; refs/mokotup/s95/streetview/*_h135.jpg | yes | the whole street front |
| North | the garden | 180 | refs/mokot/s60/streetview/*_h202.jpg; refs/mokot/s60/streetview/*_h155.jpg; refs/mokotup/s60/streetview/*_h185.jpg | yes | the fire wall and the creeper |
| East | the yard | 90 | none (closed yard; read from the 3D view, h090) | no | plain window rows |
| South | number 12 | 0 | none (party wall) | no | nothing to see |

Photos of September 2026. Graffiti, flags and real shop names are left out.

## 4. Roof

Flat felt behind a plain parapet with a low central pediment.

## 5. Colour and material

Plaster #a18a5e, stone #a19e97, fire wall #b5a27c, creeper in greens with a little rust.

## 6. Ground

Stands on the pavement at about 13.0 m. The whole outline collides.

## 7. Night and hours

Night check: refs/mokot_mly/street/map_150477207056560.jpg 2019-12-14, from a car on the street: dark upper walls, lamp light on the lower floors, a few lit windows

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the glass door | amber | dusk to dawn | pack_pane rank 0 |
| flood | the street walls, low | warm | dusk to dawn | kit_flood FLOOD_SOFT (the street lamps on the walls) |

By day and in rain: the relief of the front carries the look; at night a few warm windows and the ground floor lights.

## 8. Detail level and budget

L3, a street the camera drives along. Triangle budget 8000. The flats are homes: `kit_home_window` gives every room its own lamp, curtains, blind or TV.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| house | prism | 22 x 28 x 33.4 m | map outline | plaster | 1 |
| balcony stacks | kit_curved_balcony_run, kit_pilaster, kit_pediment | 5.4 m wide | two | stone | 2 |
| long balcony | kit_balcony_run STONE_BALUSTERS | 20.8 m | 9.75 m up | stone | 3 |
| creeper | _mok_creeper | leaf clusters of about 0.5 m | front and fire wall | leaves | 1, 4 |
