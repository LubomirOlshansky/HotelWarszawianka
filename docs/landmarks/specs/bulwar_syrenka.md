# The boulevard from Most Świętokrzyski to the railway bridge (sites `bulwar_syrenka`, `bulwar_syrenka_bary`)

Written 2026-12-23. F: the boulevards on the other bank "are not yet redone". The place by layers is
docs/areas/bulwar_syrenka.md; this file is what the two sites draw.

## 1. Identity

The Vistula boulevard by the Syrenka monument: a striped stone plaza over a 3 m river wall, long concrete
seat rows down to a low quay, a stepped terrace by the water station, then 234 m of six low rows over a green
bank, with red bar cabins on the lawn, a white tent barge and people on every step.

## 2. Massing

3D check: refs/bulwar_syrenka/ortho.png 2026-12-23 (no 3D view: the 3D Tiles there are older than the 2019
rebuild and show the building site. Read instead: GUGiK's current orthophoto and its 1 m terrain.)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| river wall, west | wall line from (536.4, -767.6) to (602, -692.3) | 3.2 m drop, plaza -17.1 to walkway -20.3 | fixed: was one slope into the river |
| west rows | nothing | five rows from -20.3 to the quay at -21.9 | fixed: built |
| terrace by the water station | mapped walls and ramp | a flat terrace at -20.3 with four rows in its edge, a stair and a ramp | fixed: built between OSM's wall lines |
| long rows | nothing | six rows, 7.8 m deep, 234 m long, -17.1 to -20.3 | fixed: built |
| green bank | river edge 14 m too far inland | grass from the quay down to stones at the water | fixed: the river's edge moved out |
| bar cabins | four outlines with no height | four gabled cabins, ridge about 4 m | fixed: built on the outlines |
| tent barge | nothing | a white hull 20 x 10.6 m with six tent roofs, a working hull outside it | fixed: built |
| Dworzec Wodny, the two bar barges | own sites | moored in front of the rows | not ours: sites of their own, unchanged |

Heights are the terrain model's, in game metres. The ground is map_builder.gd SUNKEN `bs_*`; paving, lawns and
the river's edge are `tools/bulwar_syrenka_ground.py`.

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| river | the Vistula and the bridge | 45 | refs/bulwar_syrenka/pano/676413945538460.jpg | yes | the wall, the rows with a lighter nosing, the walking flights, the railing |
| street | the living street and the park | 225 | refs/bulwar_syrenka/pano/1381244243463948.jpg | no | cabins with a serving hatch, decks, parasols, bulbs on posts |
| under the bridge | the skate spot | 135 | refs/bulwar_syrenka/pano/4481554132081362.jpg | no | a painted wall in colour fields, neon tubes over it, concrete ledges, pale blocks |

## 4. Roof

Cabins: two grey slopes, 0.35 m eaves. Tent barge: six pointed white roofs. The rest has none.

## 5. Colour and material

Wall `#cdc9bf`, floors `#bdbab2`, rows as `schodki_wisla`, plaza slabs `#c6c3bb`, bands `#a2a4a6`, the slab before the Syrenka `#a1a8ae`, rust masts
`#7a4a31`, cabins `#b8462f` to `#8f3a2d`. The city's one building surface, no new material.

## 6. Ground

`tools/bulwar_syrenka_ground.py`: 14 plaza bands square to the wall, each read off the orthophoto, garden paving, two lawns, the
green bank, the stones at the water. The living street and four walks over the plaza are kept for people and lanes but not drawn.

## 7. Night and hours

Night check: refs/bulwar_syrenka/pano/1390166063246474.jpg 2026-12-23 (the plaza; the neon: 28020719610954728.jpg, the bars: 1381244243463948.jpg)
Family: bridge and river
Profile: public_dark

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| edges | tubes over the painted wall under the bridge | green, magenta, blue | dusk to dawn | M_NIGHT_LAMP beam |
| flood | lamp heads on the four plaza masts, slits in the grey slab | warm white | dusk to dawn | M_LAMP cap |
| screen | the cabins' hatches, the bulbs over their decks, the tent barge's glazing | amber | bar hours | M_PAVILION, M_LAMP |

By day and in rain: low sun draws every row as a light line and a dark one; the wet plaza mirrors the masts.

## 8. Detail level and budget

L2, triangle budget 5600 for `bulwar_syrenka` (an exception: 400 m of steps, walls and railing) and 3000 for
`bulwar_syrenka_bary`. No new material or MultiMesh: +0 draw calls. The rows' crowd uses the existing
`crowds.gd` step seats. Measured numbers: `check_mesh_quality.gd`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| rows | prism per row between flights | 5, 4 and 6 rows, 0.32 to 0.53 m rise | SUNKEN `bs_w_rows`, `bs_m_rows`, `bs_s_rows` | M_STONE | the seat steps |
| walls | prism with coping and railing | 3.2 m | OSM's wall lines | M_STONE | the river wall |
| terrace | slabs, a stair, a 39 m ramp | 6 to 9 m wide | by the water station | M_STONE | the way down |
| masts | beams with a lamp head | 10.5 to 12 m | the plaza | M_STONE, M_LAMP | hammocks between them |
| slits | flat light bars | 1.5 m each | the grey slab before the Syrenka | M_LAMP | lit from dusk |
| stones | five-sided blocks | 0.45 to 0.75 m | the green bank's foot | M_STONE | the ragged edge |
| underpass | wall in colour fields, tubes, ledges | 23 m long, 3.3 m | under the bridge | M_STONE, M_NIGHT_LAMP | skate spot |
| cabins | box and gable roof | 3.9 m to the ridge | four OSM outlines | M_STONE, M_PAVILION | bars |
| barge | hulls, glazed hall, six tents | 20 x 10.6 m | by the long rows | M_STONE, M_PAVILION | tent barge |
