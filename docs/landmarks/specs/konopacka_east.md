# Konopacka east frontage north of Wileńska

## 1. Identity

The pale silver roof joins a steeper green corner roof above olive plaster. The two attic silhouettes are the strongest features on this side of Konopacka.

[Street and address photos](https://commons.wikimedia.org/wiki/Category:Konopacka_Street_in_Warsaw). Local source files are under
`refs/konopacka/photos/` and `refs/konopacka/streetview/`.

## 2. Massing

3D check: refs/konopacka/3dtiles/konopacka_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 1073,-2775,1142,-2694 --heights`.
Heights are above local grade. For flats start with the visible level count at
about 3.2 m per storey and allow the taller old ground floor where the street
view shows one. The zone owns the selected mapped outlines, plus any
LoD2 run centre in the court of the same plot. Map-edge walls end at z = −2775.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Courtyard block beyond the Konopacka frontage | (1127, -2752), h 27.4 m (LoD2), 15 corners, 15 x 34 m, 472 m2, roof bands 26 m | Long grey roof across the garden and side lane. | not ours: independent rear address |
| Rear apartment group toward Wileńska | (1128, -2717), h 27.4 m (LoD2), 7 corners, 19 x 13 m, 236 m2, roof bands 27 m | High dark roof east of the green range. | not ours: independent courtyard block |
| Silver-roofed range north of the green corner | (1091, -2731), h 20.8 m (LoD2), 16 corners, 18 x 21 m, 319 m2, roof bands 23, 24 m | Four full wall levels and a deep silvery attic above rose off-white plaster. | fixed: 17.9 m eave, 23 m main ridge |
| Silver attic street projections | Inside the mapped parent at (1091, -2731) | Small repeated projections and two short extensions break the silver roof. | fixed: keep the shallow silver dormer roofs and rear breaks |
| Green-roofed Konopacka corner and return | (1105, -2715), h 20.8 m (LoD2), 8 corners, 28 x 23 m, 521 m2, roof bands 24, 25 m | Four full wall levels under a steep green attic, with a short return behind the corner. | fixed: 17 m eave, 23.4 m main ridge |
| Green roof Wileńska return | Within the mapped parent at (1105, -2715) | The cross-arm carries its own green ridge and turns to follow Wileńska. | fixed: separate return ridge at 23.4 m |
| Green attic dormers | On both street slopes of the same parent | Cream dormer fronts and green caps interrupt the roof silhouette. | fixed: solid projections on both slopes |
| Inset garden strip | (1107, -2723), h 4.3 m (LoD2), 4 corners, 14 x 8 m, 118 m2, roof bands 0 m | Below the attic and entrance roof line. | not ours: separate garden parcel |
| Far yard block | (1139, -2756), h 4.3 m (LoD2), 8 corners, 27 x 17 m, 424 m2, roof bands 4 m | Low roof behind the outer Konopacka court. | not ours: separate service building beyond the street ranges |

## 3. Facade

The rendered elevations use the following street rhythms. The counts combine the
address photos, street panoramas and readable orbit faces. The widths
encode narrow and paired bays. A negative width carries plain wall.
The pale and green wings alternate narrow windows and wider balcony doors. Dormer caps retain their silver and green roofs, with dark attic glazing in cream frames. The most oblique return bays and the exact depth of the street lobbies are provisional.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| Silver range, Konopacka | [1, 1, 1, 1.25, 1, 1, 1] | 3 | Rose plaster, small balcony pairs and six attic axes. |
| Green range, Konopacka | [1, 1, 1, -0.72, 1, 1.2, 1, 1] | 3 | Pale green wall, attic rhythm and iron above the recessed door. |
| Green return | [1, 1, 1, 1.2, 1, 1] | 3 | Street-height return and a shorter attic row. |

Use simple casements for later infill, stone heads where the older photos
show them, and even bare panes only on the yard and rear. Shopfront signs
use generic or invented words. Use iron balcony runs where the photos show rails.

## 4. Roof

Read `refs/konopacka/3dtiles/konopacka_top.png` for the roof breaks and use the
ridges, roof colours and height steps in the massing and parts tables.
Keep the splits above the open courts. Use the roof silhouettes for
the shape and add the visible chimney clusters over the party walls in the facade pass.

## 5. Colour and material

The massing uses M_STONE with individual roof and plaster tones in the parts
table. The facade palette uses wall plaster `#bec4a6`, accent `#805345`
and frame `#f7f1de`. Keep the dark accent distinct at game-camera scale.
Use M_PANE for the occupied flats and M_PAVILION for the entry glow.

## 6. Ground

Use the visible recessed doors. The lower garden strip is separate from the corner block. Keep the right-of-way clear outside the entrances.

## 7. Night and hours

Night check: no night photo (the address searches yielded daylight photos and no usable night view of these elevations), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Recesses in the silver and green fronts and the Wileńska return | soft amber | dusk to dawn | kit_lobby |
| stairwells | Panes above the central green door | cream | evening, sparser late | kit_stair_strip |

By day and in rain: West sun reaches both fronts and turns the silver roof bright. Warm glass lights the vestibule area in rain above the cooler wet street.

## 8. Detail level and budget

L2 triangle budget 2375. The final ceiling is the budget set before Phase 1.
Pre-build estimate 2156 includes the facade and lights.

```sh
python3 -I tools/facade_budget.py casement_dressed:50 tenement_window:10 casement:20 balcony_run:16 panes:46 shopfront:2 shade:16 chimney:10 stair_strip:1:5 --base=640 --budget=2375
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| plot_1 | Closed wall shell with mansard roof | 17.9 m eave, 23 m ridge | Silver-roofed range north of the green corner | M_STONE #cbbab2, roof #a9afb6 | Four full wall levels and a deep silvery attic above rose off-white plaster. |
| plot_2 | Closed wall shell with mansard roof | 17 m eave, 23.4 m ridge | Green-roofed Konopacka corner and return | M_STONE #bec4a6, roof #3c7976 | Four full wall levels under a steep green attic, with a short return behind the corner. |
| street | kit_rhythm, kit_casements and kit_tenement_window | See the street schedule | Street faces | M_PANE and M_STONE | Different rhythms on the dressed and infill fronts |
| ground | kit_lobby and kit_stair_strip | Ground-floor openings | Silver and green fronts and the Wileńska return | M_STONE and M_PAVILION | Entries and retail glazing |
| rail | Open ironwork over kit_ledge with kit_shade | See the street schedule | Street faces | M_STONE dark accent | Paired and single iron stacks below the attic line |
