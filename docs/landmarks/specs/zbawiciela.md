# Kościół Najświętszego Zbawiciela (Church of the Holiest Saviour): spec

Site key `zbawiciela` in `game/scripts/landmarks/churches.gd` (`_find_zbawiciela`, `_build_zbawiciela`).
Third build, 2026-12-24, for the Plac Zbawiciela reel. It replaces the 2026-11-13 model, whose fat
square towers, dome-topped crossing and single chapel did not match the 3D view.

## 1. Identity

Neo-Renaissance basilica (Józef Dziekoński and Józef Piotrowski, 1901-1911) on the south side of
Plac Zbawiciela, its front to the north.

1. Two slim eight-sided towers with tapering copper spires, about 63 m to the crosses.
2. White walls and steep pale verdigris roofs on a cross plan, a low pyramid over the crossing.
3. Four matching stepped gables with scrolls, urns and an open niche.
4. A ribbed copper dome with a white lantern in each corner behind the transept.

## 2. Massing

3D check: refs/zb_church/3dtiles/zb_church_top.png 2026-12-24, with the eight headings of the same set and the reel's own frame

Frame: origin (-417.6, 1612.3), the front's middle, u east along the front, +v out to the north.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Body | 34 m outline | cross of 51 x 37 m, eaves 24.2 m, ridges 32.4 m | fixed: height and roof pitch |
| Crossing | 35 m square | a low box with a pyramid to 36.6 m, no lantern tower | fixed: the old lantern is gone |
| Two towers | 76 m parts, 8 m wide | octagons 9.5 m wide to 13 m, 7.9 m to 25 m, 5.5 m to 44 m, spire to 57 m, cross 62.8 m | fixed: height, girth and shape |
| Two chapels | none | octagons 9.9 m wide at u +-15.6, v -38.4, dome to 17.3 m, cross 23.9 m | fixed: the west one was missing |
| Sacristies | none | low walls 10.2 m with lean-to copper roofs to 14.2 m | fixed: added |
| Aisles | none | flat dark roofs at 13.3 m between towers and transept, a small round apse | fixed: added |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North | Plac Zbawiciela | 180 | refs/zb_church/photos/f1.jpg | yes | portal of grey columns, three-light window, stepped gable between the towers |
| East | Marszałkowska | 270 | refs/zb_church/photos/f1.jpg | yes | transept gable, chapel with round windows, tower |
| West | Mokotowska | 90 | refs/zb_ring/streetview/_ym3t2IQPRfw9EjDPNQdhg_h250.jpg | yes | the same as the east side, mirrored |
| South | the yard | 0 | refs/zb_church/photos/f1.jpg | yes | chancel gable, dark round-headed windows over the sacristies |

A beige plinth of 1.5 m and quoins on a plain wall up to a string course at 12.5-13.4 m; above it
tall round-headed windows and flat pilasters up to the main cornice at 22.7-24.2 m. Each end has a
three-light window (4 m wide, 14.6-21.4 m) and a gable in three steps to 35.2 m with a cross.
The towers: small windows in the shaft, a balcony, eight free columns round a niched core at
26.3-32.4 m, a balcony with urns, the belfry with an arch on every face, a cornice with pinnacles.

## 4. Roof

Pale verdigris sheet with a standing seam about every 1.5 m. The spires are a little darker: a
tapering octagon from 45 to 53 m, a balcony, a lantern of eight small pinnacles, a needle.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Plaster | #efece4 | M_STONE |
| Trim | #faf8f2 | M_STONE |
| Sandstone plinth, quoins, chapel piers | #c9bda8 | M_STONE |
| Copper roofs, seams | #97b9a8, #7ea492 | M_STONE |
| Spires | #74988a | M_STONE |
| Windows | #7d7060 darkened, #3a3d40 | M_LAMP, M_GLASS |
| Crosses | #e8c05a | M_LAMP |

No new material or draw call.

## 6. Ground

The car meets the body, the towers, the aisles, the chapels, the sacristies and the portal's steps.

## 7. Night and hours

Night check: refs/zb_church/photos/f4.jpg 2026-12-24

Family: floodlit stone

Profile: skin

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | twelve small lamps at the portal, towers, transept and chancel | warm | dusk to dawn | M_LAMP |
| lobby | windows: stained glass in the ends, the nave and the chapels | dim amber | dusk to dawn | M_LAMP |
| crown | crosses on the towers, gables, crossing and chapels | gilt | dusk to dawn | M_LAMP |

By day and in rain: white walls and green copper read against every other roof of the square.

## 8. Detail level and budget

L3. Triangle budget 8000, set before the build (exception: the hero of a reel, seen from above and
from every street of the square); measured 7794. No new material.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | prisms of `ZB_BODY` | 51 x 37 x 24 m | the cross | M_STONE | 2 |
| roofs | 2 gables with seams, a pyramid | ridge 32.4 m | nave, transept, crossing | M_STONE | 2 |
| ends | `_zb_end` | 24 to 37 m | four | M_STONE, M_LAMP | 3 |
| towers | `_zb_tower` | 63 m | u +-9.3, v -9.4 | M_STONE, M_GLASS | 1 |
| chapels | `_zb_chapel` | 24 m | u +-15.6, v -38.4 | M_STONE, M_GLASS | 4 |
| sacristies | `_zb_sacristy` | 14 m | beside the chancel | M_STONE | 4 |
