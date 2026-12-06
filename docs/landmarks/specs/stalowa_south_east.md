# Stalowa south frontage, nos. 6–12

## 1. Identity

The street ridges grow from the muted plaster at no. 6 to the taller attic at no. 12. The deep Mała 7 return breaks the long street strip.

[Street and address photos](https://fotopolska.eu/Warszawa/u81732,ul_Stalowa.html). Local source files are under
`refs/stalowa/photos/` and `refs/stalowa/streetview/`.

## 2. Massing

3D check: refs/stalowa/3dtiles/stalowa_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 870,-2765,987,-2688 --heights`.
Heights are above local grade. For flats start with the visible level count at
about 3.2 m per storey and allow the taller old ground floor where the street
view shows one. The zone owns the selected mapped outlines, plus any
LoD2 run centre in the court of the same plot. Map-edge walls end at z = −2775.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Stalowa 12 | (972, -2751), h 20.8 m (LoD2), 22 corners, 31 x 14 m, 368 m2, roof bands 20, 22 m | Five masonry levels and a taller grey attic roof above the adjoining strip. | fixed: 18.5 m eave, 21.5 m main ridge |
| Stalowa 12 west court return | Within the mapped parent at (972, -2751) | A lower return roof above the west edge of the court notch. | fixed: 17.1 m eave and 19.3 m ridge |
| Stalowa 12 east court return | Within the mapped parent at (972, -2751) | Smaller lower projection east of the exposed rear face. | fixed: 17.3 m eave and 19.2 m ridge |
| Stalowa 9 | (889, -2758), h 17.5 m (LoD2), 36 corners, 24 x 25 m, 403 m2, roof bands 20, 22 m | Deep dark roof and open yard across the road. | not ours: the north Stalowa site owns this parcel |
| Mała street house behind Stalowa 8 | (916, -2701), h 17.5 m (LoD2), 13 corners, 20 x 13 m, 244 m2, roof bands 18, 19 m | A short bar next to the Mała 7 return. | not ours: a separate Mała frontage |
| Stalowa 8 / Mała 7 | (927, -2718), h 17.5 m (LoD2), 45 corners, 25 x 37 m, 634 m2, roof bands 20, 22 m | Five levels with a continuous street ridge that changes direction at the side wing. | fixed: 17.8 m eave, 20.5 m main ridge |
| Mała 7 cross-range | Within the mapped parent at (927, -2718) | A brick-backed range and a transverse slate-grey ridge extend south of the street house. | fixed: 16.2 m eave and 18.2 m ridge |
| Mała 7 street bar | Within the mapped parent at (927, -2718) | A shorter pitch turns to face Mała. | fixed: 17.0 m eave and 19.3 m ridge |
| Stalowa 10 | (945, -2737), h 17.5 m (LoD2), 22 corners, 29 x 15 m, 353 m2, roof bands 21, 22 m | Five cream levels with a shallow grey pitched roof and small back notch. | fixed: 17.6 m eave, 20 m main ridge |
| Mała frontage at 980, −2739 | (980, -2739), h 17.5 m (LoD2), 19 corners, 23 x 19 m, 290 m2, roof bands 17, 19 m | The house runs to Mała with its own low ridge. | not ours: the parcel is beyond the street strip |
| Stalowa 6 | (889, -2713), h 14.2 m (LoD2), 26 corners, 46 x 15 m, 557 m2, roof bands 20 m | Five levels and a slate-grey street roof. Two shorter yard returns sit on the far side. | fixed: 16.7 m eave, 19.2 m main ridge |
| Stalowa 6 west court return | Within the mapped parent at (889, -2713) | Short lower grey pitch west of the yard slot. | fixed: 15.5 m eave and 17.3 m ridge |
| Stalowa 6 east court return | Within the mapped parent at (889, -2713) | A deeper lower arm runs down the other side of the slot. | fixed: 15.6 m eave and 17.6 m ridge |
| Mała frontage at 949, −2714 | (949, -2714), h 14.2 m (LoD2), 6 corners, 20 x 11 m, 210 m2, roof bands 17 m | Short low north-facing courtyard wall across from no. 10. | not ours: a separate Mała address and roof |
| Mała frontage at 966, −2732 | (966, -2732), h 14.2 m (LoD2), 19 corners, 23 x 19 m, 287 m2, roof bands 17, 18 m | Pitched return sits west of the smaller court. | not ours: a separate Mała address and roof |
| Mała street house | (899, -2695), h 10.9 m (LoD2), 17 corners, 20 x 13 m, 237 m2, roof bands 14, 16 m | Lower grey ridge facing Mała. | not ours: independent Mała address and roof |
| Mała detached frontage | (984, -2706), h 10.9 m (LoD2), 5 corners, 20 x 12 m, 238 m2, roof bands -1 m | Free-standing roof at the next bend on Mała. | not ours: part of the opposite Mała side |
| Rear workshop near Stalowa 9 | (875, -2764), h 4.3 m (LoD2), 12 corners, 23 x 8 m, 176 m2, roof bands 12 m | Low separate roof beyond the court exit. | not ours: independent service roof at the edge |
| Mała yard structure | (982, -2693), h 4.3 m (OSM tag only), 4 corners, 10 x 2 m, 19 m2 | Low outline under the yard’s green cover. | not ours: separate yard parcel south of Mała |

## 3. Facade

The rendered elevations use the following street rhythms. The counts combine the
address photos, street panoramas and readable orbit faces. The widths
encode narrow and paired bays. A negative width carries plain wall.
The arched no. 6 entry is visible in the address photo. The additional no. 8 court entry and the tree-screened end bays are provisional. Mała 7 keeps its exposed return brick. The no. 10 shop fascia carries the generic word KAWA.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| Stalowa 6 | [1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1, 1, 1, 1, 1] | 4 | Long grey run with spaced iron balcony axes. |
| Stalowa 8 | [1, 1, 1.2, 1, 1, 1, 1, 1] | 4 | Sashes and iron balconies over the shop base. |
| Mała 7 | [1, 1, 1.3, 1, 1, 1] | 4 | Exposed end brick and sash rhythm under a low eave. |
| Stalowa 10 | [1, 1.25, 1, 1, 1.25, 1, 1, 1] | 4 | Wider balcony axes over retail fascia. |
| Stalowa 12 | [1, 1, 1, 1.25, 1, 1, 1, 1, 1] | 4 | Dressed heads and iron balconies, then a tighter attic row. |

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
table. The facade palette uses wall plaster `#c0b4a0`, accent `#624b40`
and frame `#fff5df`. Keep the dark accent distinct at game-camera scale.
Use M_PANE for the occupied flats and M_PAVILION for the entry glow.

## 6. Ground

Yard finder locates courts near (897, −2705) and (951, −2731). Retain their clears and put gateways at observed arched entries. Use generic KAWA NA ROGU or SKLEP for photographed business fronts.

## 7. Night and hours

Night check: no night photo (the address searches yielded daylight photos and no usable night view of these elevations), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Door overlights at the court entries | amber | dusk to dawn | kit_crown_band with M_PAVILION |
| lobby | Mała 7 pedestrian entrance | warm cream | dusk to dawn | kit_lobby |
| letters | Retail fascia at no. 10 | muted warm white | dusk to dawn | kit_crown_band with M_LAMP |

The fascia uses the available steady night strip. A closing-hour switch for M_LAMP letters is deferred.

By day and in rain: West light picks out the taller no. 12 wall and exposed brick. In rain the small lit fascia and low door glows sit above the cool street sheen.

## 8. Detail level and budget

L2 triangle budget 3775. The final ceiling is the budget set before Phase 1.
Pre-build estimate 3410 includes the facade and lights. An L2 budget exception covers the multiple full-size street fronts.

```sh
python3 -I tools/facade_budget.py casement:120 casement_dressed:40 tenement_window:20 balcony_run:24 panes:125 gateway:3 shopfront:8 shade:32 chimney:15 --base=720 --budget=3775
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| plot_1 | Closed wall shell with gable roof | 16.7 m eave, 19.2 m ridge | Stalowa 6 | M_STONE #b9b0a1, roof #505560 | Five levels and a slate-grey street roof. Two shorter yard returns sit on the far side. |
| plot_2 | Closed wall shell with gable roof | 17.8 m eave, 20.5 m ridge | Stalowa 8 / Mała 7 | M_STONE #a99c88, roof #575b65 | Five levels with a continuous street ridge that changes direction at the side wing. |
| plot_3 | Closed wall shell with gable roof | 17.6 m eave, 20 m ridge | Stalowa 10 | M_STONE #c0b4a0, roof #565c67 | Five cream levels with a shallow grey pitched roof and small back notch. |
| plot_4 | Closed wall shell with mansard roof | 18.5 m eave, 21.5 m ridge | Stalowa 12 | M_STONE #a79a87, roof #525763 | Five masonry levels and a taller grey attic roof above the adjoining strip. |
| street | kit_rhythm, kit_casements and kit_tenement_window | See the street schedule | Street faces | M_PANE and M_STONE | Different rhythms on the dressed and infill fronts |
| ground | kit_gateway, kit_lobby, kit_shopfront and M_LAMP letters | Ground-floor openings | Carriage recesses, Mała 7 pedestrian door and no. 10 shops | M_STONE, M_PAVILION and M_LAMP | Entries, retail glazing and lettering |
| rail | kit_balcony_run panels, open ironwork over kit_ledge and kit_shade | See the street schedule | Street faces | M_STONE dark accent | Wider groups on no. 10 and open pickets on the older houses |
