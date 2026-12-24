# Supreme Court and Institute of National Remembrance (Plac Krasińskich 2/4/6): spec

**Identity pin.** Plac Krasińskich 2/4/6, one complex by Marek Budzyński and Zbigniew Badowski, 1999. The Warsaw branch of the Institute of National Remembrance (IPN) is its south-west wing, footprint around x `-1375`, z `-1755`, beside Pałac Krasińskich; the wing bridges the street and joins the Supreme Court (x `-1342..-1232`, z `-1807..-1696`). The institute opened a second address on Praga (Szwedzka 22) in May 2026; its site still gives this one for the branch, and Praga's lies outside our map. Site key `sad_najwyzszy`, found and built in `game/scripts/landmarks/sad_najwyzszy.gd`. F's words (2026-12-22, translated): "the Institute of National Remembrance, Warsaw branch, needs a remodel first."

This replaces the spec of 2026-11-02, which modelled the colonnade only and left the blocks to the map: the bridge was walled down to the ground over the street, the Institute's columns kept a white window pattern and the roofs were beige lids.

## 1. Identity

1. **Two long mirror-glass wings round the square** with one roof level, pale sky-blue in a fine grid, deep teal in the columns' shade.
2. **The bridge**: three storeys of the glass wing cross the street on nothing visible, with a flat dark underside.
3. **The colonnade**: 76 square piers by the court's own count (the map has 72 with the three figures) of ribbed, pale green patinated copper, with dark lines of legal maxims, a joint a third of the way up and a relief capital, under pale ribbed beams with a clump of grass over every pier.
4. **The roof garden** inside a wide pale yellow-green edge: lawns, paths with round beds, trees, plant under lattices.
5. **The court's upper block**: two deep light wells with glass roofs at the bottom, a zinc roof in a U round a moss roof, and a curved glass slope in front of it.
6. **The free piers**: the angled colonnade beside the Uprising monument with two lone piers, three at the Institute's palace end, two tall ones with heads at the street side of the bridge.

## 2. Massing

Two plan frames in metres. Main: u north-west along the court's front from its south corner, v into the block. Institute: u north-east from the palace's end, v away from the square. The fronts meet at main (99.6, 0). Heights are over the street (6.2 m).

3D check: refs/sad_najwyzszy/3dtiles/sad_najwyzszy_top.png 2026-12-22 (also eight orbit views, and `refs/ipn/3dtiles/ipn_top.png` with ten views). Roof heights are the measured GUGiK ones: 23.0 m above sea datum for every garden roof, 26.5 m for the upper block, 14.9 to 15.5 m for the glass roofs in the light wells. The map's storey guesses (beams 12 to 14 m, roofs 18 m) stand 1.2 m too high over the street and are scaled to them.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Institute wing, u 0..77, v 0..14.2 | block to 18 m, ends lifted 4 m | one glass bar to 16.8 m, the palace end lifted on two round posts | fixed: height, lifted ends open |
| Bridge, u 39.2..57.1 | part from 8 m, drawn to the ground by the measured block | open from 7.2 m, dark flat underside | fixed: the street is open |
| Court, u 0..83.4, v 0..38.8 | block to 18 m | 16.8 m with a garden | fixed: height |
| Court's upper block, u 6..75.3, v 13.1..38.8 | not mapped | 20.3 m, flush with the back wall | fixed: added |
| Light wells, two | not mapped | open shafts to 8.9 m with 5 and 2 glass roofs | fixed: added |
| Main hall top, u 39..64.5, v 1.7..31.4 | not mapped | curved glass slope, roof lights, moss roof in a zinc U rising to 23.6 m | fixed: added |
| North wing, u 92.6..113.4, v 8..39.6 | block to 18 m | 16.8 m with a lawn; its court corner lifted 5.5 m | fixed: height, lifted corner |
| Open court, u 83.4..96.9, v 15.9..38.8 | glass room 6 to 12 m, three 12 m columns | glass room set askew, link, three standing figures under a beam | fixed: figures and pool |
| Glass blade over the joint of the wings | not mapped | leaning glass triangle, highest at the street wall | fixed: added |
| Stair bay, u 45.4..61, v 38.8..42.3 | parts from 8 and 12 m | bay on two piers over a recess | match, scaled |
| Colonnades | 72 columns, 8 beams | the same | match in plan, beams 11 to 12.8 m |
| Glass porches, six | 2.5 m boxes | leaning teal shards | fixed: sloped |
| Pałac Krasińskich, Mazowieckie Centrum | neighbours | neighbours | not ours: sites of their own |

## 3. Facade, base to top

