# Bonifraterska 16 at Konwiktorska

## 1. Identity

The 1968 counterpart of no. 10B forms the angled corner across from Polonia. Pink-brown render panels, a pale stair slit, and a red-accented corner shop distinguish it from its twin. [Warsaw planning inventory](https://bip.warszawa.pl/documents/53790/1552420/885_uch%2Bzal_3_2025_.pdf#page=18)

## 2. Massing

3D check: refs/bonifraterska_east/3dtiles/bonifraterska_east_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py -1620,-2216,-1569,-2171 --heights`.
Follow the skewed Konwiktorska bar and square return toward the church court. Keep the street-end recess and the gap to no. 7.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 16 at −1597, −2192 | 593 m² L, 41 × 30 m, OSM 17.5 m, LoD2 17–18 m | Five rows at the street, grey low deck | fixed: 16.4 m deck and open corner recess |
| Return toward the church | Second arm in same ring | Five rows, balconies to the court. Pale small end beneath grey deck | match: same 16.4 m deck |
| Roof vents | Within LoD2 deck band | Low stacks arranged on two axes | fixed: seven muted grey vent groups |

## 3. Facade

Read west to east along Konwiktorska with `[1.1, 1, 1, -0.8, 1, 1, 1.15, 1]`. The short Bonifraterska end uses `[0.9, 1, 0.85]`. The east side and the short south face use `[1, 1.15, 1, 1]` and `[1, 1, 1.15, 1]`. Cream render marks the stair stripe. Fine horizontal panel seams run under each upper row on the Konwiktorska frontage. Put pale solid rails on the recessed outdoor stacks, particularly at the south and the interior corner. Use a red and brown shop fascia with neutral glass at the west junction end.

## 4. Roof

Grey membrane under a thin coping. The L turn shifts half a bay toward the courtyard; two lines of low vents keep the main roof legible.

## 5. Colour and material

Pink-brown plaster `#b3a194`, darker render base `#766d61`, warm white frames `#f3efe6`. Use M_PANE neutral blue-grey glass and M_STONE coping, rails and deck.

## 6. Ground

Keep clear of the traffic corner and church approach. Use the corner shop entry and a sheltered court entrance.

## 7. Night and hours

Night check: no night photo (address searches showed daylight or promotional renderings), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | narrow street slit and inside landing | warm white | dusk to dawn | kit_stair_strip |
| lobby | inside landing entrance | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low western sun softens the pink-brown street panels. Late light leaves individual warm flats above the wet corner.

## 8. Detail level and budget

L2 triangle budget 2180. Use the lean parts below. Review the
north-up and orbit views, then the day, dusk, night and late-night rows.

```sh
python3 -I tools/facade_budget.py casement_dressed:89 panes:55 balcony_run:12 shopfront:1 shade:10 stair_strip:2:4 chimney:7 --base=435 --budget=2180
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | L prism | 16.4 m deck | corner by Polonia | M_STONE | street step and court wing |
| roof | level grey cap | seven vent groups | both arms | M_STONE | open elbow from above |
| facade | mullioned casements and balcony stacks | five levels | Konwiktorska, Bonifraterska and court | M_PANE and M_STONE | pale bedroom frames and deeper shade |
| base | shop and entrance | one wide service front | west end | M_PANE and M_PAVILION | low street scale |
