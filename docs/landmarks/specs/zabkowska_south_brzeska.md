# Ząbkowska 12 and 14, and Brzeska 29/31 · South Brzeska

## 1. Identity

The dark-roofed Jurman house at 12 overlooks the parking gap, the historic shop front at 14 stays low, and the pale corner house wraps toward Brzeska. The taller building behind 14 belongs to the modern redevelopment.

[No. 12 yard photographs](https://czmurek.com/kamienica-zabkowska-12/) · [Separate rear development at no. 14](https://www.renobud.biz/zabkowska-14/)

## 2. Massing

3D check: refs/zabkowska_west/3dtiles/zabkowska_west_top.png 2026-12-04

Map survey command: python3 -I tools/massing_parts.py 1062,-2130,1170,-2050 --heights.
Use parcel edges from the map. Residential estimates use about 3.2 m per
level, adjusted for the observed eaves and tall shop bases.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 14 modern rear housing (1122, -2095) | h 24.1 m (OSM tag only), 16 corners, 42 x 20 m, 674 m2 | Pale modern block and flat white terraces behind the historic frontage | not ours: modern housing behind the old street house |
| 12 street range (1089, -2099) | h 17.5 m (LoD2), 24 corners, 35 x 20 m, 479 m2 | Four tall levels under charcoal pitch, open gap west to car park | fixed: eave 15.6 m, ridge 18.2 m |
| Brzeska 29/31 corner (1136, -2121) | h 17.5 m (LoD2), 22 corners, 33 x 29 m, 568 m2 | Five-level corner with rounded shoulder and dark roof | fixed: eave 16.2 m, roof to 19 m |
| Brzeska 29/31 return (1153, -2105) | h 17.5 m (LoD2), 8 corners, 17 x 14 m, 231 m2 | Continuation down Brzeska with the same grey roof | match: eave 16.2 m |
| 12 east yard wing (1110, -2080) | h 14.2 m (LoD2), 11 corners, 34 x 12 m, 294 m2 | Dark grey narrow wing behind the street house | fixed: eave 12.8 m, ridge 15.05 m |
| 12 transverse yard wing (1100, -2062) | h 10.9 m (LoD2), 4 corners, 24 x 13 m, 299 m2 | Low dark rear range with exposed brick | fixed: eave 8.6 m, ridge 10.5 m |
| Car park west border (1068, -2079) | h 4.3 m (LoD2), 6 corners, 24 x 3 m, 62 m2 | Narrow low car-park structure | not ours: parking boundary |
| Market access side (1076, -2066) | h 4.3 m (OSM tag only), 6 corners, 27 x 6 m, 144 m2 | Low element beside the parking area | not ours: outside 12's yard wings |
| 14 historic street house (1108, -2117) | h 4.3 m (LoD2), 9 corners, 20 x 12 m, 241 m2 | One shop level under a pale low roof with attic | fixed: eave 4.4 m, blue-grey ridge 6.6 m |
| Market-side strip (1124, -2062) | h 4.3 m (LoD2), 10 corners, 55 x 5 m, 251 m2 | Long low structure behind the houses | not ours: bazaar side |
| Small yard structure (1139, -2091) | h 4.3 m (OSM tag only), 6 corners, 5 x 5 m, 26 m2 | Detached low shelter in the corner lot | not ours: separate rear-yard element |
| Low Brzeska rear range (1158, -2080) | h 4.3 m (LoD2), 8 corners, 28 x 5 m, 117 m2 | Low roof beyond the corner building | not ours: beyond the return |
| Across Ząbkowska (1064, -2122) | h 3.5 m (LoD2), 4 corners, 4 x 3 m, 13 m2 | Small fixture near the north-side house | not ours: across the road |
| Car park fixture (1066, -2086) | h 3.5 m (LoD2), 4 corners, 8 x 2 m, 19 m2 | Small independent ground-level part | not ours: independent car park structure |
| 12 open yard | Three mapped ranges open on west | Trees and paving within the U | match: retain the yard and its opening |

## 3. Facade

Read Ząbkowska west to east and Brzeska from the junction along each return.
The Mapillary photo log is refs/zabkowska_west/photos/SOURCES.md. The
near-square 3D views h135, h180 and h225 were used to count upper openings and
separate them from ground-floor shops. The farthest return axes are read
at an angle.

| street face | upper rows | kit_rhythm | ground and accents |
| --- | --- | --- | --- |
| 12 | 4 | [1.07, 0.92, 0.98, 1.12, 0.91, 1.04, 1.3, 0.96, 1, 1.03, 0.91, 1.09, 0.95] | Three tall residential rows and a shallow attic row, a stone arch near the middle. |
| 14 | 0 | [1.28, 0.87, 1.04, -0.82, 1.08, 1.25] | Five wide retail and door openings divided by masonry below blue zinc. |
| 29/31, Ząbkowska | 4 | [1.12, 0.87, 1, 1.14, 0.91, 1, 0.88, 1.13] | Paired black balcony stacks and narrow shop openings before the turn. |
| 29/31, chamfer | 4 | [1] | Narrow windows on the bevel. |
| 29/31, Brzeska | 4 | [1.08, 0.9, 1.1, 0.94, 1.08, 0.93, -0.64, 1.05, 0.91, 1.04] | Junction shops give way to simple residential doors and paired casements. |

Use the group's deepest heads at 12 and smaller attic windows under the eave. Put iron stacks at the corner and plain windows around the low chamfer. No. 14's frontage is ground level under the zinc pitch.

Use kit_tenement_window HOOD or LINTEL on the photographed stone heads,
cross-bar kit_casements elsewhere, and kit_shade under the cornices and
balcony slabs. Plain kit_panes face the courts.

## 4. Roof

Read zabkowska_west_top.png and the eight orbits. The dark front ridge and roof of the east yard wing of 12 sit above the weathered transverse range. At 14 a single low blue-grey ridge covers the old frontage. Charcoal pitches share an angled ridge turning at the chamfer of Brzeska. The flat white roofs behind 14 belong to the modern development.

Keep two major stacks on no. 12's street ridge and one on the east wing, and two along the corner ridge of 29/31. Leave 14's low ridge simple until the attic is reviewed.

## 5. Colour and material

Plaster #c0b5a4 at 12, #ccc2ae at 14 and #c8c4b4 at 29/31. Exposed brick accent #906e60 in the yard. Cream frames #ede5d7 and dark grey-brown shop frames #514942. Charcoal roof #555962 and pale blue zinc #8396aa at 14. Plaster, brick and zinc use M_STONE, glazing uses M_PANE and lit entrance glass uses M_PAVILION.

## 6. Ground

Keep the west parking gap and the open U-shaped yard at 12. Fit kit_gateway in 12's front and recess the passage beside the shop openings at 14. Keep Brzeska's return sidewalk clear. Use a generic painted SKLEP fascia at 14. Keep the brick party wall at 12 free of windows.

## 7. Night and hours

Night check: no night photo (indexed views showed temporary street illuminations and the source images returned HTTP 403), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | 12's yard entrance and the Brzeska return stair | warm cream | all night | segmented kit_crown_band |
| lobby | No. 14's SKLEP display | warm white | dusk to closing | one kit_shopfront with closing kit_lobby |

By day and in rain: West light reaches the brick at the parking gap and the plaster over Brzeska. Wet setts pick up the display by 14's low shop range.

## 8. Detail level and budget

L2 triangle budget 2750. The phase 2 plan estimates 2696 triangles.
The base allowance covers the signed shell, cornices, string courses,
segmented stair glass, the single warm display and painted fascia lettering.

python3 -I tools/facade_budget.py tenement_window:18 casement_dressed:106 panes:66 balcony_run:10 shopfront:16 gateway:3 shade:23 --base=490 --budget=2750

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | pitched and shallow-roof shells | eaves in the volumes table | street and yard wings | M_STONE plaster and brick | Distinct heights and outline per house |
| roofs | ridges, hips and prominent chimney masses | heights in the volumes table | street crowns and wings | M_STONE grey zinc | Open yards and roof colour |
| upper faces | kit_rhythm, kit_casements, kit_tenement_window and kit_balcony_run | per street rhythm | public faces | M_STONE and M_PANE | Plaster axes and iron balconies |
| yard faces | kit_panes and kit_shade | simple punched panes in the wings | court and back | M_PANE | Deep open yards |
| ground shops | kit_gateway, kit_shopfront and kit_lobby | one ground storey | street and court access | M_STONE, M_PANE and M_PAVILION | Recessed gateways and shop openings |
| stair lights | segmented kit_crown_band | short vertical stacks | entrance bays | M_PAVILION | Warm light after closing |
