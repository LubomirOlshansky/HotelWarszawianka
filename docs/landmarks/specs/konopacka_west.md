# Konopacka west frontage at Mała

## 1. Identity

An older dark-grey corner wraps Mała. Across that street a taller cream insert with a pale metal roof steps up above the lower remnant at the map edge.

[Street and address photos](https://commons.wikimedia.org/wiki/Category:Konopacka_Street_in_Warsaw). Local source files are under
`refs/konopacka/photos/` and `refs/konopacka/streetview/`.

## 2. Massing

3D check: refs/konopacka/3dtiles/konopacka_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 1008,-2775,1077,-2690 --heights`.
Heights are above local grade. For flats start with the visible level count at
about 3.2 m per storey and allow the taller old ground floor where the street
view shows one. The zone owns the selected mapped outlines, plus any
LoD2 run centre in the court of the same plot. Map-edge walls end at z = −2775.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Tall insert north of Mała | (1023, -2755), h 27.4 m (LoD2), 12 corners, 14 x 13 m, 159 m2, roof bands 26, 28 m | Seven to eight bands including the ground level. Silver hips over cream and salmon walls. | fixed: 24.4 m eave, 27.2 m main ridge |
| Tall insert raised centre | Inside the mapped parent at (1023, -2755) | A pale intersecting crest sits back behind the street hip. | fixed: a compact raised upper cap |
| Wileńska 31 Konopacka return | (1060, -2700), h 24.1 m (LoD2), 9 corners, 47 x 13 m, 611 m2, roof bands 24, 25 m | Long continuous grey slab toward Wileńska. | not ours: existing wilenska_north_konopacka site owns this bar |
| Stalowa 14 lower return at the edge | (1020, -2767), h 17.5 m (LoD2), 11 corners, 13 x 11 m, 145 m2, roof bands 20, 21 m | Five levels and a charcoal seam below the tall insert. At the map edge. | fixed: 17.6 m eave, 19.7 m main ridge, clipped at z = −2775 |
| Konopacka 9 / Mała 15 corner | (1034, -2727), h 17.5 m (LoD2), 17 corners, 33 x 22 m, 537 m2, roof bands 20 m | Five levels on the Konopacka side and a separate Mała wing with a clipped street corner. | fixed: 17.2 m eave, 19.6 m main ridge |
| Mała arm | Inside the mapped parent at (1034, -2727) | A separate shallow grey pitch turns to follow Mała. The inner court stays open south of it. | fixed: a separate pitch at 17.2 m eave |
| Next Mała building | (1015, -2716), h 14.2 m (LoD2), 12 corners, 23 x 12 m, 208 m2, roof bands 17, 18 m | Lower grey roof west of the corner’s wing. | not ours: independent Mała parcel |
| Mała yard range | (1024, -2705), h 7.6 m (LoD2), 11 corners, 30 x 7 m, 210 m2, roof bands 12, 13 m | Narrow low roof running behind the Mała houses. | not ours: free-standing yard neighbour |
| Mała yard annex | (1025, -2715), h 4.3 m (LoD2), 9 corners, 8 x 8 m, 41 m2, roof bands 5, 6, 19 m | Low connector near the garden head. | not ours: separate yard structure behind the corner |
| Stalowa 14 main corner house | Main volume extends north of the graft | The older row continues over the boundary. | not ours: primary street body beyond the map edge |

## 3. Facade

The rendered elevations use the following street rhythms. The counts combine the
address photos, street panoramas and readable orbit faces. The widths
encode narrow and paired bays. A negative width carries plain wall.
The insert has vertically stacked cream sash on Mała and a salmon divider. Stripped render exposes brick along the foot of the older Mała corner. The precise rhythm at the boundary and the older corner entry are provisional. Keep the insert vestibule warm and the corner stair glazing narrow.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| Low edge return | [1, 1, 1, 1] | 4 | Plain sash, with brick showing at the recess. |
| Tall insert, Konopacka | [1.1, 1, 1, 1.1] | 6 | Narrow upright rhythm beside a salmon divider. |
| Tall insert, Mała | [1, 1.5, 1, 1] | 6 | Paired windows over a darker retail base. |
| Konopacka 9 | [1, 1.15, 1, 1, 1, 1.15] | 4 | Pale frames and iron balconies in darker plaster. |
| Mała 15 | [1, 1, 1.2, 1, -0.8, 1, 1, 1, 1] | 4 | Dressed masonry heads and a glazed ground base. |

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
table. The facade palette uses wall plaster `#aca99e`, accent `#714c44`
and frame `#f2e9d7`. Keep the dark accent distinct at game-camera scale.
Use M_PANE for the occupied flats and M_PAVILION for the entry glow.

## 6. Ground

The access gap west of the corner opens toward the Mała court. Keep the gap and parking edge clear. The older corner and taller insert have separate thresholds.

## 7. Night and hours

Night check: no night photo (the address searches yielded daylight photos and no usable night view of these elevations), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Tall insert vestibule and the Mała 15 stair entrance | warm cream | dusk to dawn | kit_lobby |
| stairwells | Mała 15 entry landings | neutral amber | evening, sparser late | kit_stair_strip |

By day and in rain: The light wall at the north corner catches sun across Mała. In rain the lit vestibule sits above the wet paving and the street lamp warms the junction.

## 8. Detail level and budget

L2 triangle budget 2350. The final ceiling is the budget set before Phase 1.
Pre-build estimate 2128 includes the facade and lights.

```sh
python3 -I tools/facade_budget.py casement:82 tenement_window:24 balcony_run:16 panes:60 gateway:1 shopfront:4 shade:24 chimney:7 stair_strip:1:5 --base=520 --budget=2350
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| plot_1 | Closed wall shell with gable roof | 17.6 m eave, 19.7 m ridge | Stalowa 14 lower return at the edge | M_STONE #bba99d, roof #5a6068 | Five levels and a charcoal seam below the tall insert. At the map edge. |
| plot_2 | Closed wall shell with hip roof | 24.4 m eave, 27.2 m ridge | Tall insert north of Mała | M_STONE #d9c4b5, roof #a8b0b7 | Seven to eight bands including the ground level. Silver hips over cream and salmon walls. |
| plot_3 | Closed wall shell with gable roof | 17.2 m eave, 19.6 m ridge | Konopacka 9 / Mała 15 corner | M_STONE #aca99e, roof #525761 | Five levels on the Konopacka side and a separate Mała wing with a clipped street corner. |
| street | kit_rhythm, kit_casements and kit_tenement_window | See the street schedule | Street faces | M_PANE and M_STONE | Different rhythms on the dressed and infill fronts |
| ground | kit_lobby and kit_shopfront | Ground-floor openings | Insert vestibule, Mała 15 entrance and shop glazing | M_STONE and M_PAVILION | Entries and retail glazing |
| rail | Open ironwork over kit_ledge with kit_shade | See the street schedule | Street faces | M_STONE dark accent | Narrow balcony stacks on the insert and the Mała corner |
