# Jagiellońska 30–36

## 1. Identity

The pre-war group south of the school has four distinct street fronts. No. 36 is the tall cream house near the school, no. 34 is low, no. 32 is a deep pale house with rear setbacks, and no. 30 marks the change to the historic theatre plot. [Municipal heritage listings](https://www.mickiewicza.waw.pl/pdf/GEZ_ZalacznikDoZarzadzenia%2024_07_2012.pdf#page=202)

## 2. Massing

Follow the parcel seams and retain the court gap behind no. 34. The houses step down from no. 36 to 34 and back up to the linked court ranges. The theatre ensemble at no. 28 straddles the southern cutoff, including its LoD2 runs. Preserve its whole existing geometry.

3D check: refs/jagiellonska/3dtiles/jagiellonska_top.png 2026-12-04

Survey with `python3 -I tools/massing_parts.py 642,-2144,761,-2046 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| No. 36 front range | 312 m², h 24.1 m, LoD2 23–25 m | Six cream levels under a muted grey-brown double pitch | fixed: 21.0 m eave, 25.0 m ridge |
| Northern transverse rear wing | 257 m², h 20.8 m, LoD2 23–25 m | Dark higher range along the inner court seam | fixed: 21.0 m eave, 24.2 m shallow ridge |
| part at 716, -2124 | h 20.8 m (LoD2), 33 corners, 23 x 13 m, 266 m2 | Tall run beyond the courtyard edge | not ours: neighbouring back building |
| No. 36 rear wing | 164 m², h 17.5 m, LoD2 22–25 m | Narrow darker ridge dropping behind the main front | fixed: 19.9 m eave and 23.2 m ridge |
| part at 701, -2137 | h 17.5 m (OSM tag only), 10 corners, 22 x 19 m, 349 m2 | Pale block beyond the court | not ours: another parcel |
| No. 30 front | 296 m², h 17.5 m, LoD2 18–19 m | Five pale levels with a shallow dark roof, rear step at the court | fixed: 16.3 m eave and 19.1 m ridge |
| part at 736, -2062 | h 17.5 m (LoD2), 27 corners, 43 x 20 m, 597 m2 | High silver-roofed theatre range crossing the lane limit | not ours: Baj complex extends south of z −2046 |
| Low inner return | 170 m², h 14.2 m, LoD2 8–15 m | Short lower deck towards the separate east block | fixed: 12.5 m dark deck |
| No. 32 front bar | 21-point envelope, 23 × 64 m, 1365 m²; h 14.2 m, LoD2 17–19 m | Pale five-storey street volume. A main zinc roof along the street, then a lower seam | fixed: 16.6 m eave and 19.7 m main ridge |
| No. 32 rear arm | Same outline, LoD2 17 m central band | Broad continuation perpendicular to the street with a flatter dark middle and pale end roof | fixed: a 16.7 m inner deck and 19.2 m rear roof |
| part at 707, -2047 | h 14.2 m (LoD2), 5 corners, 11 x 8 m, 82 m2 | Theatre pavilion at the street with roof step | not ours: same intact Baj complex across limit |
| part at 715, -2051 | h 14.2 m (LoD2), 8 corners, 10 x 10 m, 94 m2 | Short theatre link and roof notch | not ours: same intact Baj complex across limit |
| No. 34 low front | 306 m², h 10.9 m, LoD2 12–13 m | Three-level pale buff frontage with a low grey lid | fixed: 12.7 m flat deck |
| part at 667, -2129 | h 7.6 m (LoD2), 8 corners, 21 x 6 m, 132 m2 | Low return along the school grounds | not ours: lyceum site |
| part at 736, -2135 | h 4.3 m (OSM tag only), 4 corners, 6 x 4 m, 25 m2 | Small freestanding yard outline | not ours: across rear edge |
| part at 741, -2078 | h 4.3 m (LoD2), 6 corners, 9 x 5 m, 42 m2 | Small yard fixture | not ours: theatre-side yard |
| part at 741, -2090 | h 4.3 m (LoD2), 6 corners, 21 x 6 m, 127 m2 | Low service roof against the east boundary | not ours: theatre-side yard |

## 3. Facade

Use `[1, 1.14, 1, 1.20, -0.55, 1, 1.14, 1]` at no. 36, `[1, 1, 1.35, 1, 1]` at 34, `[1.18, 1, 1, 1.3, 1, 1, 1.18]` at 32 and `[1, 1, 1.15, 1.25, 1.15, 1, 1]` at 30. Keep the photographed wide arch and balcony groups at the pale wall and the small low-shop rhythm under no. 34. Use tall single windows with `Bars.CROSS`, selected stone heads with `kit_tenement_window`, paired sashes at no. 32 and plain panes in the courts. The roof seam expresses each parcel independently.

## 4. Roof

Keep the two shades of charcoal grey behind no. 36, the light zinc street and end roof at no. 32, the low deck at no. 34 and the simple shallow grey ridge at no. 30. The top and west orbit show a larger low valley in the interior. The silver theatre roofs are beyond the southern edit limit.

## 5. Colour and material

Use wall `#ccc0a6` at no. 36, `#bcae92` at 34, `#d0c9b9` at 32 and `#bcb4a6` at 30. Use warm brown-grey accent `#82786a` and pale window frames `#f1eadc`. Grey zinc `#939397` at 32, charcoal bitumen `#595b64` inland. Use M_STONE and M_PANE.

## 6. Ground

Keep each frontage and the pavement clear at the historic party walls. Preserve the open strip beside the theatre. Use existing collision helpers on building rings.

## 7. Night and hours

Night check: no night photo (street and address searches gave daylight façades), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | entry bay of the tall house, behind the entrance | warm white | all night | kit_stair_strip and a warm kit_crown_band landing |

By day and in rain: Late west sun warms the Jagiellońska face. In rain lit shops and scattered flats reflect under the darker roofline.

## 8. Detail level and budget

L2 triangle budget 3800. The pre-build estimate is 3501 triangles, including all massing and the proposed facade pass. A block-size exception covers the separate properties in this stretch. Phase 1 uses the top and orbit comparisons. Phase 2 uses the day, dusk, night and late-night closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:136 tenement_window:26 panes:85 balcony_run:15 shopfront:6 gateway:4 shade:22 chimney:11 --base=595 --budget=3800
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street | four massing parcels | 12.7–25.0 m roof heights | Jagiellońska 30–36 | M_STONE and grey zinc | stepped street silhouette |
| back | three wings and inset roof planes | 12.5–24.2 m | inner parcels | M_STONE plaster and grey lid | open court and dark rear recesses |
| faces | kit_casements, kit_gateway and kit_shopfront | three to six rows | west-facing streets | M_STONE, M_PANE and M_PAVILION | parcels distinguished by rhythm |
