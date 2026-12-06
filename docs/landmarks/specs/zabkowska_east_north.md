# Ząbkowska 23/25 and the 17/19 court

## 1. Identity

The white Kolonia Ząbkowska street wall links a rounded Brzeska end to the curved
Markowska wing. Green roofs and square rooftop heads rise behind low reconstructed street
houses. Red-brick ends and separate roofs still mark the older court ranges.

[History and addresses of the Kolonia and the incorporated houses](https://www.twoja-praga.pl/praga/ulice/2611.html)
[Municipal renovation photo of the separate court buildings](https://investmap.pl/warszawa-kolejne-praskie-kamienice-do-remontu-teraz-czas-na-zabkowska.a313322)

## 2. Massing

3D check: refs/zabkowska_east/3dtiles/zabkowska_east_h000.png 2026-12-04, with refs/zabkowska_east/3dtiles/additional/zabkowska_east_top.png

Map survey: `python3 -I tools/massing_parts.py 1128,-2270,1243,-2190 --heights`.
h045, h090, h135, h180, h225 and h270 distinguish the historic pairs, roof ends and court links.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 23/25 whole outline (1231, -2226) | h 24.1 m, LoD2, 78 corners, 2710 m² | The street part folds back at both ends. Large open court behind and distinct western rear wing | fixed: build the ranges and breaks below on the mapped parcel |
| Brzeska corner and west yard return | West end of the main outline, lower roof band around 20 m | Ground plus five residential levels at the rounded end, near-white wall, green hips. Return runs about 33 m back | fixed: 17.5–18.0 m eaves, 20–22 m green ridges and a rounded prow capped at 20.45 m |
| West rear cross range | Turn in main footprint around (1155, -2217) | White wing with a low green hip and two squared rooftop shoulders above the court | fixed: 18.0 m eave, 22.1 m ridge and dark flat heads |
| Three main street sections | Long 12–15 m-deep strip of the main outline | Green roof in long pitches with pronounced divisions. Street face reads six to seven levels overall, some behind projecting white upper sections | fixed: stepped 19.5, 21.5 and 22.3 m eaves, with 23.2–26.5 m broken green slopes |
| Low house fronts and undercut | Included in the main OSM outline | Pale reconstructed two-level fronts with a green-grey pitched strip. White flats sit back above the roof on the east house | fixed: low frontage volumes at 4.7 m plus roof. Recessed band up to 11.2 m, with projecting upper storeys above |
| Markowska curve and tail | Bent east end of main footprint | Tall white wing turns toward Markowska with shallow green hips and squared plant heads. The yard opens behind its curved section | fixed: segmented plan with 21.5–22.3 m eaves and ridges to 26.1 m |
| 17 rear house (1203, -2234) | h 14.2 m, LoD2, 318 m² | Lower, four-level historic range. Grey shallow roof and weathered brick surfaces | fixed: 15.8 m eave and 19 m ridge from the height bands and the oblique view |
| 19 rear house (1218, -2243) | h 17.5 m, LoD2, 280 m² | Four to five levels, grey roof with red brick party ends visible above the trees | fixed: 17.2 m eave and 20.2 m ridge |
| Eastern court range (1238, -2244) | h 17.5 m, LoD2, 284 m² | White higher court range with a green roof on the east side of the grey pair | fixed: 19.1 m eave and 23 m green ridge |
| Court link (1241, -2231) | h 17.5 m, LoD2, 88 m² | Narrow green roof joins the modern court range and the street building | fixed: keep the 18.5 m eave and the green ridge at 21.4 m |
| Detached back range (1213, -2269) | h 17.5 m, LoD2, 529 m² | Separate grey roof beyond the second yard, with its own Markowska approach | not ours: rear Markowska parcel |
| Telecom block (1137, -2226) | h 10.9 m, LoD2, 729 m² | Dark flat roofs beyond the west garden | not ours: Brzeska 24 |
| Telecom yard shed (1129, -2263) | h 4.3 m, LoD2, 133 m² | Low service roof north-west of the new site | not ours: Brzeska 24 yard |
| Works and garden east of Markowska | Plac Konesera and the mapped Ząbkowska 27 works are east of the street edge | Brick works and perimeter garden stand beyond the intersection | not ours: the Koneser parcel across Markowska |

## 3. Facade

Read public fronts west to east, with returns away from the junction.
Street reference: refs/zabkowska_east/streetview/ and refs/zabkowska_east/photos/
The rhythms use one entry per opening or blind stair position. Read the upper storeys separately
from shop and passage openings. Trees and changes in setback hide some end bays. The highest rows at the west and above the east insert use shallow panes.

| street face | upper rows | kit_rhythm | ground and accents |
| --- | --- | --- | --- |
| Brzeska return | 5 | [1.3, 1, 0.9, 1.2, 1, 1.1, 1.5] | Plain side casements with the photographed plated base. |
| Rounded Brzeska prow | 5 | [1] | Five curved-corner balcony slabs seen in street view h320. |
| Ząbkowska west | 5 | [1.7, 1, 1.05, 1, 0.85, 1.1, 1, 1.25, 1, 1.7] | Grey-white wall, recessed green ground shops and one warm display. |
| Ząbkowska middle west | 5 | [1.4, 1, 1.1, 0.9, 1.15, 1, 1.1, 1.2, 1.45] | Wide outer bays and a ground passage. |
| Overhang and recessed wall | 5 | [1.4, 1, 1.1, 1, 0.95, 1, -0.8, 1, 1.2, 1, 1.35] | Recessed tan middle rows, projecting white rows and an attic band, with one blind bay. |
| Rebuilt low fronts | 1 plus roof | [1.04, 1, 1.07, 0.9, 1.1, -1.08] and [1.2, 1, 0.9, 1, 1.25] | Green frames and stone heads on the two street inserts visible in h325. |
| Ząbkowska east | 5–6 | [1.45, 1, 0.95, 1.2, 1, 0.9, 1.1, 1.2] and [1.2, 1, 1.3] | Dark recessed balcony stacks beside the low restored fronts. |
| Markowska face and return | 6 | [1.1, 1, 1.15, 1.3] and [1.4, 1, 1.15, 0.9, 1, 1.15, 1, 1.1] | Twelve axes in the street and garden views, with balconies on the taller near end. |

## 4. Roof

The full east top and seven orbits show the green mansards with dormers and square stair heads. The pale rounded Brzeska prow sits lower than the stepped street runs. Two historic grey roofs meet the two green modern court roofs. The low restored house inserts have green-grey caps.

## 5. Colour and material

Wall #d2cdc1 on flats and #c1b7a4 at the low fronts. Accent #9b6752 on the exposed
court brick and #657761 on green-painted doors. Window frames #eeeae0. Roofs #698979
on the Kolonia, #60616a on the older court, and #73847b on the low houses.
Use shared M_STONE for the mass and M_PANE for ordinary glazing. The warm shop display uses the closing M_PANE mode from kit_lobby.

## 6. Ground

Keep the 1,601 m² open north court and the two smaller rear pockets clear. The
yard finder was run using a projection of the baked building and road footprints because
Overpass refused the raw download. It locates yard gaps, and the photos locate the street
passages. Use kit_gateway at the west public entrance and the photographed recessed court
access. Green-lit doors and the museum entry are phase 2 shopfront-scale pieces.
Use generic Polish shop labels with English glosses in the data if signs are needed in phase 2.

## 7. Night and hours

Night check: no night photo (the searched night views show the works or the older block west of Brzeska), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | Main court stairs and the Markowska end | warm cream | all night | kit_stair_strip with glass_lantern |
| lobby | One Ząbkowska west display | warm amber | dusk to closing | closing kit_lobby in one kit_shopfront |

By day and in rain: South-facing white plaster catches the low sun along the long green crown. Wet setts pick up amber light at the west entrance.

## 8. Detail level and budget

L2 triangle budget 3000. Phase 2 pre-build estimate 2986 triangles within the fixed phase 1 cap.
Use dress on street-level and identity bays, plain casements on repeated upper axes, and panes
on the rear. The massing allowance includes the dormers where visible, the fixed roof geometry and small light strips.

`python3 -I tools/facade_budget.py casement:266 casement_dressed:12 tenement_window:5 loggia:17 balcony_run:8 panes:28 shopfront:8 gateway:2 shade:16 stair_strip:2:5 --base=600 --budget=3000`

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street ranges | stepped plaster ranges, hips, curved end and rooftop boxes | 17–26.5 m | main north outline | M_STONE plaster and green roof | tall street wall with stepped roof |
| low fronts | short gabled entrance ranges | 4.7 m eaves | two street inserts | M_STONE pale plaster and green-grey roof | two-level historic scale |
| court ranges | separate hip roofs and lower link | 15.8–23 m | north of main range | M_STONE brick and slate | open north court and darker rear ends |
| street fronts | kit_rhythm, kit_casements, kit_tenement_window, kit_balcony_run | per street rhythm | street and returns | M_STONE and M_PANE | windows, bars and balcony stacks |
| ground and night | kit_gateway, kit_shopfront, kit_stair_strip, kit_lobby | ground level, stair stacks | public street, passage and court | M_PANE (including the closing shop display) | occupied base and quiet court light |
