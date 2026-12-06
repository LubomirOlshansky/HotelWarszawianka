# Brzeska west, 23 to 15/17

## 1. Identity

The market edge gives way to no. 21’s shallow grey range, no. 19’s tall party wall, the pale frontage at 17A and the brown tenement at 15/17. The open courtyards and the long, repeated returns matter as much as the small street fronts. The market hall at no. 23 keeps the gap in the residential cornice.

[Brzeska photograph catalogue](https://fotopolska.eu/Warszawa/WszystkieZdjecia/u77916%2CUlica_Brzeska.html) · [Warsaw heritage register](https://nid.pl/wp-content/uploads/2025/02/MAZ-WAR_rej_31.01.2025.pdf#page=17)

## 2. Massing

Use the new-area map in local street coordinates from (1139.6, −2150.7).
The along-street unit is (0.672, 0.740), positive toward Kijowska. The
positive cross-street direction is east. Select the addressed outlines
individually and preserve the neighboring parcels. Heights are measured from
local grade. Residential storeys use 3.2 m as the starting measure, and
institutional and office floors use 3.7 m. Measured eaves include the
taller base and visible attic faces where present.

3D check: refs/brzeska/3dtiles/brzeska_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 1167,-2104,1292,-1948 --heights`.
The top and the orbit ring are in `refs/brzeska/3dtiles/`. Street-level
references are in `refs/brzeska/photos/` with recorded source pages.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 17A, street range | h 20.8 m (LoD2), 34 corners, 44 x 27 m, 703 m2 | Five levels (16.0 m), light plaster and dark grey ridge. | fixed: 18.0 m eave plus 3.1 m for the steep roof |
| 19, rear return | h 17.5 m (LoD2), 13 corners, 29 x 7 m, 185 m2 | Narrow slate return against the southern wall of 21’s yard. | fixed: separate 15.5 m eave |
| 17A, rear range | h 17.5 m (LoD2), 22 corners, 15 x 27 m, 354 m2 | Grey cross roof closes the court, with rear strip slightly lower than the street ridge. | fixed: 16.0 m eave plus 3.5 m tile rise |
| 19, street range | h 17.5 m (LoD2), 11 corners, 18 x 21 m, 270 m2 | Five levels including the ground, dark brown-grey shallow roof, taller than 21. | fixed: 16.0 m eave and 3.0 m ridge rise |
| 15/17, street range | h 17.5 m (LoD2), 39 corners, 44 x 24 m, 651 m2 | Four storeys (12.8 m), low charcoal roof and exposed end brick. | fixed: 14.0 m eave plus 2.2 m pitch |
| 21, street range | h 14.2 m (LoD2), 36 corners, 44 x 28 m, 673 m2 | Four storeys (12.8 m), charcoal shallow ridge, gabled outer party wall above the market. | fixed: 13.4 m eave and 2.1 m rise |
| part at 1253, -2064 | h 14.2 m (LoD2), 16 corners, 39 x 24 m, 474 m2 | Across brzeska, separate street frontage or yard. | not ours: across Brzeska, separate street frontage or yard |
| part at 1269, -2039 | h 14.2 m (LoD2), 14 corners, 26 x 27 m, 424 m2 | Across brzeska, separate street frontage or yard. | not ours: across Brzeska, separate street frontage or yard |
| part at 1279, -2018 | h 10.9 m (LoD2), 4 corners, 25 x 16 m, 387 m2 | Across brzeska, separate street frontage or yard. | not ours: across Brzeska, separate street frontage or yard |
| part at 1173, -2085 | h 7.6 m (LoD2), 7 corners, 11 x 7 m, 62 m2 | Low market structure north of no. 23. | not ours: low market structure north of no. 23 |
| part at 1173, -1950 | h 4.3 m (LoD2), 5 corners, 25 x 6 m, 157 m2 | Detached further-west roof. | not ours: detached further-west roof |
| part at 1173, -2092 | h 4.3 m (LoD2), 5 corners, 7 x 8 m, 48 m2 | Low market structure north of no. 23. | not ours: low market structure north of no. 23 |
| part at 1176, -2020 | h 4.3 m (OSM tag only), 5 corners, 5 x 4 m, 16 m2 | Small separate shed at the market side of 21. | not ours: small separate shed at the market side of 21 |
| part at 1180, -2086 | h 4.3 m (LoD2), 6 corners, 10 x 5 m, 49 m2 | Standalone market kiosk. | not ours: standalone market kiosk |
| 21, rear end of north wing | h 4.3 m (OSM tag only), 5 corners, 9 x 4 m, 34 m2 | Narrow building-height continuation near the bazaar, with an open end to the court. | fixed: extend the wing at its observed height rather than model a one-storey shed |
| part at 1185, -2081 | h 4.3 m (LoD2), 5 corners, 6 x 4 m, 21 m2 | Standalone market kiosk. | not ours: standalone market kiosk |
| part at 1190, -2001 | h 4.3 m (LoD2), 9 corners, 21 x 6 m, 131 m2 | Low outbuilding behind 21’s south return. | not ours: low outbuilding behind 21’s south return |
| part at 1190, -2055 | h 4.3 m (LoD2), 4 corners, 20 x 3 m, 69 m2 | Separate market kiosk. | not ours: separate market kiosk |
| part at 1197, -2035 | h 4.3 m (OSM tag only), 4 corners, 6 x 3 m, 17 m2 | Small separate lean-to at the market side of 21. | not ours: small separate lean-to at the market side of 21 |
| part at 1200, -2000 | h 4.3 m (LoD2), 7 corners, 11 x 7 m, 61 m2 | Separate garage behind 19. | not ours: separate garage behind 19 |
| 23, street market hall | h 4.3 m (LoD2), 10 corners, 34 x 11 m, 367 m2 | One storey, dark flat lid, long shallow face and a setback at its southern end. | match at 4.2 m |
| part at 1207, -1987 | h 4.3 m (LoD2), 10 corners, 49 x 3 m, 135 m2 | Low site boundary beyond 19 and 17a. | not ours: low site boundary beyond 19 and 17A |
| part at 1223, -2082 | h 4.3 m (LoD2), 17 corners, 29 x 7 m, 177 m2 | Across brzeska, separate street frontage or yard. | not ours: across Brzeska, separate street frontage or yard |
| 15/17, rear service wing | h 4.3 m (LoD2), 4 corners, 14 x 6 m, 78 m2 | Low abutting roof beyond the short south return. | match at 5.0 m |
| part at 1269, -2082 | h 4.3 m (LoD2), 5 corners, 11 x 7 m, 76 m2 | Across brzeska, separate street frontage or yard. | not ours: across Brzeska, separate street frontage or yard |
| part at 1281, -2090 | h 4.3 m (LoD2), 7 corners, 17 x 9 m, 142 m2 | Across brzeska, separate street frontage or yard. | not ours: across Brzeska, separate street frontage or yard |
| 21, north and south returns | Inside the 36-corner 21 outline | Two unequal grey roof runs bound the open court. | fixed: 12.2 m and 12.5 m eaves |
| 17A, court wings | Inside 17A’s 34-corner shell | Pair of narrower pitched wings around the long open court. | fixed: 16.4 m eaves with 2.7 m hips |
| 15/17, court wings | Inside 15/17’s 39-corner outline | Two pale/brick yard wings flank a narrow green court. | fixed: 13.5 and 13.8 m eaves |
| 29/31 and the Ząbkowska corner | Outside this zone | Corner takes the first residential mass at Ząbkowska. | not ours: existing zabkowska_south_brzeska |

## 3. Facade

North to south, the measured upper-bay plan is 21 `[1, 1, 1, 1, 1.2, 1, 1, 1, 1]` (three rows), 19 `[1, 1, 1.25, 1, 1, 1.25, 1, 1]` (four), 17A `[1, 1, 1, 1.3, 1, 1, 1, 1]` (four) and 15/17 `[1, 1, 1.25, 1, 1, 1.25, 1, 1]` (three). The rows above the gates carry the wider centre axes. Use `kit_rhythm`, `kit_casements` with a modest sill and crossbar and `kit_tenement_window` at the few surviving stone heads. Use `kit_balcony_run` over the paired bays at 19 and 15/17 and `kit_shade` below their rails and the eaves. At the market hall, use a single wide `kit_shopfront` between closed bays in a ground-floor rhythm of `[1, -0.55, 1.45, 1]`. Yard walls have roughly 4.2 m repeated bays with untrimmed panes.

## 4. Roof

Read `brzeska_top.png` and the oblique views in `refs/brzeska/3dtiles/`.

The top and the west-facing orbit show separate shallow pitches, steepest at 17A, and a dark single deck at no. 23. Split 21’s U and 17A’s closed court into individual roof runs. Retain 15/17’s lower rear tail. Reduce roof equipment to the grouped silhouettes visible on the ridges.

## 5. Colour and material

Main walls alternate grey plaster #bcb7ac at 17A and exposed red-brown brick #9c7560, #886652 and #996953 on 21, 19 and 15/17. Uneven lime remnants sit on brick spandrels and yard returns. Use smoked ochre-brown #736451 and related stone tones as the accent and sand-white #e6ded0 frames. The grey-to-slate roof values range from #555861 to #73737a. Stone and brick are M_STONE, with M_PANE glazing.

## 6. Ground

Keep market doors flush to the pavement, with no canopy in the carriageway. The gate openings at 21, 19, 17A and 15/17 follow street photos. Yard finder on the baked outlines picks the narrow 17A opening (yard_2483_-4004). Use `kit_gateway` for the three arches and the square-headed entrance at 17A. The old market sheds outside the building footprint remain separate.

## 7. Night and hours

Night check: no night photo (the Commons download was denied and the local Mapillary panoramas cover only the Kijowska corners at twilight), family default

Family: residential grid

Profile: flats_warm



| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | 19 and 17A, court-side stairs | muted amber | all night | kit_stair_strip |
| lobby | gate overlights at 19 and 21 | warm cream | all night | kit_crown_band with M_PAVILION |
| lobby | one display at no. 23 | pale amber | evening | kit_lobby with closing schedule |

By day and in rain: The upper flats light singly, with sparse stairs at 19 and 17A. The single market display goes dark late. East-facing plaster catches morning light. The evening sky appears in the upper glass, and lit doorways and warm flats make short reflections on wet paving.

## 8. Detail level and budget

L2 triangle budget 3500. Block-size exception for the separate properties sharing this site.
The pre-build estimate is 3070 triangles, including roofs, wall
shells, street-facing glazing and sparsely dressed yard faces. Review the lit top and orbit alongside the full day through dead-of-night facade sheet.

```sh
python3 -I tools/facade_budget.py casement_dressed:99 tenement_window:16 casement:16 panes:145 balcony_run:12 gateway:4 shopfront:7 shade:16 stair_strip:2:4 chimney:18 --base=550 --budget=3500
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| market | flat prism and kit_shopfront | 34 × 11 × 4.2 m | 23 at north end | M_STONE grey, M_PANE | Low roof leaves a break above the market |
| fronts | four pitched prisms and kit_casements | 21–27 m wide, 13.4–18 m eaves | Brzeska west pavement | M_STONE plaster, M_PANE | Cornice steps from 21 through 17A |
| returns | hipped ranges and kit_panes | 6–7 m wide, 12.2–16.4 m eaves | behind the street fronts | M_STONE brick-grey | Open courts, one with rear cross range |
| gates | kit_gateway and kit_crown_band | four gates, clear width about 2.5 m | street level | M_STONE and M_PAVILION | Dark timber gates and amber overlights |
