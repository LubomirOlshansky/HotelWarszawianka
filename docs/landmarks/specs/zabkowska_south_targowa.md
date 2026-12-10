# Ząbkowska 4 and 6 · South Targowa

## 1. Identity

The grey-plaster house at 4 meets no. 6's bright zinc roof and blind brick end wall. Two separate light courts read from above. The existing Ząbkowska 2 model completes the corner at Targowa.

[Conservation account of no. 2](https://test.ewarszawa.pl/news-news-6077-kamienica_przy_zabkowskiej_2_zostala_zabytkiem_ma_ciekawa_historie_ktora_przypominamy)

## 2. Massing

3D check: refs/zabkowska_west/3dtiles/zabkowska_west_top.png 2026-12-04

Map survey command: python3 -I tools/massing_parts.py 943,-2071,1044,-1987 --heights.
Use parcel edges from the map. Residential estimates use about 3.2 m per
level, adjusted for the observed eaves and tall shop bases.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 6 side and back ranges (1032, -2050) | h 20.8 m (LoD2), 22 corners, 23 x 22 m, 321 m2 | Zinc roof wraps three sides of a narrow deep inner court | fixed: open court, eave 17.1 m, ridge about 20 m |
| 4 roof ring and court (1008, -2050) | h 17.5 m (LoD2), 19 corners, 34 x 26 m, 867 m2 | Tall plaster front and dark pitches around a small rectangular well | fixed: open 13 × 11 m court, eave 17.3 m, ridge 20.2 m |
| Rear annex behind 2 and 4 (1009, -2015) | h 17.5 m (LoD2), 16 corners, 36 x 7 m, 244 m2 | Independent roof and rear connection on museum side | not ours: keep the last range as it is |
| 6 street range (1024, -2060) | h 17.5 m (LoD2), 23 corners, 16 x 24 m, 312 m2 | Five levels, bright zinc roof and bare east brick flank | fixed: eave 17.1 m, ridge 20.2 m |
| 2 corner range and wings, existing photo front (982, -2018) | h 17.5 m (LoD2), 8 corners, 32 x 41 m, 1206 m2 | Five levels, two street faces and an open rectangular court | not ours: pf_b12639 already owns the corner house and its roof |
| Targowa 62 (949, -2069) | h 14.2 m (LoD2), 20 corners, 58 x 34 m, 1844 m2 | Zinc-roof block across the street at the garden | not ours: opposite parcel |
| South rear block (1022, -2006) | h 10.9 m (OSM tag only), 6 corners, 39 x 11 m, 358 m2 | Separate low strip behind the street courts | not ours: rear parcel |
| Targowa 56 (989, -2001) | h 10.9 m (LoD2), 16 corners, 30 x 18 m, 376 m2 | Lower museum-side range beside the corner house | not ours: Targowa museum-side building |
| Museum-side yard service piece (1010, -1988) | h 4.3 m (LoD2), 7 corners, 7 x 7 m, 49 m2 | Tiny low roof behind the street parcel | not ours: separate rear service lot |
| Bazaar-side low structure (1036, -1989) | h 4.3 m (LoD2), 4 corners, 12 x 6 m, 67 m2 | Low box between service road and stalls | not ours: bazaar side |
| 4 yard fixture (1011, -2037) | h 2.6 m (OSM tag only), 4 corners, 4 x 3 m, 12 m2 | Small element below the roofline | differs: keep the mapped low fixture |
| Existing no. 2 yard fixture (984, -2020) | h 2.6 m (LoD2), 4 corners, 5 x 3 m, 14 m2 | Small element below the roofline | not ours: separate no. 2 parcel |
| Vacant 8 and 10 plots | Frontage stops at 6; paths and parking to the east | Open parking and market access, exposed brick flank at 6 | match: keep open |

## 3. Facade

Read Ząbkowska west to east and Brzeska from the junction along each return.
The Mapillary photo log is refs/zabkowska_west/photos/SOURCES.md. The
near-square 3D views h090 and h135 were used to count upper openings and
separate them from ground-floor shops. The farthest return axes are read
at an angle.

| street face | upper rows | kit_rhythm | ground and accents |
| --- | --- | --- | --- |
| 4 | 4 | [1.15, 0.83, 0.98, 1.02, 1.2, 0.86, 0.93, 1.14, 0.9, 1.05] | Pale central bay and iron stacks, shop openings plus the court arch. |
| 6 | 4 | [1.14, 0.95, 0.98, 1.16, 0.95, 0.91, 1.06] | Narrow brown-grey front, two iron stacks, and dark brick on the blind east end. |

At 4, ornate pale heads and a pair of balcony stacks break up the broader front. At 6, tall windows and a warm grey-brown plaster face turn to the blind brick wall. Both courts get simple punched panes.

Use kit_tenement_window HOOD or LINTEL on the photographed stone heads,
cross-bar kit_casements elsewhere, and kit_shade under the cornices and
balcony slabs. Plain kit_panes face the courts.

## 4. Roof

Read zabkowska_west_top.png and the eight orbits. The dark grey roof ring at 4 sits beside the brighter zinc on no. 6's tight ring. Keep the distinct long street ridges and a few large chimney groups.

Keep three main chimney masses on each roof ring, clustered near the street ridge and at the rear. The exposed east gable at 6 stays uninterrupted.

## 5. Colour and material

Wall plaster #bdb6a7 at 4 and warm grey-brown #bba894 at 6. Muted brick accent #a47b69 and warm white frames #ebe6dc with ground shop timber #534841. Dark zinc-grey #62636b at 4 and pale zinc #8d97a3 at 6. Plaster, brick and zinc use M_STONE, glazing uses M_PANE and lit entrance glass uses M_PAVILION.

## 6. Ground

Keep two separate open light courts. No. 6's 171 m² court is detected directly. LoD2 roof cells recover the void lost in the full OSM ring at 4. Fit kit_gateway at each verified arch and leave the parking and bazaar access east of 6 clear. Use a generic painted CHLEB fascia on the single lit display at 4.

## 7. Night and hours

Night check: no night photo (indexed views showed temporary street illuminations and the source images returned HTTP 403), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | Court stairs at 4 and 6 | warm cream | all night | segmented kit_crown_band |
| lobby | No. 4's CHLEB display | warm white | dusk to closing | one kit_shopfront with closing kit_lobby |

By day and in rain: The upper street cornice warms in late light while the blind brick gable stays shaded. Wet setts pick up the display in front of 4's shop.

## 8. Detail level and budget

L2 triangle budget 2000. The phase 2 plan estimates 1736 triangles.
The base allowance covers the signed shell, cornices, string courses,
segmented stair glass, the single warm display and painted fascia lettering.

python3 -I tools/facade_budget.py tenement_window:18 casement_dressed:50 panes:74 balcony_run:8 shopfront:10 gateway:2 shade:17 --base=310 --budget=2000

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | pitched and shallow-roof shells | eaves in the volumes table | street and yard wings | M_STONE plaster and brick | Distinct heights and outline per house |
| roofs | ridges, hips and prominent chimney masses | heights in the volumes table | street crowns and wings | M_STONE grey zinc | Open yards and roof colour |
| upper faces | kit_rhythm, kit_casements, kit_tenement_window and kit_balcony_run | per street rhythm | public faces | M_STONE and M_PANE | Plaster axes and iron balconies |
| yard faces | kit_panes and kit_shade | simple punched panes in the wings | court and back | M_PANE | Deep open yards |
| ground shops | kit_gateway, kit_shopfront and kit_lobby | one ground storey | street and court access | M_STONE, M_PANE and M_PAVILION | Recessed gateways and shop openings |
| stair lights | segmented kit_crown_band | short vertical stacks | entrance bays | M_PAVILION | Warm light after closing |
