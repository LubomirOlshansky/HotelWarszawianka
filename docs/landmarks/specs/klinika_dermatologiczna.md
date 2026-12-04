# Klinika Dermatologiczna WUM

## 1. Identity

The former dermatology pavilion at Koszykowa 82A has a long pale street elevation, a central pediment over the recessed arch, and a west wing that angles toward Oczki. A rounded court pavilion and a smaller service bay project from the back. [National heritage inventory](https://zabytek.pl/pl/obiekty/g-253604), [owner's photos and roof plan](https://bip.wum.edu.pl/attachments/6625/download/Dokumentacja%2520fotograficzna%252C%2520rzuty%2520Koszykowa%252082a)

## 2. Massing

3D check: refs/klinika_dermatologiczna/3dtiles/klinika_dermatologiczna_top.png 2026-12-01

The line follows the lane's reference date. A December 4 capture retrieved the terrain and no usable building detail. Use GUGiK's roof geometry and the WUM roof plan with the street photos. Map survey: `python3 -I tools/massing_parts.py -1785,1085,-1585,1215 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Koszykowa street range | Named 52-corner outline at −1693, 1153, 2392 m², tag 7.6 m. 119 m on the street axis, about 15 m deep | Tiles unresolved. Two tall storeys over a raised basement and partial attic. Street photos show a charcoal roof and central pediment. The measured long hip has a shallow east court pitch | fixed: 10 m eaves and 12.9 m ridge with a crossing front gable |
| Angled west return | Same outline, outer arm turns toward Oczki | Tiles unresolved. Owner's roof plan and LoD2 show the silhouette of a pitched elbow with a shallow west edge | fixed: two-storey west return, hip at about 12.7 m |
| Low northwest annex | Same ring, toward yard side of west return, LoD2 about 6 m | Tiles unresolved. Low skewed extension continues past the elbow | fixed: about 6 m, with a separate low grey lid |
| Rounded north pavilion | Same ring, central rear projection, about 15.5 × 13 m | Tiles unresolved. Owner's plan shows a rounded end and a short ridge, LoD2 rises to 9.7 m | fixed: rounded wing at 7 m eaves under its own hip |
| East service wing and narrow link | Same ring, 8 × 7 m end plus a 3.7 × 6.5 m link | Tiles unresolved. Survey and roof plan give a small hip and lower connecting run | fixed: hip to 7.1 m and link to 6 m |
| Upper east roof upstand | LoD2 only, about 1.8 × 3.2 m in plan | Tiles unresolved. A single large cap rises from the shallow east court pitch | fixed: raised volume to 13.95 m |
| East corner range at −1590, 1137 | OSM 20.8 m, LoD2 roofs at 13 and 23–24 m | Tiles unresolved. Taller long corner building in street photos east of the pavilion | not ours: separate Koszykowa and Oczki block |
| Oczki 3 at −1671, 1123 | 643 m², OSM 10.9 m, LoD2 15–16 m | Tiles unresolved. The owner's plans identify a separate long, pitched street building across the yard | not ours: independent Oczki 3 building |
| Part at −1741, 1111 | 208 m², LoD2 about 11–12 m | Tiles unresolved. Separate small pitched building northwest | not ours: outside the clinic grounds |
| Part at −1691, 1091 | 836 m², OSM 8 m, LoD2 6–7 m | Tiles unresolved. Separate range north of Oczki | not ours: across Oczki |
| Filtry service house at −1663, 1208 | 263 m², LoD2 about 8 m | Tiles unresolved. Small freestanding roof south of Koszykowa | not ours: within the existing Filtry model |
| Part at −1649, 1132 | 99 m², LoD2 roof about 5 m | Tiles unresolved. Detached yard building | not ours: north of east wing |
| Part at −1668, 1134 | 35 m², OSM 4 m, separate mapped pad | Tiles unresolved. Independent small court structure | not ours: unconnected to the rounded pavilion |
| Part at −1725, 1107 | 97 m², LoD2 about 4 m | Tiles unresolved. Detached low roof northwest | not ours: beyond the west annex |
| South school and west hospital | LoD2 centres −1592, 1226 and −1791, 1066, beyond the survey box | Tiles unresolved. Higher surrounding roofs seen in open data | not ours: separate university and hospital blocks |

## 3. Facade

The square-on Koszykowa photograph (`photos/fotopolska_koszykowa.jpg`) shows five centre bays, two boarded upper openings west of a broad central sash, pilasters, and the sealed arch below. Use `[1, 1, 1.35, 1, 1]` in the centre. The oblique Mapillary sequence shows the flanking sections stepping back. Split each provisional fourteen-bay wing into a nine-bay recessed run and a short five-bay end. West-to-east ranges use `[1.2, 1, 1, 1, 1.1]`, `[1.12, 1, 1, 1, 1, 1, 1, 1, 1.12]`, the centre, the same nine-bay rhythm, and `[1.1, 1, 1, 1, 1.2]`. Oblique views leave end bays uncertain. Use tall T-bar upper sashes, stone heads and iron bars on the lower windows, and neutral-brown boards at the centre. The angled west side uses `[1, 1.25, 1.4, 1.25, 1]` with simpler returns. The small west entry has a compact dark iron guard. Smaller punched windows follow the rounded pavilion, annex and court ranges.

## 4. Roof

Use the WUM roof plan and GUGiK survey for the long 21° main hip, the shallow east slope toward the court, the roof crossing at the front pediment and the bent western hip. The low curved pavilion has its own ridge, and the east service wing has a compact hip separated by a low link. The Koszykowa photograph shows dark grey standing seams and pale chimney stacks. The signed roof retains its measured east upstand. Smaller chimney positions need a readable aerial view.

## 5. Colour and material

Wall weathered warm limestone-grey `#c4bfb0`, accent darker sill and plinth stone `#858173`, window frames cream-white `#efebe0`. The roof is charcoal zinc `#535b61`. Use M_STONE for plaster, roof and buff plaster heads, M_PANE for sashes, and matte brown on boarded openings.

## 6. Ground

The central arch sits just behind the Koszykowa footway. Keep both the footway and the canopy-free court clear. Use an unlit house-number plaque and a closed boarded arch as in the photographs. Collide the outline around the west bend and both rear projections.

## 7. Night and hours

Night check: no night photo (address, Polish night and illumination searches found daylight street photographs), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | public_dark only, to match the closed pavilion and boarded entrance |

By day and in rain: Low sun brings out the pediment and worn south-facing plaster. The wet pavement reflects the existing street lamps. The boarded arch stays dark.

## 8. Detail level and budget

L2 triangle budget 2200, set from the pre-build estimate of 2012. Phase 1 uses the top and orbit views, followed in phase 2 by street-distance and night closeups.

```sh
python3 -I tools/facade_budget.py tenement_window:56 casement_dressed:28 panes:48 shade:12 gateway:3 chimney:10 --base=280 --budget=2200
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street mass | long hipped bar and cross gable | 119 × 15 m, ridge 12.9 m | Koszykowa | M_STONE | Low, continuous frontage and triangular centre |
| west return | angled wing and shallow annex | about 29 m depth, ridges 12.7 m and 6 m | towards Oczki | M_STONE | Bent western silhouette |
| rounded pavilion | angled hip over rounded plan | 15.5 × 13 m, ridge 9.7 m | centre of court face | M_STONE | Rounded north projection |
| service wing | compact hip and narrow link | 8 × 7 m, ridge 7.1 m | northeast | M_STONE | Separate small roof beyond the bar |
| roof upstand | box | 1.8 × 3.2 m, top 13.95 m | east court pitch | M_STONE | Large pale roof volume |
| dress | kit_casement, kit_door, kit_gateway and kit_lesenes | two main window rows and central arch | Koszykowa and west return | M_STONE, M_PANE | Tall windows, closed boarded arch and worn stone detail |
