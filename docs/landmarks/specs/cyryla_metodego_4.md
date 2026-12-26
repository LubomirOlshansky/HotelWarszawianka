# Świętych Cyryla i Metodego 4

## 1. Identity

A plain post-war housing block of five floors on ul. Świętych Cyryla i Metodego 4, 70 m long, between the parish house on Jagiellońska and the cerkiew's yard. From the church's side it is the long quiet cream wall with a dark flat roof behind the domes. Built for the Dworzec Wileński still reel (F, 2026-12-22). Before it the game drew a generic dark red block here.

## 2. Massing

3D check: refs/cyryla_metodego_4/3dtiles/cyryla_metodego_4_top.png 2026-12-22

Survey: `python3 -I tools/massing_parts.py 555,-2350,632,-2290 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at 595, -2321 | h 17.5 m (OSM tag only), 20 corners, 70 x 17 m, 1021 m2 | One long flat block of five floors, a wider head at the east end stepping out to both sides, dark roof with a pale rim | fixed: 16.6 m with the outline's own steps |
| part at 595, -2300 | h 4.3 m (OSM tag only), 6 corners, 24 x 8 m, 135 m2 | A low garage row in the church's yard | not ours: outbuilding |
| part at 605, -2301 | h 4.3 m (OSM tag only), 7 corners, 10 x 3 m, 31 m2 | The end of the same row | not ours: outbuilding |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| street | NW, ul. Świętych Cyryla i Metodego | 225 | refs/wil_house4/street/map_1758455951497726.jpg | no | even rows of small two-light windows on plain cream plaster, a slightly darker ground floor, two doors under narrow stair windows |
| end | SW, over the parish house towards Jagiellońska | 315 | refs/wil_house4/street/map_1033680066440634.jpg | yes | four windows a floor on a blank cream wall |
| yard | SE, the church's yard | 45 | none (a closed yard, seen only in the 3D view) | no | even rows of windows, as the 3D view shows from above |
| head | NE, the yard behind Solidarności | 135 | none (trees and parked cars hide it from the street) | no | four windows a floor, taken from the opposite end |

The street wall reads `[1, 1, -0.6, 1, 1, 1, 1, 1, -0.6, 1, 1, 1]` over five floors with doors in bays 2 and 7. The end walls read `[1, 1, 1, 1]`. The yard has `kit_panes` every 3.45 m.

## 4. Roof

A dark grey membrane inside a pale parapet rim, two low stair houses and nine small vents in two loose rows, as in the 3D view.

## 5. Colour and material

Walls pale cream `#e4d6b0`, ground floor a shade darker, brown window frames `#5b4a3c`, roof `#54575e`, vents `#b8b2a6`. M_STONE and M_PANE only.

## 6. Ground

The pavement and the parked cars on the street belong to the map. The whole outline is solid.

## 7. Night and hours

Night check: no night photo (Mapillary has only daytime drives on this short street), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | the two stair strips | warm | all night | kit_stair_strip and kit_crown_band |

The flats themselves light through `kit_night` with `flats_warm`: most in the evening, few after midnight.

By day and in rain: Low sun turns the end wall gold beside the church. In rain the plaster goes flat grey-cream and the stair windows carry the wall.

## 8. Detail level and budget

L2 triangle budget 2000 (measured 2026-12-23: 1204).

```sh
python3 -I tools/facade_budget.py casement:70 panes:60 stair_strip:2:5 shade:8 --base=260 --budget=2000
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| block | `_jagiellonska_deck` prism | 70 x 17 m, 16.6 m | the outline | M_STONE cream | the long plain block |
| roof | inset cap, stair houses, vents | 0.45 m rim | on top | M_STONE dark grey | the dark flat roof |
| faces | `_jagiellonska_facades` PLAIN | five floors | all four sides | M_PANE | even rows of windows |
