# Hôtel de Saxe and the southern tenements

## 1. Identity

Hôtel de Saxe on the west side of Krakowskie Przedmieście at x −701.2 to −684.4,
z −1124.9 to −1113.2. The site runs south as far as the yellow rounded house
opposite Mickiewicz. Main fronts face east. Site `kp_saxe` in `landmarks/kp_wessel.gd`.

## 2. Massing

3D check: refs/kp_north/3dtiles/kp_north_top.png 2026-12-26

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Rounded yellow house 5420 | 14 m polygon with a chamfered turn at the passage | Yellow wall and broad red hipped mansard over the turn | fixed: 14.7 m eaves, turned hip and dormers |
| Buff house 5421 | 14 m four-sided parcel | Three-axis house under a red ridge of its own | fixed: 14.2 m eaves and tiled ridge |
| Narrow house 6868 | 4 m annex | Tall narrow infill rising into a dark pitched roof | fixed: 11.0 m eaves and a 5.8 m rise |
| Hôtel de Saxe 5430 | 14 m four-sided parcel | Pale narrow street front with a red-brown roof and party-wall steps | fixed: 14.6 m eaves and broken pitch |
| Slot beside 5420 | Open space south and west of the bend | Short dark recess by the palace wing | match: separate mapped rings leave it open |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East | Krakowskie Przedmieście | 270 | refs/photos/krakowskie/26.jpg and 27.jpg. 3D view h270 and h225 | yes | Three axes at the yellow and buff houses, two at the pale infill, three at Saxe |
| South | Passage and Trębacka approach | 0 | none (close 3D view h000 and h315 only) | no | Corner windows and pale dressings continue around the yellow turn |
| West | Kozia | 90 | none (close 3D view h090 only) | no | Compact rear grids under individual roof slopes |
| North | Heyna party wall | 180 | none (3D view h180 only) | no | Roof steps with pale gable ends above the junction |

The east front retains a taller first upper row and smaller windows at the eaves.
The rear grids follow the corresponding wing where the aerial detail is indistinct.

## 4. Roof

5420 has the rounded red mansard, 5421 a red-brown through ridge, 6868 a darker
steep pitch and Saxe a lower skirt beneath the red-brown ridge. Dormers are discrete
openings, with pale chimneys on the roofs.

## 5. Colour and material

Golden yellow, buff, grey beige and pale warm stone from south to north. Dark timber
or painted frames, and individual clay, brown or grey roof colours.

## 6. Ground

Four straight or bent collider rings follow the mapped walls. Street door and
shop openings use the kit. Awnings and fascia have plain colours.

## Night and hours

Night check: no night photo (the supplied aerial set is daylight only), family default
Family: residential grid, screens and shop glass
Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Saxe entrance at the middle east bay | Warm amber | Dusk to dawn | `kit_lobby` |
| lobby | Selected ground-floor displays below the yellow corner | Warm gold | Dusk to dawn | `kit_display_window` |

By day and in rain: low sun warms the two yellow fronts. The wet kerb picks up
the yellow house's shop glass and the Saxe entrance.

## 7. Detail level and budget

L2 with a 3500 triangle budget exception for four full houses, set 2026-12-26.
The east fronts receive the dressed openings and Kozia uses lean panes.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| yellow | curved corner and mansard | 14.7 m eave | southern end | ochre plaster and orange tile | street turn |
| buff | narrow pitched house | 14.2 m eave | second from south | buff plaster and warm tile | separate cornice |
| infill | steep pitched house | 11 m eave | between buff house and Saxe | grey-beige plaster and grey-brown tile | roof step |
| saxe | pitched house with shoulder | 14.6 m eave | northern end | warm plaster and red-brown tile | three-axis front |
