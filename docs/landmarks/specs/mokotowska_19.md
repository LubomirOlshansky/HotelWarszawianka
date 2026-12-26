# Mokotowska 19

## 1. Identity

ul. Mokotowska 19, footprint about x -431 to -391, z 1477 to 1517 (map outline 1650). Built for the night reel's street (F, 2026-12-23: compare the fronts with Street View, make them less pixelly).

1. A beige classical corner house with three street fronts.
2. A rough-stone ground floor where lit shop windows and round arches take turns.
3. Tall windows in dark green frames over baluster panels, flat pilasters every third bay.
4. A bracketed cornice with a glass storey set back on top.

## 2. Massing

3D check: refs/mokot/3dtiles/mokot_top.png 2026-12-23, with eight views round the street; heights are the LoD2 roofs'.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| House | one outline, 20.8 m | 4 storeys, cornice 19.4 m over the pavement (LoD2 32.6 m) | fixed: height |
| Glass attic | none | set back about 0.3 m, to 23.2 m | fixed: added |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East | Mokotowska | 90 | refs/mokot/s118/streetview/*_h292.jpg; refs/mokot/s118/streetview/*_h250.jpg; refs/mokot/s95/streetview/*_h292.jpg | yes | the whole front with the car park opening beside 21 |
| South | plac Zbawiciela | 0 | refs/mokot/s140/streetview/*_h292.jpg; refs/mokot_mly/street/ | yes | the short corner front, shops |
| West | Marszałkowska | 270 | refs/mokot_marsz/streetview/KkHxUAnrSquzEt7KC1b8Fg_h060.jpg; refs/mokot_marsz/streetview/KkHxUAnrSquzEt7KC1b8Fg_h110.jpg | yes | the same order of bays |
| North | number 21 and the yard | 180 | none (party wall and yard; read from the 3D view, h000) | no | plain window rows |

Photos of September 2026. Graffiti, flags and real shop names are left out.

## 4. Roof

Pale sheet slopes over the glass storey up to a kerb, a sunken dark deck with two big fan units, ducts and a stair head (3D view, 2026-12-24).

## 5. Colour and material

Walls #d8ccb1, trims #e6dbc3, base #a39784, plinth #8a5a48, frames #26352f.

## 6. Ground

Stands on the pavement at about 13.0 m. The whole outline collides.

## 7. Night and hours

Night check: refs/mokot_mly/street/map_150477207056560.jpg 2019-12-14, from a car on the street: dark upper walls, lamp light on the lower floors, a few lit windows

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | shop windows: ground floor, all three streets | warm gold | dusk to dawn | kit_display_window |
| lobby | car park light: over the opening | warm | dusk to dawn | _kquad M_LAMP |
| flood | the street walls, low | warm | dusk to dawn | kit_flood FLOOD_SOFT (the street lamps on the walls) |

By day and in rain: the relief of the front carries the look; at night a few warm windows and the ground floor lights.

## 8. Detail level and budget

L3, a street the camera drives along. Triangle budget 9800 (exception: one house with three full street fronts). The flats are homes: `kit_home_window` gives every room its own lamp, curtains, blind or TV.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| house | prism | 34.2 x 26 x 19.4 m | map corners | plaster | 1 |
| ground floor | _mok_rustic, kit_display_window, kit_gateway | 4.85 m | three streets | stone | 2 |
| windows | kit_proud_window, kit_pilaster | 12, 5 and 13 bays | three streets | plaster | 3 |
| cornice | _mok_brackets, _kbox | 0.9 m out | three streets | plaster | 4 |
| attic | prism, kit_curtain_grid | to 22.7 m | 1.2 m back | glass | 4 |
