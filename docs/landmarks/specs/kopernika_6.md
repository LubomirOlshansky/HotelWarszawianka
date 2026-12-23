# Kopernika 6

## 1. Identity

ul. Kopernika 6, the tower of flats on the corner of Szczygla, footprint about x -189 to -170, z -62 to -37 (map outline 9220).

1. A tower of nine storeys over shops.
2. Both long fronts are a grid of concrete frames: loggias at the ends, windows between.
3. The Szczygla end is blank but for one column of windows with salmon panels.

## 2. Massing

3D check: refs/foksal_okolnik/3dtiles/foksal_okolnik_top.png 2026-12-22, with its eight orbit views; the outline and the levels below were drawn over four of them and sit on the edges.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Tower | one outline, 34 m | 14.8 x 16.7 m, 35.4 m | fixed: cut to the tower |
| Lower strip | the same outline | 14 x 4.2 m, 22 m, to the south | fixed: its own height |
| Lift room | none | 8.8 x 4.2 m, 2.8 m | fixed: added |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | Kopernika | 270 | refs/kop_s/streetview/ikKd5pi3MCzv80ywbkJsNA_h135.jpg; refs/kop_n/streetview/vXEhuFodb9xocq50rLQDLg_h135.jpg | yes | loggia, three windows, loggia on eight floors, a wide studio front on the ninth |
| North | Szczygla | 180 | refs/szcz_ww/streetview/aJTaTDofvDvqRQRVJTfshw_h180.jpg; refs/kop_s/streetview/ikKd5pi3MCzv80ywbkJsNA_h135.jpg | yes | ribbed beige cladding, one column of windows with salmon panels, shops |
| East | Szczygla 8 | 90 | none (over the yard; read from the 3D view, h270) | no | loggia, window, stairs, window, loggia on nine floors |
| South | over Kopernika 4 | 0 | none (over the neighbour's roof; read from the 3D view, h000) | no | blank, six windows near the top |

Ground floor 4.4 m, storeys 3.3 m (nine window rows counted on the Szczygla end).

## 4. Roof

Flat felt, a pale kerb, the lift room and two aerials.

## 5. Colour and material

Walls #d9d0c3, frames #e3d3ca, panels #cc8468.

## 6. Ground

Stands at about 8.4 m. Both volumes collide.

## 7. Night and hours

Night check: no night photo (street-level panoramas here are all by day and no Commons night photo shows this house), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | the shop panes come from the retail glass, no sign or crown |

For the light reel every pane is listed by `FacadeKit.reel_sites["kopernika_6"]` and the house builds dark (docs/design/facade-kit.md).

By day and in rain: the frames shade the loggias, so the grid reads even in flat light.

## 8. Detail level and budget

L2. Triangle budget 2600. The flats are homes: `kit_home_window` gives every room its own lamp, curtains, blind or TV (F, 2026-12-22).

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| tower | _ok_flat_block | 14.8 x 16.7 x 35.4 m | map corners | render | 1 |
| grid | _k6_grid | frames 0.4 m deep | east and west | concrete | 2 |
| north column | kit_home_window, salmon panel | 1.9 m wide | 7.3 m from the east corner | panels | 3 |
| lower strip | _ok_flat_block | 14 x 4.2 x 22 m | south | render | 1 |
