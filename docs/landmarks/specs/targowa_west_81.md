# Targowa 81 at Plac Wileński

## 1. Identity

A white nine-level slab stands back from Targowa around the square.
Its square loggias alternate with broad windows over the row of
shop glazing. The Targowa end is a pale blind wall split by a narrow
vertical stair slot. A low service volume sits behind the tower.
[Street photographs](https://fotopolska.eu/Targowa_81_Warszawa) and
[building history](https://www.twoja-praga.pl/praga/ulice/2567.html)

## 2. Massing

3D check: refs/targowa_west/3dtiles/targowa_west_top.png 2026-12-04

Survey: `python3 -I tools/massing_parts.py 585,-2453,660,-2384 --heights`.
The tower's square-facing long edge runs from (608.3, −2401.2) to
(640.8, −2425.2). Leave the square and the Targowa setback free.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Apartment slab at 617, −2417 | 7 corners, 40 × 16 m, 645 m², h 30.7 m, LoD2 about 30–32 m | Eight residential rows above a taller commercial ground storey (9 × 3.2 m plus roof edge and shop allowance). Pale wall, mostly flat deck | fixed: 29.8 m body and 30.25 m perimeter |
| Long roof bar | 32 m LoD2 band over 255 m² | Setback service roof on the inland half, grey cap. Low support rack on the street side | fixed: 32 m service bar with a shallower street-side deck |
| Rear podium at 615, −2435 | 29 × 11 m, 312 m², h 4.3 m, LoD2 near 4 m | One-storey broad dark deck against the back wall. Skylights punctuate it | match at 4.1 m |
| Garage head at 621, −2447 | 34 m², h 4.3 m, LoD2 near 6 m | Short pale roof riser at the north end of the service terrace | fixed: cap at 5.7 m |
| Garage at 602, −2433 | 32 m², mapped 4.3 m, LoD2 at grade | Small at-grade cover on the northwest side of the rear podium | fixed: low grey roof less than half a metre above grade |
| Garage at 611, −2440 | 92 m², mapped 4.3 m, LoD2 at grade | Long at-grade garage strip behind the dark deck | fixed: low flush roof with the yard access open |
| Cyryla i Metodego 1 | Outside survey box at 568, −2356 | Long bar on its own street, behind the square | not ours: separate Cyryla frontage |
| Sobór and church precinct | Outside survey box | Green domes, walled garden and long blocks set back across Cyryla i Metodego | not ours: existing cathedral site and precinct |

## 3. Facade

Across the square-facing wall, provision the alternating loggia and
casement rhythm `[0.85, 1.4, 0.85, 1.4, 0.85, 1.4, 0.85, 1.4, 0.85, 1.4, 0.85, 1.4, 0.85, 1.15]`.
There are eight visible upper rows. Fit `kit_loggia` for the seven
plaza stacks and `kit_casement` with `Bars.THIRDS` for wider
windows. The north end reads `[-2.1, -0.35, -1.9]` with the
stair slit at the central narrow division and low punched lights at
ground. The opposite return exposes stacked recesses with one additional stack in the budget and a rhythm
`[-0.8, 1.4, 0.85, 1.4, -0.75]`. Rear openings use a regular grid.
Keep the glazed ground-floor businesses and their shade band.
Show the restaurant's separate Kameralna entrance and the broader
service panes facing the square. Use the invented fascia `CHLUPKA` (Little Slurp) over the Kameralna door. [Entrance and address](https://www.slinkacieknie.pl/lokal/restauracja-zrodlo/)

The large green rooftop
advertisement is incidental and may be represented by its mounting
rack if it still reads in the Phase 2 comparison.

## 4. Roof

`refs/targowa_west/3dtiles/targowa_west_top.png` shows a pale-rimmed
grey deck and an inset, darker long plant roof with small vents.
The rear podium roof is a separate dark rectangle with scattered
pale skylights. Keep the lower yard roofs at grade.

## 5. Colour and material

Wall off-white `#dfddd1`, loggia accent taupe `#807569` and
frames pale grey `#f9f7f0`. Main roofs weathered grey
`#585a62`, service roof charcoal `#48474b`. Use M_STONE,
M_PANE and M_PAVILION.

## 6. Ground

Use solid wall collision around the body and podium where they meet
grade. Preserve the planted square and paths in front. The yard survey
found an open 89 m² rear recess at (603, −2423), with a 19 m gap
towards the estate. No gate crosses that opening. Glass storefronts face
the square beneath a narrow overhang.

## 7. Night and hours

Night check: no night photo (road images face along Targowa and miss the square elevation), family default

Family: residential grid, screens and shop glass

Profile: panel_estate

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | narrow Targowa end slot | neutral white | dusk to dawn | kit_stair_strip with panel_estate and a small M_PAVILION landing |
| lobby | square-facing residential entry and adjacent shops | warm cream at entry, warm neutral in shops | entry dusk to dawn, shops dusk to 01:00 | kit_lobby and kit_shopfront with closing glass |

By day and in rain: Sun picks out the depth of the loggia wall and the pale stripe across the roof. At night wet paving reflects the shops and entrance below the quieter flats.

## 8. Detail level and budget

L2 triangle budget 2900. Pre-build estimate 2634. Phase 1 checks
the turntable and reference comparison. Use the closeups in Phase 2.

```sh
python3 -I tools/facade_budget.py casement_dressed:112 loggia:64 panes:120 stair_strip:1:9 shopfront:8 shade:8 canopy:1 --base=280 --budget=2900
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | rectangular prism with small plan step | 40 × 16 m, 29.8 m high | Plac Wileński | M_STONE warm white | White slab and blind stair end |
| crown | low inset service bar and rim | 32 m high | inland roof half | M_STONE grey | Long raised roof volume |
| service | flat podium, headhouse and yard covers | 4.1 m, 5.7 m and under 0.5 m high | behind the slab | M_STONE charcoal | Low rise behind the tower |
| housing | kit_loggia and kit_casement | eight rows | square face and return | M_PANE and M_STONE | Dark recesses alternating with wide glass |
| shops | kit_shopfront and kit_lobby | eight lower bays | square front | M_PAVILION and M_STONE | Underlit street base |
