# Wydział Elektroniki i Technik Informacyjnych

## 1. Identity

Kazimierz Thor's six-storey Electronics building at Nowowiejska 15/19
has a long front bar, four tall teaching wings, two projecting street
entrances with Stanisław Preyzner mosaics and lower lecture theatres
between the wings. Two newer laboratory blocks extend the western wings.
[Warsaw University of Technology](https://www.pw.edu.pl/kampus/gmach-elektroniki)

## 2. Massing

3D check: refs/pw_elektroniki/3dtiles/pw_elektroniki_top.png 2026-12-01

The local Tiles source log dates the capture to 2026-12-03.
Map survey uses `python3 -I tools/massing_parts.py -945,1606,-727,1726 --heights`.
The named footprint starts at (−903.9, 1642.6) with its long axis
(0.99841, 0.05635). Keep all three spaces between the south wings open
above the low auditoria. Each separate roof and lower annex has its own height.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Nowowiejska spine | Named 53-corner comb, 151 × 46 m, 3235 m², h 27.4 m; LoD2 main bands at 26 and 28 m | Six teaching levels × 3.7 m plus deeper ground and roof edge, with a straight grey deck | fixed: continuous 24.8 m roof over the teaching bar |
| Original west wing | First finger of named outline, 16 × 45 m | Tall pale wing ending against the first laboratory block, with a narrower grey raised roof strip | fixed: 24.8 m body and a raised roof strip |
| Original middle-west wing | Second finger, 15 × 40 m | Tall stepped box at the second laboratory, with a lifted roof band | fixed: 24.8 m body and a raised roof strip |
| Original middle-east wing | Third finger, 15 × 40 m | Full-height pale blind end, flat roof and a raised narrow cap inboard | fixed: 24.8 m body and a raised roof strip |
| Original east wing | Fourth finger, 15 × 40 m | Full-height pale blind end, with a deep street-facing return and raised flat cap | fixed: 24.8 m body and a raised roof strip |
| West laboratory at −898, 1694 | 16 × 15 m addition, h 20.8 m | Six smaller levels with grey and olive panels and paired raised open frames on the roof | fixed: 22.4 m lab deck with open frames up to 24.7 m |
| Middle-west laboratory at −853, 1692 | 20 × 16 m addition, h 20.8 m | Second six-level block on the same south line, separated by one open slot | fixed: 22.4 m lab deck and matching raised frames |
| West entrance at −873, 1634 | 17 × 10 m projection, h 7.6 m, LoD2 about 10 m | Two levels beneath a flat dark cap, upper mosaic box over a recessed entrance | fixed: 10.6 m pavilion with inset ground level |
| East entrance at −783, 1639 | 17 × 10 m projection, h 7.6 m, LoD2 about 10 m | Second low detached-looking projection attached to the street spine, with its own mosaic face | fixed: matching 10.6 m profile including the ground recess |
| West lecture theatre at −874, 1666 | 30 × 27 m outline, h 7.6 m, LoD2 roof at 12 m with plant near 15 m | Low T-shaped volume between fingers, narrowing to a slightly tapered long hall with a raised box | fixed: low connector at 10.2 m, flat hall at 11.7 m and a raised plant box |
| Centre transverse link at −829, 1660 | 30 × 6 m outline, h 7.6 m, LoD2 about 12 m | Low band against the main block across the middle slot | fixed: 10.2 m roof over the link |
| Centre lecture theatre at −830, 1668 | 11 × 16 m outline, h 7.6 m, LoD2 11–14 m | Shorter central hall projecting from its low transverse link under a flat grey roof | fixed: 11.1 m hall and pale raised plant box |
| East lecture theatre at −785, 1671 | 30 × 27 m outline, h 7.6 m, LoD2 12–15 m | Long low hall with a muted orange end, grey roof and narrow raised plant box | fixed: low connector at 10.2 m, flat hall at 11.7 m and raised plant |
| Small east infill at −796, 1666 | 39 m² garage tag, h 4.3 m | Small low roof against the tall wing in the recess beside the east theatre | fixed: small attached service volume under 4 m |
| Part at −786, 1709 | Separate 71 × 20 m outline, h 4.3 m | Long low roof south of the two eastern finger ends | not ours: separated behind the school |
| Part at −744, 1715 | Detached 16 × 11 m outline, h 4.3 m, LoD2 about 7 m | Small roof at the east access road | not ours: detached outbuilding |
| Part at −843, 1726 | Detached 12 × 7 m service outline, h 4.3 m | Low separate utility roof by the southern grounds | not ours: service building beyond the forecourt |
| ITC | Named outline beyond Rektorska | Taller Nowowiejska front with two wings around the roofed court | not ours: existing ITC site |
| Stołówka | Named outline beyond Rektorska | Low canteen and west service roof | not ours: separate site in this row |
| ITB | Named outline to the southwest | Long narrow slab with lower end roofs | not ours: separate site in this row |
| Housing across Polna and Main Building across Nowowiejska | Separate urban blocks and Gmach Główny PW outline | Tall tenements and stepped apartment blocks beyond the school grounds, with the campus north of Nowowiejska | not ours: buildings outside the Electronics block |

## 3. Facade

On Nowowiejska, the six bands read as close three-light classroom
windows separated by warm spandrel panels. Group the north elevation
west to east with `kit_rhythm` as
`[9 × 1, -0.75, 15 × 1, -0.6, 8 × 1, -0.6, 15 × 1, -0.75, 9 × 1]`.
The two low projections overlay the bottom bands around the axes at
u=31 m and u=120 m. Each has a blind full-width mosaic gable and five
side lights above a recessed entrance. Use `kit_ribbon` for the long
rows, `kit_shade` where concrete overhangs the glazing, and flat opaque
fields for both distinct mosaics.

The original west and east outer faces have a blind end strip, then a
long row of paired frames. Read the street-facing west return
`[-1.3, 7 × 1, -0.7, 8 × 1]` from the corner. On the east return
use `[-1.3, 8 × 1, -0.7, 7 × 1]`. The old south tips have narrow stair
glazing on their pale blind walls. Use regular pane grids in the inner
courts. The lab ends get dark horizontal glazing behind alternating
grey and olive spandrels and the dark fin lines. Use `kit_curtain` with
four wide fields per end and a narrower end field at each corner.
[North entrance and upper pavilion](https://fotopolska.eu/1637243,foto.html)
[West pavilion mosaic](https://fotopolska.eu/2075946,foto.html)
[Laboratory extension](https://fotopolska.eu/2709150,foto.html)

## 4. Roof

The top and south orbit show a flat grey spine and long raised
roof strips with broader ends down the original four fingers. The lecture
halls have charcoal flat tops with pale equipment enclosures. The new
laboratory decks are lower than the original comb and carry paired
open, slightly raked metal frames near their south edges. The street
pavilion caps are plain dark grey.

## 5. Colour and material

Use warm light plaster `#d2cebf`, muted brick accent `#aa7157` and
pale window frames `#f4f4ee` around blue-grey glass `#647986`. Main roof membrane is `#6b7078`,
the raised old roof bands are slightly lighter and the new lab roof
frames are cool zinc grey. Use M_STONE, M_PANE and M_PAVILION.

## 6. Ground

Set the two entrances under their cantilevered mosaic boxes, with
recessed glazed doors and the right-hand access ramp. Keep the front
garden and the three south courts open around the lower halls. Use
solid collision around the building volumes at grade. The south
forecourt remains free under the laboratory wings' projecting roofs.

## 7. Night and hours

Night check: no night photo (campus and address searches returned the Main Building illuminations or daylight Electronics views), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | under the two mosaics on Nowowiejska | warm white | dusk to closing | kit_lobby with closes enabled |
| stairwells | slim glazed strips on the old south tips | neutral white | evening, sparse late | kit_stair_strip with office_rows |

By day and in rain: Low sun warms the west laboratory face and the old cream end walls. The north path reflects two pools of lobby light, with only scattered classroom bands late.

## 8. Detail level and budget

L2 triangle budget 2990. The staged kit plan counts 2720 triangles with
360 in the massing and other shared allowance. Review top and orbit
pairs in Phase 1 and the facade and night sheets in Phase 2.

```sh
python3 -I tools/facade_budget.py ribbon:6:56 ribbon:12:15 ribbon:24:9 panes:156 curtain:4:30 stair_strip:4:5 lesenes:2:9 shade:28 canopy:2 --base=360 --budget=2990
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| comb | continuous flat prism | 151 m wide, four legs to 40–45 m | named outline | M_STONE plaster and membrane | Long bar and four teaching wings |
| labs | two lower prisms and open roof frames | about 16 × 15 m and 16 × 20 m | two western south tips | M_STONE cool concrete and zinc | Recent additions extend two fingers |
| theatres | stepped low prisms | three halls 11–16 m across | between comb fingers | M_STONE plaster, brick and membrane | Preserves low gaps between wings |
| entrances | projecting flat prisms with inset bases | two 10 × 17 m volumes | Nowowiejska | M_STONE and M_PAVILION | Paired mosaic boxes above recessed doors |
| teaching fronts | kit_ribbon, kit_stair_strip, kit_shade | six main levels | along spine and outer wings | M_STONE and M_PANE | Horizontal rows split by stairs |
| mosaic fronts | flat fields, kit_lobby and kit_canopy | two gables | north pavilion tips | M_STONE and M_PAVILION | Mosaic above a lit doorway |
