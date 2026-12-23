# Karowa 20, the Bristol's neighbour

## 1. Identity

Address Karowa 20, game x,z (-491, -945), north side of Karowa, street front facing south-south-east,
between the Hotel Bristol (west) and Karowa 18a (east). A cream historic front, one family with the
Bristol: (1) a grey stone plinth storey with small barred windows; (2) a row of very tall barred
windows with half-round lights over them; (3) three floors of windows between flat pilasters; (4) a
deep cornice with a low attic of small windows over it and a flat mid-grey roof with small huts.

## 2. Massing

3D check: refs/karowa_20/3dtiles/karowa_20_top.png 2026-12-22

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| street range at -495, -935 | one unnamed outline, h 20.8 m, LoD2 roof 28 to 30 m | five storeys plus attic over a plinth, flat dark roof | fixed: parapet 26 m over the pavement, 16 m deep |
| rear part at -495, -950 | same outline, LoD2 roof 25 m | lower flat roof towards the palace court | fixed: a second volume at 22.4 m |
| Karowa 18a at -465, -953 | h 30.7 m | tan staggered boxes | not ours: `karowa18a` |
| garage at -475, -963 | h 4.3 m | low flat deck behind | not ours: left to the city |
| block at -491, -982 | h 14.0 m | rear cluster | not ours: left to the city |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Karowa | 0 | refs/karowa_20/photos/s_1.jpg | yes | plinth with barred windows, tall grilled windows under half-round lights, pilasters, entrance with canopy at the west end |
| south-east | Karowa looking west | 45 | refs/karowa_20/photos/e_1.jpg | yes | the same rhythm running west into the Bristol |

Base to top, heights over the pavement. Seven bays, `kit_rhythm` [1, 1, 1, 1, 1, 1, 1] over 32 m.
Plinth to 2.6 m in grey stone, barred windows 1.9 by 1.15 m. West bay: door 2.3 by 3.7 m under a dark
canopy, a window over it. Other bays: a grilled window 2.7 by 4.55 m from 3.45 m, then a half-round
light of radius 1.45 m at 8.95 m. Belt cornice at 10.8 m. A stone balustrade panel, then windows at
12.7 m (hood), 16.2 m (lintel) and 19.4 m, between eight pilasters from 11.2 to 22 m. Main cornice at
22.25 m, two small attic windows a bay, coping at 25.75 m. Rear faces: plain rows of work windows.
The party walls stay blind.

## 4. Roof

Read from refs/karowa_20/3dtiles/karowa_20_top.png: flat dark membrane, one lift house and two small
plant boxes set back from the street parapet; the rear part is lower and lighter.

## 5. Colour and material

Wall cream `#d8d0bd` (M_STONE), accent stone `#c2b9a3` for courses, hoods and archivolts, plinth
`#918b80`, window frames `#eeeadf`, grilles `#35342f`, glass `#4d5a63`, roof `#7b7d81` (mid grey against the 3D view, 2026-12-23).

## 6. Ground

The pavement runs along the plinth; the door is at the Bristol end. No forecourt of its own.

## 7. Night and hours

Night check: refs/karowa_20/night/karowa_20_night_1.jpg 2026-12-22

Family: screens and shop glass

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the tall windows and the lights over them | warm and cool white | dusk through evening | kit_casement and the lunette panes |

By day and in rain: the low sun catches the cream front; the wet pavement takes the street lamps.

## 8. Detail level and budget

L2, triangle budget 3000. Built at 1,742.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | two flat-roofed prisms | 32 m front, 26 m and 22.4 m high | the mapped outline | M_STONE cream, grey plinth | the block beside the Bristol |
| tall | grilled windows with half-round lights | six bays, 2.7 m wide | 3.45 to 10.4 m | M_STONE, M_PANE | the arches and grilles |
| upper | pilasters and three window rows | seven bays | 11.2 to 22 m | M_STONE, M_PANE | the historic rhythm |
| crown | cornice, attic windows, roof boxes | 32 m | 22 to 27.8 m | M_STONE, M_PANE | one family with the Bristol |
