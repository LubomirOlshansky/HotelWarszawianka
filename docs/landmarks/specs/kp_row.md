# Krakowskie Przedmieście 4 to 26

Sites `kp_row_north` (nos. 16 to 22 and the yard behind them), `kp_row_south` (nos. 4 to 14 with their
wings) and `uw_roch` (Szpital św. Rocha, no. 24/26) in `game/scripts/krakowskie_rows.gd`, drawn by
`rynek_houses.gd`. Written 2026-12-26 for the rebuilt square between the University and Copernicus.

## 1. Identity

The east side of the street across from Holy Cross, about (-435, -565), fronts to the south-west.

1. The white hospital with its low pediment and three tiled ranges round a court, a baroque gable inside it.
2. Nine narrow fronts in nine colours: cream, salmon, peach, cream, sand, straw, apricot, stone grey.
3. White fire walls between tiled roofs, each with its own dormers: square, round-headed, triangular.
4. A crimson mansard in the middle of a long grey yard wing.
5. A blue-grey mansard with dormers both ways behind no. 22.

## 2. Massing

3D check: refs/kp_row/3dtiles/kp_row_top.png 2026-12-26, its four orbit views; heights from the laser roofs, cut across every house.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| uw_roch: street wing | 17 m skin, one red and grey roof | seventeen bays, eaves 21.9 m, sheet ridge 24.0 m, pediments to the street and the court | fixed: own roof, both projections |
| uw_roch: back range | in the same skin | eaves 18.9 m, tiled ridge 23.7 m | fixed |
| uw_roch: range by no. 22 | in the same skin | one tiled slope from 18.4 m up to 24.2 m, white dormers | fixed |
| uw_roch: range by the gate | in the same skin | tiled mansard, ridge 21.8 m, seven dormers | fixed |
| uw_roch: court house | in the same skin | gable to the west, ridge 22.0 m | fixed |
| no. 22 | one block with no. 20 | eaves 24.5 m, tiled ridge 28.9 m | fixed: split at the party wall |
| no. 20 | one block with no. 22 | eaves 26.3 m, sheet ridge 30.5 m, two wide dormers | fixed |
| nos. 16 and 18 | one block, even roof | eaves 25.5 m, tile to 30.0 m, then a dark felt deck | fixed |
| no. 14 and its wing | plain block | eaves 23.4 m, ridge 28.0 m, white gable over the middle | fixed |
| no. 12 and four wings | one long block | eaves 23.5 m, ridge 28.0 m; wings at 26.7, 27.8, 22.6 and 22.9 m | fixed: five roofs |
| no. 10 | plain block | eaves 23.5 m, ridge 28.2 m, back eaves 22.7 m | fixed |
| no. 8 and its wing | plain block | eaves 23.5 m, ridge 27.7 m; wing 24.9 m | fixed |
| nos. 4 and 6 | plain block | eaves 24.3 m, tile to 28.2 m, sheet deck behind | fixed |
| yard: narrow range, mansard | plain blocks | flat 20.5 m; mansard ridge 23.9 m | fixed |
| yard: two university sheds | plain blocks | sheet ridges at 17.4 and 16.6 m | fixed |
| yard: open sheds behind no. 20 | a block | bare paved court | fixed: removed |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Hospital | the street, south-west | 90 | refs/kp_row_st/street/view_-453_-612_1017349460850816.jpg; refs/kp_row_st/street/view_-458_-625_2511947855890366.jpg (Mapillary, 2026-06) | yes | seven, three and seven bays, small hoods on the first floor, flat pediment, café awnings, carriage gate in the right part |
| Nos. 16 to 22 | the street, south-west | 90 | refs/kp_row_st/street/view_-440_-568_2025281224732511.jpg; refs/kp_row_st/street/view_-445_-587_938395625892009.jpg (Mapillary, 2026-06) | yes | three bays each, no. 20 a floor higher, weathered peach front with a balcony at no. 16 |
| Nos. 8 to 14 | the street, south-west | 90 | refs/kp_row_st/street/view_-430_-540_1316844997183504.jpg; refs/kp_row_st/street/view_-434_-553_1317140136471781.jpg (Mapillary, 2026-06) | yes | arched top windows and a white gable at 14, first-floor hoods at 12, three balconies at 8 |
| Nos. 4 and 6 | the street, south-west | 90 | refs/kp_row_st/street/view_-418_-507_1979261556042597.jpg (Mapillary, 2026-06) | yes | eight even bays in grey stone over shops, a passage in the middle |
| Yards | inner courts | 270 | none (closed yards; read from the 3D view) | no | plain plaster, two to five rows of small windows, blank fire walls |

## 4. Roof

Each house has its own section from the laser model. New orange tile on 14, 10, 16 to 22 and the
range by the campus gate, dark red on 12, 8, 6 and the hospital, light sheet on 20 and the yards,
felt on the decks. Dormers, roof windows and chimney stacks stand where the 3D view has them.

## 5. Colour and material

Plaster from the photos of June 2026: `col`, `base` and `trim` in each row. White fire walls stand
0.3 to 0.45 m over the tiles; the hospital's stay under its roof.

## 6. Ground

Colliders follow every house's own plan, so the yards, the hospital's court and the passages between the wings are open.

## 7. Night and hours

Night check: no night photo (the June 2026 photos are of the evening sun), family default
Family: residential grid, screens and shop glass
Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | shop windows of the street ground floors | warm | dusk to closing | `kit_display_window` |

By day and in rain: the low sun from the west lights the whole coloured row; wet setts mirror the lit shops.

## 8. Detail level and budget

L2 each house, budget 7900 triangles for the largest site (kp_row_north 6000, uw_roch 5900; `check_mesh_quality.gd`). Exception over
L2: each site is a whole row, 12, 12 and 8 volumes, about 600 triangles a house.
No new materials, no draw calls of their own beyond the row's shared roof cloth.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hospital | five wings and a court house | 38.7 m front | north end | white plaster, sheet, tile | pediment, baroque gable |
| no_20 | four-storey house | 11 m front | second from the hospital | salmon plaster, sheet | wide dormers, glass roof |
| no_12 | house and four wings | 58 m deep | middle | sand plaster, dark tile | triangular dormers, crimson mansard |
| no_6 | long stone house | 24.6 m front | south end | grey stone, dark tile | eight roof windows, passage |
| yard mansard | free-standing range | 20 by 14 m | behind no. 22 | blue-grey sheet | dormers on both slopes |
