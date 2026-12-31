# Stone boulevard by the two bridges

## 1. Identity

From Most Śląsko-Dąbrowski to the footbridge, two levels of pale stone run along the water.
Behind the pavilions, planted stairs break up a dark cobbled slope. A pale wall with an arched
passage frames the second plaza. Beyond the landing a lower pink stone bank follows the street.

## 2. Massing

3D check: refs/blvd/plan_A.png 2026-12-26 (no 3D view supplied for this job. The orthographic plans A and B, OSM coordinates, the terrain samples and sheets 00 through 04 give the breaks of slope.)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| bridge quays | 1772–1774, 8091–8096 and shore | separate walks below the promenade | fixed with two drops under the bridge |
| promenade | 5 m path above blurred terrain | flat stone apron | fixed at −17.05 m |
| stairs by water | 463, 2004, 693, 692 and 687 | narrow landings beside the railing | fixed with stone treads and a lower walk |
| gardens | 474, 473 and 1420 | planted ledges flanking stairs | fixed with five rows on each side |
| upper bank | street rails and wall fragments | sloping cobbles then large pale slabs | fixed with a coping, ramp and tunnel mouth |
| footbridge | elevated decks at the end of the mound | stone below the landing | fixed with a stone face below the decks |
| field stones | rail behind cycle path | low bank and slab walk | fixed in plan B with openings at crossings |
| bridges, pavilions and fountain | existing landmarks | independent structures | not ours, including the fountain steps in bulwar_plac |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| river | NE | 135 | refs/blvd/sheet_00.jpg | yes | bent posts, three rails, quay coping and planted seats |
| plaza | NE | 135 | refs/blvd/sheet_01.jpg | yes | courses of cobbles, pale panels, glass and a low arch |
| street | SW | 315 | refs/blvd/sheet_02.jpg | no | black posts above the ramp and the two arms of the bridge |
| cycle path | NE | 135 | refs/blvd/sheet_04.jpg | yes | rounded warm stones and the walk at their crest |

## 4. Roof

Open terraces. The two bridge decks keep their own geometry and headroom.

## 5. Colour and material

Slabs use `#c6c3bb`, shaded bands `#a2a4a6`, dark cobbles `#5f5a57` and field stones
`#b79f90`. All geometry uses the existing city surface. Blue-grey panels suggest glass.

## 6. Ground

The two sites follow the SUNKEN rings in `map_builder.gd`. The walk at −20.3 m and the
lowest quay at −21.9 m stand above the local river bed. Nearby wet terrain nodes have median heights from −23.34 to −23.21 m.
The two sets of water floors use −23.33 and −23.26 m respectively to stay under that surface. The upper stairs reach −14.3 m.
The wall toes, ramp sides and quay rails stop cars. Walking stairs and seating use ride
profiles. The two halves of each garden give `crowds.gd` separate seat runs with an open aisle.
Plan B retains the existing fountain and its own lower stairs.

## 7. Night and hours

Night check: refs/blvd/sheet_03.jpg 2026-12-26

Family: bridge and river

Profile: public_dark

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| none | quay and street | reflected warm light | dusk to dawn | existing bridge and street lamps light the paving |

By day and in rain: pale nosings catch the low sun above darker risers. The wet walk reflects the bridge lights.

## 8. Detail level and budget

L3, triangle budget 9000 each for `bulwar_stone_a` and `bulwar_stone_b`. The exception covers
the repeated posts and stone courses along both banks of the promenade. Each site uses one surface. The measured counts are 8,958 and 8,706 triangles respectively.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| edge | slab and face | up to 6.3 m | mapped shore | M_STONE | straight water line |
| railing | bent posts and pipes | 1.1 m high | quay edges | M_STONE | three steel bars |
| flight | treads and risers | 11–18 steps | mapped stairs | M_STONE | open landings |
| seats | broken ledges and shrubs | five 0.55 m rises | both plazas | M_STONE | seats ahead of plants |
| cobbles | inclined courses | eight courses | upstream of the road bridge | M_STONE | cast posts every 2 m |
| passage | segmental arch | 6.8 m wide | second plaza | M_STONE | dark recess |
| ramp | inclined slab | 86 m | behind pavilions | M_STONE | railing beside glass wall |
| landing | stone courses | 2.75 m rise | below the bridge forks | M_STONE | pale abutment |
| bank | faceted stones | four courses | plan B | M_STONE | warm stone and slab walk |

## Ring index

The tables give the world (x, z) vertices of each SUNKEN ring in metres, in the order used
by `map_builder.gd`. Join the last vertex to the first to close each outline. Heights run
from the high end towards the low end on the stairs and ramp.

### `bulwar_stone_a`

