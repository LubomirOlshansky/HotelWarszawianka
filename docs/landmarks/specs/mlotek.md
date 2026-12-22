# Młotek (Smolna 8): spec

Smolna 8, footprint centre (83, 32) in game metres, long face to the south over the Smolna car park; OSM's outline "Młotek", Smolna 8 in the Commons photo's title (`refs/mlotek/14.jpg`). Site key `mlotek` (`landmarks/srodmiescie.gd` `_build_mlotek`), its windows and head glass in one table, `mlotek_lights.gd`; the yard down to the car park is the place `mlotek_yard.gd`. Remodelled 2026-12-22 for F's light reel from 17 Commons photos, the GUGiK aerial, Street View, Mapillary, the 3D view and F's two night photos. The mass, facades and foot of the 2026-11-05 build are gone.

## 1. Identity

Jan Bogusławski and Bohdan Gniewiewski's 1976 block on the escarpment. What makes a passer-by say its name, judged first:

1. The hammer's head: a wedge of blank concrete over a glazed band, jutting past the east end on a jaw whose dark underside climbs to its lip.
2. The glass band round the head's east half, an event room that glows blue to magenta at night.
3. Balconies stacked on both ends with a yellow flower trough on every storey.
4. Nineteen rows of old casements in uneven groups on grey-brown roughcast, with dark panels between the groups, and a blank wall before the east corner.
5. The concrete pergola over the café terrace and the solid canopy over the entrance, at the top of a broad pale stair.

## 2. Massing

3D check: refs/mlotek/3dtiles/mlotek_top.png 2026-12-22, with the eight orbits beside it.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Slab, (83, 34) | h 66.0 m (LoD2), 15 corners, 36 × 17 m | 35.5 × 17.1 m, nineteen rows over a painted ground row, to 57.7 m | fixed: LoD2's 66 m is the plant and masts, the slab ends under the head |
| East balcony stack | inside the slab | Balconies the full width of the end, 2.1 m deep, back wall at u 33.4 | fixed: recessed between two side fins |
| West balcony stack | inside the slab | Wraps 5.45 m round both long faces, the core 1 m in | fixed: core set back, pale stair wall between |
| Head | not mapped | 43 × 18.3 m wedge, roofline dips at the west and climbs to 63.4 m at the east tip | fixed: was a flat box with a neck |
| Jaw | not mapped | From the slab at u 32.3, 55.7 m up to the lip at u 39.2, 57.1 m | fixed: was sloped from the whole end |
| Terrace and pergola | not mapped | 9 × 21 m floor 3.3 m over the north yard, slats on a deep frame, canopy on the south | fixed: was a pergola on bare ground |
| Garage row, (66, 42) | h 4.3 m (LoD2), 19 × 4 m | One storey, flat roof, along the west drive | not ours: the car park's garages, drawn by the city |
| Garage row, (68, 6) | h 4.3 m (OSM tag only), 41 × 7 m | One storey, flat roof, north of the drive | not ours: drawn by the city |
| Low house, (88, 9) | h 4.3 m (OSM tag only), 19 × 6 m | One storey behind the terrace | not ours: drawn by the city |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Smolna car park | 0 | refs/mlotek/1.jpg; refs/mlotek/street/map_1545047390748779.jpg; refs/mlotek/night/mlotek_night_2.jpg | yes | 19 rows: five leaves behind the west balcony, then groups of 4, 2, 6, 6, 6 leaves with dark panels between, a lone group of three at u 26.5 to 28.8, blank to the corner; head glass from u 26.6, two rows of slits west of it |
| East | Escarpment park, the river | 90 | refs/mlotek/5.jpg; refs/mlotek/13.jpg; refs/mlotek/night/mlotek_night_1.jpg | yes | A balcony across the whole end on every storey, three flats a storey behind it, yellow troughs with a gap where a tenant took his down; the jaw over the top one; the glass band; pergola and café glass at the foot |
| North | Escarpment park | 180 | refs/mlotek/3.jpg; refs/mlotek/16.jpg | no | The same storey with other groups (6, 3, 6, 6, two single leaves), painted ground row lower down the slope |
| West | Drive and garages | 270 | refs/mlotek/17.jpg | no | Pale stair wall with a dark slot of three leaves a storey, one pair of leaves each side, balconies wrapping both corners |

One storey is one line of `MlotekLights.ROW`: face, from, to, leaves, flat, room. Leaves are the old casements, a narrow vent beside a wide leaf (`TWO`, `FOUR`, `SIX`). Rows are 2.8 m apart from 3.0 m, sills 0.85 m over the floor, glass 1.4 m high. Six flats a storey. Air conditioners hang on nine windows (photos 1 and 14).

## 4. Roof

From the 3D top view: a grey deck with a pale rim that follows the roofline, a raised middle 22 × 12 m with its own rim and five vents, an open well at the west, two white cabinets at the east corners, two masts to 68.5 m and a steel rail frame over each end. One red lamp, on the taller mast.

## 5. Colour and material

