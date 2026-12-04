# Editorial offices at Słupecka 6

## 1. Identity

The Ochota editorial office pairs a rebuilt pre-war house with a
stone-clad corner extension and a glazed connection. The street view
shows squared green-grey casements, a dark ground floor and a thin
projecting roof over the setback conference room and terrace.
[Architect's project](https://trzebiatowskiarchitekci.pl/polityka)
[Mostostal's account of the two wings and link](https://www.mostostal.waw.pl/realizacje/ogolne/budynek-redakcji-tygodnika-polityka-przy-ul-slupec)

## 2. Massing

Use only the named OSM outline at Słupecka and Odrzykońska. Start
at its southwest corner (−2857.6, 1502.9) with local u toward the
northeast along (0.23, −0.973). The top and all orbits are coarse
terrain imagery without readable walls or roof edges. Use the OSM
plan, street photos and the contractor's wing description for the
separation below. The 3D manifest lists 2026-12-04.

3D check: refs/polityka_bldg/3dtiles/polityka_bldg_top.png 2026-12-01

Survey: `python3 -I tools/massing_parts.py -2900,1430,-2725,1555 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Polityka at −2840, 1480 | Named 26-corner outline, 49 × 26 m, 988 m², h 20.8 m. Negligible LoD2 sliver near southwest corner | Tiles unresolved. Contractor confirms two wings and a connector; street image resolves the southeast end | fixed: split the single mapped height into two ranges, a connector and a setback upper room |
| South corner extension | South end of named outline, about 20 × 20 m | Street image resolves a dark base with four rows above under a rooftop terrace | fixed: five-level body to 18.5 m using 3.7 m average |
| North adapted house | Northern part of same outline, narrow west side with stepped end | Tiles unresolved. Contractor records a five-level existing house | fixed: retain the north range with a slightly lower 17.6 m flat roof |
| Central link | Narrow middle of named outline | Contractor describes a connector. Photo at a shallow angle leaves the yard face and roof indistinct | fixed: use a recessed dark connector to 16.7 m with the west yard notch open |
| Terrace and rooftop room | Upper storey included in mapped h 20.8 m | The Słupecka street photo and publisher's roof photo show a setback room, slim canopy and terrace | fixed: use a pale flat canopy to 22.1 m over a smaller upper room |
| Part at −2729, 1520 | h 20.8 m, LoD2 23–25 m | Unresolved, across the eastern edge of the survey | not ours: separate east-side houses |
| Part at −2747, 1479 | h 20.8 m, LoD2 17–20 m | Unresolved, beyond Odrzykońska's opposite block | not ours: separate eastern residence |
| Part at −2747, 1508 | h 20.8 m, LoD2 16–26 m | Unresolved, east of the opposite courtyard | not ours: existing east residential wing |
| Part at −2845, 1537 | h 20.8 m, LoD2 20–22 m | Cream and grey housing opposite in the Słupecka street run | not ours: across Słupecka |
| Part at −2762, 1555 | h 17.5 m, LoD2 ground-only sliver | Unresolved near southeast limit | not ours: separate southern edge outline |
| Part at −2779, 1550 | h 17.5 m, LoD2 ~20 m | Unresolved near southeast limit | not ours: separate Słupecka frontage |
| Part at −2794, 1492 | h 17.5 m, LoD2 17–20 m | Street-side tenements on the far side of Odrzykońska | not ours: opposite L-shaped block |
| Part at −2805, 1545 | h 17.5 m, LoD2 20–22 m | Housing on the south side of Słupecka | not ours: opposite residential building |
| Part at −2866, 1488 | h 17.5 m, LoD2 21–22 m | Unresolved behind the north range | not ours: Andrzejowska block adjoining the rear yard |
| Part at −2883, 1530 | h 17.5 m, LoD2 20–23 m | Pale tenement at the southwest junction in street context | not ours: separate corner housing |
| Part at −2894, 1459 | h 17.5 m, LoD2 ground-level only | Unresolved northwest of the site | not ours: across Andrzejowska |
| Part at −2863, 1444 | h 14.2 m, LoD2 18–19 m | Unresolved at northwest edge | not ours: separate northwest range |
| Part at −2864, 1470 | h 14.2 m, LoD2 18–19 m | Unresolved west of the north wing | not ours: Andrzejowska housing |
| Part at −2889, 1438 | h 14.2 m, LoD2 near ground | Unresolved at northwest edge | not ours: opposite-side outline |
| Part at −2869, 1553 | h 10.0 m, LoD2 5–6 m | Unresolved south of Słupecka | not ours: courtyard outbuilding |
| Part at −2883, 1549 | h 4.3 m, LoD2 near ground | Unresolved south of Słupecka | not ours: separate small rear structure |
| North party-wall continuation | Adjacent mapped street block 1092870340 touches northern end beyond survey centre box | Tiles unresolved, separate extent north of the break in the office roof | not ours: existing street block, with its own outline |

## 3. Facade

Use four rows of green-grey windows over a charcoal glazed ground
floor on the south extension. The Słupecka face has the working
`kit_rhythm` `[1, 1, 1.2, 1.2, 1, 1]` with narrow edges and the
stronger entry group at the corner. On Odrzykońska use
`[1, 1, 1, 1, 1, -0.6, 1.3, 1.3, 1, 1, 1]` split at
the dark connector. The street photos are oblique and trees obscure
several bays. Check these divisions in a square-on view for the facade
build. Give the older north range smaller punched openings and the
connector unbroken ribbon glass. Keep yard-side casements simple.
Place red editorial lettering above the Słupecka entry.

## 4. Roof

Use flat grey membrane on both wings, with a lower, darker join.
Recess the upper conference room to expose a south and east terrace
and extend its thin pale roof as the canopy visible from Słupecka.
Use the darker roof behind this street corner. The supplied top
image cannot resolve separate plant. The roof photo confirms an
accessible terrace.
[Publisher's terrace photograph](https://www.polityka.pl/opolityce/1571443,1,o-wydawnictwie-polityka.read)

## 5. Colour and material

Use light ivory stone `#d3d1c7`, charcoal plinth `#44484a` and
green-grey window frames `#57716d`. Use muted blue-grey glazing,
`#676970` roof membrane and `#96999a` canopy metal. M_STONE,
M_PANE and M_PAVILION are shared.

## 6. Ground

Keep the main Słupecka door inside the dark corner base. Use a modest
`REDAKCJA` fascia over the entry. Keep the adjoining pavement and west
service recess clear.
Collide around the exterior footprint, including the west courtyard break.

## 7. Night and hours

Night check: no night photo (address and publisher searches returned daylight images), family default

Family: office tower, neon and letters

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glazed Słupecka corner entrance | warm cream | dusk to dawn | kit_lobby |
| letters | over the corner entrance | subdued red | dusk to 01:00 | REDAKCJA in M_LAMP, with hour cutoff pending |
| stairwells | glazed link facing the yard | neutral white | dusk to dawn | kit_stair_strip with glass_lantern |

By day and in rain: Low sun catches the south stone and the canopy rim. The dark plinth sets off the warm door, which reflects with the small red sign in wet pavement. The office runs thin out late.

## 8. Detail level and budget

L2 triangle budget 1600. Pre-build estimate 1435, with the canopy,
shells, lights and sign allotted in the massing allowance.

```sh
python3 -I tools/facade_budget.py casement:90 casement_dressed:36 ribbon:5:6 panes:30 shopfront:2 canopy:1 shade:12 --base=265 --budget=1600
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street extension | flat prism | about 20 × 20 m, 18.5 m high | Słupecka corner | M_STONE, M_PANE | Pale stone above dark base |
| north range | stepped flat prism | about 26 × 21 m, 17.6 m high | northern party wall | M_STONE, M_PANE | Adapted earlier wing |
| link | narrow inset prism | 16.7 m high | between wings | M_STONE, M_PANE | Dark seam and garden recess |
| terrace | setback prism and thin cap | room to 21.7 m, canopy to 22.1 m | south roof | M_STONE | Setback conference room and canopy |
| entry | glazed lobby and letters | one ground level | Słupecka corner | M_PAVILION, M_LAMP | Editorial entrance under the canopy line |
