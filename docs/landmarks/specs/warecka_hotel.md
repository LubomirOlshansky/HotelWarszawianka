# Hotel wing at Warecka and Plac Powstańców

Site key `warecka_hotel` (`_build_warecka_hotel` in `game/scripts/landmarks/powstancow.gd`), 2026-12-22.

## 1. Identity

1. A long postmodern block on the south side of Warecka, its narrow end on the square.
2. Cream plaster bays between pink-brown ones, a dark red corner bay.
3. A **green barrel roof** along the middle between raised cream ends.
4. A dark glass foot along the pavement.

## 2. Massing

3D check: refs/warecka/3dtiles/warecka_top.png 2026-12-22

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main block at (-647, -68), 40.5 x 17 m | h 30.7 m, flat | Seven storeys to 25 m, a curved green roof to about 29 m between flat ends | fixed: walls to 25 m, the barrel to 29.3 m |
| Neighbours to the east (-599, -67) and south | 27.4 m, 24 m | Separate houses with their own roofs | not ours: city buildings |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North | Warecka and the bank | 180 | refs/warecka/street/map_4313572318674788.jpg | yes | bays in two colours, even windows, glass foot |
| West | Plac Powstańców Warszawy | 90 | refs/warecka/street/map_218380546416390.jpg | yes | the dark red corner bay |
| South | the court | 0 | none (no street sees it; 3D view h000) | no | plain wall with windows |
| East | the next house | 270 | none (party wall) | no | a blank party wall, no window |

## 4. Roof

The green barrel in ribbed sheet, two dormer blocks, flat grey ends behind parapets.

## 5. Colour and material

Cream #e6cfa3, pink-brown #cdb5a6, corner red #8a3a3c, roof green #6f8f7a, foot #2b3440, glass #3b4856.

## 6. Ground

Collision on the footprint. The pavement and the car park ramp are the map's.

## Night and hours

Night check: no night photo (none found on Commons or Mapillary), family default
Family: residential grid
Profile: skin

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the glass foot on Warecka | warm white | all night | M_PAVILION |

By day and in rain: the green barrel catches the noon sun; the wet pavement mirrors the lit glass foot.

## 7. Detail level and budget

L1, 556 triangles, budget 700.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| block | prism | 40.5 x 17 x 25 m | Warecka 10 side | M_STONE | 1 long block |
| bays | kit panes and quads | seven storeys | north, west, south | M_STONE, M_PANE | 2 bays |
| barrel | curved quads | to 29.3 m | between the ends | M_STONE green | 3 barrel roof |
| foot | glass band | one storey | north, west | M_PAVILION | 4 glass foot |
