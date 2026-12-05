# Igrek

## 1. Identity

The slab at Emilii Plater 55 has three radiating wings, pale panel walls
and a small roof spine that turns at the centre and runs toward the
southeast arm. Its open yards and low one-storey service ranges remain
visible around the base.
[Architectural survey of the Mariańska estate](https://centrala.net.pl/wp-content/uploads/2020/09/secret-life-of-concrete-.pdf#page=2)

## 2. Massing

3D check: refs/igrek/3dtiles/igrek_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -1610,-110,-1490,10 --heights`.
The north arm meets the two southern arms at the core. The southwest
and southeast arms enclose an open V facing the low southern range.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Southwest and southeast arms at −1546, −37 | 18-corner V, h 36 m, LoD2 38–40 m | Twelve flat rows over the ground level. The wide southwest arm and the shallower southeast arm carry one charcoal deck | fixed: use a 38.4 m deck and retain the open V and small core offset |
| North arm at −1559, −67 | 10 corners, 37 × 17 m, h 35 m, LoD2 37 m roof | Twelve visible floor bands, broad plain flat roof and a squared end at the street | fixed: keep the arm flat at 37.8 m, below the centre roof |
| Roof spine at −1542, −40 | 12 corners, h 38 m with 36 m minimum | Narrow light-sided mechanical enclosure from the core toward the southeast tip, with a higher return at the core | fixed: carry the spine to 41.0 m above the court |
| West service range at −1596, −50 | 39 × 7 m, h 7 m | Long low grey-roof wing west of the court. One storey in oblique view | fixed: 3.8 m, with its own path gap |
| East entrance at −1528, −37 | 6 × 3 m, h 4 m | Low entry projection below the avenue-side arm | match: 3.8 m entrance roof at the foot of the slab |
| Inner projection at −1546, −49 | 5 × 5 m, h 4 m above 2.5 m | Small upper step above the core entrance | match: 3.8 m flat step |
| South service range at −1552, −13 | 66 × 15 m, h 3.5 m, LoD2 4 m | Low dark flat-roof row south of the V, on the opposite edge of the open yard | match: flat 3.8 m roof |
| Pavilion at −1541, −86 | 3 × 3 m, h 2.5 m | Small independent street fixture by the north tip | not ours: freestanding pavement structure |
| Core entrance at −1546, −49 | 5 × 7 m, h 2.5 m | Low flat projection at the inside of the junction | match: use the low core volume below the step |
| Shed at −1587, −17 | 15 × 7 m, h 2.5 m | Low detached element among the parking trees | not ours: separate yard structure |
| Towers across the streets | Outside survey box | Tall glass blocks behind the north and southwest arms | not ours: existing skyline sites and street fabric |

## 3. Facade

Use pale ground piers and a darker recessed ground seam. The approximate
rhythm of each long face from the centre outward is north
`[1, 2, 1, 2, 1, -0.6, 2, 1, 2, 1]`, southwest
`[1, 2, 1, 1, 2, 1, -0.6, 2, 1, 1, 2]`, and southeast
`[1, 2, 1, 2, 1, -0.6, 2, 1]`. At the north end use
`[-1, 1, 1.4, 1, -1]`. Southwest and southeast end panels each
use `[-1, 1, 1, -1]`. Use flat horizontal rows with `kit_ribbon`,
selective deep balcony runs and separate stair slots. The planted-yard
faces can group their simple panes more evenly.

## 4. Roof

The top view shows a continuous dark deck on the south two arms and a
long roof seam at the north arm. Pale parapets run around the flat
perimeters. A light-sided, dark-topped spine angles from the core down the
southeast arm. Three rows of low vent housings sit near the arm centrelines.

## 5. Colour and material

Wall pale cool grey `#c3c3bd`, accent panels grey blue `#7f8b91`,
frames charcoal `#555b60`. The flat membrane is blue charcoal
`#505762`. Use M_STONE shell and roof, M_PANE windows and M_PAVILION
entry glass.

## 6. Ground

Keep pedestrian space around the ends of each arm and the yards between
them. The southern service range gets small anonymous shopfronts and the
slab entrances stay recessed.

## 7. Night and hours

Night check: no night photo (the Mapillary front and aerial reference views are daytime), family default

Family: residential grid

Profile: panel_estate

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | centre joint and stair stacks along each wing | neutral cool white | dusk to dawn | kit_stair_strip |
| lobby | low entrance on the eastern wing | soft warm cream | dusk to dawn | kit_lobby |

By day and in rain: The southwest slab turns warm at sunset while the east wing stays cool. At night the ground and wet parking pick up small reflections at the entrances, with scattered lit homes above.

## 8. Detail level and budget

L2 triangle budget 2490. The plan estimates 2150. Use the top view to
review the wing angles and the roof spine, then the driving closeups
to review stair columns and balcony runs.

```sh
python3 -I tools/facade_budget.py ribbon:33:14 balcony_run:24 panes:36 stair_strip:3:12 shopfront:8 shade:12 --base=360 --budget=2490
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| north | flat prism | 37 × 17 m, 37.8 m deck | north arm | M_STONE grey panels | Long leg of the Y |
| south | bent flat prism | 40 × 40 m extent, 38.4 m deck | southwest and southeast arms | M_STONE grey panels | Two arms around an open yard |
| spine | stepped prism | 34 m long, crest to 41 m | core and southeast roof | M_STONE pale sides and dark lid | Asymmetric cap |
| services | separated flat boxes | one storey | south and west court edges | M_STONE muted plaster | Low court edge |
| rows | kit_ribbon and kit_balcony_run | 12 bands | long arms | M_PANE and M_STONE | Residential ribbon rhythm |
