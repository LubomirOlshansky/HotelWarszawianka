# Foksal City

## 1. Identity

The Foksal City office building, ul. Krywulta 2, by PHN, 2014, footprint about x -138 to -104, z -88 to -52 (map outline 5400).

1. Sandstone fins over glass three floors tall, on a low stone base.
2. Two set-back top floors in thin stone and glass strips.
3. A round corner to Okólnik.
4. Grass roofs on the lower part.

## 2. Massing

3D check: refs/foksal_okolnik/3dtiles/foksal_okolnik_top.png 2026-12-22, with its eight orbit views; the outline and the levels below were drawn over four of them and sit on the edges.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Lower block | one outline, 10.9 m | bent outline, parapet 17.2 m | fixed: height |
| Set-back floors | none | 13.2 x 21 m, top 24.3 m | fixed: added |
| Round corner | three short edges | curved bay at the north-east | fixed: built on the map edges |
| South-east ramp | a 5 x 4.6 m piece | low, no building | differs: left out, nothing stands there |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North | Szczygla | 180 | refs/okolnik_se/streetview/yFf_DyydViojrblMtw6KSQ_h180.jpg; refs/y_city/streetview/yFf_DyydViojrblMtw6KSQ_h190.jpg | yes | eight glass bays between piers as wide as the glass, a dark slot, a corner block of three narrow bays; base: blank stone, entrance, red plate, three windows, second door |
| West | Krywulta | 270 | refs/szcz_w/streetview/725LYNAwBxgN-aP2oZcIlg_h180.jpg | yes | nine wide glass bays between fins, a mezzanine row and tall ground-floor openings below |
| East | the parking court | 90 | none (private court; read from the 3D view, h270) | no | ten bays between fins, the round corner standing out |
| South | the yard of Foksal 10 | 0 | none (closed yard; read from the 3D view, h000) | no | six tall glass slots in a stone wall |

Base windows 3.35 to 4.75 m, stone band at 4.85 m, glass to 16.3 m, kerb at 17.2 m.

## 4. Roof

Sedum on the lower roof, pale gravel on top, four plant units at the south end behind a screen.

## 5. Colour and material

Sandstone #cdbfae, glass #3d4d5c with blue floor bands #34568a, sedum #76733f, metal kerbs #a9adaf.

## 6. Ground

Stands at about 7.7 m. The block collides.

## 7. Night and hours

Night check: no night photo (street-level panoramas here are all by day and no Commons night photo shows this house), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the entrance on Szczygla | cool white | all night | kit_curtain_grid in M_PAVILION |

For the light reel every pane is listed by `FacadeKit.reel_sites["foksal_city"]` and the house builds dark (docs/design/facade-kit.md).

By day and in rain: the fins cast stripes across the glass; the wet street mirrors the lobby.

## 8. Detail level and budget

L2. Triangle budget 3000. Fins and panes in equal parts.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| lower block | _ok_flat_block | map outline, 17.2 m | map corners | sandstone, sedum | 1 |
| fins and glass | _city_front | fins 0.3 m deep | every front | sandstone, glass | 1 |
| top floors | prism, strips | 13.2 x 21 x 7.1 m | set back from Krywulta | stone, glass | 2 |
| round corner | map edges 5 to 7 | about 5 m across | north-east | sandstone, glass | 3 |
| grass roof | roof cap | lower roof | round the top floors | sedum | 4 |
