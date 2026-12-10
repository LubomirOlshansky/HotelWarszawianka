# Bonifraterska 10, Sapieżyńska corner

## 1. Identity

This 1950 four-storey house turns from the east side of Bonifraterska
toward Sapieżyńska. The two pale wings frame an open tree-filled court.
The street-facing branch has a small top-window row, a mostly blind
hinge by the return and a low grey roof. [Municipal building data reproduced by SonarHome](https://sonarhome.pl/ceny-mieszkan/warszawa/srodmiescie/ul-bonifraterska/10)

## 2. Massing

3D check: refs/bonifraterska_10/3dtiles/bonifraterska_10_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py -1550,-2067,-1465,-2013 --heights`.
Use the 8-corner L at −1507, −2037. Its hooked short wing ends at the
party wall toward the east. Two small replacement marks cover the
mapped mean and the LoD2 bounds centre in the open L. The collision
and model follow only the footprint.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Bonifraterska wing at −1507, −2037 | 441 m² L, 34 × 28 m in the footprint's frame, OSM 14.2 m, LoD2 deck near 15 m | Ground plus three upper rows, about 12.8 m before foot and cap. Grey roof and pale walls face the road, with a short end wall by the hinge | fixed: 13.9 m deck with 0.4 m rim and the original L |
| Sapieżyńska return | East arm of the same ring | Four levels with the same roof level as the main wing, runs to the small plan jog at the party wall | match: retain the short return and its open inside corner |
| Roof hinge and stacks | Roof band near 15 m | One squat cream box at the corner and smaller dark vent clusters across both wings | fixed: hinge box to 15.2 m and subdued low vents |
| East wing at −1473, −2051 | Separate outline, 499 m² and LoD2 deck at about 15 m | Longer deck beyond the jog, continuing the court toward the northeast | not ours: separate Sapieżyńska building beyond the party wall |

## 3. Facade

Count nine upper openings on Bonifraterska and a blind corner bay.
From the corner toward the north, `kit_rhythm` uses `[-1.2, 1, 1, 1, 1, 1, 1, 1, 1, 1]`. The narrow stair glass sits in the gap.
The Sapieżyńska return has nine fields `[0.8, 1, 1, 1, 1, 1, 1, 1, 0.8]`.
For the north end use `[1, 1, 1]` and the exposed hinge face
`[1, 0.8]`. The square-on h090 shows smaller windows just under the
rim. Use plain dressed casements with T-bars, a low grey base, and flat
lit panes around the back. One discreet shopfront reads as a converted
service bay. Reference the h090 view and Mapillary obliques in
`refs/bonifraterska_10/photos/` for the ground height and the blank hinge. July 2026 Street View under `refs/bonifraterska_10/streetview/` shows the small attic row above the continuous band.

## 4. Roof

The north-up and h090 views show a low blue-grey membrane behind a narrow stone rim. A small local fall in the LoD2 samples has little effect on the continuous edge seen from the street. Keep the open courtyard triangle at the inside hook.
Put the squat pale roof box over the hinge and the low rectangular
flues along the centre of each arm.

## 5. Colour and material

M_STONE plaster `#d4cbb6`, foundation accent `#8a8170`, sash
`#f1eee6` and neutral glass in M_PANE. Use `#636a76` for roof
membrane, `#bdb6a6` for the coping and `#b7ad95` on the roof box.

## 6. Ground

Keep the green verge and pedestrian path between the front and the
road. `yard_finder.py` finds an open court to the east with two broad
gaps and no covered gate. Preserve those approaches. The west
entrance is in the blind-corner area and the service bay is a narrow
pavement-level opening with simple glazing.

## 7. Night and hours

Night check: no night photo (the address and intersection searches returned daytime photos), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | hinge and inside return | subdued warm white | dusk to dawn | kit_stair_strip |
| lobby | sheltered Bonifraterska entrance | cream amber | dusk to dawn | kit_lobby |

By day and in rain: The Bonifraterska wall faces the late sun and the end stays bright against the trees. At night damp paving catches a small warm reflection below the entrance.

## 8. Detail level and budget

L2 triangle budget 1780 for a pre-build estimate of 1620 triangles,
including allowances for the envelope, entrances and roof.

```sh
python3 -I tools/facade_budget.py casement_dressed:92 panes:57 shade:8 chimney:7 stair_strip:2:4 shopfront:1 --base=272 --budget=1780
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | L prism | 34 × 28 m extent, 13.9 m to deck | Bonifraterska at Sapieżyńska | M_STONE plaster | Four-storey cream turn |
| roof | flat deck and rim | 0.4 m rim | both arms | M_STONE grey membrane and stone | Low roof reads across both streets |
| hinge | low box | top at 15.2 m | elbow of both arms | M_STONE pale render | Only large roof projection |
| flues | grouped rectangles | 0.4–0.75 m high | deck along both axes | M_STONE grey | Break up the membrane |
| facade | casements and shopfront | four levels | street wall and return | M_PANE, M_PAVILION and M_STONE | Small top row and wider lower windows |