| SUNKEN key | Height (m) | Ring (x, z) |
| --- | --- | --- |
| `stone_a_walk` | -20.3 | (-353.50, -1659.60) (-342.40, -1643.40) (-326.80, -1621.00) (-305.50, -1590.90) (-304.48, -1585.54) (-293.49, -1571.00) (-274.55, -1546.20) (-255.15, -1522.95) (-258.03, -1520.17) (-284.00, -1551.67) (-294.65, -1565.71) (-307.36, -1583.05) (-332.96, -1619.49) (-351.94, -1646.62) (-356.50, -1656.68) |
| `stone_a_quay` | -21.9 | (-300.00, -1583.50) (-287.00, -1566.70) (-272.00, -1547.70) (-253.30, -1524.70) (-255.15, -1522.95) (-274.55, -1546.20) (-293.49, -1571.00) (-304.48, -1585.54) (-305.50, -1590.90) |
| `stone_a_463` | -17.05 → -20.3 | (-253.30, -1524.70) (-243.49, -1512.93) (-247.22, -1509.34) (-258.03, -1520.17) |
| `stone_a_landing` | -17.05 | (-243.49, -1512.93) (-241.00, -1509.90) (-231.35, -1498.11) (-233.27, -1496.26) (-247.22, -1509.34) |
| `stone_a_2004` | -17.05 → -20.3 | (-231.35, -1498.11) (-227.41, -1493.57) (-229.31, -1491.73) (-233.27, -1496.26) |
| `stone_a_pier` | -20.3 | (-227.41, -1493.57) (-220.50, -1485.80) (-222.30, -1484.20) (-229.31, -1491.73) |
| `stone_a_top` | -17.05 | (-356.50, -1656.68) (-351.94, -1646.62) (-332.96, -1619.49) (-307.36, -1583.05) (-294.65, -1565.71) (-284.00, -1551.67) (-258.03, -1520.17) (-247.22, -1509.34) (-233.27, -1496.26) (-229.31, -1491.73) (-222.30, -1484.20) (-215.95, -1477.53) (-199.59, -1459.27) (-154.70, -1407.80) (-172.23, -1390.88) (-252.21, -1476.57) (-247.17, -1481.44) (-276.35, -1511.65) (-277.79, -1510.26) (-297.89, -1533.94) (-305.40, -1548.93) (-309.26, -1559.11) (-324.18, -1579.45) (-339.30, -1588.48) (-366.68, -1628.49) (-369.52, -1644.10) |
| `stone_a_garden` | -14.3 → -17.05 | (-276.35, -1511.65) (-262.11, -1496.90) (-264.16, -1488.94) (-281.38, -1506.78) |
| `stone_a_garden_e` | -14.3 → -17.05 | (-258.63, -1493.30) (-247.17, -1481.44) (-252.21, -1476.57) (-260.68, -1485.35) |
| `stone_a_474` | -14.3 → -17.05 | (-258.63, -1493.30) (-260.68, -1485.35) (-264.16, -1488.94) (-262.11, -1496.90) |
| `stone_a_bridge` | -14.3 | (-366.68, -1628.49) (-339.30, -1588.48) (-341.53, -1586.33) (-368.98, -1626.27) |
| `stone_a_crest` | -14.3 | (-305.40, -1548.93) (-297.89, -1533.94) (-277.79, -1510.26) (-281.38, -1506.78) (-252.21, -1476.57) (-172.23, -1390.88) (-175.10, -1388.10) (-255.08, -1473.79) (-284.26, -1504.00) (-303.64, -1528.39) (-313.75, -1540.87) |
| `quay_water_stone_a0` | -23.33 | (-353.50, -1659.60) (-342.40, -1643.40) (-326.80, -1621.00) (-305.50, -1590.90) (-293.27, -1602.71) (-341.27, -1671.41) |
| `quay_water_stone_a1` | -23.33 | (-305.50, -1590.90) (-300.00, -1583.50) (-287.00, -1566.70) (-272.00, -1547.70) (-253.30, -1524.70) (-241.07, -1536.51) (-293.27, -1602.71) |
| `quay_water_stone_a2` | -23.33 | (-253.30, -1524.70) (-241.00, -1509.90) (-230.20, -1496.70) (-220.50, -1485.80) (-222.30, -1484.20) (-210.07, -1496.01) (-241.07, -1536.51) |
| `quay_water_stone_a3` | -23.33 | (-222.30, -1484.20) (-215.95, -1477.53) (-199.59, -1459.27) (-154.70, -1407.80) (-142.47, -1419.61) (-210.07, -1496.01) |

### `bulwar_stone_b`

