# Jamnik (Kijowska 11): spec

Site key `jamnik` (`_build_jamnik`, `game/scripts/landmarks/praga3.gd`). Written 2026-12-14 from Mapillary photos of the courtyard and both ends, one Commons photo of the street side (2012), Street View and the 3D view (both looked at only). F asked for recognisable Warsaw estate blocks and said yes to this one. Before this change the outline was drawn as a plain dark red brick house.

## 1. Identity

1. One straight slab, 506 m long and 10.5 m deep, along the square in front of Warszawa Wschodnia. Its nickname is "Jamnik", the dachshund.
2. Ochre and grey panels that change side floor by floor, white windows, grey loggia stacks in an even beat.
3. The blue-grey flat roof with its long row of vent caps.
4. The mural of a long dog winding up the west gable.
5. A grey ground floor of shops under six storeys.

## 2. Massing

The OSM outline (found by `JAM_IN`) is one straight bar, its Kijowska face from `JAM_A` to `JAM_B` (506 m, 26 degrees north of east). Height: 3.4 m of ground floor and plinth, six storeys of 2.85 m, a 0.35 m parapet, 20.85 m in all (OSM says 20.8). Sources give seven storeys, some partly below ground.

3D check: refs/jamnik/3dtiles/jamnik_top.png 2026-12-14

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Jamnik, part at 1697, -2137 | h 20.8 m (OSM tag only), 51 corners, 506 x 11 m | one straight flat-roofed bar, seven storeys counted with the ground floor, no steps in plan or height | fixed: modelled as a four-corner bar at 20.85 m, the outline's small notches dropped |
| roof houses | none mapped | a few low boxes over the roof | fixed: four boxes 5.6 x 5.2 m, their places estimated |
| slabs at 1538, -2149 and 1734, -2241 | h 37.3 m, 104 x 24 m | two taller blocks behind the courtyard | not ours: they stand north of the courtyard and stay as they are |
| long house at 1534, -2244 and the school and kiosks | h 4.3 to 17.5 m | separate houses in the courtyard | not ours: no part of the slab |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Kijowska | south-south-east, 506 m | 0 | refs/jamnik/photos/jamnik1.jpg | yes | ochre wall with grey panels, single and double loggia stacks, pairs of a window and a balcony door, grey ground floor with shop signs |
| courtyard | north-north-west, 506 m | 180 | refs/jamnik/photos/courtyard.jpg | yes | cream wall, white windows in an even grid, a raised walk with a railing on the plinth, entrance kiosks, stairs, a passage through |
| west gable | west, 10.5 m | 270 | refs/jamnik/photos/west_gable.jpg | yes | the long-dog mural on navy blue over a grey ground floor, a garage ramp and metal stairs at its foot |
| east gable | east, 10.5 m | 90 | refs/jamnik/photos/east_gable.jpg | no | a blank cream gable with an aerial mast |

Kijowska face: 54 units of 9.4 m, each a loggia stack and two window bays; every fifth unit has a double loggia and one bay. A bay is one 2.1 m window in a white frame (the window and balcony door of the photo drawn as one, for weight). Grey or ivory patches 1.5 x 0.9 m sit under the windows, changing side each floor (the checkerboard), and a grey column runs beside each loggia. Courtyard face: 43 stairwells of 11.8 m, each three windows and a grey column of stair windows (one for two storeys) with a door and a canopy under it; a grey surround ties two of the windows on each storey. Simplified: the real beat varies more than the two units drawn here.

## 4. Roof

Read from `refs/jamnik/3dtiles/jamnik_top.png`: flat, blue-grey, a row of small dark vent caps in pairs down the middle (drawn as 24 pairs), thin pale joints between sections (8), a low pale rim, four low roof houses.

## 5. Colour and material

Wall ochre, accent grey and ivory panels, window frames white.

| Part | Colour | Material code |
| --- | --- | --- |
| Kijowska wall | #d8c092 | M_STONE |
| Courtyard face | #e6c193 | M_STONE |
| East gable | #dfc795 | M_STONE |
| Grey panels | #bdb9ae | M_STONE |
| Ivory panels | #e7e0ca | M_STONE |
| Walk railing | #e4e4e0 | M_STONE |
| Plinth | #a7a7a2 | M_STONE |
| Window frames | #eeede8 | M_STONE |
| Loggia rails | #d3d1c9 | M_STONE |
| Roof | #5f7f9c | M_STONE |
| Vents, doors, passages | #4d535b | M_STONE |
| Mural ground | #2f466b | M_STONE |
| Dog | #e8d2a8 | M_STONE |
| Ear and paws | #8a5a3a | M_STONE |
| Window glass | PAL_GLASS_DARK | M_PANE |

No new material, light or draw call. The mural is our own drawing of a long dog; the real one's lettering and logo are left out.

## 6. Ground

A grey plinth with shop glass, generic trade signs (clinic, pharmacy, shop, print, bakery) and a pale railed walk edge on the Kijowska side; three dark passages with steps up to the walk and low garage windows on the courtyard side; a stair, a landing and a print shop board under the mural. Simplified: the real steel stairs, ramps and fence are only blocks.

## 7. Night and hours

Night check: no night photo (none of the block found on Commons or Mapillary), family default

Family: residential grid

Profile: panel_estate

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | courtyard, one column a stairwell | warm white | all night | _kquad with _lit |

By day and in rain: the ochre wall goes warmer in low sun, the wet square mirrors the lit windows.

## 8. Detail level and budget

L2. Triangle budget 10500 (`check_mesh_quality.gd`): a named exception over the level's usual figure because this one slab is as long as about seventeen ordinary fronts. It is one mesh and one draw call like any site, and it is drawn in two layers a window so that its sector stays inside the weight ratchet (`check_sector_weight.py`).

Shots: `tools/turntable.sh jamnik`, `tools/closeups.sh jamnik --at=1703,-2135`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | four walls and a flat cap | 506 x 10.5 x 20.85 m | JAM_A, JAM_B, 10.5 m north | M_STONE | 1 slab |
| street | panel quads and lit panes (_kquad), kit_shop_band, kit_letters | 54 units, six storeys | Kijowska face | M_STONE, M_PANE | 2 panels |
| yard | kit_panes, _kquad stair columns, _kbox canopy, kit_balcony_run | 43 stairwells | courtyard face | M_STONE, M_PANE | 5 ground floor |
| mural | flat quads | 10.5 x 17 m | west gable | M_STONE | 4 mural |
| roof | boxes and a ring slab | 36 vent pairs, 8 joints, 4 houses | on the cap | M_STONE | 3 roof |
