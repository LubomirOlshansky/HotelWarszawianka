# Metropoint Office

## 1. Identity

The office on Hrubieszowska 6B in Wola has an eleven-level blue-grey
glass shaft, vertical silver fins, a deep glazed ground floor and flat
green terraces on its lower shoulders. The taller mass occupies the
Karolkowa side of the plot. The Crown offices across the lane and the
Metropoint apartment buildings belong to other outlines.
[Asbud project and floor plans](https://asbud.com/inwestycje/metro-point-office/)
[Technical supervision](https://mjl.com.pl/en/completed-projects/commercial-facilities/metropoint-office-warsaw)

## 2. Massing

Use the named OSM outline as the replacement zone. The local plan starts
at (−3063.0, 354.6), along (0.984, −0.178), with depth toward the south.
The shape below uses the outline, Asbud's plans and completed-building
imagery. The supplied tiles capture the previous low building and the
construction site opposite. The title line uses the requested review
date. The local capture manifest lists 2026-12-04.

3D check: refs/metropoint/3dtiles/metropoint_top.png 2026-12-01

Survey: `python3 -I tools/massing_parts.py -3120,285,-2920,470 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Metropoint Office at −3040, 378 | OSM h 37.3 m, 25 corners, 36 × 41 m, 1130 m². Small LoD2 roof slivers around 24–27 m belong to adjacent runs | Top and west orbit show a low grey-roofed building with a projecting square plant deck, arched upper panes and a green lower wall on today's plot | fixed: use the contemporary office footprint and terraces from Asbud's plans |
| Recessed base | Retail 599 m² and floor 1 903 m² in Asbud plans | Unavailable in this vintage. The plans show a recess toward the patio and a smaller ground plate below the main block | fixed: two recessed lower tiers to 7.4 m with an east patio cut |
| Lower office shoulders | Floor 2–4 plate 1051 m², floor 5 plate 909 m² | Current plans show the broad lower plate and a south terrace at floor 5 | fixed: full plate to 18.5 m and smaller shoulder to 22.2 m |
| Upper office shaft | Floor 6–10 plate 649 m² | Current plans show a rectangular upper plate, with a wider eastern terrace and narrow strips alongside | fixed: set back the east and south plate edges. Use 11 × 3.7 m = 40.7 m overall |
| Main roof plant | Unmapped as a separate part | Historic roof plant belongs to the demolished block. Current roof plant lacks a usable overhead view | differs: flat slate roof held clear pending evidence of current plant positions |
| Crown Square at −2995, 362 | h 43.9 m, LoD2 27–50 m | Tall stepped offices immediately east of the lane | not ours: existing Crown Square model |
| Crown Tower at −2979, 401 | h 37.3 m, LoD2 4–46 m | Stepped pale and glazed tower beyond the office's southeast side | not ours: existing Crown Tower model |
| Crown Point at −3000, 449 | h 24.1 m, LoD2 23–31 m | Long Prosta office farther south | not ours: existing Crown Point model |
| Proximo II at −2932, 353 | h 42.0 m, OSM | Large separate modern plate beyond the Crown row | not ours: existing Proximo II skin |
| Part at −3061, 289 | h 55.0 m, OSM | North edge of the survey, beyond the old grey roof | not ours: separate northern block |
| Part at −3107, 318 | h 47.2 m, OSM | Opposite side of Karolkowa and outside the tight orbit | not ours: west-side development |
| Part at −3035, 309 | h 20.8 m, OSM | Dark office/residential frontage north of the low historic mass | not ours: adjoining northern frontage |
| Part at −3101, 392 | h 47.2 m, OSM | Construction excavation across Karolkowa in this capture | not ours: separately mapped west-side development |
| Part at −3046, 413 | h 20.8 m, LoD2 ~23 m | Pale building with a mint pitched roof immediately south | not ours: adjacent old range |
| Part at −3046, 459 | h 20.8 m, LoD2 23–24 m | Separate roof across the southern street edge | not ours: beyond Prosta |
| Part at −3012, 409 | h 14.2 m, LoD2 ~17 m | Low block behind the mint roof and Crown shoulder | not ours: separate south/east wing |
| Part at −3032, 418 | h 14.2 m, LoD2 17–18 m | Part of the low fabric behind the historic frontage | not ours: separate south wing |
| Part at −3074, 462 | h 7.6 m, LoD2 4–10 m | Low structure near the southwest survey edge | not ours: south of the office block |
| Part at −3054, 467 | h 4.3 m, LoD2 ~4 m | Small roof south of Prosta | not ours: separate service structure |
| Part at −3058, 467 | h 4.3 m, LoD2 ~3 m | Second small roof south of Prosta | not ours: separate service structure |

## 3. Facade

Use curtain walls on the office faces with grouped double-height fins
and a recessed lobby. The following `kit_rhythm` groupings are the
working divisions of the visible fields in the developer gallery.
Confirm the individual mullion count on a current square-on capture.

| Front | Office rhythm | Floors and base |
| --- | --- | --- |
| Karolkowa | [1, 1, 2, 2, 2, 2, 1, 1] | Ten office levels above the ground-level glazed shops. Retain the tall corner lobby opening across two levels |
| Hrubieszowska return | [2, 2, 1, 1, 2, 2] | Curtain wall with two staggered shoulders. Break the floor runs at the terrace cuts |
| North lane | [1, 2, 2, 2, 2, 1] | Continuous shaft, wider lower plate |
| Patio and rear | Five to eight curtain bays per face, aligned by tier | Darker glass on recessed faces and a glazed ground passage |

Separate vision panels from charcoal spandrels with continuous
`kit_curtain` runs. Give each glass group its nearer silver fin with
`kit_lesenes` and leave the short patio returns with straight mullions.
The Karolkowa first tier omits the sixth group for the upper lobby.
Seat the glazed shops in the dark base below the upper plates.

## 4. Roof

The top image is of the previous building. Use flat slate membrane for
the 40.7 m slab and muted planted deck surfaces on the 18.5 m south and
22.2 m east steps indicated in the plans. Use a shallow dark coping at
each exposed deck edge. A current overhead photo is needed for plant and
guardrail placement.

## 5. Colour and material

Use blue-grey wall and spandrel `#506775`, silver fin accent `#adb7ba`,
and charcoal window frames `#303b43`. Use glass `#75909f`, roof membrane
`#626870`, and green-grey shoulder decks `#69765c`. Shared M_STONE for
solid volumes, M_PANE for office panes, M_PAVILION for the lobby.

## 6. Ground

Keep the lower floor inset at the street corner and open toward the
east patio. Collide with the ground ring so the public paving remains
clear below the overhang. The lobby carries `BIURA 6B` as neutral
address lettering.

## 7. Night and hours

Night check: no night photo (current building searches returned daylight photos and promotional visualizations), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed double-height corner entrance | warm neutral | dusk to dawn | kit_lobby and kit_crown_band |
| letters | small letters above the recessed entrance | warm white | dusk to dawn | BIURA 6B in M_LAMP |

By day and in rain: The west glass reflects the sunset sky while the pale fins catch side light. Wet paving picks up the warm entrance and the brighter letters. Office rows thin out after closing.

## 8. Detail level and budget

L2 triangle budget 2200. Pre-build estimate 1970, including tier shells,
deck structure and small entrance lettering in the base allowance.

```sh
python3 -I tools/facade_budget.py curtain:10:63 lesenes:4:20 shopfront:4 shade:20 --base=450 --budget=2200
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | inset prisms | 3.7 and 7.4 m | under office shoulders | M_STONE, M_PAVILION | Recessed lobby and patio approach |
| shoulders | two stepped prisms | 36 × 41 m envelope, 18.5 and 22.2 m | lower half | M_STONE | Terraces on south and east |
| shaft | flat-topped long prism | about 22 × 34 m, to 40.7 m | Karolkowa side | M_STONE, M_PANE | Eleven levels and silver fins |
| roof | three flat decks | main slab and two terraces | top and shoulders | M_STONE | Dark membrane and planted shoulders |
| entry | glazed lobby and tenant-neutral letters | two floor heights | street corner | M_PAVILION, M_LAMP | Warm-lit recess |
