# Barbakan and the old walls: spec

Site `barbakan` (`_find_barbakan`, `_build_barbakan` in `game/scripts/landmarks/old_town.gd`), rebuilt 2026-12-26;
the walls are `OLD_WALLS` and the ruined walk in `game/scripts/city_barriers.gd`. Replaces the version of
2026-11-02, a closed brick drum.

## 1. Identity

The brick outwork of 1548 before the Nowomiejska gate, burned in 1944, rebuilt 1952-1954.

1. A round bastion with an open paved court, its tiled roof a ring that leans inwards.
2. Four round towers under pointed tile cones with deep eaves, in two pairs on the arms towards the town.
3. A crown of brick posts under grey stone caps with small gables between them.
4. A street that runs through it on a bridge with two pointed arches over the dry moat.
5. Two lines of town wall beside it: the inner one with towers and ruined stretches, the outer one low.

## 2. Massing

3D check: refs/sq_barbakan/3dtiles/sq_barbakan_top.png 2026-12-26, refs/sq_mury/3dtiles/sq_mury_top.png 2026-12-26, and their sixteen orbit views.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| bastion | closed C-shaped block, flat top | ring round an open court, roof leaning to the court, crown on the outer edge | fixed: court open, ring roof, crown |
| arms | part of the same block | two walls with tiled tops from the bastion to the gate wall | fixed: own height, tiles, moat arches |
| four towers | four octagons 13 m high | round towers, cones to about twice the wall's height | fixed: place, width, cone |
| gate wall to Nowomiejska | none | a wall with a round arch between the arms' ends | fixed: arch open to walk through |
| moat bridge | none | a paved deck on the axis over the dry moat | fixed: deck, rails, arches |
| Baszta Prochowa on Podwale | painted block | square tower base with a tiled roof by the footbridge | fixed: own model in the walls |
| gate and footbridge on Podwale | none | gate in the inner wall and a small bridge over the moat | fixed: gatehouse, bridge |
| inner wall | even line | towers, full height, then broken stretches | fixed: heights follow the ruin |
| houses inside the zone | houses | houses on Nowomiejska and Krzywe Koło | not ours: stare_miasto_houses.md dresses them |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Court and town side | Nowomiejska, south-east | 135 | refs/ot_nowomiejska/street/map_947960749847238.jpg | yes | brick towers under cones, the crown, the round arch to the town |
| Walls' walk | the moat, south-west | 225 | refs/ot_nowomiejska/street/map_145428091859783.jpg; refs/ot_nowomiejska/street/map_133647716345535.jpg | yes | red brick walls with a brick walk, a rail, grass in the moat |
| Wall by the castle square | Podwale | 135 | refs/ot_piwna/street/map_159509316925218.jpg | yes | broken brick wall, higher and lower stretches |
| New Town side | Freta, north-west | 315 | none (no open street photo from Freta; read from the 3D view and the photos F sent in November) | no | the pointed gate in the bastion, two rows of loopholes |

## 4. Roof

The bastion's roof is a ring of tiles that falls to the court. Towers: cones with a flared eave and a small stone
ball. The arms and the gate wall carry narrow tiled tops.

## 5. Colour and material

| Part | Colour | Material |
| --- | --- | --- |
| Walls and towers | the brick constant `BARB_WALL` | plain wall |
| Tiles | #c4573a | plain tile colour |
| Caps, rails | #aba699 | stone |
| Paving | #8d8780 | stone |

## 6. Ground

The street stands at 0.82 m through the Barbican, the footbridge at 1.12 m; walkers use both (`pedestrians.gd`).
Cars stop at the walls. The moat is grass from the ground pass. Painters with easels stand in the passage
(`stare_miasto_things.gd`).

## 7. Night and hours

Night check: no night photo (none in the open street sets), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | the street lamps light the brick; a wash of its own waits for a night photo |

By day and in rain: afternoon sun rakes the crown and the cones from the west; the wet street through the arch mirrors the lamps.

## 8. Detail level and budget

L2, budget 4600 triangles for the Barbican (an exception to the L2 cap: ring, four towers, bridge and passages are one landmark); the walls are part of the city's barriers.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ring | wall and leaning roof | about 3.5 m thick | round the court | brick, tile | 1 |
| crown | posts, caps, gables | 1.3 m high | the ring's outer edge | brick, stone | 3 |
| towers | drum and cone, four | about 2.2 m radius | two on each arm | brick, tile | 2 |
| arms | walls with moat arches | 6.6 m high | bastion to gate wall | brick, tile | 4 |
| passages | vaulted openings | 2.4 m wide | bastion front and back, gate wall | brick | 4 |
| deck | paved slab and rails | 6.9 m wide | on the axis | stone | 4 |
| walls | brick lines, towers, ruin steps | up to 7 m | Podwale | brick | 5 |
