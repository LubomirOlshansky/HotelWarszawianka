# The riverside bar pavilions on Bulwar Grzymały-Siedleckiego

Site key `bulwary_pawilony`, built by `_build_bulwar_pavilions` in `game/scripts/landmarks/river.gd`.
Six mapped pavilions on the left bank between Wybrzeże Kościuszkowskie and the Vistula.
`refs/blvd/plan_A.png` and `refs/blvd/osm_A.txt` give the bank frame and the first four outlines.
Sheets 00–02 show all six from the cycle path and the footbridge.

## 1. Identity

1. Long, low volumes on graphite concrete plinths with chamfered corners.
2. Dark glass and timber fins lean inward. The fins occur in pairs with opposing tilts, with tighter runs of upright slats between the glazed bays on the inland side.
3. A deep graphite fascia surrounds a pale-grey roof terrace with a slim metal rail.
4. The open end has a timber floor, rust-coloured trestles and six to eight cream fabric bays.

## 2. Massing

3D check: refs/kl_low8/3dtiles/kl_low8_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Six pavilions, about 25–57 m long | Six 4.3 m pavilion outlines | Low single-storey buildings on plinths with covered ends | fixed at 3.94 m overall with a 1.10 m plinth and up to 9.4 m of the length under cream fabric |
| Stage gazebo between the third and fourth | Seasonal structure outside the outlines | Small white-roofed stage | not ours (temporary event stage) |
| River terraces | Seasonal furniture outside the outlines | Umbrellas along the river side | fixed with timber platforms and varying arrangements of tables, counters and planters |

Canopy ends, north-west to south-east, are south-east, north-west, south-east, north-west,
north-west and south-east. The earlier top view gave the least certain readings for the first three.

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South-west | Embankment and cycle path | 45 | refs/blvd/sheet_00.jpg, refs/blvd/sheet_01.jpg, refs/blvd/sheet_02.jpg | yes | Graphite plinth, access ramp and railing, recessed service bay, paired fins and close slats |
| North-east | Vistula and river walk | 225 | refs/blvd/sheet_00.jpg, refs/blvd/sheet_02.jpg | no | Raked glass behind the timber fins, cream or grey umbrellas on river terraces |
| North-west | The next pavilion | 135 | refs/blvd/sheet_01.jpg, refs/blvd/sheet_02.jpg | no | Chamfered glass end or the open deck with rust-coloured trestles |
| South-east | The next pavilion | 315 | refs/blvd/sheet_00.jpg, refs/blvd/sheet_01.jpg | no | Open deck under fabric or chamfered enclosed end |

## 4. Roof

The graphite fascia sits inside the plinth line. Pale-grey boards, a slim perimeter rail and
alternating rooflights and planters finish the flat roof. Each open end has six to eight broad
folds of cream fabric with rust-brown ribs between them.

## 5. Colour and material

Graphite concrete `#45484d`, fascia `#2e3238`, dark blue-grey glazing `#434f55`, cream fabric
`#eee2c8` and timber stains from rust-red to honey. Meshes use the existing building surface and
material codes.

## 6. Ground

The concrete foot uses `_ground_under` on the chamfered footprint. The cycle-side service landing
and ramp run along the plinth, with the ramp toe sampled at its own footprint. The river decks
sample their ground independently. The existing pavilion outlines still provide car collision
and the ground follows the boulevard terrain.

## Night and hours

Night check: no night photo (sheets 00–02 show this row by day), family default
Family: screens and shop glass
Profile: retail_podium

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Glazing behind the fins on all six summer bars | warm | evening | M_PAVILION + 0.75 |
| edges | Bulbs strung above the river decks | amber | evening | M_LAMP |
| letters | Existing parody names on the roof edge | neon | evening | _bulwar_sign |

By day and in rain: the cream fabric and the pale boards mark the roof from above. The glass and
graphite fascia pick up the sky and wet reflections between the timber fins.

## 7. Detail level and budget

L2 exception for six buildings in one site. The shared building surface measures 8148 triangles
against a budget of 9500.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| plinth | Chamfered prism | 1.10 m above sampled ground | Each mapped footprint | M_STONE graphite | Concrete base |
| glazing | Inclined quads | 0.42 m inward rake | Long faces and both ends | M_PAVILION | Dark glass and warm interior |
| screen | Square timber fins | About 1.1 m apart with tighter slat runs | Both long faces | M_STONE timber | Paired diagonal rhythm |
| service | Recess, landing and ramp | 3.1 m wide porch, ramp up to 7.4 m | Cycle-path side | M_STONE graphite | Service access |
| roof | Fascia, boards and rail | 0.52 m fascia, 0.97 m rail | Above the enclosed body | M_STONE | Roof terrace and rooflight or planter |
| pergola | Trestles, ribs and pleated fabric | Up to 9.4 m long, 6–8 bays | One open end | M_STONE timber and cream fabric | Covered timber terrace |
| patio | Timber deck and furniture | 2.8–3.3 m deep | River side | M_STONE, M_LAMP | Tables, umbrellas, planters, counters and festoons |
