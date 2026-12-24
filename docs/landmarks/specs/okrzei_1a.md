# Okrzei 1A (the white tower with the green glass corner)

Site key `okrzei_1a` (`_build_okrzei_1a` in `game/scripts/landmarks/kladka_houses.gd`), 2026-12-24.
Footprint at x 393, z -1646 (centrum.json building 1714), on the north side of Okrzei at its west end.
The low grey office wing behind (building 1712, 17.5 m, ribbon windows) is a separate house and stays the city's.

## 1. Identity

1. A **white tower** of thirteen floors over a dark green glass foot.
2. A **curved dark green glass strip** up the south corner, full height.
3. A **regular grid of small dark square windows** on the south-west and north-west sides.
4. On Okrzei a **ribbon of glass and brown panels** per floor; a stepped white and green crown.

## 2. Massing

3D check: refs/kl_corner/3dtiles/kl_corner_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Tower, outline about 19 x 13 m | h 50.5 m, flat | Glass foot, thirteen floors, a set-back white plant storey to about 50 m | fixed: walls to 48 m, plant to 50.5 m |
| Corner facing south | a chamfer of the outline | A rounded glass bay standing out of the corner | fixed: the chamfer bulges 2.1 m |
| Low wing behind, building 1712 | h 17.5 m | A separate grey office house with ribbon windows | not ours: city building |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South-west | Kłopotowskiego park and the river | 45 | refs/kl_okrzei1a/street/map_1065874726086559.jpg | yes | the tower over the road, white with dark windows |
| South-east | Okrzei | 315 | refs/kl_okrzei1a/street/map_144655214310065.jpg | yes | the tower from Okrzei, floors in ribbons |
| North-west | the courtyard | 135 | none (no street sees it; 3D view h135) | no | two window columns, the green strip, blank white |
| North-east | the wing | 225 | none (no street sees it; 3D view h225) | no | blank white with one narrow slit |

## 4. Roof

Flat, a green coping, a set-back white plant storey with a small white box, a mast.

## 5. Colour and material

White #e2e1dc, green #2c5c4e, dark mullion #1c3b32, foot #24352f, panes #2b333c, brown panels #7e5a44, roof #9a9a96.

## 6. Ground

Collision on the footprint with its glass bay. Ground is the map's.

## Night and hours

Night check: refs/kl_okrzei1a/street/map_1065874726086559.jpg 2026-12-24
Family: office tower
Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the glass foot | pale | office hours | kit_panes |

By day and in rain: the white walls go warm at the low sun; the green glass stays dark.

## 7. Detail level and budget

L2, 1008 triangles, budget 2500.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | outline walls | 48 m | the outline | M_STONE | white tower |
| foot | wall and panes | 5.5 m | all round | M_STONE, M_PANE | glass foot |
| corner | five curved panes | 48 m | south corner | M_STONE, M_PANE | green glass strip |
| grid | kit casements | thirteen floors | SW and NW | M_STONE, M_PANE | small square windows |
| ribbons | kit panes | thirteen floors | on Okrzei | M_PANE | ribbon windows |
| crown | prisms | to 50.5 m | the roof | M_STONE | white and green crown |
