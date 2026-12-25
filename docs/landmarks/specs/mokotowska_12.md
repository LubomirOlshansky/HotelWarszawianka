# Mokotowska 12

## 1. Identity

ul. Mokotowska 12, footprint about x -386 to -354, z 1501 to 1536 (map outline 721). Built for the night reel's street (F, 2026-12-23: compare the fronts with Street View, make them less pixelly).

1. A white plaster giant over a pale stone base that turns the corner to plac Zbawiciela.
2. Wide windows under shallow arches on the mezzanine, a rock-faced arch over the door.
3. A square bay on stone corbels from the second floor to the attic.
4. A green mansard band with white dormers under a pale sheet roof; a pharmacy below, a glazed winter garden with a green roof on the square.

## 2. Massing

3D check: refs/mokot/3dtiles/mokot_top.png 2026-12-23, with eight views round the street; heights are the LoD2 roofs'. Corrected 2026-12-24 against refs/zb_church/3dtiles/zb_church_h045.png and Street View of 2026-08: the house is white and green and has no turret.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| House | one outline, 30.7 m | eave 34.4 m over the pavement (LoD2 47.5 m) | fixed: height |
| Mansard | none | a green band at 30-33 m, a white attic, pale sheet slopes to 38.4 m (LoD2 51.5 m) | fixed: added |
| Bays on the square | none | a box bay over four floors, a narrower one by the party wall, a winter garden at 5-8.7 m | fixed: added |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | Mokotowska | 270 | refs/mokot/s118/streetview/*_h112.jpg; refs/mokotup/s118/streetview/*_h112.jpg; refs/mokotup/s118/streetview/*_h100.jpg | yes | the street front |
| South | plac Zbawiciela | 0 | refs/mokot/s140/streetview/*_h112.jpg; refs/mokot/s118/streetview/*_h155.jpg | yes | the corner, the bays and the winter garden to the square |
| East | the yard | 90 | none (closed yard; read from the 3D view, h090) | no | plain window rows |
| North | number 14 | 180 | none (party wall) | no | nothing to see |

Photos of September 2026. Graffiti, flags and real shop names are left out.

## 4. Roof

A green mansard band with a dormer over each window, a white attic, pale sheet slopes and three long flues.

## 5. Colour and material

Plaster #e9e5dc, stone #cbc5b9, roof #b4b8b8, green #4f8464, white frames.

## 6. Ground

Stands on the pavement at about 13.0 m. The whole outline collides.

## 7. Night and hours

Night check: refs/mokot_mly/street/map_150477207056560.jpg 2019-12-14, from a car on the street: dark upper walls, lamp light on the lower floors, a few lit windows

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | pharmacy: ground floor under the bay | cool white | dusk to dawn (open 24 h in the photo) | kit_curtain_grid |
| lobby | café window: north end | warm | dusk to dawn | kit_display_window |
| flood | the street walls, low | warm | dusk to dawn | kit_flood FLOOD_SOFT (the street lamps on the walls) |

By day and in rain: the relief of the front carries the look; at night a few warm windows and the ground floor lights.

## 8. Detail level and budget

L3, a street the camera drives along. Triangle budget 6000. The flats are homes: `kit_home_window` gives every room its own lamp, curtains, blind or TV.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| house | prism | 19.5 x 24 x 34.4 m | map outline | plaster | 1 |
| stone floors | _mok_rustic, kit_proud_window | 9.4 m | street | stone | 2 |
| bay | _kbox, kit_proud_window | 5.8 x 0.85 x 20 m | over the pharmacy | plaster | 3 |
| mansard | _m12_mansard, _frustum | 4 m | street wing | metal | 4 |
| square front | _m12_square | 0.8 and 1.7 m deep | the square | plaster, glass | 4 |
