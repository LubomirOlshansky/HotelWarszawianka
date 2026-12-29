# White corner house on Senatorska

**Identity pin.** Game x,z (-1107, -1113), map building 1938, the corner of Senatorska and Plac Teatralny beside the artists' church. Site `senatorska_corner`.

## 1. Identity

A white house on a chamfered corner with arched shops, flat pilasters, a strong cornice and a steep dark mansard full of dormers. Its blank gable always carries one huge banner.

## 2. Massing

3D check: checked against the 3D view by the lane session 2026-12-26, orbit of 8 headings and top (`canaletta_top.png`, `canaletta_h000` to `canaletta_h315`).

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Walls | LoD2 roof levels 17 to 22 m | three storeys to about 14.5 m | fixed, eaves at 14.4 m |
| Mansard | LoD2 22 m, 364 m2 | steep on both streets and the yard, flat on top | fixed, 5.6 m high |

## 3. Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Senatorska front | SW | 0 | refs/corner_mansard/street/map_507031438743809.jpg, refs/corner_mansard/street/map_1188204205750018.jpg | yes | Six bays: arched shop windows, tall cross-barred windows with small cornices, plain windows above, dormers with arched heads. |
| Square front | SE | 90 | refs/corner_mansard/street/map_507031438743809.jpg, refs/tower_se/street/map_510129826789747.jpg | yes | Five bays in the same order, pilasters at the ends. |
| Gable | NW | 270 | refs/tower_sw/street/map_1059818301289450.jpg | yes | A blank white wall with one tall banner; ours is a plain blue, yellow and white panel without words. |
| Yard | NE | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Plain windows in three rows, the mansard goes on. |

## 4. Roof

Dark grey sheet, steep on the streets and the yard, upright at the gable, flat on top.

## 5. Colour and material

Walls `#f2f0ea`, trim `#fbfaf6`, mansard `#5e6664`.

## 6. Ground

One datum on the street side.

## 7. Night and hours

Night check: 2026-12-26, refs/tower_se/street/map_510129826789747.jpg (2020-06-21, white uplights on the street fronts, shop arches partly lit, the windows above dark).
Family: floodlit stone
Profile: public_dark

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| flood | the two street fronts | cream white | dusk to dawn | `kit_flood` |
| lobby | arched shop windows | warm and cool by shop | until closing time | `kit_round_window` |

By day and in rain: the white fronts stand out against the grey towers.

## 8. Detail level and budget

L2, triangle budget 3000, shared material.

## 9. Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| fronts | arches, casements, ledges, pilasters, cornice | 14.4 m | two streets and the chamfer | stone and pane | arched shops |
| mansard | sloped roof with dormers | 5.6 m | top | stone | one dormer a bay |
| banner | flat panels | 12 x 11.6 m | gable | stone | no words |
