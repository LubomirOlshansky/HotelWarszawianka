# Stalowa south frontage, no. 4 and the setback crosswing

## 1. Identity

A yellow-ochre run with a grey base and a long zinc roof. Two shorter wings leave the court visible from above. The rounded Stalowa 2 corner belongs to the existing Inżynierska site.

[Street and address photos](https://fotopolska.eu/Warszawa/u81732,ul_Stalowa.html). Local source files are under
`refs/stalowa/photos/` and `refs/stalowa/streetview/`.

## 2. Massing

3D check: refs/stalowa/3dtiles/stalowa_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 780,-2708,875,-2652 --heights`.
Heights are above local grade. For flats start with the visible level count at
about 3.2 m per storey and allow the taller old ground floor where the street
view shows one. The zone owns the selected mapped outlines, plus any
LoD2 run centre in the court of the same plot. Map-edge walls end at z = −2775.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Inżynierska courtyard upright | (818, -2662), h 20.8 m (LoD2), 9 corners, 12 x 7 m, 75 m2, roof bands 23, 25 m | Tall corner-side volume beside the shared court. | not ours: its LoD2 run continues into Inżynierska 10 |
| Setback court crosswing | (832, -2670), h 20.8 m (LoD2), 16 corners, 23 x 10 m, 156 m2, roof bands 16 m | A four-level crosswing sits roughly one front depth behind the street, with a short rear step. | fixed: 13.2 m eave, 15.2 m main ridge |
| Low Mała premises | (836, -2662), h 20.8 m (LoD2), 13 corners, 23 x 14 m, 295 m2, roof bands 11, 12 m | Short pale roof on the Mała side of the block. | not ours: independent Mała shell |
| Stalowa 1 | (798, -2706), h 17.5 m (LoD2), 25 corners, 20 x 33 m, 446 m2, roof bands 2 m | Cream hip beyond the opposite curb. | not ours: the north Stalowa site owns the wedge |
| Stalowa 2 / Inżynierska return | (799, -2669), h 14.2 m (LoD2), 34 corners, 47 x 15 m, 533 m2, roof bands 20 m | The rounded cream corner under a hipped roof. | not ours: existing inzynierska_east_listopada site owns this shell |
| Stalowa 4 | (850, -2689), h 14.2 m (LoD2), 20 corners, 49 x 14 m, 567 m2, roof bands 20 m | Five visible levels under a broad grey lengthwise ridge. The yellow front spans the parcel in one bar. | fixed: 16.7 m eave, 19.2 m main ridge |
| Stalowa 4 west yard wing | Within the mapped parent at (850, -2689) | Shallow slate pitch on the west side of the open rear notch. | fixed: return with a 15.6 m eave |
| Stalowa 4 east yard wing | Within the mapped parent at (850, -2689) | Brick-toned end with a separate return roof. | fixed: return with a 15.9 m eave |
| Mała court development | (861, -2676), h 14.2 m (LoD2), 41 corners, 33 x 24 m, 535 m2, roof bands 7, 15, 16 m | Different roof height beyond the yellow house’s two rear wings. | not ours: independent Mała frontage |

## 3. Facade

The rendered elevations use the following street rhythms. The counts combine the
address photos, street panoramas and readable orbit faces. The widths
encode narrow and paired bays. A negative width carries plain wall.
The yellow elevation and its two iron stacks are read from the Stalowa panorama. The tree-covered bay count and centre-line of the carriage entry are provisional. The court photos show areas of exposed brick and grey weathering on the west and east returns.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| Stalowa 4 street | [1, 1, 1, 1.2, 1, 1, -0.68, 1, 1, 1, 1.2, 1, 1, 1, 1] | 4 | Single sashes with two iron stacks and a narrow quiet division in the long yellow front. |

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
table. The facade palette uses wall plaster `#c1ae82`, accent `#625b4b`
and frame `#faf4e5`. Keep the dark accent distinct at game-camera scale.
Use M_PANE for the occupied flats and M_PAVILION for the entry glow.

## 6. Ground

Yard finder locates enclosed ground near (855, −2683) and (829, −2664). Keep both open. Use a gateway at the photographed carriage entry and solid street walls in Phase 1.

## 7. Night and hours

Night check: no night photo (the address searches yielded daylight photos and no usable night view of these elevations), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Carriage-gate overlight | amber | dusk to dawn | kit_crown_band with M_PAVILION |

By day and in rain: West light warms the gable, long plaster wall and courtyard returns. The arch overlight marks the entrance above the muted wet pavement.

## 8. Detail level and budget

L2 triangle budget 1875. The final ceiling is the budget set before Phase 1.
Pre-build estimate 1694 includes the facade and lights.

```sh
python3 -I tools/facade_budget.py casement_dressed:36 tenement_window:20 balcony_run:8 panes:60 gateway:1 shopfront:2 shade:14 chimney:6 --base=450 --budget=1875
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| plot_1 | Closed wall shell with gable roof | 16.7 m eave, 19.2 m ridge | Stalowa 4 | M_STONE #c1ae82, roof #565c66 | Five visible levels under a broad grey lengthwise ridge. The yellow front spans the parcel in one bar. |
| plot_2 | Closed wall shell with gable roof | 13.2 m eave, 15.2 m ridge | Setback court crosswing | M_STONE #b6a787, roof #54565f | A four-level crosswing sits roughly one front depth behind the street, with a short rear step. |
| street | kit_rhythm, kit_casements and kit_tenement_window | See the street schedule | Street faces | M_PANE and M_STONE | Different rhythms on the dressed and infill fronts |
| ground | kit_gateway and M_PAVILION overlight | Ground-floor openings | Stalowa 4 carriage recess | M_STONE and M_PAVILION | Entries and retail glazing |
| rail | Open ironwork over kit_ledge with kit_shade | See the street schedule | Street faces | M_STONE dark accent | Two iron stacks on the long plaster front |
