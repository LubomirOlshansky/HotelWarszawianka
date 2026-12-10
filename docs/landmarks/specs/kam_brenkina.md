# Kamienice Brenkina

## 1. Identity

The pale three-level range along the west side of Plac Grzybowski has arched
shop bays, paired windows at projecting front panels and two grey metal roofs
with a kink at the join. The historic range is associated with Józef Brenkin.
The Trachtenberg tenement named in Row 205 is a separate building at
Jana Pawła II 38 and has its own spec.
[Fundacja Warszawa 1939 archive](https://www.warszawa1939.pl/widok/grzybowski)

## 2. Massing

3D check: refs/kam_brenkina/3dtiles/kam_brenkina_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -1498,-363,-1380,-245 --heights`.
The mapped landmark wraps the two adjoining outlines. The street edge runs
north-northeast and bends at the shorter range. Leave the open garden west
and the verge at the south end clear.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Long south range at −1442, −295 | 34 corners, 49 × 15 m, 645 m², h 14 m, LoD2 14–15 m roof | Ground plus two upper levels. A long shallow blue-grey roof, broad arched shop base, three small rear stair projections and two shallow street projections | fixed: set 10.4 m eaves and 14.1 m ridge, keep the main offsets |
| Short north range at −1432, −329 | 4 corners, 24 × 13 m, 306 m², h 13.3 m, LoD2 band around 13 m | Ground plus two upper levels. Shorter and slightly lower pitched roof following the kink, with its own shop rhythm | fixed: set 10.1 m eaves and 13.4 m crest and keep the roof break |
| South rear stair | First lobe in the south ring | Projecting rounded bay and short zinc cap | match: retain the projection near the blank end |
| Middle rear stair | Second lobe in the south ring | Rounded projection projecting into the garden | match: retain the projection halfway along the west wall |
| North rear stair | Third lobe in the south ring | Shallow chamfered bay just below the roof join | match: retain the projection and cap at the kink |
| Terrace building at −1481, −328 | 20 corners, h 48.8 m, LoD2 stair steps 28–43 m above a 10 m podium | White residential building with broad stepped terraces and turquoise ends | not ours: existing street-block model 98345944 across the open rear court |
| Low utility box in the paved lot | Separate object beyond the south end | Small low box near the car park with a dark top | not ours: separated from the plaster end wall |
| Housing opposite and church beyond the square | Outside survey box | Taller flat blocks across the street and twin church towers south of the site | not ours: separate street fabric and church landmark |

## 3. Facade

On the east front, from south to north, use the long range rhythm
`[1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1]` and the short
range `[1, 1, 1, 1.15, 1, 1, 1]`. The two wide fields carry paired
sashes and small shallow balconies over the arches. At grade use grouped
round-headed gateways and recessed shopfronts. Box-dressed heads only go
on the projecting classical panels. Both ends are substantially blind
`[-1]`. West courtyard windows can use simple paired panes at a wider
spacing. Keep the stair turns legible in the plan.

## 4. Roof

The top view shows two shallow zinc roofs and a clear change of axis and
eave at the party line. The long roof has three rear stair projections and
several small vents. Carry the long ridge nearly to the south end. Turn the
short roof with the street and finish it at the north end wall.

## 5. Colour and material

Wall pale sandstone plaster `#d9cbb0`, accent warm taupe `#8a7965`,
frames brown-grey `#55504b`. Use zinc `#89949e` on the long roof and
`#86919b` on the short roof. M_STONE walls and roof, M_PANE upper sashes,
and M_PAVILION behind the sheltered shop openings.

## 6. Ground

Set the arched shops directly beside the existing sidewalk and keep the
corners clear of the street and the tram sightline. Use fictional retail
signs. The rear court remains open.

## 7. Night and hours

Night check: no night photo (street and historic searches yielded daylight exteriors), family default

Family: residential grid + screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | active shop bays in the east arcade | warm cream | dusk to 23:00 | kit_lobby |
| stairwells | narrow rear stair stacks of the long range | muted warm white | dusk to dawn | kit_stair_strip |

By day and in rain: The east walls warm in morning sun and the west breaks catch the last low light. Shop glass reflects as small warm pools along the wet square edge.

## 8. Detail level and budget

L2 triangle budget 1480. The plan counts 1301 triangles. Review the roof
seam in the turntable and the east arcade in the later driving closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:46 panes:38 gateway:4 shopfront:14 balcony_run:5 shade:10 --base=365 --budget=1480
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| long | stepped prism | 49 × 13 m, 10.4 m eave | south of party line | M_STONE plaster | Long classical street front |
| short | skewed prism | 24 × 13 m, 10.1 m eave | north end | M_STONE plaster | Bend in the square's frontage |
| roofs | two pitched caps | 14.1 and 13.4 m crest | above the two shells | M_STONE blue-grey zinc | Visible ridge break |
| stairs | rounded or chamfered prisms | three projections to the roof | west of long range | M_STONE plaster and zinc | Yard silhouette |
| upper | kit_casements and kit_balcony_run | two window rows | east walls | M_PANE and M_STONE | Paired wide bays |
| ground | kit_gateway and kit_shopfront | one tall row | square-side base | M_STONE and M_PAVILION | Shop arches |
