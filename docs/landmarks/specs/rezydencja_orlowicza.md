# Rezydencja Orłowicza

## 1. Identity

At Mieczysława Orłowicza 12, the 2015 residence reads as a narrow
pale-stone slab with repeated glass balconies, a recessed dark belt
halfway up and a setback top floor. Mostostal records nine storeys and
three ground-floor service premises.
[Mostostal](https://mostostal-sa.pl/zrealizowane/rezydencja-orlowicza/)

## 2. Massing

3D check: refs/rezydencja_orlowicza/3dtiles/rezydencja_orlowicza_top.png 2026-12-01

Use the named shell alone, aligned along the access lane. The short
north face starts at (580.8, 284.3) and follows the axis to (592.7, 280.6).
Depth runs south. Preserve the large east-side jog and simplify the
102-point west wall to its main plane. The standard review date is above.
The supplied image manifest records the capture on 2026-12-03.

`python3 -I tools/massing_parts.py 510,212,670,394 --heights`

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Lower residence | Named 102-corner outline, 19 × 40 m, 597 m², 7.6 m tag and no LoD2 | Dark ground base and three light upper rows, about 4 × 3.2 m. West side straight, east side steps outward near the southern half | fixed: base to 3.65 m, lower stone to 13.25 m, clean building-scale steps |
| Recessed middle floor | Within same outline | A continuous dark recessed storey between the two light groups, especially clear on the west and south faces | fixed: 0.45 m setback from 13.25 to 16.45 m |
| Upper residence | Within same outline | Three more stone rows, about 9.6 m, over the dark belt. The lane side continues straight. The top shows a shallow shoulder on the east side | fixed: 26.05 m terrace level, with the 6 m lower east jog narrowing to about 2.4 m at the upper shoulder |
| Setback ninth floor and roof | Same outline, no height split | Pale grey setback floor above a terrace lip. Narrower on the north, two visibly separated roof fields with a planted north patch and pale grey south deck | fixed: staggered attic to about 29.2 m with pale grey membrane and muted planted terrace |
| South one-storey projection | No separate tag immediately beside the residence. Its neighbours have their own garage outline | Pale upright plinth under the narrow end, with a shallow roof terrace behind the south edge, visible above the garage court | fixed: shallow 3.65 m southern extension, projecting 1.6 m toward the garage court |
| Roof plant | No separate footprints | Compact groups of small grey raised units along the roof centre with clear deck around them | fixed: simple low blocks; tallest unit reaches about 30.3 m |
| Part at 656, 364 | h 40.6 m, LoD2 about 34–37 m | Independently roofed high slab at the far southeast of the surrounding estate | not ours: southeast flats |
| Part at 584, 231 | h 30.7 m, LoD2 about 27–30 m | Separate pale stepped slab toward the north | not ours: north flats |
| Part at 624, 273 | h 30.7 m, LoD2 about 33–37 m | Taller pale flat-roof slab at the northeast, screened at ground by trees | not ours: first east slab |
| Part at 642, 317 | h 30.7 m, LoD2 about 33–37 m | Separate pale flat-roof slab to the east and south, behind the wooded gap | not ours: second east slab |
| Part at 517, 261 | h 27.4 m, LoD2 most roof near 26 m | Long west apartment range beyond the access lane | not ours: west estate |
| Part at 523, 325 | h 20.8 m, OSM only | Separate flat-roof housing in the west complex | not ours: west of the first opposite block |
| Part at 550, 305 | h 20.8 m, OSM only | Modern flat-roof building facing the site across the parking and access lane | not ours: first opposite block |
| Part at 562, 342 | h 20.8 m, OSM only | Second modern block on the lane's west side, partly hides the south end in oblique angles | not ours: southern opposite block |
| Part at 567, 265 | h 4.3 m, OSM only | Low park-side service form north of the lane entrance | not ours: separate service outline |
| Part at 609, 346 | h 4.3 m, OSM only, 55 × 20 m garage outline | Two low parallel garage rows and the open driveway between them, confirmed by Street View | not ours: independent garage court south of the residence |
| Part at 614, 241 | h 4.3 m, OSM only | Small service form mostly screened by the trees and north flats | not ours: north estate service outline |
| Part at 640, 384 | h 4.3 m, LoD2 mainly 5–8 m | Low complex beyond the south end of the garage court | not ours: separate retail outline |

## 3. Facade

On the lane-facing west side, read the repeated alternation of narrow
punched windows and broad balcony groups in the 072 face and July 2026
Street View. Encode the grouping with `kit_rhythm`
`[1.4, 0.7, 1.5, 0.75, 1.5, 0.75, 1.5, 0.75, 1.1]`, from north to
south. Put four stacks of projecting glazed balconies and one shallower
end stack in the broad groups, with single casements in the narrow ones.
Keep balcony depths near 1.2 m and use `Rail.GLASS`. The garage-facing south end shows three small
openings per stone row in the 342 face and the 2022 Street View.
Use `[0.8, 0.8, 0.8, -0.7]` there, reserving the blind edge for the
service side. Start the count at the west edge. The two main east runs
use `[1.25, 0.9, 0.85, -1.0, 0.8]` and `[0.8, 1.25, 0.85, 1.35]`
from south to north. These place the stair recess between punched bays
and alternate pairs of windows with loggias near the jog. Use simpler
punched panes on the screened north end. Dress the street glazing with
brown-grey frames and `Bars.MULLION`. The recessed middle level uses dark
glazing in the same axes and the roof floor omits the corner bays. Give
the three shopfront groups three glazed modules each around the separate
lobby. The pale garage-court wall has seven slender dark uprights.

## 4. Roof

From `rezydencja_orlowicza_top.png`, use two main flat deck fields.
The north field has an olive-grey planted strip and small pale areas
around plant. The southern field is mostly pale grey with a compact
line of mechanical boxes. The central step separates a small western
roof block from a longer eastern one. Use a low stone lip at the
surviving terrace ledges and a few plant boxes, without replicating the
scan's jagged shadows.

## 5. Colour and material

Use pale natural stone `#d9d4ca`, a smoky blue-grey accent at the
middle floor and base `#505b64`, and deep brown-grey window frames
`#3f3632`. Use grey-green glass `#81989b` for balcony panels.
Walls and parapets are M_STONE, panes are M_PANE, and the lobby is
M_PAVILION. Roof membrane is `#a7a69f` with a planted patch `#73765d`.

## 6. Ground

The entry and commercial base face the parking lane on the west.
Keep collision on the ground shell and south terrace wall, with the
parking bays, garage driveway and sidewalk clear. Add the entry canopy
and separate glazed lobby in the facade phase. The long garage court
is a separate map building.

## 7. Night and hours

Night check: no night photo (developer and address search results show daylight exteriors and interior listings), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | slender recess on the east return next to the jog | muted neutral white | dusk to dawn, sparse late | kit_stair_strip with flats_warm |
| lobby | recessed main entrance on the lane | warm cream | dusk to dawn | kit_lobby with M_PAVILION |

By day and in rain: The west stone warms and glass balconies reflect the sky as the sun drops. The wet parking lane catches the lobby and lit flats in small patches, with the lobby brightest.

## 8. Detail level and budget

L2 triangle budget 2700. The pre-build plan is 2416 triangles, including
590 for the shell, deck and rooftop volumes. Review the massing turntable
and top comparison first. After the facade build use the four-side
closeups from day through the dead of night.

```sh
python3 -I tools/facade_budget.py casement_dressed:68 loggia:40 balcony_run:22 panes:36 shopfront:3 shade:18 stair_strip:1:8 canopy:1 --base=590 --budget=2700
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | recessed prism and low southern projection | 3.65 m to lower stone | ground | M_STONE charcoal and M_PAVILION | Dark shop level and garage-end terrace |
| lower | stepped prism | up to 13.25 m, 40 m long | three stone rows above base | M_STONE | Straight lane wall and stepped park side |
| belt | recessed prism | 3.2 m high | from 13.25 to 16.45 m | M_STONE and M_PANE | Single dark middle row |
| upper | stepped prism | tops at 26.05 m | three rows above belt | M_STONE pale stone | Terrace and return shoulders |
| attic | stepped flat roof and plant | primary roof around 29.2 m | behind terrace lip | M_STONE membrane and muted green | Planted north and pale south deck |
| lane | kit_rhythm, kit_casements, kit_loggia and kit_balcony_run | nine grouped axes | west street elevation | M_PANE and glazed rail | Wide balcony stacks alternating with narrow windows |
| stair and lobby | kit_stair_strip and kit_lobby | one bay each | east jog and ground-floor west | M_PANE and M_PAVILION | Small neutral stair lights and warm entrance |
