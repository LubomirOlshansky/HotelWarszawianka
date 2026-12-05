# Stalowa north frontage, nos. 1 and 5–9

## 1. Identity

The cream wedge at Inżynierska starts a low grey roofline that steps through sandy plaster and the brick-backed house at no. 9. The adjoining N18 site owns the 11 Listopada return.

[Street and address photos](https://fotopolska.eu/Warszawa/u81732,ul_Stalowa.html). Local source files are under
`refs/stalowa/photos/` and `refs/stalowa/streetview/`.

## 2. Massing

3D check: refs/stalowa/3dtiles/stalowa_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 782,-2775,901,-2689 --heights`.
Heights are above local grade. For flats start with the visible level count at
about 3.2 m per storey and allow the taller old ground floor where the street
view shows one. The zone owns the selected mapped outlines, plus any
LoD2 run centre in the court of the same plot. Map-edge walls end at z = −2775.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Stalowa 1 | (798, -2706), h 17.5 m (LoD2), 25 corners, 20 x 33 m, 446 m2, roof bands 20, 21 m | Five cream levels. The narrow end turns to the junction, with a larger court behind the slate-grey hip. | fixed: 17.2 m eave, 20.5 m main ridge |
| Stalowa 3 / 11 Listopada 18 | (818, -2728), h 17.5 m (LoD2), 28 corners, 24 x 38 m, 597 m2, roof bands 20, 21 m | V-shaped, five-storey range around the triangle. | not ours: the east 11 Listopada site owns both arms |
| 11 Listopada 18A | (823, -2748), h 17.5 m (LoD2), 9 corners, 13 x 18 m, 230 m2, roof bands 20 m | Detached grey ridge near the tree screen. | not ours: the east 11 Listopada site owns the bar |
| 11 Listopada 20 | (836, -2766), h 17.5 m (LoD2), 8 corners, 19 x 13 m, 228 m2, roof bands 19 m | Shallow-roof apartment bar at the upper edge. | not ours: the east 11 Listopada site owns the bar |
| Stalowa 5 | (840, -2731), h 17.5 m (LoD2), 13 corners, 21 x 14 m, 283 m2, roof bands 20, 21 m | Five levels of sandy plaster, a low grey roof and a straight eave over continuous balcony rails. | fixed: 16.2 m eave, 17.7 m main ridge |
| Stalowa 7 | (861, -2742), h 17.5 m (LoD2), 10 corners, 32 x 14 m, 433 m2, roof bands 20 m | Five levels with a longer street ridge and a break at the next parapet. | fixed: 16.5 m eave, 18.6 m main ridge |
| Stalowa 9 | (889, -2758), h 17.5 m (LoD2), 36 corners, 24 x 25 m, 403 m2, roof bands 20, 22 m | Five levels on the street bar with a dark zinc-grey ridge. | fixed: 17.6 m eave, 19.9 m main ridge |
| Stalowa 9 west yard wing | Within the mapped parent at (889, -2758) | Short dark zinc turn at the street wing’s west end. | fixed: 16.0 m eave and a separate 17.9 m crest |
| Stalowa 9 east yard wing | Within the mapped parent at (889, -2758) | Deeper narrow rear leg with an offset at its foot. | fixed: 15.2 m eave and a separate 17.4 m crest |
| Stalowa 4 | (850, -2689), h 14.2 m (LoD2), 20 corners, 49 x 14 m, 567 m2, roof bands 20 m | Long grey ridge above a yellow five-storey front. | not ours: the south Stalowa site owns this parcel |
| Stalowa 6 | (889, -2713), h 14.2 m (LoD2), 26 corners, 46 x 15 m, 557 m2, roof bands 20 m | Grey street ridge with short rear arms. | not ours: the south Stalowa site owns this parcel |
| Mała street house | (899, -2695), h 10.9 m (LoD2), 17 corners, 20 x 13 m, 237 m2, roof bands 14, 16 m | Lower grey ridge facing Mała. | not ours: independent Mała address and roof |
| Back-lot strip at the map edge | (855, -2769), h 4.3 m (OSM tag only), 7 corners, 15 x 6 m, 93 m2 | A narrow low patch under trees behind the grey housing strip. | not ours: a different service parcel beside the edge |
| Rear workshop near Stalowa 9 | (875, -2764), h 4.3 m (LoD2), 12 corners, 23 x 8 m, 176 m2, roof bands 12 m | Low separate roof beyond the court exit. | not ours: independent service roof at the edge |
| Stalowa 11 onward | No frontage shell in the survey box beyond no. 9 | Additional terraces continue east beyond the north clip. | not ours: building mass extends north of the graft edge |

## 3. Facade

The rendered elevations use the following street rhythms. The counts combine the
address photos, street panoramas and readable orbit faces. The widths
encode narrow and paired bays. A negative width carries plain wall.
The four-axis junction elevation and the row types at nos. 5 and 7 are readable. The extreme bays at nos. 5–9 and the exact carriage alignment at no. 9 are provisional. The gate is presented as a closed recess. The balcony slabs of nos. 5 and 7 span adjacent openings.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| Stalowa 1 junction end | [1, 1, 1, 1] | 4 | Cream end with iron pairs. |
| Stalowa 1 street | [1, 1, 1.2, 1, 1, 1.2, 1, 1, 1, 1, 1] | 4 | Plain sash, iron stacks and a corner shop. |
| Stalowa 5 | [1, 1.35, 1, -0.9, 1.35, 1, 1, 1] | 4 | Paired glass and linked balcony bays. |
| Stalowa 7 | [1, 1, 1.4, 1, 1, -0.82, 1, 1.4, 1, 1, 1] | 4 | Grouped balconies and a recessed entrance. |
| Stalowa 9 | [1, 1, 1.15, 1, 1, 1.15, 1, 1] | 4 | Older punched wall, iron pairs and a recessed gateway. |

Use simple casements for later infill, stone heads where the older photos
show them, and even bare panes only on the yard and rear. Shopfront signs
use generic or invented words. Use iron balcony runs where the photos show rails.

## 4. Roof

Read `refs/stalowa/3dtiles/stalowa_top.png` for the roof breaks and use the
ridges, roof colours and height steps in the massing and parts tables.
Keep the splits above the open courts. Use the roof silhouettes for
the shape and add the visible chimney clusters over the party walls in the facade pass.

## 5. Colour and material

The massing uses M_STONE with individual roof and plaster tones in the parts
table. The facade palette uses wall plaster `#cec9b9`, accent `#6a5142`
and frame `#fcf7e9`. Keep the dark accent distinct at game-camera scale.
Use M_PANE for the occupied flats and M_PAVILION for the entry glow.

## 6. Ground

Keep the pavement clear at the cream corner. The yard beyond no. 9 stays open. Entry from Stalowa needs a closer field view.

## 7. Night and hours

Night check: no night photo (the address searches yielded daylight photos and no usable night view of these elevations), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Street entrances at nos. 1, 5 and 7 | warm cream | dusk to dawn | kit_lobby |
| lobby | No. 9 gate overlight | amber | dusk to dawn | kit_crown_band with M_PAVILION |
| stairwells | Landings over the entries | warm neutral | evening, sparser late | kit_stair_strip |

By day and in rain: Southwest light warms the junction end and cream corner. Occupied flats and amber doors sit above the cool sheen of wet paving.

## 8. Detail level and budget

L2 triangle budget 3400. The final ceiling is the budget set before Phase 1.
Pre-build estimate 3084 includes the facade and lights. An L2 budget exception covers the multiple full-size street fronts.

```sh
python3 -I tools/facade_budget.py casement:128 tenement_window:32 balcony_run:34 panes:68 gateway:1 shopfront:5 shade:25 chimney:12 stair_strip:2:5 --base=580 --budget=3400
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| plot_1 | Closed wall shell with hip roof | 17.2 m eave, 20.5 m ridge | Stalowa 1 | M_STONE #cec9b9, roof #525863 | Five cream levels. The narrow end turns to the junction, with a larger court behind the slate-grey hip. |
| plot_2 | Closed wall shell with gable roof | 16.2 m eave, 17.7 m ridge | Stalowa 5 | M_STONE #b9ad91, roof #555961 | Five levels of sandy plaster, a low grey roof and a straight eave over continuous balcony rails. |
| plot_3 | Closed wall shell with gable roof | 16.5 m eave, 18.6 m ridge | Stalowa 7 | M_STONE #c9bc9d, roof #555760 | Five levels with a longer street ridge and a break at the next parapet. |
| plot_4 | Closed wall shell with gable roof | 17.6 m eave, 19.9 m ridge | Stalowa 9 | M_STONE #a99a87, roof #54616e | Five levels on the street bar with a dark zinc-grey ridge. |
| street | kit_rhythm, kit_casements and kit_tenement_window | See the street schedule | Street faces | M_PANE and M_STONE | Different rhythms on the dressed and infill fronts |
| ground | kit_gateway, kit_lobby and kit_shopfront | Ground-floor openings | Doors at nos. 1, 5 and 7, no. 9 carriage recess and no. 1 shop | M_STONE and M_PAVILION | Entries and retail glazing |
| rail | kit_balcony_run panels, open ironwork over kit_ledge and kit_shade | See the street schedule | Street faces | M_STONE dark accent | Wider groups at nos. 5 and 7, open pickets at nos. 1 and 9 |
