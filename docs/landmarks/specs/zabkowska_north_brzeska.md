# Ząbkowska 11 and 13 · North Brzeska

## 1. Identity

Two low historic fronts. The higher wings north of 11 enclose a small court. At 13 a low corner house faces Ząbkowska and a narrow service wing runs up Brzeska to a taller rear building.

[No. 11 exterior](https://www.twoja-praga.pl/praga/ulice/5473.html) · [No. 13 heritage photos](https://zabytek.pl/pl/obiekty/g-215990?setlang=1)

## 2. Massing

3D check: refs/zabkowska_west/3dtiles/zabkowska_west_top.png 2026-12-04

Map survey command: python3 -I tools/massing_parts.py 1057,-2200,1120,-2132 --heights.
Use parcel edges from the map. Residential estimates use about 3.2 m per
level, adjusted for the observed eaves and tall shop bases.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 13 back range (1086, -2191) | h 14.2 m (LoD2), 15 corners, 16 x 27 m, 289 m2 | Higher pale yard block at the far end of the Brzeska wing, grey roof | match: eave 12.7 m, roof to 15 m |
| 11 side and north ranges (1077, -2161) | h 10.9 m (LoD2), 35 corners, 28 x 35 m, 565 m2 | Three taller ranges around an open rectangular court | fixed: eaves 11.4–12 m, grey ridges to 14.4 m |
| 11 street range (1091, -2140) | h 10.9 m (LoD2), 24 corners, 30 x 21 m, 424 m2 | Ground and two upper levels under a long grey ridge | match: eave 9.9 m, ridge 12.1 m |
| 13 west yard annex (1095, -2164) | h 7.6 m (LoD2), 9 corners, 16 x 7 m, 105 m2 | Low narrow range beside 11's party wall | match: eave 6.4 m, low grey slope |
| 13 Brzeska wing (1110, -2174) | h 7.6 m (LoD2), 13 corners, 30 x 8 m, 210 m2 | Long low roof at the Brzeska edge with plain wall | match: roof from 5.5 to 6.4 m |
| 13 street range (1111, -2152) | h 7.6 m (LoD2), 16 corners, 15 x 26 m, 360 m2 | Two levels over the street, grey pitched roof below no. 11's cornice | fixed: eave 7.3 m, ridge 9.8 m |
| Detached gap structure (1065, -2136) | h 4.3 m (OSM tag only), 6 corners, 5 x 3 m, 15 m2 | Small stand-alone shape at the green recess | not ours: outside the street range |
| 11 north crosswing | Rear arm of the same U-shaped outline at 1077, -2161 | Taller transverse roof closes the back of the court | match: eave 12 m, ridge 14.4 m |
| Open yards | Individual ranges separate the two courts | Narrow void inside 11 and broader open area beside 13 | match: leave both courts open |

## 3. Facade

Read Ząbkowska west to east and Brzeska from the junction along each return.
The Mapillary photo log is refs/zabkowska_west/photos/SOURCES.md. The
near-square 3D views h315 and h045 were used to count upper openings and
separate them from ground-floor shops. The farthest return axes are read
at an angle.

| street face | upper rows | kit_rhythm | ground and accents |
| --- | --- | --- | --- |
| 11, Ząbkowska | 2 | [1.08, 0.93, 1, 0.92, 1, 1.16, 1, 0.92, 1, 0.93, 1, 1.08] | Small iron balcony over the passage. Quiet bays around it. |
| 13, Ząbkowska | 1 | [1.1, 0.9, 1.07, 0.91, 1.17, 1.11, 0.91, 1, 0.9, 1.1] | Low front with doors and deep shop displays. |
| 13, Brzeska | 1 | [0.9, 1.12, 1, -0.85, 1.08] | The short upper return at the corner. |
| 13, low service return | 0 | [1.06, 0.92, -1.1, 0.85, 1.15, -1.18, 1] | Small punched service openings between blank wall panels. |

The long first-floor stone lines and twelve axes at 11 contrast with the lower ten-axis front at 13. Break the Brzeska face at the change from the corner house to the service wing.

Use kit_tenement_window HOOD or LINTEL on the photographed stone heads,
cross-bar kit_casements elsewhere, and kit_shade under the cornices and
balcony slabs. Plain kit_panes face the courts.

## 4. Roof

Read zabkowska_west_top.png and the eight orbits. Keep the north crosswing higher than the street front of 11, and the small break at its west court wall. At 13 the main ridge sits lower, with a shallow service roof along Brzeska and a separate higher grey roof at the back.

Keep two prominent street-ridge stacks and one crosswing stack on 11, plus one on the long roof at 13. Smaller pots can be checked in the roof detail pass.

## 5. Colour and material

Use plaster #c6b8a4 at 11 and #b8ac93 at 13, exposed brick accent #82665b, and dark red-brown frames #6d473b at 11 and grey-brown #50483f at 13. Zinc roofs #5e626c at 11 and #575a62 at 13. Plaster, brick and zinc use M_STONE, glazing uses M_PANE and lit entrance glass uses M_PAVILION.

## 6. Ground

The yard run finds a 336 m² pocket and a 756 m² recess here. Keep the gate and residential threshold at 11 recessed. At 13 keep the deep service yard. Use the generic painted KAWA fascia on the Ząbkowska front at 13.

## 7. Night and hours

Night check: no night photo (indexed views showed temporary street illuminations and the source images returned HTTP 403), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | Entrance stair at 11 | warm cream | all night | segmented kit_crown_band |
| lobby | No. 13's KAWA display on Ząbkowska | warm white | dusk to closing | one kit_shopfront with closing kit_lobby |

By day and in rain: Sun warms the Brzeska corner while the deep court stays shaded. Wet setts pick up the display near 13's corner cafe.

## 8. Detail level and budget

L2 triangle budget 1650. The phase 2 plan estimates 1367 triangles.
The base allowance covers the signed shell, cornices, string courses,
segmented stair glass, the single warm display and painted fascia lettering.

python3 -I tools/facade_budget.py tenement_window:12 casement_dressed:26 panes:63 balcony_run:4 shopfront:12 gateway:3 shade:14 --base=425 --budget=1650

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | pitched and shallow-roof shells | eaves in the volumes table | street and yard wings | M_STONE plaster and brick | Distinct heights and outline per house |
| roofs | ridges, hips and prominent chimney masses | heights in the volumes table | street crowns and wings | M_STONE grey zinc | Open yards and roof colour |
| upper faces | kit_rhythm, kit_casements, kit_tenement_window and kit_balcony_run | per street rhythm | public faces | M_STONE and M_PANE | Plaster axes and iron balconies |
| yard faces | kit_panes and kit_shade | simple punched panes in the wings | court and back | M_PANE | Deep open yards |
| ground shops | kit_gateway, kit_shopfront and kit_lobby | one ground storey | street and court access | M_STONE, M_PANE and M_PAVILION | Recessed gateways and shop openings |
| stair lights | segmented kit_crown_band | short vertical stacks | entrance bays | M_PAVILION | Warm light after closing |
