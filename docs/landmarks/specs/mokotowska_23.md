# Mokotowska 23

## 1. Identity

ul. Mokotowska 23, footprint about x -394 to -374, z 1439 to 1464 (map outline 3125). Built for the night reel's street (F, 2026-12-23: compare the fronts with Street View, make them less pixelly).

1. Smooth, almost white plaster over a pink-grey ground floor with thin grooves and a dark plinth.
2. A round-arched gate with dark wooden doors in the middle bay of seven.
3. Small iron balconies on the third and fifth bays of the three upper floors.
4. A thin eave with a low attic storey set back over it.

## 2. Massing

3D check: refs/mokot/3dtiles/mokot_top.png 2026-12-23, with eight views round the street; heights are the LoD2 roofs'.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| House | one outline, 17.5 m | 4 storeys, eave 18.7 m over the pavement (LoD2 31.6 m) | fixed: height, seven bays |
| Attic storey | none | set back about 2 m, flat roof at 21.2 m | fixed: added |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East | Mokotowska | 90 | refs/mokot/s60/streetview/*_h292.jpg; refs/mokot/s75/streetview/*_h292.jpg | yes | the whole street front |
| North | the seminary gate | 180 | refs/mokot/s40/streetview/*_h292.jpg; refs/mokot/s20/streetview/*_h250.jpg | yes | the gable over the gate lodge, a few windows |
| West | the yard | 270 | none (closed yard; read from the 3D view, h270) | no | plain window rows |
| South | number 21 | 0 | none (party wall) | no | nothing to see |

Photos of September 2026. Graffiti, flags and real shop names are left out.

## 4. Roof

Flat felt over the eave and on the attic storey, two chimneys.

## 5. Colour and material

Plaster #d9d9d5, ground floor #a99c97, plinth #5d6065, white frames, iron #24262a.

## 6. Ground

Stands on the pavement at about 13.0 m. The whole outline collides.

## 7. Night and hours

Night check: refs/mokot_mly/street/map_150477207056560.jpg 2019-12-14, from a car on the street: dark upper walls, lamp light on the lower floors, a few lit windows

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | gate lanterns: both sides of the gate | warm | dusk to dawn | _kbox M_LAMP |
| lobby | gate glass: the wooden doors | amber | dusk to dawn | pack_pane rank 0 |
| flood | the street walls, low | warm | dusk to dawn | kit_flood FLOOD_SOFT (the street lamps on the walls) |

By day and in rain: the relief of the front carries the look; at night a few warm windows and the ground floor lights.

## 8. Detail level and budget

L3, a street the camera drives along. Triangle budget 2500. The flats are homes: `kit_home_window` gives every room its own lamp, curtains, blind or TV.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| house | prism, kit_cornice_ring | 21.1 x 13 x 18.7 m | map corners | plaster | 1 |
| ground floor | kit_bands, kit_ledge | 5.2 m | street and north | plaster | 1 |
| gate | kit_gateway | 2.5 m wide | bay 4 | wood | 2 |
| balconies | kit_balcony_run PICKET | 2.1 x 0.85 m | bays 3 and 5 | iron | 3 |
| attic | prism | to 21.2 m | 2 m back | plaster | 4 |
