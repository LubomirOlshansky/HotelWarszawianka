# Bonifraterska 15 and the Muranowska return

## 1. Identity

The northwest corner opposite St John of God is a four-storey section of the
postwar Andersa housing ensemble. The two arms turn from the Bonifraterska
pavement to the western reach of Muranowska. Cream plaster, the deeply shaded
fourth-storey course and the blue-grey roofs distinguish the low corner from
the tall block uphill. [NIAiU's Muranów guide](https://ade.niaiu.pl/files/2023-01/poradnikmur.pdf#page=56)

## 2. Massing

3D check: refs/bonifraterska_housing/3dtiles/bonifraterska_housing_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py -1734,-2158,-1647,-2130 --heights`.
Use the two touching residential outlines only. Preserve the obtuse corner,
the recess at the inside elbow and the exposed south end of the Bonifraterska
leg. The long Muranowska arm meets its taller neighbour at a party wall.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Bonifraterska 15 at −1668, −2141 | 445 m², 38 × 19 m envelope, OSM 20.8 m, LoD2 roof about 16 m | Four rows, about 12.8 m plus raised foot and crown. Grey low roof, angled south end and narrow inside recess | fixed: 14.4 m at the street-side deck edge, 0.30 m rim, four full rows |
| Muranowska arm at −1708, −2140 | 574 m², 51 × 11 m, OSM 20.8 m, LoD2 sampled from roof so relative bands return 0 m | Four rows at the same roof line as no. 15. Long grey strip falling toward the court runs to the taller west end | fixed: continue the 14.4 m deck around the corner, with the west party wall on the mapped seam |
| Upper strip | Same outlines | Top row sits just behind the dark continuous horizontal edge, the corner stays square | fixed: 0.28 m setback over the 11.3 m shoulder, continuing along both arms |
| Roof plant at the corner | No separate OSM part | Short raised grey platform along the Muranowska side of the bend, with low vents scattered on both arms | fixed: compact corner roof block to 15.5 m and low chimney groups |

## 3. Facade

On Bonifraterska the third and fourth rows read as
nine repeating paired fields with a narrow end bay. From the south end use
`kit_rhythm` weights `[0.8, 1, 1, 1, 1, 1, 1, 1, 1, 0.8]`. On Muranowska
use `[1, 1, 1, 1, -0.6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]` from the
corner. The short south end uses `[0.85, 1, 0.85]`. Use plain paired
casements and T-bars, with a dark shade under the fourth-floor string.
Give the early postwar plaster a low grey stone skirt. Keep the back
in simpler panes. Street views under `refs/bonifraterska_15/photos/` and
orbit h270 show the end wall, horizontal bands and two contrasting materials. September 2026 Street View under `refs/bonifraterska_15/streetview/` confirms the Muranowska shoulder.
The shop uses a plain fascia over the small Muranowska service opening.

## 4. Roof

In `bonifraterska_housing_top.png` the two blue-grey membrane decks meet at
a shallow elbow. The pale perimeter line and the raised platform at the
turn are the strongest details from above. Place low aligned chimney
groups along the east arm and the longer north arm, leaving the long
outer roof edges clear.

LoD2 cross-sections and the oblique views show a fall of about 0.9 m across a typical wing, down toward the court. The mesh grades the two roof arms toward the inside while retaining the signed street-side height.

## 5. Colour and material

Wall plaster `#d2c9b7` in M_STONE, accent foundation render `#858071` in
M_STONE, ivory frames `#f3eee4` and neutral glass in M_PANE. Roof membrane
`#656b77` and cap plaster `#b9b4a9` in M_STONE. The frames and accent
separate clearly from the wall at distance.

## 6. Ground

The green margin widens along Bonifraterska and the corner. Keep the
walks around the south end and into the open back clear. The yard scan
found no through passage here. Use wall collision on the mapped ring,
with the foundation sunk into the grade on the lower side.

## 7. Night and hours

Night check: no night photo (address and junction searches returned daylight street scenes), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | entrance stacks on the inner faces of the two arms | soft warm white | dusk to dawn | kit_stair_strip |
| lobby | ground-floor doors at the inner elbow | subdued warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low sun warms the Muranowska front and the exposed Bonifraterska end. Wet paving catches subdued entrance amber, with individual flats brighter than their reflections.

## 8. Detail level and budget

L2 triangle budget 2600. The pre-build plan totals 2342 triangles with
two arm volumes, raised roof pieces and an allowance for the entrances
in the shell count.

```sh
python3 -I tools/facade_budget.py casement_dressed:124 panes:88 shade:6 chimney:13 stair_strip:2:4 shopfront:1 --base=480 --budget=2600
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | two joined footprint prisms | 11.3 m to shoulder | Bonifraterska and Muranowska | M_STONE plaster | Low four-storey corner |
| upper | setback prism | 3.1 m from shoulder to roof | both arms | M_STONE plaster | Shaded fourth row |
| deck | sloping roof, rim and low boxes | 14.4 m street-side deck, 15.5 m at plant | both arms and near the bend | M_STONE blue-grey membrane | Continuous roof line |
| openings | paired casements, panes and short shop run | four rows | street and back | M_PANE, M_STONE and M_PAVILION | Measured street rhythm and warmer entrance |
