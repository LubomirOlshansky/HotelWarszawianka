# Bonifraterska 13

## 1. Identity

The 1957 four-storey block on the west side is part of the Andersa
ensemble at the Muranów edge. The pale long bar turns west at the
Sapieżyńska end, leaving an open green court behind. Its shaded upper
course runs below a dark flat roof with ranks of low stacks.
[Municipal building data reproduced by SonarHome](https://sonarhome.pl/ceny-mieszkan/warszawa/srodmiescie/ul-bonifraterska/13)

## 2. Massing

3D check: refs/bonifraterska_housing/3dtiles/bonifraterska_housing_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py -1674,-2119,-1606,-2043 --heights`.
Follow the tapered L and the recess of the courtyard corner. The
southwest end steps out slightly into the court. Ground falls toward
the street, exposing more of the foot there than on the return.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Bonifraterska bar at −1638, −2079 | 998 m², 19 corners, 65 × 43 m envelope, OSM 14.2 m, LoD2 deck around 15 m | Four rows, 12.8 m plus foot and crown. Long blue-grey deck falling gently toward the court alongside Bonifraterska | fixed: use a 14.3 m street-side deck falling to the court, with low rim and the offset ends |
| Southwest return | South arm of the same L | Four-storey run turns at right angles, with an indented courtyard corner and squared-off west end | match at the main deck height, open to the courtyard on two sides |
| Upper course | In the main shell | Fourth row sits behind a pronounced continuous shoulder and just below the roof edge | fixed: 0.28 m inset above 11.2 m on both arms |
| Roof boxes | Within LoD2 main roof band | Blue-grey membrane, pale edges, alternating long and short raised stack groups following each wing | fixed: low roof stacks following both axes |
| −1659, −2096 | 26 m² detached part, OSM 2.8 m | Tiny yard structure amid trees west of the slab | not ours: separate yard structure |

## 3. Facade

The photo and 3D face views show 21 columns on the long Bonifraterska face
from the southern end using `kit_rhythm`
`[0.8, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.8]`.
The street return has ten columns `[1, 1, 1, 1, 1, 1, 1, 1, 1, 0.8]`.
The west end uses `[1, 1, 1]`, and the north end `[1, 1]`.
Orbit h270 and the Mapillary views in `refs/bonifraterska_13/photos/`
show repeated pale paired sashes with the smaller top row above the
shade line. Use T-bars and a simple lintel in the top course where the
shadow makes it read. Keep the plinth darker and the entrances modest.
September and July 2026 Street View under `refs/bonifraterska_13/streetview/` confirms the band at the shoulder. The protected courtyard faces use four simpler rows of panes.

## 4. Roof

In `bonifraterska_housing_top.png` the dark grey deck follows the L,
including the slight changes in width and the northern setback end.
Low stone vents form a loose line down each arm, with wider squat
groups in the middle of the long roof. A narrow coping shows above the
slim dark roof edge.

LoD2 cross-sections and the oblique views show a fall of about 0.9 m across a typical wing, down toward the court. The mesh grades the two roof arms toward the inside while retaining the signed street-side height.

## 5. Colour and material

M_STONE wall `#cdc5b5`, base accent `#817c70`, window frames
`#f3eee4` and muted grey glass in M_PANE. Blue-grey roof `#656b77`,
coping `#b9b4a9`. Warm grey stack walls use the roof palette.

## 6. Ground

The front is set off the pavement by a green strip. Preserve the wrap
of the footpath at the south and the gap at the northwest end. The
yard scan found no covered passage. Enter the open court around the
ends. Set the collision on the two arms and keep their re-entrant
corner clear.

## 7. Night and hours

Night check: no night photo (junction and address searches returned daytime street and property images), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | court-facing stairs distributed along the two arms | muted warm white | dusk to dawn | kit_stair_strip |
| lobby | courtyard entrances | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low sun picks out the southern end and the court return. At night the wet paths catch muted doorstep light and warm flats remain distinct against the stone.

## 8. Detail level and budget

L2 triangle budget 2825 for a pre-build estimate of 2566 triangles.
Include both arms, the upper course, roof boxes and courtyard entrance
glazing within the base allowance.

```sh
python3 -I tools/facade_budget.py casement_dressed:144 panes:100 shade:9 chimney:15 stair_strip:3:4 --base=410 --budget=2825
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | tapered L prism | 65 × 43 m extent, 11.2 m shoulder | Bonifraterska street line and return | M_STONE plaster | Long pale bar and open court |
| upper | shallow inset prism | 3.1 m high | over both arms | M_STONE plaster | Recessed top row |
| roof | sloping deck, rim and stack boxes | 14.3 m deck | both wings | M_STONE dark membrane and light stone | L plan visible from above |
| facade | casements and shade courses | 21 + 10 street columns | street and south return | M_PANE and M_STONE | Narrow top and repeated paired windows |
| entries | stairs, glass and doors | three axes | courtyard | M_PAVILION and M_PANE | Warm light at the foot |
