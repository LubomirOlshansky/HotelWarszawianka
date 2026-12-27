# Towarowa 25 and 25A (Rondo Daszyńskiego, behind the museum's park): spec

Site keys `towarowa25a` (the tall office with the round glass end) and `towarowa25` (the low block along the car park) in `game/scripts/landmarks/shared.gd` (`SKINS` rows with `model`), built by `_build_towarowa25a` and `_build_towarowa25` in `game/scripts/landmarks/daszynski.gd`. Written 2026-12-26 from Google 3D Tiles (`refs/towarowa25/3dtiles/`) and Mapillary (`refs/towarowa25/street/`), reference only, never shipped.

Identity pin: the unnamed outlines with their centres at about (-2861, 345) and (-2834, 330), north-west of Rondo Daszyńskiego. OSM tags the low one "Towarowa 25" with seven storeys; the street photos and the 3D view show a block of two storeys there and the tall office behind it.

## 1. Identity

1. A tall long slab with a **round blue glass end** to the roundabout and a white blade of a parapet over it (map_328511542031044, map_1208805961395294).
2. The side to Towarowa: a **white grid** of three bays, a sheet of bare glass, a white grid of eight bays, on a foot of round columns with a white balcony band (map_212484597107521, map_320243786125668).
3. Two glazed storeys over the grid under a white roof that sails out on slim white struts (map_212484597107521).
4. In front of it a long low block: fifteen bays of tall dark windows between pale piers under a deep white eave, a white lift house across the roof (3D view h270, map_319852826328585).

## 2. Massing

3D check: refs/towarowa25/3dtiles/towarowa25_top.png 2026-12-26

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| tall office at -2861, 345 | LoD2 roof 36 m over the ground, 98 x 16 m | a straight slab of 36 m with a round south-west corner, open top corner to the south-east | fixed: foot set back behind columns, whole middle, open top corner, roof slab 1.6 m past the wall |
| its low wing on the west side | in the same outline | one storey, about 5.4 m | fixed: its own prism |
| low block at -2834, 330 | h 27.4 m from the storey tag, 94 x 14 m | about 8.7 m, flat dark roof, slanted south end | fixed: 8.7 m |
| lift house, stair tower, glazed hall and bridge | not in the map | white box 3.2 m over the low roof, a tower beside it, a glazed wedge and a bridge to the tall office | fixed: built from the view from above |
| dark offices to the west | own outlines | the neighbour's three blocks | not ours: the plain map houses of the next plot |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east (tall) | ul. Towarowa over the low block | 90 | refs/towarowa25/street/map_212484597107521.jpg, refs/towarowa25/street/map_320243786125668.jpg | yes | white grid of eight bays by four rows, bare glass, two glazed storeys with white struts, columns and a balcony at the foot |
| south (tall) | Rondo Daszyńskiego | 0 | refs/towarowa25/street/map_328511542031044.jpg, refs/towarowa25/street/map_1208805961395294.jpg | yes | the round glass end, a blank white wall, the open corner on top, the curved canopy over the entrance |
| north (tall) | the museum's park | 180 | none (trees hide it from the street; 3D views h135 and h180 read) | no | white wall with one group of windows a storey, glass over it |
| west (tall) | the yard | 270 | none (the yard is private; 3D views h045 and h090 read) | no | windows in groups of three, four and four bays, two blank stair cores with small windows |
| east (low) | the car park and ul. Towarowa | 90 | refs/towarowa25/street/map_319852826328585.jpg | yes | fifteen bays, tall windows between pale piers, short ones with small awnings, deep white eave |
| south (low) | Rondo Daszyńskiego | 0 | refs/towarowa25/street/map_1208805961395294.jpg | no | a white wall with three dark slots |

Tall: foot 7.0 m, four storeys of 4.95 m in the grid to 28.1 m, two glazed storeys to 35.0 m, roof at 36.0 m, glass and blade of the round end to 37.6 m. Low: windows to 7.2 m, eave from 7.7 to 8.7 m.

## 4. Roof

Tall: taupe felt with two groups of plant rooms, pale ducts, chillers with round fans and an open steel rack, placed from the view from above. Low: dark felt inside a white kerb, a rust-streaked gutter along the car park, the white lift house with one chiller.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Cladding, grid, struts | #dcdedd | M_STONE |
| Curtain walls | #3f5870 mirroring #57748f | M_PAVILION and office panes |
| Grid windows | #4b6a8a | office panes |
| Mullions | #5d7892 | M_STONE |
| Taupe felt | #85807e | M_STONE |
| Low block's walls | #cfcfca | M_STONE |
| Low block's felt | #625e5b | M_STONE |

No new material or draw call.

## 6. Ground

The city's paving, car park and trees stay as they are. The car's collision follows the walls of both blocks, the low wing, the hall and the stair tower.

## 7. Night and hours

Night check: no night photo (none of the street photos within 95 m is from the night), family default

Family: office tower

Profile: `office_rows` (part of the low block `office_late`, so that it stays behind the tall one)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | no lit crown, letters or floodlight on any photo |

By day and in rain: the round end and the bare glass take the low sun beside the matt white grid; the wet car park mirrors the low block's windows.

## 8. Detail level and budget

L2 for both. The low block: triangle budget 1500 (measured 794). The tall office: triangle budget 5200 (measured 4011), an exception over the L2 range, because its two hero sides are 98 m of windows and curtain panes that light up one by one at night.

Shots: `tools/turntable.sh towarowa25a`, `tools/closeups.sh towarowa25a`, the same for `towarowa25`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | prisms: foot, middle, top | 98 x 16 x 35 m | T25_SOUTH to T25_NORTH | white stone | 2 |
| round end | curtain wall on five facets | 37 m tall | T25_DRUM | mirror glass | 1 |
| grids | proud wall with windows | 3 and 8 bays of 5.76 m | the east face | white, blue glass | 2 |
| foot | columns, balcony band, set-back glass | 7 m tall | under the grids | white, dark glass | 2 |
| struts | bent bars | 1 m wide, 7 m tall | from the grid's top to the roof's edge | white | 3 |
| roof | slab, blade, plant | 1 m thick, 1.6 m past the wall | on the top storeys | white, taupe felt | 1, 3 |
| low block | prism under an eave | 94 x 14 x 8.7 m | T25_LOW_RING | pale walls, dark glass | 4 |
| lift house | box | 14 x 13 x 3.2 m | across the low roof | white | 4 |
| hall and bridge | glazed wedge, box | 4 m tall | between the two blocks | dark glass, white | 4 |
