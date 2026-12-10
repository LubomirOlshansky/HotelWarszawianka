# Ząbkowska 28 and 30 · Markowska 13

## 1. Identity

A grey five-level tenement and a longer salmon-plaster neighbour lead into the
white 2024 corner building. The dark granite-coloured shop base turns onto Markowska.
A set-back grey-white top and the enclosed court distinguish the new wing from the two
older street fronts.

[No. 28 conservation and storey count](https://www.twoja-praga.pl/praga/ulice/4794.html)
[Completed 2024 corner and court photos](https://investmap.pl/nowe-mieszkania-tbs-na-pradze-polnoc-maja-juz-swoich-lokatorow-zdjecia.a310158)
[Developer’s connected C and L wings](https://www.tbswp.pl/node/256)

## 2. Massing

3D check: refs/zabkowska_east/3dtiles/zabkowska_east_h135.png 2026-12-04, with refs/zabkowska_east/3dtiles/additional/zabkowska_east_top.png

Map survey: `python3 -I tools/massing_parts.py 1287,-2220,1360,-2158 --heights`.
h000, h045, h090, h180, h225 and h270 show the older 28 and 30 roofs and the predecessor site behind them. The 2026 street photos show the completed Markowska 13.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 28 street range (1295, -2196) | h 17.5 m, LoD2, 14 corners, 278 m² | Ground plus four upper floors in h148. Grey-brown plaster and shallow dark zinc pitches in the east top and h180 | fixed: 17.7 m eave and 20.9 m ridge on the observed five-level street body |
| 28 narrow court wing (1310, -2186) | h 10.9 m, LoD2, 129 m² | Short, lower roof under 28 in the east top, partially screened by the court tree | differs: retain 11.3 m eave and 1.8 m rise as supported by the east overhead and survey |
| 30 front house (1314, -2206) | h 17.5 m, LoD2, 7 corners, 415 m² | Five levels in h155, salmon plaster and vertical balcony stacks. Shallow grey roof with raised chimney groups in the east top | fixed: keep distinct 17.6 m body, low 19 m ridge and short rear shoulder |
| 30 low link (1312, -2195) | h 4.3 m, LoD2, 50 m² | Low mapped link at the court mouth under the taller shell. Interior partly screened | differs: render a separate 3.8 m link below the courtyard eave |
| Markowska 13 whole address (1334, -2187) | h 24.1 m, 26 corners, 2639 m². LoD2 includes predecessor sheds | The east imagery captures the earlier parcel with its older rear wings. The 2026 street photos show the completed six-level corner | fixed: replace the obsolete LoD2 runs and split the current outline into its main L and the reconstructed rear |
| New L on both streets | East and north edges of the 13902 outline | Four upper rows below the top row above the dark base, narrow chamfer, outdoor setback across parts of the top | fixed: 3.5 m shop base, wall to 17.0 m, inset top to 20.2 m, matte grey flat roof |
| Reconstructed C and court link | Rear/west branches of the current outline, LoD2 roof band 20–22 m near (1329, -2185) | Earlier east imagery shows slate and brick in the predecessor court. Published courtyard photos and the developer plan show the later linkage | fixed: lower rear branch and short linking cross range, 16.2–18.0 m wall and shallow grey crowns |
| Low west yard property (1319, -2165) | h 7.6 m, LoD2, 178 m² | Low roof west of the new range, beyond the inner court; independent OSM ring | not ours: preserve the mapped outbuilding off the street parcel |

## 3. Facade

Read public fronts west to east, with returns away from the junction.
Street reference: refs/zabkowska_east/streetview/ and refs/zabkowska_east/photos/
The rhythms use one entry per opening or blind stair position. Read the upper storeys separately
from shop and passage openings. Trees and changes in setback hide some end bays.

| street face | upper rows | kit_rhythm | ground and accents |
| --- | --- | --- | --- |
| 28 | 4 | [1.05, 1, 1.3, 1, 1.15, 1.3, 0.95] | Grey cornice, a central iron balcony stack and dark street shops. |
| 30 | 4 | [1.25, 0.9, 1, 1.05, 1.25, 1, 1, 1.25, 1, 0.95, 1.15, 1.2] | Salmon plaster and iron balconies grouped in stacks in the August 2026 view. |
| 13 Ząbkowska and chamfer | 5 | [1, 1.18, 1.05, 1, 1.15, 1.1] and [1] | Black frames over the granite-coloured plinth and one narrow corner stack. |
| 13 Markowska return | 5 | [1.1, 1, 1.05, 1, 1.16, 1.5, 1, 1.05, 1, 1, 1.18, 1.5, 1, 1, 1.15, 1, 1.1] | Two broad dark loggia stacks. The fifth window row sits on the inset top storey. |

## 4. Roof

The east top and h135/h180 give 28 and 30 separate grey roof slopes. The imagery predates the completed Markowska 13. The June and August 2026 street views establish its flat parapet and slight top setback. The current rear and plant are still inferred from the 2024 completion references and the mapped outline. Keep the 352 m² court clear.

## 5. Colour and material

Walls #b4aa96 at 28, #c3a38e at 30 and #cbc9c3 at 13. Accent #6d6256
for brick and older ironwork, #555657 for the slate/granite shop base at 13. Window frames
#e7e2d6 on the older pair and #43494c on the new wing. Roof #60616a at 28, #66666b at
30 and #777b7e at 13.
Use shared M_STONE for the mass and M_PANE for ordinary glazing. The warm shop display uses the closing M_PANE mode from kit_lobby.

## 6. Ground

The yard finder detects the enclosed 352 m² new court. Plan a kit_gateway at the
Markowska passage shown in the city reference and on the separate entrance at the older
fronts where the photos confirm access. Shops stay as kit_shopfront in five new units and
the irregular old shop openings. Keep the court floor and the low west outbuilding clear
of the new mass.
Use generic Polish shop labels with English glosses in the data if signs are needed in phase 2.

## 7. Night and hours

Night check: no night photo (the searched night views show the works or the older block west of Brzeska), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | Stair stack on the Markowska courtyard return | warm cream | all night | kit_stair_strip with glass_lantern |
| lobby | One new shop on the Markowska frontage | warm white | dusk to closing | closing kit_lobby in one kit_shopfront |

By day and in rain: The pale Markowska return reflects the low eastern sky while the old shop bases stay dark. Wet paving reflects the warm shop glass at the corner.

## 8. Detail level and budget

L2 triangle budget 2800. Phase 2 pre-build estimate 2756 triangles within the fixed phase 1 cap.
Use dress on street-level and identity bays, plain casements on repeated upper axes, and panes
on the rear. The massing allowance includes the dormers where visible, the fixed roof geometry and small light strips.

`python3 -I tools/facade_budget.py casement:128 casement_dressed:64 tenement_window:7 panes:75 balcony_run:15 loggia:8 shopfront:13 gateway:2 shade:19 stair_strip:2:5 chimney:7 --base=250 --budget=2800`

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| 28 and 30 | separate front shells and lower rear volumes | 17.6–20.9 m roofs and 3.8–13.1 m returns | western side of the corner site | M_STONE plaster and zinc | grey and salmon tenement roofs |
| Markowska L | dark plinth, chamfered white corners and stepped upper slab | 17.0 m eave and 20.2 m top | Markowska and Ząbkowska sides | M_STONE warm white and slate | taller modern corner edge |
| court C | lower rear shell and connecting ranges | 16.2–18 m walls | south and west of the court | M_STONE grey roof and plaster | enclosed yard |
| street bays | kit_rhythm, kit_casements, kit_tenement_window and kit_loggia | per street rhythm | public faces | M_PANE and M_STONE | plaster axes and dark recesses |
| entrances and night | kit_gateway, kit_shopfront, kit_stair_strip, kit_lobby | street level and upper stair bays | court access, corner shops | M_PANE (including the closing shop display) | warm occupied base |