| SUNKEN key | Height (m) | Ring (x, z) |
| --- | --- | --- |
| `stone_b_tip` | -17.05 | (-154.70, -1407.80) (-152.45, -1409.64) (-140.15, -1395.64) (-139.42, -1395.04) (-141.28, -1393.24) |
| `stone_b_693` | -17.05 → -20.3 | (-139.42, -1395.04) (-126.46, -1384.76) (-129.35, -1381.97) (-141.28, -1393.24) |
| `stone_b_landing` | -20.3 | (-126.46, -1384.76) (-120.45, -1379.99) (-123.42, -1377.13) (-129.35, -1381.97) |
| `stone_b_692` | -17.05 → -20.3 | (-120.45, -1379.99) (-115.90, -1376.57) (-119.10, -1373.37) (-123.42, -1377.13) |
| `stone_b_point` | -17.05 | (-115.90, -1376.57) (-114.13, -1377.58) (-107.05, -1364.44) (-96.10, -1354.16) (-99.87, -1350.51) (-119.10, -1373.37) |
| `stone_b_687` | -17.05 → -20.3 | (-96.10, -1354.16) (-87.78, -1346.35) (-91.56, -1342.70) (-99.87, -1350.51) |
| `stone_b_walk` | -20.3 | (-87.78, -1346.35) (-41.30, -1302.60) (-44.83, -1299.13) (-55.20, -1308.72) (-53.32, -1310.81) (-80.39, -1336.10) (-82.41, -1334.16) (-91.56, -1342.70) |
| `stone_b_top` | -17.05 | (-154.70, -1407.80) (-141.28, -1393.24) (-129.35, -1381.97) (-123.42, -1377.13) (-119.10, -1373.37) (-99.87, -1350.51) (-91.56, -1342.70) (-82.41, -1334.16) (-80.39, -1336.10) (-53.32, -1310.81) (-55.20, -1308.72) (-44.83, -1299.13) (-41.30, -1302.60) (-19.03, -1283.17) (-35.84, -1266.94) (-61.16, -1278.77) (-120.91, -1340.63) (-123.79, -1337.85) (-138.38, -1352.95) (-134.49, -1356.70) (-141.58, -1364.04) (-143.66, -1362.03) (-146.44, -1364.90) (-148.24, -1363.17) (-152.96, -1368.06) (-149.08, -1371.81) (-162.28, -1385.48) (-165.44, -1382.42) (-172.23, -1390.88) |
| `stone_b_garden` | -14.3 → -17.05 | (-162.28, -1385.48) (-149.08, -1371.81) (-152.96, -1368.06) (-166.16, -1381.72) |
| `stone_b_garden_e` | -14.3 → -17.05 | (-137.41, -1359.72) (-134.49, -1356.70) (-138.38, -1352.95) (-141.29, -1355.97) |
| `stone_b_473` | -14.3 → -17.05 | (-137.41, -1359.72) (-141.29, -1355.97) (-145.46, -1360.29) (-141.58, -1364.04) |
| `stone_b_1420` | -15.1 → -17.05 | (-146.44, -1364.90) (-143.66, -1362.03) (-145.46, -1360.29) (-148.24, -1363.17) |
| `stone_b_ramp` | -14.3 → -17.05 | (-120.91, -1340.63) (-61.16, -1278.77) (-64.04, -1275.99) (-123.79, -1337.85) |
| `stone_b_crest` | -14.3 | (-172.23, -1390.88) (-165.44, -1382.42) (-166.16, -1381.72) (-64.04, -1275.99) (-66.27, -1273.83) (-168.39, -1379.57) (-175.10, -1388.10) |
| `stone_b_head` | -14.3 | (-61.16, -1278.77) (-35.84, -1266.94) (-30.75, -1259.47) (-36.53, -1252.58) (-64.04, -1275.99) |
| `stone_b_field` | -14.3 | (-17.38, -1238.07) (29.35, -1198.86) (37.69, -1187.03) (55.31, -1172.24) (53.58, -1170.17) (35.96, -1184.96) (26.65, -1195.64) (-20.08, -1234.85) |
| `stone_b_field_e` | -14.3 | (59.14, -1169.03) (130.38, -1109.25) (127.81, -1106.18) (57.41, -1166.96) |
| `stone_b_fork` | -13.4 | (-29.49, -1253.19) (-18.76, -1244.19) (-21.98, -1240.36) (-32.70, -1249.36) |
| `quay_water_stone_b0` | -23.26 | (-154.70, -1407.80) (-152.45, -1409.64) (-140.15, -1395.64) (-115.90, -1376.57) (-114.13, -1377.58) (-101.90, -1389.39) (-142.47, -1419.61) |
| `quay_water_stone_b1` | -23.26 | (-114.13, -1377.58) (-107.05, -1364.44) (-94.82, -1376.25) (-101.90, -1389.39) |
| `quay_water_stone_b2` | -23.26 | (-107.05, -1364.44) (-41.30, -1302.60) (-29.07, -1314.41) (-94.82, -1376.25) |
| `quay_water_stone_b3` | -23.26 | (-41.30, -1302.60) (-19.03, -1283.17) (-6.80, -1294.98) (-29.07, -1314.41) |
