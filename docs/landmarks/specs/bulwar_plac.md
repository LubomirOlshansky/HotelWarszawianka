# The bank at Skwer Cubryny (bulwar_plac)

The Vistula boulevard below Wybrzeże Gdyńskie between the river steps and the bars (F, 2026-12-23, the
helicopter reel's first frame: "a piece of the riverbank, make it good"). Site `bulwar_plac`,
`game/scripts/landmarks/bulwar_plac.gd`; its ground is `tools/heli_reel_ground.py`. Plan frame: origin
(77.7, -1197.7), u upstream along the quay, v inland.

## 1. Identity

1. A wet play floor of dark granite with big pale stone water animals (a curled catfish, a rearing fish, a sturgeon) and jets out of the ground.
2. A field of sand on the quay with a shoal of leaping stone fish.
3. A long timber pavilion under a flat white ribbed roof.
4. Broad concrete steps down to the river with a walkway half way.
5. Gardens of clipped beds under white shade sails.

## 2. Massing

3D check: refs/heli_bank_o/3dtiles/heli_bank_o_top.png 2026-12-23

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| splash floor | a playground outline, 37 x 9 m | grey floor with a long tail along the promenade | fixed: granite, animals at the places seen |
| stone basin | an eight-cornered fountain | nothing there | fixed: taken off |
| sand | sand, 35 x 10 m | the same, four stone fish | match |
| pavilion | not mapped | 19 x 8 m, about 4 m high | fixed: built |
| river steps | a smooth bank, one stair | seven rows, a walkway, three rows, 11.5 m deep | fixed: built, the low quay 3 m wider than the real one because the map's shore lies further out |
| deck with tables | not mapped | 8 x 9 m, four dark tables | fixed: built |
| garden beds and sails | not mapped | about 18 beds, 5 sails | fixed: 18 beds, 4 sails |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| river side | NE | 135 | refs/heli_bank/streetview/CAoSF0NJSE0wb2dLRUlDQWdJQzRvWWFweVFF_h180.jpg | yes | the steps, the sand and its fish, the pavilion open to the river |
| promenade side | SW | 315 | refs/heli_bank/streetview/CAoSFkNJSE0wb2dLRUlDQWdJRFVvY1NZRkE._h270.jpg | yes | the pavilion's slatted back, the hedge, the beds and sails |

## 4. Roof

The pavilion's roof: 19 x 8.2 m, white panels between thirteen dark ribs, a brown board along the edge.

## 5. Colour and material

Stone `#d3d2cb`, fish `#e4e1d8`, sand `#e6bd74`, timber `#7a4a33` and `#9a6446`, concrete `#cfccc4`, sails `#fffdf6`; all `M_STONE`.

## 6. Ground

Every piece samples its own ground. The steps' treads lie level with the bank at their land-side edge, and the
two footways of the map run near those edges, so walkers stand on them.

## 7. Night and hours

Night check: no night photo (none found of this stretch), family default

Family: bridge and river

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | three lamps under the pavilion's roof | warm | dusk to dawn | M_LAMP |

By day and in rain: the low sun lights the stone animals against the dark wet floor; the granite mirrors the lamps.

## 8. Detail level and budget

L2, triangle budget 8500 (8068 built; exception: a 190 m stretch of bank, not one house).

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| animals | curved tubes | 3 to 6 m | splash floor | M_STONE | 1 |
| jets | thin cones | 0.9 to 1.6 m | splash floor | M_STONE | 1 |
| fish | curved tubes with tails | 3 to 5 m | sand | M_STONE | 2 |
| pavilion | posts, slats, ribbed roof | 19 x 8.2 x 4 m | u 8.6 to 27.6 | M_STONE | 3 |
| steps | twelve treads | 91 m long | u -95 to -3.6 | M_STONE | 4 |
| beds | clipped boxes with tufts | 3 to 7 m | gardens | M_STONE | 5 |
| sails | four curved cloths on masts | 6 m | gardens | M_STONE | 5 |
