# 11 Listopada east frontage, 18–20

## 1. Identity

Five-storey fronts and slate-grey roofs line the east side of the tram corridor. The northwest side of the rails is a park. The southern building returns obliquely to Stalowa.

[Street and address photos](https://fotopolska.eu/Warszawa/u81785,ul_11_Listopada_.html). Local source files are under
`refs/listopada/photos/` and `refs/listopada/streetview/`.

## 2. Massing

3D check: refs/listopada/3dtiles/listopada_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 740,-2775,837,-2659 --heights`.
Heights are above local grade. For flats start with the visible level count at
about 3.2 m per storey and allow the taller old ground floor where the street
view shows one. The zone owns the selected mapped outlines, plus any
LoD2 run centre in the court of the same plot. Map-edge walls end at z = −2775.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Inżynierska courtyard upright | (818, -2662), h 20.8 m (LoD2), 9 corners, 12 x 7 m, 75 m2, roof bands 23, 25 m | Tall corner-side volume beside the shared court. | not ours: its LoD2 run continues into Inżynierska 10 |
| Part at 832, -2670 | (832, -2670), h 20.8 m (LoD2), 16 corners, 23 x 10 m, 156 m2, roof bands 16 m | Separate roof outside the surveyed street fronts. | not ours: an independent side-street parcel |
| Low Mała premises | (836, -2662), h 20.8 m (LoD2), 13 corners, 23 x 14 m, 295 m2, roof bands 11, 12 m | Short pale roof on the Mała side of the block. | not ours: independent Mała shell |
| Stalowa 1 | (798, -2706), h 17.5 m (LoD2), 25 corners, 20 x 33 m, 446 m2, roof bands 20, 21 m | Cream hip beyond the opposite curb. | not ours: the north Stalowa site owns the wedge |
| 11 Listopada 18 / Stalowa 3 | (818, -2728), h 17.5 m (LoD2), 28 corners, 24 x 38 m, 597 m2, roof bands 20, 21 m | Five levels on the west-facing bar. The corner returns to Stalowa beside a triangular green court. | fixed: 16.7 m eave, 19.3 m main ridge |
| Stalowa 3 street arm | Inside the mapped parent at (818, -2728) | A street-depth arm turns toward Stalowa and closes the south end of the garden. | fixed: a separate grey hip at 16.6 m eave |
| 11 Listopada 18A | (823, -2748), h 17.5 m (LoD2), 9 corners, 13 x 18 m, 230 m2, roof bands 20 m | Five levels in a separate shallow pitched bar on the same building line. | fixed: 16.5 m eave, 18.5 m main ridge |
| 11 Listopada 20 | (836, -2766), h 17.5 m (LoD2), 8 corners, 19 x 13 m, 228 m2, roof bands 19 m | Five levels divided from 18A by a slim gap. Dark roof on the nearly rectangular block at the map edge. | fixed: 16.1 m eave, 17.9 m main ridge, clipped at z = −2775 |
| Stalowa 2 / Inżynierska return | (799, -2669), h 14.2 m (LoD2), 34 corners, 47 x 15 m, 533 m2, roof bands 20 m | The rounded cream corner under a hipped roof. | not ours: existing inzynierska_east_listopada site owns this shell |
| West side of 11 Listopada | Green strip and park paths | Park and tram verge behind the western pavement. | not ours: no tenement volume in this stretch |
| 11 Listopada 22 onward | Main outline stands north of z = −2775 | The adjoining row continues past the edge. | not ours: beyond the playable map |

## 3. Facade

The rendered elevations use the following street rhythms. The counts combine the
address photos, street panoramas and readable orbit faces. The widths
encode narrow and paired bays. A negative width carries plain wall.
Use the paired sash and wide handrails visible from the park-side tram verge. The three stair positions are provisional where the foliage covers the doors. The 18 and Stalowa 3 fronts share the same early infill character.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| 11 Listopada 18 | [1.35, 1, 1, 1.35, 1, -0.72, 1, 1.35, 1, 1, 1.25] | 4 | Paired sash and linked iron runs. |
| Stalowa 3 junction end | [1, 0.86, 1] | 4 | Three axes in pale plaster, visible in orbit 045. |
| Stalowa 3 street | [1, 1.35, 1, 1, 1.35, 1, 1.12, 1] | 4 | Casements, two narrow iron stacks and a shop. |
| 11 Listopada 18A | [1, 1.35, 1, -0.8, 1, 1.35, 1] | 4 | Paired white sashes, iron rails and a dark plinth. |
| 11 Listopada 20 | [1.35, 1, 1, -0.8, 1.35, 1, 1] | 4 | Alternating balcony widths and paired windows. |

Use simple casements for later infill, stone heads where the older photos
show them, and even bare panes only on the yard and rear. Shopfront signs
use generic or invented words. Use iron balcony runs where the photos show rails.

## 4. Roof

Read `refs/listopada/3dtiles/listopada_top.png` for the roof breaks and use the
ridges, roof colours and height steps in the massing and parts tables.
Keep the splits above the open courts. Use the roof silhouettes for
the shape and add the visible chimney clusters over the party walls in the facade pass.

## 5. Colour and material

The massing uses M_STONE with individual roof and plaster tones in the parts
table. The facade palette uses wall plaster `#c7b8a0` on the park arm,
paler `#cfc6b4` at the Stalowa corner, accent `#695648`
and frame `#fcf5e2`. Keep the dark accent distinct at game-camera scale.
Use M_PANE for the occupied flats and M_PAVILION for the entry glow.

## 6. Ground

Keep the triangular garden void and the park-side pavement clear. The finder’s complete-yard filter stops at the map edge. The orbit shows court access through a break near the junction.

## 7. Night and hours

Night check: no night photo (the address searches yielded daylight photos and no usable night view of these elevations), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Doors at nos. 18, 18A and 20 | warm cream | dusk to dawn | kit_lobby |
| stairwells | Stair cores above the east-front entries | warm neutral | evening, sparser late | kit_stair_strip |

By day and in rain: The fronts catch low sun across the park. In rain amber street-lamp pools land on the wet pavement below the doorway and stair light.

## 8. Detail level and budget

L2 triangle budget 2400. The final ceiling is the budget set before Phase 1.
Pre-build estimate 2178 includes the facade and lights.

```sh
python3 -I tools/facade_budget.py casement:120 balcony_run:31 panes:72 shopfront:2 shade:24 chimney:10 stair_strip:3:5 --base=470 --budget=2400
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| plot_1 | Closed wall shell with gable roof | 16.7 m eave, 19.3 m ridge | 11 Listopada 18 / Stalowa 3 | M_STONE #c7b8a0, roof #555a63 | Five levels on the west-facing bar. The corner returns to Stalowa beside a triangular green court. |
| plot_2 | Closed wall shell with gable roof | 16.5 m eave, 18.5 m ridge | 11 Listopada 18A | M_STONE #c0aa8a, roof #53575f | Five levels in a separate shallow pitched bar on the same building line. |
| plot_3 | Closed wall shell with gable roof | 16.1 m eave, 17.9 m ridge | 11 Listopada 20 | M_STONE #c9c4b0, roof #585c65 | Five levels divided from 18A by a slim gap. Dark roof on the nearly rectangular block at the map edge. |
| street | kit_rhythm, kit_casements and kit_tenement_window | See the street schedule | Street faces | M_PANE and M_STONE | Different rhythms on the dressed and infill fronts |
| ground | kit_lobby and kit_shopfront | Ground-floor openings | Doors at nos. 18, 18A and 20, and the Stalowa 3 shop | M_STONE and M_PAVILION | Entries and retail glazing |
| rail | kit_balcony_run panels and open ironwork over kit_ledge, with kit_shade | See the street schedule | Street faces | M_STONE dark accent | Wide park-side screens and narrow Stalowa stacks |
