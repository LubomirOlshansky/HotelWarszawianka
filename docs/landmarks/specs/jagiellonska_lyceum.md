# VIII Liceum im. Władysława IV

## 1. Identity

The school at Jagiellońska 38 occupies the southeast corner of aleja Solidarności. Its tall red-brick corner pavilion, slate-grey hips and two lower classroom arms define the crossing. Inside the elbow is the sports court. [School statute](https://wladyslaw.edu.pl/dokumenty/Statut%20VIII%20LO.pdf)

## 2. Massing

The main OSM ring is an L. Keep its yard open and break the roof at the corner and at the low Jagiellońska arm. The school assembly follows the long avenue axis and the perpendicular side street. Model the 3.7 m storey module with extra height for the tall brick base and corner roof.

3D check: refs/jagiellonska/3dtiles/jagiellonska_top.png 2026-12-04

Survey with `python3 -I tools/massing_parts.py 605,-2240,716,-2112 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at 658, -2114 | h 24.1 m (LoD2), 13 corners, 15 x 23 m, 312 m2 | Tall cream residential building at no. 36 | not ours: east tenements |
| part at 673, -2116 | h 17.5 m (LoD2), 12 corners, 25 x 10 m, 164 m2 | Dark pitched rear range from no. 36 | not ours: east tenements |
| part at 701, -2137 | h 17.5 m (OSM tag only), 10 corners, 22 x 19 m, 349 m2 | Tall yard-side residential range | not ours: further east of the school court |
| Avenue end range | 467 m², 17.5 m tag, LoD2 roof 17–19 m | Pale four-level range following the avenue and touching the classroom arm at its long end. Low warm tile hip | match: 15.1 m eave and 19.0 m ridge |
| part at 703, -2116 | h 14.2 m (LoD2), 4 corners, 15 x 12 m, 170 m2 | Lower court-side connector | not ours: east tenements |
| Corner pavilion of no. 38 | 46-point L, 86 × 63 m envelope, 2112 m², h 10.9 m. LoD2 high bands 22 and 25 m | Four apparent storeys including the tall base. High grey hip over the brick corner, with a hip returning into each arm | fixed: 17.7 m eave and 24.9 m hip |
| Solidarności classroom arm | Long leg of same ring, LoD2 17–19 m | Four rows, a long charcoal pitched roof and repeated red chimney stacks above the courtyard | fixed: 15.4 m eave, 19.3 m ridge |
| Jagiellońska classroom arm | Short leg of same ring, part of 17–19 m bands | Four shallow rows under a grey long hip, inset slightly from the pavilion end | fixed: 14.9 m eave, 18.5 m ridge |
| Low courtyard range | 132 m², 7.6 m tag, LoD2 11 m | Lower building on the south side of the court with a dark shallow roof | fixed: 8.8 m walls and 10.8 m ridge |
| part at 693, -2200 | h 4.3 m (OSM tag only), 6 corners, 10 x 4 m, 36 m2 | Short shelter along court edge | not ours: yard fixture |
| part at 706, -2187 | h 4.3 m (LoD2), 8 corners, 36 x 6 m, 213 m2 | Low run on the next property boundary | not ours: park-side yard boundary |

## 3. Facade

Set the brick pavilion on a pale base. Plan its avenue side as `[1.15, 1, 1.15]` and its Jagiellońska side as `[1, 1.12, 1, 1.35, 1, 1.12, 1]`. The avenue arm reads in groups `[1, 1, 1, 1, -0.65, 1, 1, 1, 1, 1, -0.65, 1, 1, 1, 1]`. Use `[1, 1, 1, 1, -0.6, 1, 1, 1, 1]` on the lower Jagiellońska arm. Use tall casements with `Bars.TEE` and contrasting pale stone heads on the brick, a stone plinth and horizontal courses under the eaves and across the street entrance. Confirm the break between window groups where trees hide the outer avenue end. Use plain reset glazing in the yard.

## 4. Roof

The top view shows a broad high hip at the corner, a shallow grey ridge along the avenue and a shorter crossing grey roof above the lower street wing. Group the red stacks on their ridges. The avenue end is warmer tile. Use the top view above and the west orbit to keep the exposed school court open.

## 5. Colour and material

Pavilion brick `#9b6248`, arm wall `#b89170`, accent pale stone `#d5c8b2` on brick and deeper plinth `#76716b` on the arm. Use cream window frames `#eee8dc`, charcoal zinc `#575b62` and aged terracotta `#876758`. Use M_STONE and M_PANE.

## 6. Ground

Keep the pavilion against its own footprint, with the forecourt and crossing clear. The shared solid walls follow the street outline. Preserve the schoolyard and its gate approach.

## 7. Night and hours

Night check: refs/jagiellonska_lyceum/night/jagiellonska_lyceum_night_1.jpg 2026-12-04

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed main entrance at the brick pavilion | warm cream | dusk and evening, shuts by dead of night | kit_lobby with closing schedule |

By day and in rain: Low west sun warms the brick and the stone heads. The wet evening reference shows road-lamp reflections and a largely dark school front. Keep the classroom glass dark at night, with a small entry glow until closing.

## 8. Detail level and budget

L2 triangle budget 2900. The pre-build estimate is 2632 triangles, including all massing and the proposed facade pass. Phase 1 uses the top and orbit comparisons. Phase 2 uses the day, dusk, night and late-night closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:102 casement:72 panes:65 lesenes:1:22 gateway:1 shade:16 chimney:14 --base=590 --budget=2900
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| pavilion | hip-roofed prism | about 28 × 23 m, 24.9 m high | corner | M_STONE brick and slate | tall corner silhouette |
| arms | two long hips, low tiled end and court range | 15–19.3 m main roofs | avenue, Jagiellońska and courtyard | M_STONE brick, plaster and tile | open L around sports court |
| rhythm | kit_casements, kit_lesenes and kit_gateway | four floors | street elevations | M_STONE and M_PANE | long school rows |