- **Square, court front (south-west)**: deep teal glass behind two runs of piers (14 and 12) with an open entrance bay at u 50..57; beam with three grooves, grass clumps, then 4 m of pale mirror glass and the pale roof edge. Pairs of white-red flags over the entrance and at both ends of the bridge.
- **Square, Institute front (south-east)**: the same with 10 piers, the bridge, then 6 piers to the corner.
- **Street side (north-west)**: plain mirror glass from the pavement to the roof, no piers but the two tall ones beside the bridge; it bends at the joint under the glass blade.
- **Monument side (south-east)**: ten piers, then the angled free colonnade.
- **Back (north-east)**: plain glass to the upper block's top, the stair bay, the small open court.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| court front | Plac Krasińskich and its street | 45 | refs/sad_najwyzszy/street/map_1360038299378750.jpg, refs/sn_east/street/map_1579548763866666.jpg | yes | two runs of pale green piers with maxims, open entrance bay, grass on the beam, blue glass band, flags |
| Institute front and bridge | Plac Krasińskich and the palace lawn | 315 | refs/ipn/street/map_4392228794369034.jpg, refs/sad_najwyzszy/street/map_1360038299378750.jpg | yes | ten piers, three-storey glass bridge with a dark underside, piers into the corner |
| street side | Świętojerska and Bonifraterska crossing | 135 | refs/sn_north/street/map_1554333719749946.jpg, refs/sn_north/street/map_1002735965676850.jpg | yes | plain mirror glass, two tall ribbed piers with heads beside the opening, glass blade at the bend |
| monument side | the Uprising monument | 0 | refs/pomnik_powstania/01_whole_square.jpg, refs/pomnik_powstania/13_columns.jpg | yes | ten piers with relief capitals, angled free colonnade, two lone piers |
| back | a closed car park and gardens | 225 | none (closed yard, no street photo exists; read from the 3D view) | no | plain glass, stair bay on two piers, the open court with three figures |

## 4. Roof

Pale edge 1.3 m wide, garden 0.3 m under it. Main: soil bed with a long roof light, lawn between the wings with an L path and a round bed. Institute: soil bed, lattice plant, long duct, cross path with a round bed at u 47.3, lawn with a path to the corner, shrubs. Upper block: pale walks round a grey plant deck with three lattices.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Mirror glass | `#8fc4dc`, proud mullions and transoms `#2f5f78` | `skin_use(S_MIRROR, Use.OFFICE)` with its grid drawn at 1.5 x 1.75 m, `M_STONE` |
| Glass in the shade | `#3f7f95` | `skin_use(S_DARK, Use.SERVICE)` |
| Piers | `#a9c8bb`, streaks `#5d8d7d` and `#c9dcd3`, capital `#9fb5aa`, relief `#d3dfd5`, letters `#33403d` | `M_STONE`, floodlit |
| Beams | `#c3cfc6`, grooves `#93a39b` | `M_STONE`, floodlit |
| Roof edge, lawn, soil, moss, zinc | `#d3d6b4`, `#79a350`, `#737355`, `#80803a`, `#7fa3b8` | `M_STONE` |
| Underside of the bridge | `#43484a` | `M_STONE` |

Everything merges into the shared building mesh.

## 6. Ground

One datum (the street before both fronts); walls run to the lowest ground under each face, because the back stands 2.4 m lower. Colliders: the outline that touches the ground, every pier, post and porch. Nothing blocks the street under the bridge. Lawns, paths and paving in front stay the map's.

## 7. Night and hours

Night check: refs/pomnik_powstania/07_night_candles.jpg 2026-12-23 (the court's piers behind the monument, lit from below in warm cream; the glass between them nearly dark).

Family: floodlit stone
Profile: skin

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | every pier and beam, brightest low | warm cream | dusk to dawn | `kit_flood(FLOOD_WARM)` for the colonnades only |
| edges | office windows in both wings, a few at a time | cool and warm white | dusk to late evening | `skin_use(S_MIRROR, Use.OFFICE)` |
| lobby | glass porches, a few panes | warm white | dusk to late evening | `skin_use(S_DARK, Use.OFFICE)` |

By day and in rain: the low western sun warms the court's piers while the glass band over them mirrors the sky; the wet street takes the piers' warm light at night.

## 8. Detail level and budget

L3, 8000 triangles (measured 7832), +0 draw calls. The colonnade alone took 6669 before.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| glass | faces by stretch, each with its own lower edge | to 16.8 and 20.3 m | both wings | `M_SKIN` | 1, 2 |
| undersides | flat dark faces | 3.8, 5.5 and 7.2 m up | palace end, bridge, court corner | `M_STONE` | 2 |
| piers | square shaft with stripes, joint, five letter lines, relief capital | 2 x 2 m, to 11 m | every mapped column | `M_STONE` | 3, 6 |
| beams | prism with three grooves | 1.8 m tall | 11 to 12.8 m | `M_STONE` | 3 |
| gardens | edge ring, lawns, paths, beds, trees, plant, flags | whole roof | 16.5 m | `M_STONE` | 4 |
| upper block | glass box with two wells, plant deck, zinc U, curved slope | 69.3 x 25.7 m | u 6..75.3 | `M_SKIN`, `M_STONE` | 5 |
| figures | five-part tapered bodies | to 11 m | open court | `M_STONE` | 6 |
