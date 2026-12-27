# British Embassy, Kawalerii 12: spec

Identity pin: the glass block behind the canal at x 1080, z 1705 (Tony Fretton Architects, 2009). Site key
`uk_embassy` (`_build_uk_embassy` in `game/scripts/landmarks/lazienkowska.gd`), quiet, found by the first points of
its four unnamed outlines and kept for the streamed path by `tools/bake_sectors.py` SITE_AREAS. Built 2026-12-24 for
the Legia and Torwar reel, where it stands in the lower right corner; the map drew orange and white plain houses.

## 1. Identity

1. A long symmetrical block of three storeys with a fourth over the middle.
2. A second skin of glass on slim bronze fins over the whole front.
3. Planted roof terraces round a rooflight on both wings, pale stone rims.
4. A low garage house with square skylights on the east.

## 2. Massing

3D check: refs/uk_embassy/3dtiles/uk_embassy_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| main block at 1066, 1715 | 57.5 x 21.4 m in two parts | three storeys, about 10 m | fixed: 10.4 m |
| middle at 1095, 1695 | part of the block | a fourth storey 28 m long | fixed: 14.8 m |
| west part at 1067, 1694 | part of the block | the west wing's roof garden | match: inside the wing |
| garage at 1110, 1695 | 16 x 20 m | one storey, eight skylights | fixed: 4 m |
| gatehouses on the street | small parts | two low white houses | not ours: the city's own building pass draws them |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Kawalerii | 0 | refs/uk_embassy/streetview/ciHqZv2jUnBP1CVK-mhGnw_h000.jpg | yes | glass skin on fins, the tall middle, the porch |
| west | the garden | 270 | none (a closed garden, only the 3D view h090) | no | nine bays of the same skin |
| north | the canal | 180 | none (trees and a fence, only the 3D view h180) | no | rows of dark windows between bronze |
| east | the garage | 90 | refs/uk_embassy/streetview/ciHqZv2jUnBP1CVK-mhGnw_h320.jpg | no | the wing's end over the garage |

## 4. Roof

Gravel over the middle with plant boxes; pale terraces with planting beds and glass rooflights over the wings.

## 5. Colour and material

Glass #66838c, bronze #7c6d5a, fins #5b5247, stone #d2cdc1, gravel #b9aca2, planting #4d7038. No new material.

## 6. Ground

The street fence, its bollards and the garden are the map's.

## 7. Night and hours

Night check: no night photo (a guarded street, no photo shows it at night), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the glass skin on all sides | cool white | evenings | kit_night office_rows with kit_curtain |

By day and in rain: the glass front mirrors the southern sky.

## 8. Detail level and budget

L1, triangle budget 1150 (`check_mesh_quality.gd`), 1050 used.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| block | box, curtains | 57.5 x 21.4 m, 10.4 m | the outline | glass, M_STONE | 1, 2 |
| middle | box, curtains | 27.8 m, to 14.8 m | the block's middle | glass, M_STONE | 1 |
| terraces | caps, beds, rooflights | 13 x 20 m each | the wings' roofs | M_STONE | 3 |
| porch | slab on posts | 6.8 x 7.8 m | the south front | M_STONE | 2 |
| garage | box, 8 skylights | 16 x 20 m, 4 m | east | M_STONE | 4 |
