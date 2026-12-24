# Kopernika 8/18

## 1. Identity

ul. Kopernika 8/18, the long block of flats on the east side of Kopernika, footprint about x -221 to -161, z -215 to -98 (map outline 2746).

1. A block 120 m long with a slight bend.
2. Eight decks of balconies along the whole street front, red and cream parapets by turns.
3. A cream gable to Szczygla with one column of twin windows.
4. A recessed link with a stack of red balconies up to the corner slab.

## 2. Massing

3D check: refs/foksal_okolnik/3dtiles/foksal_okolnik_top.png 2026-12-22, with its eight orbit views; the outline and the levels below were drawn over four of them and sit on the edges.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| South half | one bent outline, 30.7 m | 60 x 12 m, 25.4 m | fixed: height |
| North half | the same outline | 59 x 9 m, 25.4 m | fixed: height |
| Link | the same outline | 8.7 x 8 m, 22.6 m | fixed: set back and lower |
| Lift rooms | none | four on the yard side, 2.3 m | fixed: added |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | Kopernika | 270 | refs/kop_n/streetview/vXEhuFodb9xocq50rLQDLg_h045.jpg; refs/kop_s/streetview/ikKd5pi3MCzv80ywbkJsNA_h000.jpg | yes | eight balcony decks in red and cream, dark glazed ground floor |
| South | Szczygla | 0 | refs/z_p10/streetview/aJTaTDofvDvqRQRVJTfshw_h020.jpg | yes | cream gable, twin windows by the east corner, glass at the ground-floor corner, the red balconies of the link |
| East | the library yard | 90 | none (closed yard; read from the 3D view, h270) | no | twin columns of three-light windows on a peach wall |

Ground floor 3.7 m, storeys 2.65 m, twelve bays in each half.

## 4. Roof

Flat dark felt, a cream kerb, lift rooms and low chimneys on the yard side.

## 5. Colour and material

Walls #dfc8ab, parapets #b4534c and #e3d7bb, link balconies #cf7f6c, roof #4d5054.

## 6. Ground

Stands at about 7.5 m. All three volumes collide.

## 7. Night and hours

Night check: no night photo (street-level panoramas here are all by day and no Commons night photo shows this house), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | the shop panes come from the retail glass, no sign or crown |

For the light reel every pane is listed by `FacadeKit.reel_sites["kopernika_8"]` and the house builds dark (docs/design/facade-kit.md).

By day and in rain: the decks shade each other; in the evening the red parapets catch the sun down the whole street.

## 8. Detail level and budget

L2. Triangle budget 4600. An exception to the level's range: the house is 120 m long with about 280 windows on a driving street, four ordinary houses' worth of front.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| halves | _ok_flat_block | 60 x 12 and 59 x 9 x 25.4 m | map corners | render | 1 |
| balcony front | _k8_front | 1.15 m deep, 8 decks | Kopernika | render, panels | 2 |
| gable | kit_home_window | two of 1.36 m a floor | 7.1 and 8.75 m from Kopernika | white frames | 3 |
| link | _ok_flat_block, kit_balcony_run | 8.7 x 8 x 22.6 m | to the slab | render | 4 |
