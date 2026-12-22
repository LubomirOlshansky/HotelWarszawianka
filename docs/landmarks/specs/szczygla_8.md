# Szczygla 8

## 1. Identity

ul. Szczygla 8, a small post-war block on the corner of Krywulta, footprint about x -176 to -147, z -72 to -50 (map outline 10180).

1. Four storeys of pinkish render under a flat roof.
2. French doors with small dark balconies stepping across the front like a chessboard.
3. A two-storey link to Kopernika 6 with a shop of three windows.

## 2. Massing

3D check: refs/foksal_okolnik/3dtiles/foksal_okolnik_top.png 2026-12-22, with its eight orbit views; the outline and the levels below were drawn over four of them and sit on the edges.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Block | part of one outline, 14.2 m | 20 x 9.4 m, 13.5 m | fixed: split from the link |
| Link | the same outline | 14 x 5 m, 7.8 m | fixed: its own height |
| Garage | (-151, -50), 4.3 m | low roof behind | not ours: stays the map's |
| Kopernika 6 | the wall to the west | tower | not ours: its own site |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East | Krywulta | 90 | refs/foksal_m/streetview/1OpmBC2-JRuN-efd08vEBA_h315.jpg; refs/y_sz8/streetview/aJTaTDofvDvqRQRVJTfshw_h100.jpg | yes | eight bays, balconies on every fourth, dark plinth, a door |
| North | Szczygla | 180 | refs/szcz_ww/streetview/aJTaTDofvDvqRQRVJTfshw_h135.jpg; refs/szcz_ww/streetview/aJTaTDofvDvqRQRVJTfshw_h180.jpg | yes | the block's blank end with one column, the link with four windows over a glazed door and three display windows |
| South | the yard | 0 | none (closed yard; read from the 3D view, h270) | no | blank with two tiny windows |
| West | the yard | 270 | none (closed yard; read from the 3D view, h090) | no | plain windows |

Sills at 1.75, 4.75, 7.75 and 10.7 m.

## 4. Roof

Flat grey felt, a pale kerb, four low vents.

## 5. Colour and material

Render #d6c9c1, plinth #5d4a42, white frames, iron balconies.

## 6. Ground

Stands at about 8.6 m. Both volumes collide.

## 7. Night and hours

Night check: no night photo (street-level panoramas here are all by day and no Commons night photo shows this house), family default

Family: residential grid, neon and letters

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | small, on the last display window of the link | white | all night | kit_letters in M_LAMP |

For the light reel every pane is listed by `FacadeKit.reel_sites["szczygla_8"]` and the house builds dark (docs/design/facade-kit.md).

By day and in rain: the balconies cast small shadows down the front; the shop lights the pavement.

## 8. Detail level and budget

L2. Triangle budget 1800. The flats are homes: `kit_home_window` gives every room its own lamp, curtains, blind or TV (F, 2026-12-22).

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| block | _ok_flat_block | 20 x 9.4 x 13.5 m | map corners | render | 1 |
| balconies | kit_balcony_run IRON | 1.9 x 0.8 m | every fourth bay, staggered | iron | 2 |
| link | _ok_flat_block, kit_curtain_grid | 14 x 5 x 7.8 m | to Kopernika 6 | render, glass | 3 |
