# Kamienica Muranów

## 1. Identity

KAPS Architekci's 2016 apartment building at Dzielna 72 wraps the
Bellottiego frontage in a white wall with two rounded corners and tall,
dark window slots. Short returns toward the older houses step down to
planted terraces. The long upper penthouse sits back from the white rim.
[Volumetric's completed projects](https://www.volumetric.pl/pl/zrealizowane)

## 2. Massing

3D check: refs/kamienica_muranow/3dtiles/kamienica_muranow_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -3030,-1125,-2855,-955 --heights`.
The capture manifest in `3dtiles/SOURCES.md` dates the supplied images December 4.
Follow the named 67 × 30 m outline. The long axis runs from Pawia to
Dzielna along `(0.410, 0.912)`. Both rounded corners and the open rear
court have a larger effect on the silhouette than the small edge notches.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main arc-ended block at −2940, −1043 | Kamienica Muranów, 55 corners, 1012 m², 24.1 m tag, OSM only | Dark recessed base and six bands of flats across the long white wall. The white rim rolls around both corners | fixed: 22.4 m rim over the recessed base, with both rounded corners intact |
| Pawia step against the old houses | Northwest end of same outline | Low narrow terrace beside the pale pitched roof of the older house | fixed: lower white return with a planted roof at 16.2 m |
| Dzielna step against no. 74 | Southwest end of same outline | Five levels, then the lower green terrace before the taller rounded corner | fixed: 16.2 m step with green terrace, followed by the rounded 22.4 m shoulder |
| Central penthouse | No separately mapped part | Long charcoal top level set back from the street and short of both corners, with brown-green roof | fixed: 3.2 m setback level over the main run |
| Corner terraces and plant | No separately mapped parts | Green south shoulder, darker north shoulder, light core caps and dark mechanical equipment | fixed: separate terrace colours and simple plant blocks |
| −2886, −1065 | 1446 m², 37.3 m, OSM only | Large construction-era shell opposite Bellottiego | not ours: across the street |
| −3028, −1011 | 748 m², 37.3 m tag, LoD2 30–35 m | Tall isolated slab beyond the west side of the block | not ours: separate housing |
| −2989, −1019 | 744 m², 30.7 m tag, mixed LoD2 8 and 16 m | Construction west of Dzielna 74 with a deep excavation in the capture | not ours: separate development |
| −2956, −1015 | 240 m², 14.2 m tag, LoD2 17 m | Pale Dzielna 74 house with a grey roof beside the south step | not ours: existing party-wall house |
| −2971, −1061 | 258 m², 14.2 m tag, LoD2 17 m | First pale pitched-roof house at Pawia 69 | not ours: existing party-wall house |
| −2996, −1054 | 368 m², 14.2 m tag, LoD2 16 m | Continuation of the older range along Pawia 71 | not ours: existing housing |
| −2982, −1123 | 1291 m², 10.9 m tag, LoD2 8–17 m | Long school behind the pool, visible beyond Pawia | not ours: school block |
| Pływalnia Foka | 1160 m², 7.6 m tag, LoD2 9–13 m | Low blue hall beyond Pawia and the school grounds | not ours: separate row 84 site |
| −2951, −1023 | 26 m², 4.3 m tag, LoD2 ground only | Small structure obscured by the south court edge | not ours: low court structure |
| −2960, −1036 | 16 m², 4.3 m tag, OSM only | Little red roof inside the court | not ours: freestanding court shed |
| −2976, −1035 | 23 m², 4.3 m tag, OSM only | Red roof by the court path | not ours: freestanding court shed |

## 3. Facade

On Bellottiego, count eighteen vertical fields including the narrow
centre seam. Use `kit_rhythm` `[1,1,1.5,1,1,1.5,1,1,-0.4,1,1.5,1,1,1.5,1,1,1,1]`.
Read the corners as part of the returns. From the older houses toward
Bellottiego the Dzielna return has lower fields `[1,1.5,1]` and ten tall
fields `[1,1.5,1,1,1.5,1,1,1,1,1]`. The Pawia step has `[1,1,1.5]`
below the terrace, then seven fields `[1,1.5,1,1,1.5,1,1]` around the
higher end. The north corner bay separation is approximate where trees
cross the photograph. Read `refs/kamienica_muranow/photos/` beside
`face156` and `face336` for the curved ends and `h240` for the long side.

Use full-height dark recesses behind narrow white lesenes, then split the
recesses into six unevenly lit floor bands with black-grey casements and
`Bars.MULLION` in the wide panes. Put loggias in the wide stacks. On the
court, keep the five long staggered balcony runs and a regular rear grid
of simpler panes. Shade the top of the recessed dark shop base and the
balcony undersides.

## 4. Roof

`kamienica_muranow_top.png` shows the dry planted rectangle of the set-back
floor. The south semicorner and both lower end terraces are greener, while
the north high shoulder is largely grey. Place four small paired outlets
across the main deck, core boxes near its ends, and a larger grey plant
block on the south terrace. Keep all five roof surfaces flat.

## 5. Colour and material

Wall `#e0e1df` is cool off-white, accent `#777d82` is the darker grey of
the plinth and recessed fields, and frames `#30363a` are charcoal. Use
M_STONE for the white envelope and grey cap, M_PANE for glazing and
M_PAVILION for the lobby. Use olive `#76724f` on the upper roof, muted green
`#697649` on planted terraces, and slate `#555d62` on bare membrane.

## 6. Ground

Set back the ground floor under the curved envelope. Leave the court
open between the two ends. Collide only with the base perimeter. A
small dark glazed entrance and plain `72` address plate serve
the lobby. Storefronts use generic Polish labels.

## 7. Night and hours

Night check: no night photo (the developer gallery, local Mapillary coverage and name/address searches supplied daylight views), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | narrow court-side core beside each end | warm white | dusk to dawn | kit_stair_strip |
| lobby | recessed Dzielna entrance under the south end | warm amber | dusk to dawn | kit_lobby |

By day and in rain: The Dzielna curve catches warm low sun and the long glazing reflects the sky. Wet paving picks up a small warm lobby pool and scattered light from the flats.

## 8. Detail level and budget

L2 triangle budget 2600. Planned estimate 2398, including 380 for the
massing, roof plant and unpriced night geometry. The massing pass uses
turntable and top compare. The facade pass uses driving-zoom closeups
by day, dusk, night and late night.

```sh
python3 -I tools/facade_budget.py casement:106 casement_dressed:48 loggia:30 balcony_run:12 panes:42 shop_band:3:5 shade:30 lesenes:1:29 stair_strip:2:6 --base=380 --budget=2600
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | recessed solid and soffit | 3.2 m high | round street perimeter | M_STONE grey | Overhang shading the retail frontage |
| shell | curved-ended perimeter with two low returns | 67 × 30 m, 22.4 m and 16.2 m high | named outline | M_STONE pale | White ribbon and the two older neighbours' roof heights |
| roof | setback prism and planted decks | roughly 42 × 8 m, 3.2 m rise | central axis and both shoulders | M_STONE olive, green and slate | Charcoal penthouse and stepped roof silhouette |
| slots | kit_rhythm, kit_casements, kit_lesenes and kit_loggia | six rows above base | Bellottiego and end curves | M_PANE, pale M_STONE | Dark vertical fields in the curved white wall |
| court | kit_balcony_run and kit_panes | five balcony bands | inner long wall | M_STONE and M_PANE | Layered modern housing behind the street wall |
| entry | kit_lobby and kit_stair_strip | door bay and two vertical strips | south base and court cores | M_PAVILION and M_PANE | Small warm points at night |
