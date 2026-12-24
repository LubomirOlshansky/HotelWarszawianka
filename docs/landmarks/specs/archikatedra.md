# Archikatedra św. Jana (St John's Archcathedral): spec

Site key `archikatedra` in `game/scripts/landmarks/churches.gd` (`_build_archikatedra`). First written
2026-11-01 without photos; rewritten 2026-12-24 for the Plac Zamkowy reel from the 3D view, the frame's own
view and street photos. The nave, its roof and the chancel are the kept LoD2 mass with the `archikatedra`
skin; the model adds the west front, the bell tower, the domed chapel, the east gable's lancets, the vents
and the chancel's turret. No jokes on or about the church.

## 1. Identity

Brick Gothic church of the Old Town (14th century, rebuilt after 1944). Defining:

1. **The stepped gable**: six steps of brick shafts with cream panels between, its top level with the roof's ridge.
2. **The huge steep copper roof**, bright verdigris, the largest single surface in the Old Town.
3. **The white bell tower** at the front's right-hand corner under a flat tiled pyramid.
4. **A pointed portal** under a tall pointed window.

## 2. Massing

Frame: origin (-741.3, -1633.0) (the front's west corner), u along the 27.6 m front (axis
(0.685, 0.729)), +v out of the front to the street (south-west).

3D check: refs/archikatedra/3dtiles/archikatedra_top.png 2026-12-24, with h060, h240, face 90 and face 180, and the frame's own view

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| nave with its roof | LoD2, ridge at map height 45.8 | the same steep roof, ridge 45.8 | match |
| stepped gable | OSM gives eleven thin parts, 15 to 23 m (tag only) | six steps, the top level with the ridge | fixed: the steps were 3.3 m and ended 4 m under the ridge, now 4.1 m |
| portal porch | none | a flat brick portal between two buttresses | match |
| bell tower | LoD2 block at u 33, to 30.7 m | white tower, tiled pyramid, one round-headed opening a side | fixed: it was painted brick and copper |
| chancel | LoD2, ridge at 30.4 | lower copper roof with a small turret at its far end | fixed: the turret stood inside the nave's roof |
| domed chapel | LoD2 block at u 27, v -48 | low copper dome on a drum | fixed: it had a flat top |
| red roof along Dziekania | LoD2 | low tiled building at the nave's foot | match |
| Jesuit church | its own site `jezuici` | pink church with a tower, next door | not ours: site `jezuici` |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Front | ulica Świętojańska, south-west | 225 | refs/archikatedra/street/map_746681929348442.jpg; refs/archikatedra/night/map_1218107429784623.jpg | yes | deep portal, tall middle window with a square lead grid, buttresses, the stepped gable |
| Dziekania side | the lane and the square, south-east | 135 | refs/archikatedra/street/map_2799461760315491.jpg | yes | bare brick, stepped buttresses with sloped caps, tall narrow windows between them |
| Chancel end | ulica Kanonia, north-east | 45 | none (Kanonia's houses hide it from the street; read from the 3D view) | no | plain brick gable with seven white blind lancets, the lower chancel in front |
| Jesuit side | a gap of 3 m, north-west | 315 | none (no street sees it) | no | plain brick, three windows |

Front: 16 m of brick (`M_GOTHIC_LIT`) with three pointed windows in white splays (the side ones 2 m wide to
13.4 m, the middle one 2.3 m to 14.2 m), two buttresses at 5.5 m each side, a stone frieze at 16 to 17.2 m, then
the gable. The windows are leaded diamond quarries with a mullion (F, 2026-11-26: "strange windows").

## 4. Roof

LoD2's own roof in the `archikatedra` skin: sheet copper gone green, `steep` 0.3 (its slopes are steeper than the
skin's default, or they read as brick). Three rows of six small dark vents on the slope the square sees. The bell
tower's pyramid is red tile, the chapel's dome and the chancel's turret copper.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Brick walls, shafts | #bf7259 | M_GOTHIC_LIT |
| Gable panels | #e8cdbb | M_STONE_LIT |
| Splays, bell tower's bands | #e8e1d2 | M_STONE_LIT |
| Bell tower | #ece7db | M_STONE_LIT |
| Bell tower's tiles | #c8664a | tile courses |
| Copper roof, dome | #a6cab4 | M_STONE |
| Vents, turret | #6f9a8a | M_STONE |

No new material or draw call.

## 6. Ground

The porch, the bell tower and the chapel's drum are solid for the car. Card kept: "Archikatedra św. Jana", PL
"Gotycki kościół z cegły na Starym Mieście.", EN "A Gothic brick church in the Old Town."

## 7. Night and hours

Night check: refs/archikatedra/night/map_1218107429784623.jpg 2026-12-24

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | the whole front, strongest on the gable; the bell tower fainter | warm amber | dusk to dawn | M_GOTHIC_LIT and M_STONE_LIT (facade_kit.gd) |

The windows stay dim grey-blue (leaded glass, no room light).

By day and in rain: the evening sun rakes the shafts from the south-west; the wet setts of Świętojańska carry the amber front.

## 8. Detail level and budget

L3 for the front and the bell tower, L1 elsewhere; budget 1200 (`check_mesh_quality.gd`). Shot:
`--at=-735,-1622 --yaw=313 --pitch=-48 --size=50 --nohud --no-ghost`.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| porch | box with a gable | 8.8 m wide, eave 8.5 m | the front's middle | M_GOTHIC_LIT | 4 |
| windows | pointed panels in splays | 2 and 2.3 m wide | the front wall | leaded glass | 4 |
| gable | six steps of shafts and panels | 26 m wide, 25 m over the frieze | over the front | M_GOTHIC_LIT, M_STONE_LIT | 1 |
| cross | two bars | 3.5 m | the top step | gilt | 1 |
| bell tower | box, bands, openings, pyramid | 9.5 x 10.5 m, 30.7 m to the eaves | u 33.2, v -2.6 | M_STONE_LIT, tile | 3 |
| chapel | drum and dome | radius 4.9 m, 22.3 m high | u 27.4, v -48.2 | M_GOTHIC_LIT, copper | 2 |
| east lancets | seven pointed panels | 1.1 m wide | the nave's far gable | M_STONE_LIT | 2 |
| vents | small boxes | 0.7 m | three rows on the south-east slope | copper | 2 |
| turret | octagon and cap | 7 m | the chancel ridge's far end | copper, gilt | 2 |