| part | colour | material |
| --- | --- | --- |
| Roughcast | ML_WALL, warm grey-brown | M_STONE |
| Head, soffit | #9a948a, #46423d | M_STONE |
| Troughs | #e0c02e | M_STONE |
| Panels between windows, balcony back wall | #5f584e, #7d766b | M_STONE |
| Painted ground row, pale stair wall | #b9b8b1 | M_STONE |
| Frames, glass | #eeeeea, #566676 | M_STONE, typed pane |
| Head glass | HEAD_BLUE #4a3cff, HEAD_VIOLET #9a3cff, HEAD_MAGENTA #ff2e9a | M_NIGHT_LAMP over a pane |
| Terrace base, parapet, fence | #96584a, #e6e5df, #3a3d40 | M_STONE |
| Yard stair, edges, white wall | #b3b0a7, #c9c6bd, #e4e2da | the places' shared material |

No new material and no draw call of its own.

## 6. Ground

Terrace: red tile base, white parapet, black fence with a run of painted pickets, a tall yew on the corner; entrance doors under the canopy, one short flight down.

Yard (`mlotek_yard.gd`), from Street View 2022 and Mapillary 2026, its plan the gap between OSM's lawns: a pale stair in three runs, 6.3, 7.4 and 6 to 11 m wide, the lowest widening along the sloping path and ending on the left in five seat tiers; a low white wall and a juniper bed beside it; a tree bed by the middle landing; a 0.45 m stone edge round the woods with a curled end; low rims round the two front beds; one globe lamp at the woods' steps; the woods' four flights down the escarpment in pale stone with steel rails (OSM has the steps and handrails, no photo reaches them). City lines replaced: `city_barriers.gd` SITE_WALLS, `map_builder.gd` SITE_FLIGHTS. Left out: OSM's L-shaped wall on the west lawn (70.4, 59.3), in no photo.

Not ours: the car park's asphalt, bays and north pavement; the station's walls and stairs.

## 7. Night and hours

Night check: refs/mlotek/night/mlotek_night_1.jpg 2026-12-22, and mlotek_night_2.jpg (F's web photos, the head and the south face at blue hour).

Family: residential grid, edge and crown

Profile: flats_warm

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| crown | The glass band, twenty-one panes from the south-east round the end to the north | blue through violet to magenta, set by three constants | all night | `_kquad` in M_NIGHT_LAMP from `MlotekLights.head_panes` |
| edges | Short runs of the slits in the head's west half | warm | evening | `_kquad` with `pack_pane` |
| lobby | Entrance doors, the café's glass, bulbs under the pergola | warm | evening, café closes | `pack_pane`, M_LAMP boxes |
| stairwells | The west end's slot | warm, three storeys in five | all night | `kit_home_window` at rank 0.05 |
| aviation | The taller mast | red | all night | `kit_aviation` |

Homes: every window is `kit_home_window`, one rank and one lamp colour per flat, so a flat reads as rooms of one home. `MlotekLights.dark` switches all of it off for a rig that lights the panes itself through `MlotekLights.panes`.

By day and in rain: low western sun lights the troughs and the jaw's lip while the soffit stays dark; the wet car park carries the head's magenta and the warm windows of the south face.

## 8. Detail level and budget

L3. Triangle budget 8000 (`check_mesh_quality.gd`); the yard 1500 (`Places.TABLE`).

Reel frame: `--cam=55.30,4.75,28.13 --yaw=61.25 --pitch=-14.75 --size=154.23 --camview=0 --game-clock --clock=17:23 --date=20261218 --weather=clear`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | prism, side fins, set-back west core | 26.8 m and 5.2 m long, to 57.7 m | u 0 to 35.5 | M_STONE | 4 windows |
| window_groups | `kit_home_window` per group, dark panels | 1.4 m high, 19 rows | all faces, `MlotekLights.ROW` | M_STONE, panes | 4 windows |
| stair_slot | dark strip with leaves | 2.65 m wide | west end, v 7.2 to 9.85 | M_STONE, panes | 4 windows |
| balconies | slab, rail, trough | 2.1 m deep, 18 storeys | both ends | M_STONE | 3 balconies |
| jaw | side polygons, sloped soffit, lip | 7 m reach | u 32.3 to 39.2, 55.7 to 58.1 m | M_STONE | 1 head |
| band | glass panes, slits, open west terrace | 1.45 m high | 58.55 to 60.0 m | panes, M_NIGHT_LAMP | 2 glass band |
| head | sloped roofline wedge | 40.6 × 18.3 m | 60.0 to 63.4 m | M_STONE | 1 head |
| roof_plant | rims, raised deck, vents, masts, frames | to 68.5 m | on the deck | M_STONE | 1 head |
| terrace | base, parapet, fence, pickets | 9 × 21 m, 3.3 m high | u 35.5 to 44.7 | M_STONE | 5 pergola |
| pergola | deep frame, 17 slats, posts | 7.7 × 18 m, 5.5 to 6.6 m | over the terrace | M_STONE | 5 pergola |
| entrance | canopy, piers, doors, flight | 13.4 × 3 m | u 29.8 to 43.2, v 17.2 to 22.4 | M_STONE, panes | 5 entrance |
| planting | hedges, yew, planters, globe lamps | to 5 m | front beds, terrace corner, east path | M_STONE, M_LAMP | 5 entrance |
| yard | stair, tiers, edges, beds | 35 × 25 m | v 22 to 46 | places' material | 5 stair |
