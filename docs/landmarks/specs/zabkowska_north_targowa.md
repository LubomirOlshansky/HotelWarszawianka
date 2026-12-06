# Ząbkowska 3, 5, 7 and 9 · North Targowa

## 1. Identity

A low nine-axis plaster house at no. 3 beside the open corner, a taller pale infill at 5, no. 7's iron balconies, and the step down to no. 9.

[Historic account of no. 3's nine axes](https://zabytki.online/archiwum_szz/51930386%20Spotkania%20z%20Zabytkami%20informator%20popularnonaukowy%20R.14%2C%20nr%206%20%281990%29%20%3D%20nr%2052.pdf#page=14)

## 2. Massing

3D check: refs/zabkowska_west/3dtiles/zabkowska_west_top.png 2026-12-04

Map survey command: python3 -I tools/massing_parts.py 934,-2145,1061,-2052 --heights.
Use parcel edges from the map. Residential estimates use about 3.2 m per
level, adjusted for the observed eaves and tall shop bases.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 5 front (1012, -2096) | h 24.1 m (OSM tag only), 22 corners, 18 x 23 m, 356 m2 | Five levels with a tall glazed base and a recessed upper edge, dull grey-green metal crown | fixed: eave 17.2 m and setback crown to 19.2 m |
| 5 west yard wing (1006, -2113) | h 17.5 m (LoD2), 19 corners, 24 x 6 m, 136 m2 | Narrow four-storey range with a cool zinc roof beside the taller street block | fixed: eave 13.6 m, ridge 15.3 m |
| 5 east yard wing (1015, -2116) | h 17.5 m (LoD2), 16 corners, 28 x 7 m, 183 m2 | Taller narrow wing extending to the north, dark grey roof | fixed: eave 15.8 m, ridge 17.6 m |
| 6 across the street (1024, -2060) | h 17.5 m (LoD2), 23 corners, 16 x 24 m, 312 m2 | Bright grey roof on the opposite side above the brick end wall | not ours: south Targowa group |
| 7 front (1036, -2108) | h 17.5 m (LoD2), 26 corners, 32 x 14 m, 396 m2 | Four tall levels, iron-balcony front, long dark roof and shallow rear jog | fixed: eave 15.8 m, ridge 18.3 m |
| Targowa 62 (949, -2069) | h 14.2 m (LoD2), 20 corners, 58 x 34 m, 1844 m2 | Separate zinc-roofed court block on Targowa | not ours: leave the old no. 1 plot open |
| West rear neighbour (967, -2137) | h 14.2 m (OSM tag only), 9 corners, 31 x 9 m, 269 m2 | Short roof strip behind Targowa 62 | not ours: Targowa outbuilding |
| North rear neighbour (986, -2137) | h 14.2 m (LoD2), 36 corners, 55 x 29 m, 732 m2 | Independent grey-roof yard wing | not ours: behind 3 and 5 |
| 3 side range (995, -2105) | h 14.2 m (LoD2), 18 corners, 22 x 10 m, 160 m2 | Narrow brick and plaster wing behind the street face | fixed: eave 12.8 m, grey ridge 15.1 m |
| 9 front (1060, -2120) | h 10.9 m (LoD2), 10 corners, 15 x 12 m, 174 m2 | Short three-level end volume below 7, charcoal ridge | fixed: eave 9.8 m, ridge 11.8 m |
| 3 front (995, -2081) | h 10.9 m (LoD2), 28 corners, 25 x 23 m, 363 m2 | Ground and two upper levels, grey sloped roof at south edge of yard | fixed: eave 10.9 m, ridge 13.5 m |
| 3 rear crosswing (974, -2105) | h 7.6 m (LoD2), 17 corners, 23 x 10 m, 174 m2 | Low grey wing at the north end of the narrow yard | fixed: eave 7 m, ridge 8.65 m |
| 5 rear crosswing (994, -2120) | h 7.6 m (LoD2), 17 corners, 23 x 10 m, 176 m2 | Low metal crosswing, below the parallel taller wings | fixed: eave 7.2 m, ridge 8.6 m |
| Targowa 62 court detail (955, -2078) | h 4.3 m (LoD2), 4 corners, 4 x 3 m, 12 m2 | Tiny feature by the separate house | not ours: Targowa court |
| 3 yard shed (986, -2104) | h 4.3 m (LoD2), 7 corners, 11 x 6 m, 66 m2 | Low detached form between brick walls | differs: keep the existing small shed |
| 5 upper crown | Inside no. 5 street outline | Low green-grey cap set back from the pavement | fixed: shallow roof mass rising from 17.2 to 19.2 m |
| Open courts and vacant no. 1 | Enclosed yard pockets behind 3 and 5. No building in the corner garden | The corner garden and two narrow courts remain open | match: open ground |

## 3. Facade

Read Ząbkowska west to east and Brzeska from the junction along each return.
The Mapillary photo log is refs/zabkowska_west/photos/SOURCES.md. The
near-square 3D views h315 and h000 were used to count upper openings and
separate them from ground-floor shops. The farthest return axes are read
at an angle.

| street face | upper rows | kit_rhythm | ground and accents |
| --- | --- | --- | --- |
| 3 | 2 | [1.14, 0.86, 1, 1, 1.14, 1, 1, 0.86, 1.14] | Four shop openings and the central passage. Plain west party wall. |
| 5 | 4 | [0.88, 0.92, 0.9, 1.08, 0.88, 1.06, 1, 0.96, 1.05, 0.9, 1.08, 0.88] | Narrow mullioned openings over wider shop glass in ochre surrounds. |
| 7 | 3 | [1.1, 0.9, 1, 1.1, 0.92, 1, -0.42, 1.08, 0.91, 1, 1.13, 0.89] | Six and five axes around a blind pier. Iron stacks over the second, sixth and ninth openings. |
| 9 | 2 | [0.97, 0.87, 1.11, 0.91, 1.05, 0.94, 1.06] | Lower cellular brick face with short divided shop openings. |

7's iron slabs project on the two outside stacks and near the central division. No. 5 has plainer narrow reveals and ochre shop frames. No. 9 drops to two rows in the brick front.

Use kit_tenement_window HOOD or LINTEL on the photographed stone heads,
cross-bar kit_casements elsewhere, and kit_shade under the cornices and
balcony slabs. Plain kit_panes face the courts.

## 4. Roof

Read zabkowska_west_top.png and the eight orbits. Long dark pitches at 3 and 7, lower charcoal at 9 and shallower pale sheet metal at 5. The two parallel yard wings at 5 have grey ridges. Keep the two rear cross-ranges lower than the street houses.

The phase 1 roof keeps two stacks on the street ridge of 3 and two on 7. The small pots and dormer openings belong to the roof detail pass.

## 5. Colour and material

Cream-grey #bdb6a8 at 3, pale plaster #d6c8b8 at 5, pale sand #c4b9a8 at 7 and muted brick-brown #a48a76 at 9. Use clay-brown #866353 for exposed yard brick and strong trim, warm off-white #ebe6df frames at 3 and 7 and dark timber #53433d at 5 and 9. Roofs are slate #535660 with grey-green zinc #737e80 at 5. Plaster, brick and zinc use M_STONE, glazing uses M_PANE and lit entrance glass uses M_PAVILION.

## 6. Ground

Keep the garden at no. 1, the break toward 11 and both courts open. The yard run detects the pocket at 3 (234 m²) and the enclosed recess behind 5 (270 m²). Fit kit_gateway at the courtyard entries. Use simple ground fascias at 3, 5 and 9. The painted BAR fascia at 7 is generic.

## 7. Night and hours

Night check: no night photo (indexed views showed temporary street illuminations and the source images returned HTTP 403), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | Court stairs at 3 and 5 | warm cream | all night | segmented kit_crown_band |
| lobby | No. 7's west-side BAR display | warm white | dusk to closing | one kit_shopfront with closing kit_lobby |

By day and in rain: Late light warms 3's exposed west party wall. Wet setts pick up the display at 7's west-side bar.

## 8. Detail level and budget

L2 triangle budget 2550. The phase 2 plan estimates 2519 triangles.
The base allowance covers the signed shell, cornices, string courses,
segmented stair glass, the single warm display and painted fascia lettering.

python3 -I tools/facade_budget.py tenement_window:20 casement_dressed:93 panes:66 balcony_run:9 shopfront:18 gateway:4 shade:24 --base=415 --budget=2550

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | pitched and shallow-roof shells | eaves in the volumes table | street and yard wings | M_STONE plaster and brick | Distinct heights and outline per house |
| roofs | ridges, hips and prominent chimney masses | heights in the volumes table | street crowns and wings | M_STONE grey zinc | Open yards and roof colour |
| upper faces | kit_rhythm, kit_casements, kit_tenement_window and kit_balcony_run | per street rhythm | public faces | M_STONE and M_PANE | Plaster axes and iron balconies |
| yard faces | kit_panes and kit_shade | simple punched panes in the wings | court and back | M_PANE | Deep open yards |
| ground shops | kit_gateway, kit_shopfront and kit_lobby | one ground storey | street and court access | M_STONE, M_PANE and M_PAVILION | Recessed gateways and shop openings |
| stair lights | segmented kit_crown_band | short vertical stacks | entrance bays | M_PAVILION | Warm light after closing |
