# Auditorium Maximum Uniwersytetu Warszawskiego

## 1. Identity

Site `auditorium_maximum` covers the lecture building on the north side of
the UW campus lane. The interwar building was rebuilt after the war and
modernised in 2007. Its campus front has four Ionic columns under a straight
attic, three dark timber doors and a broad flight of granite steps. The
raised, pale hipped hall roof sits between two dark, low service wings.
The university gives the campus address as Krakowskie Przedmieście 26/28.
[UW campus history](https://www.uw.edu.pl/historia/xxi-w/2007-2/),
[UW accessibility record](https://budynki.bon.uw.edu.pl/en/building-accessibility/141).

## 2. Massing

Use the single named 161-point OSM ring in `game/map/centrum.json`.
Its vertex mean is about (-356, -793), its area is 2,341 m², and its
axis-aligned box runs from (-390.7, -814.5) to (-314.4, -755.1).
The building is 68 × 37 m in its own axes. The long entrance face looks SSE.
The local origin is its southwest front corner (-376.4, -755.1).
Local u runs ENE toward (-314.4, -783.2), and d measures inward toward NNW.
Simplify the 0.3 m pilaster teeth in the walls while retaining the front end
projections and the stepped rear face. The court is the forecourt outside
the building and the narrow gaps to its neighbours. The roof has continuous
coverage across the named building.

Map baseline from `python3 -I tools/massing_parts.py -- -441,-878,-271,-708 --heights`.
The 7.6 m OSM tag understates the 11 m and 14 m LoD2 roof bands, over
1,551 and 693 m² respectively. Treat the stepped masses in the table as
heights above campus grade.

3D check: refs/auditorium_maximum/3dtiles/auditorium_maximum_top.png 2026-11-29

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Auditorium Maximum (-356, -793), named shell | h 7.6 m, LoD2, 161 corners, 68 × 37 m, 2,341 m² | Two tall visible rows, square corners with slight front projections and a stepped rear. Flat outer roof around 11 m. No internal courtyard. | fixed: use the full stepped shell with its two-storey elevation and 10–11 m eave and parapet |
| SSE portico | Shallow entrance line on the named ring, within the low roof band | Four free columns on stairs, three doors, squared entablature and straight stepped attic | fixed: project the portico roof and open colonnade from the wall |
| Central hall lantern | 14 m LoD2 band inside the same outline, over 693 m² | Raised rectangular hall with a shallow four-sided metal hip, lengthwise ridge and a small hatch | fixed: raised 31 × 21 m hall above the low roof, ridge about 15 m |
| Southwest and northeast wings | Both in the same outline's 11 m band | Dark flat decks, shallow coping, two long silver ducts on the northeast deck. Smaller units on the central hall's rear and southwest edges. | fixed: give the wings and service plant separate forms on the continuous low deck |
| Wydział Nauk Politycznych i Studiów Międzynarodowych (-418, -733) | h 14.2 m, LoD2 roof 18–22 m, 66 × 16 m | Gmach Audytoryjny, separate raised roof past the grove to the southwest | not ours: its faculty building and grounds have their own site |
| Klasztor Sióstr Wizytek (-429, -826) | h 14.0 m, 59 × 56 m, LoD2 samples 11–18 m | Red-roofed complex with its own court across the northwest lane | not ours: separate convent complex |
| Budynek pod Wizytkami (-437, -779) | h 10.9 m, LoD2 roof 14 m, 37 × 7 m | Narrow block along the convent edge west of the auditorium | not ours: campus annex |
| Dawne Centrum Informatyczne UW (-299, -791) | h 10.9 m, LoD2 roof 16–19 m, 42 × 19 m | Separate red hipped roof beyond the northeast end of the lane | not ours: Budynek Pokuratorski, the former computer centre |
| Wydział Prawa i Administracji UW (-333, -742) | h 10.9 m, LoD2 roof 14–16 m, 67 × 14 m | Long slate-roofed Collegium Iuridicum III across the south forecourt | not ours: law faculty |
| Instytut Slawistyki Zachodniej i Południowej UW (-399, -799) | h 7.6 m, LoD2 roof 9 m, 39 × 9 m | Narrow grey-green roof along the northwest lane in front of the convent | not ours: Institute of Slavic Studies |
| Red-roofed rear building (-378, -816) | h 7.6 m, LoD2 roof 9–10 m, 14 × 5 m | Small pitched roof across the back lane, marked Mały Belwederek on campus board | not ours: separate outbuilding |
| Unnamed part (-427, -874) | h 7.6 m, LoD2 roof 6–7 m, 24 × 18 m | Low structure beyond the convent garden at the north edge | not ours: convent grounds |
| Instytut Slawistyki low part (-368, -807) | h 4.3 m, LoD2 sample 2 m, 13 × 8 m | Low footprint behind the auditorium under trees near the rear lane | not ours: separately named part across the rear line |
| Unnamed part (-391, -765) | h 4.3 m, OSM tag only, 31 × 6 m | Tree-covered strip on the southwest approach, outside the building | not ours: outside the named outline |
| Unnamed part (-437, -742) | h 4.3 m, 7 × 3 m | Small independent part near the west faculty building | not ours: outside the named outline |
| Other campus landmarks | brama_uw, uruski, stara_buw and kazimierzowski are existing sites | The gate, palaces and Old Library sit on their own campus plots | not ours: outside the Auditorium Maximum site |

## 3. Facades

The front has two levels of white-painted divided sash. The ground row is
taller. Each wing has eight principal bays between the portico and a raised
end bay. The end bays carry one upstairs sash over a side entrance. The
entry rhythm uses `kit_rhythm` in the ranges u 5.8–27.6 and 40.5–62.3
with `[1, 1, 1, 1, 1, 1, 1, 1]` on each wing. The six-light sashes have
two transoms and a mullion. The portico has three equal door bays
`[1, 1, 1]` with three upper sashes. Solid piers and shallow ledges
carry across the two wing rows. Four columns stand forward of the wall.

Each short return has a blind front stretch, eight narrow tall bays and
a rear margin, in the distance band d 13–31. Within that band the rhythm
is `[-0.45, 1, 1, 1, 1, 1, 1, 1, 1, -0.53]`. Run divided sashes over
a low row of smaller windows. The rear has groups of four outer bays,
two-bay end blocks and nine recessed bays between them. Mullions mark
the recessed group, with flat panes on the outer groups.

## 4. Roof

A graphite-grey low deck covers both wings and the corridor round the
raised hall. Its white perimeter cornice and grey coping are distinct
from the wall. The hall lantern occupies u 18.5–49.5, d 7.5–28.5, with a
metal eave near 12.8 m and a low ridge near 15.1 m running ENE.
Keep the small raised hatch, paired northeast duct trunks, smaller
rear equipment, and low service housings as solid geometry.

## 5. Colours

Daylight references show nearly white plaster, ash-grey granite at the
plinth and steps, and light painted sash. The authored colours are
`#f0f0eb` plaster, `#b5b1a9` granite and `#fffdf3` sash against the
`#c6c2b6` reveal. The door leaves are deep brown `#65483a`. Use
`#9da0a5` and `#c6cdd3` to render the dark low deck and lighter zinc hip
under the shared shader.

## 6. Ground and night

Set the front floor against campus grade and continue the plinth down
towards the escarpment side. Four shallow steps reach the three timber
doors. Retain the clear approach lane and forecourt. Collision uses
the rectangular footprint of the main block, its rear projections
and the four columns. The shared pane mode groups rooms by floor on
the campus and recessed rear fronts. The main entrance has warm
door glass and two lit sconces.

## 7. Detail level and budget

L2. Triangle budget 2,750, assigned to both gates before geometry.
`python3 -I tools/facade_budget.py tenement_window:35 casement_dressed:32 panes:55 gateway:2 arcade:1:3 lesenes:1:49 joints:1:24 shade:22 --base=1060 --budget=2750`
plans 2,490 triangles with a 10.4% allowance. The base includes the
shell, mouldings, four columns with capitals, steps and roof plant.
One site in the shared building mesh and material.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| enclosure | stepped two-storey shell | 68 × 37 × 10.4 m | named OSM outline | white plaster with granite base | establishes the two long rows and the squared corners |
| campus portico | four columns, flat attic, recessed entrance | 13 × 4.8 × 11.3 m | u 27.6–40.5, facing SSE | pale stone, grey step, timber doors | recognisable campus entrance |
| central lantern | raised rectangular hall and shallow hip | 31 × 21 m, top 15.1 m | u 18.5–49.5, d 7.5–28.5 | silver-grey roof and pale clerestory | main raised roof from the air |
| wing roofs | two low flat decks and service runs | about 18 × 33 m per end | each side of hall lantern | charcoal membrane and galvanized service boxes | low framing silhouette, paired northeast ducts |
| rear projections | three adjoining shallow rectangles | about 39 × 2.7 m combined | u 14.4–53.5 at the NNW edge | pale plaster, dark coping | stepped rear around the nine-bay centre |
