# Basen Portu Czerniakowskiego · port_basin

## 1. Identity

A nearly continuous west-bank run of stern-to motorboats broken by a few houseboats. Across the open channel, the east side has grouped finger piers and scattered boats.

## 2. Massing

3D check: refs/port_spit/3dtiles/port_spit_top.png 2026-12-01

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| West mooring line | mapped water and bank, hulls absent | around 40 motorboats and houseboats, mixed lengths and colours | fixed: dense runs broken by longer houseboats |
| East fingers | water and bank mapped | three access points, long fingers parallel to shore and some boats | fixed: short gangways feed piers in clusters |
| East launch | no mapped boat | long pale boat parallel to shore north of the piers | fixed: one long launch by the east bank |
| Kayak shed (1395,755) | 24 × 12 m, LoD2 roof around 5 m | white hangar | not ours: port_halls owns detached shed |
| WTW hall (1420,794) | 37 × 13 m, 14 m tag | low blue rowing clubhouse | not ours: port_wtw owns the clubhouse |
| WTW annex (1420,805) | 19 × 13 m, 14 m tag | shorter rear wing | not ours: port_wtw owns the annex |
| Workshop (1425,835) | 32 × 15 m stepped outline | dark two-storey workshop | not ours: port_halls owns the workshop |
| Workshop link (1429,825) | 20 × 7 m mapped outline | low attached wing | not ours: port_halls owns the link |
| Footbridge and race pontoon | bridge at mouth, race pontoon out on river | open approach from basin to river | not ours: map and boat_race own these |

Scan 1300,704,1430,905. South limit z 905.

## 3. Facade

Houseboat variants are an anthracite cabin, grey barge conversion and copper-gabled cabin. Glaze the side that faces open water. Motorboats have tapered hulls, consoles and varied cockpit covers.

## 4. Roof

The dark and grey deck profiles and copper gable follow F's 08-houseboats series. The port_spit top view sets the dock positions and mooring density.

## 5. Colour and material

Ivory decks, varied hull colours and navy covers. Houseboat charcoal #3a3d42, copper #b26a3a and dark bronze #30373a frames. Shared M_STONE, M_PANE and M_LAMP.

## 6. Ground

Three east access points and a narrow west floating walk. Preserve an open centre channel and the mouth. Use static merged prop geometry, with edge collisions on large docks and houseboats.

## 7. Night and hours

Night check: refs/port_basin/night/harbour_barge.jpg 2026-12-03 (review date, historical blue-hour view)

Family: bridge and river, residential grid

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | ends of east finger piers | warm cream | dusk to dawn | M_LAMP |
| lobby | houseboat living-room glazing | warm off-white | dusk and evening, sparse overnight | kit_casement with kit_flat |

The historical image shows warm light inside a moored cabin and dark hulls below it. The pale-warm room profile groups the panes in each cabin. East pier fixture positions follow the family default.

By day and in rain: White decks break up the dark water edge. The low pier lamps read against dark wet timber in the evening.

## 8. Detail level and budget

L2 triangle budget 3650, exception for over 40 hulls and dock groups. Shared geometry and material codes.

    python3 -I tools/facade_budget.py casement_dressed:6 --base=3250 --budget=3650

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| motorboats | tapered hulls | 4–8 m long | west quay and east fingers | M_STONE | varied stern-to berths |
| houseboats | cabins on pontoons | 12–16 m long | west quay | M_STONE and M_PANE | warm glazing and varied roofs |
| piers | gangways and finger decks | three groups | east quay | M_STONE and M_LAMP | clear centre channel |
