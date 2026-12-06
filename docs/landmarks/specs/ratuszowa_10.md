# Ratuszowa 10

## 1. Identity

The Syrkuses' Praga I bar runs east along Ratuszowa to Kameralna. Three
rows of domestic windows, five salmon stair projections and a pale rim
over the long charcoal roof distinguish it from the taller flats behind.
[Jagiellońska and Ratuszowa estate inventory](https://www.twoja-praga.pl/praga/ulice/8057.html)

## 2. Massing

3D check: refs/ratuszowa/3dtiles/ratuszowa_top.png 2026-12-04

Survey: `python3 -I tools/massing_parts.py 385,-2575,477,-2483 --heights`.
Set the long axis from (417.8, −2524.1) towards (471.5, −2564.2).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Ratuszowa 10 at 446, −2543 | 67 × 11 m, 616 m², h 10.9 m, LoD2 11–12 m | Three residential rows, 3 × 3.2 m plus basement plinth and roof edge. Straight 67 m bar and shallow dark grey deck | match at 10.8 m plus a 0.48 m pale roof rim |
| West stair projection | First street jog, 6.9 m along the bar | Salmon shaft close to the west gable, below the rim | fixed: separate 10.1 m volume |
| West-middle stair projection | Second street jog, 20.2 m along the bar | Salmon shaft between the next two window groups | fixed: separate 10.1 m volume |
| Middle stair projection | Third street jog, 33.7 m along the bar | Central shaft under the straight roof edge | fixed: separate 10.1 m volume |
| East-middle stair projection | Fourth street jog, 47.1 m along the bar | Salmon shaft between the east-side window groups | fixed: separate 10.1 m volume |
| East stair projection | Fifth street jog, 60.1 m along the bar | Shaft set back from the Kameralna gable | fixed: separate 10.1 m volume |
| Roof vents | Small upstands share the bar's LoD2 band | Low grey and cream vent groups along the centre of the deck | fixed: five simplified vent groups, detailed stacks in Phase 2 |
| Kindergarten at 432, −2498 | 31 × 12 m, 374 m², h 7.6 m, LoD2 9 m | Separate pale low building with a dark deck in its own yard | not ours: detached kindergarten behind the street bar |
| Shed at 445, −2488 | 7 m², h 4.3 m, OSM only | Screened small structure at the kindergarten's yard | not ours: kindergarten grounds |
| Garage at 466, −2532 | 57 m², h 4.3 m, OSM only | Low patch screened by trees and behind the bar | not ours: separate court structure |
| Jagiellońska 46 at 408, −2479 | Outside survey box | Similar slim three-storey bar turns down Jagiellońska across a green gap | not ours: existing `jagiellonska_praga_i` |

## 3. Facade

Read the Ratuszowa face west to east. Use five blind stair widths
(`-0.72`) and 20 residential bays in the visible rhythm
`[1.15, -0.72, 1.2, 0.8, 1.25, 0.8, -0.72, 1.2, 0.8, 1.25, 0.8, -0.72, 1.2, 0.8, 1.25, 0.8, -0.72, 1.2, 0.8, 1.25, 0.8, -0.72, 1.1, 0.8, 1.1]`.
Trees hide parts of the intermediate groups in the panorama. The five
stair divisions are visible in plan and in the street photos. Fit
`kit_casement` with `Bars.MULLION` on three rows. Line up the narrow
stair panes independently with the salmon projections. Use six panes per
glazed stair return. The Kameralna gable has two columns, `[1, 0.85]`,
within broad blind margins. Use a quiet 21-column courtyard grid on three rows.
Add shade below the continuous pale rim and a dark plinth at grade.

## 4. Roof

In `refs/ratuszowa/3dtiles/ratuszowa_top.png`, the long graphite deck
with pale coping is continuous. Group the visible vent shapes around
the centre line. Keep the five projection tops lower than the main rim.

## 5. Colour and material

Wall pale buff `#c7b8a2`, accent salmon masonry `#a27365` and frames
grey ivory `#efede7`. Use charcoal-blue `#53555c` for the M_STONE roof
and M_PANE for Phase 2 glazing.

## 6. Ground

Solid masonry and stair entrances meet the grass strip along Ratuszowa.
Leave the street setback, the sidewalk and Kameralna clear. The yard
survey's open courts belong to detached structures deeper in the estate.

## 7. Night and hours

Night check: no night photo (available night road images do not resolve the building), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | five salmon shafts toward Ratuszowa | soft amber | dusk to dawn | kit_stair_strip with flats_warm and a small M_PAVILION landing |

By day and in rain: The long northwestern face takes late sun. Scattered warm flats and stair panes reflect faintly on wet paths under brighter street lamps.

## 8. Detail level and budget

L2 triangle budget 1350. Pre-build estimate 1218. Phase 1 uses the
turntable and reference comparison. Phase 2 adds the facade closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:60 panes:63 stair_strip:5:3 shade:6 chimney:10 --base=200 --budget=1350
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| bar | tapered prism and flat deck | 67 × 9.5 m, 10.8 m high | Ratuszowa | M_STONE buff and charcoal | Long unbroken low roof |
| risalits | five stepped prisms | 3 m wide and 1–2 m proud | northwestern face | M_STONE salmon | Stair rhythm breaks the long wall |
| roof rim and vents | low wall and small blocks | 0.48 m rim | roof perimeter and centre line | M_STONE pale masonry | Pale border and dark membrane |
| street openings | kit_casements and kit_stair_strip | 20 bays, three residential levels | Ratuszowa | M_PANE and M_STONE | Paired and wide flats between stairs |
| court openings | kit_panes | 21 bays, three levels | southeast | M_PANE | Regular garden-side glazing |
