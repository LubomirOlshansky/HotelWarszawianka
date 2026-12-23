# The slab at Szczygla and Okólnik

## 1. Identity

The post-war slab of flats at the corner of Szczygla and Okólnik, footprint about x -161 to -130, z -119 to -100 (map outline 2745). The street sign on its canopy reads Szczygla; the number plate is too small to read, so no number is claimed.

1. One thin slab, 30.1 x 8.9 m and 31 m high, nine floors of windows under a top floor of loggias.
2. Windows in pairs, a thin grey strip inside each pair, white panels between the floors.
3. A white canopy the whole length of Szczygla, wrapped round the Kopernika end, with the shop under it.
4. Two columns of tall French windows in a grey band on Okólnik, on an otherwise blank wall.

## 2. Massing

3D check: refs/foksal_okolnik/3dtiles/foksal_okolnik_top.png 2026-12-22, with its eight orbit views; the outline and the levels below were drawn over four of them and sit on the edges.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Slab | one outline, 34 m | 30.1 x 8.9 m, roof edge at 31.2 m | fixed: height |
| Canopy | none | 3.2 to 4.5 m, about 1.5 m out, south and west sides | fixed: added |
| Top loggias | none | six bays set back under the roof slab | fixed: added |
| Okólnik 9 | the wall to the north | a lower white house | not ours: its own site okolnik_9 |
| Kopernika 8/18 link | the wall to the west | recessed link with balconies | not ours: site kopernika_8 |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Szczygla | 0 | refs/szcz_w/streetview/725LYNAwBxgN-aP2oZcIlg_h000.jpg; refs/okolnik_se/streetview/yFf_DyydViojrblMtw6KSQ_h315.jpg | yes | nine rows of twelve windows: one, five pairs, one; loggias on top; canopy, shop, louvres, clinic glass |
| East | Okólnik | 90 | refs/y_slabe/streetview/zjf9qpVgXuQLy2gydc5TFg_h300.jpg | yes | blank wall, two columns of French windows with black rails either side of a grey band, a glazed bay and a door at the ground |
| West | the way to Kopernika | 270 | refs/z_p10/streetview/aJTaTDofvDvqRQRVJTfshw_h020.jpg | no | two columns of windows either side of a grey strip, the green FROGS band on the canopy over the shop's glass |
| North | over Okólnik 9 | 180 | none (stands over the roof of Okólnik 9; read from the 3D view, h180) | no | blank wall with three tiny windows |

South front, metres from the Kopernika corner: windows at 1.55, five pairs about 5.4, 10.3, 15.15, 20.0 and 24.85, and 28.6. First sill 5.55 m, storeys 2.6 m.

## 4. Roof

Flat grey felt behind a white kerb, seven small white vents.

## 5. Colour and material

Render #cbc7be, panels and canopy #eceae4, strips #a29c92, white frames. Shared stone and pane materials.

## 6. Ground

Stands on flat ground at about 7.2 m; the pavement and the parking bays are untouched. The slab collides.

## 7. Night and hours

Night check: no night photo (street-level panoramas here are all by day and no Commons night photo shows this house), family default

Family: residential grid, neon and letters

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | two entrances under the canopy | warm amber | all night | kit_curtain_grid in home panes |
| letters | the FROGS sign on the canopy face | green and cream | all night | front_kit.gd add_chain_front, from the chain table |

For the light reel every pane is listed by `FacadeKit.reel_sites["szczygla_slab"]` and the house builds dark (docs/design/facade-kit.md).

By day and in rain: the low sun lights the long Szczygla front; in rain the pavement mirrors the green sign and the lit shop.

## 8. Detail level and budget

L2. Triangle budget 2800. The flats are homes: `kit_home_window` gives every room its own lamp, curtains, blind or TV (F, 2026-12-22).

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | prism | 30.1 x 8.9 x 31.2 m | map corners | render | 1 |
| windows | kit_home_window | 1.28 x 1.42 m, leaves 1 to 2 | 12 x 9 south, 2 x 10 west | white frames | 2 |
| strips and panels | flat quads | 0.48 and 1.4 m wide | inside and under the pairs | render | 2 |
| canopy | boxes | 1.3 m high, 1.5 m out | south and west | white render | 3 |
| French windows | kit_home_window and three rails | 1.36 x 2.05 m | 2 x 10 on Okólnik | white frames, iron | 4 |
| loggias | recessed prism, fins, parapet | 1.35 m deep | top floor | render | 1 |
