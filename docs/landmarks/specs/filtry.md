# Stacja Filtrów Lindleya

## 1. Identity

Warsaw's waterworks at Koszykowa 81 opened in 1886. Its silhouette comes
from the slender brick water tower and broad crown, the paired technical
buildings in red brick, and the rows of low filter entrances and vents
set into green plateaus. The Steam Pump House and boiler rooms house the
Muzeum Wodociągów i Kanalizacji, mapped as technical building 2 on the
west of the tower. The 1933 Art Deco Rapid Filter Plant stands by
Filtrowa at the southeast corner. The grounds also include the 2010
Sokrates ozone plant and the reconstructed bust of Sokrates Starynkiewicz.
[MPWiK history](https://www.mpwik.com.pl/view/historia-filtrow)
· [National Heritage Institute](https://zabytek.pl/pl/obiekty/warszawa-warszawa-zespol-stacji-filtrow-williama-lindleya)

## 2. Massing

3D check: refs/filtry/3dtiles/filtry_top.png 2026-12-03. The detailed tiles return 404 and the top and eight orbits are blurred. They show the tower courtyard and broad lawns. Roof elevations and splits follow the 2018 GUGiK LoD2 survey where covered. Photos and the heritage plan identify the volumes, with OSM footprints and earlier block models informing the unsurveyed low parts.

Run `python3 -I tools/massing_parts.py -2080,1090,-1820,1340 --heights`
for the tower courtyards and `python3 -I tools/massing_parts.py -2365,1115,-1595,1685 --heights`
for the rest of the precinct. The replacement polygon follows the
mapped wall inside Koszykowa, Krzywickiego, Filtrowa and Raszyńska. OSM
buildings are selected by footprint centre. Koszykowa frontages north
of the wall, the university buildings east of Krzywickiego, and the
Filtrowa addresses south of the wall stay with the city. The small
Koszykowa audit includes four of those neighbours below.
[2012 monument boundary and building plan](https://eli.gov.pl/api/acts/DU/2012/64/text.pdf#page=2)

Keep one `filtry` key. It owns the paired plant ranges, spaces between
them and repeated lawn groups, so the turntable can show them together.
Its precinct zone drops the OSM shells and LoD2 runs together, and
the old overlapping street-block sites are skipped by ID. The museum
outline is included through `SITE_NAMES` and the rest through
`SITE_AREAS` in the sector split. `bake_city.gd` compares the streamed
site dictionary against the whole-map one before packing.

Heights in the model are metres above local terrain. Survey bands in the
table are metres above the sampled lowest LoD2 point unless labelled Y,
which is absolute game elevation. Where a ground point is missing, the
absolute survey plane compared with the terrain grid determines the
heights. The tower's tiny mapped part describes the roof fitting.
[MPWiK restoration record](https://mpwik.com.pl/view/zabytkowa-wieza-cisnien-mlodnieje--remont-zbliza-sie-do-polmetka)
· [Restoration dimensions](https://inzynieria.com/fotogalerie/branzy/fotogaleria/2/2275%2Cwarszawa-remont-zabytkowej-wiezy-cisnien-czwarty-w-historii)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Sokrates ozone and carbon plant at -2260, 1521 | -2260, 1521, 150 × 82 m, h 10.9 m | blurred, MPWiK describes a roof garden, survey predates building | fixed: earth-toned coping and green roof over the OSM main outline at 10.9 m |
| Southeast kiosk at -1713, 1545 | -1713, 1545, 13 × 13 m, h 4.3 m | blurred, OSM only, old solid envelope | fixed: 3.5 m low service cap |
| Southeast service range at -1724, 1518 | -1724, 1518, 39 × 9 m, h 4 m | blurred, OSM only, old long low envelope | fixed: 3.8 m service roof |
| West lodge / service house at -2050, 1183 | -2050, 1183, 18 × 12 m, h 7 m | blurred, LoD2 4 and 8 m, lower south bay | fixed: 4 m south annex and 8 m main deck |
| Central valve house at -1970, 1457 | -1970, 1457, 18 × 10 m, h 10 m | blurred, LoD2 11 m, nearly flat | fixed: 10.5 m flat service roof |
| East transverse service range at -1726, 1496 | -1726, 1496, 45 × 8 m, h 6 m | blurred, LoD2 sampled roof Y 18–21 m, ground Y 15 m | fixed: 4.2 m eaves and 5.7 m ridge |
| South yard annex 3 at -1916, 1523 | -1916, 1523, 14 × 13 m, h 11 m | blurred, OSM only, earlier block envelope | fixed: 4.3 m cap |
| North central service house at -1963, 1358 | -1963, 1358, 12 × 18 m, h 7 m | blurred, LoD2 3 and 8 m | fixed: 3.5 m south bay and 7.5 m higher deck |
| SW reservoir west headhouse at -2095, 1620 | -2095, 1620, 12 × 6 m, h 4 m | blurred, LoD2 4 m | fixed: 3.8 m roof edge |
| Administration at -1849, 1198 | -1849, 1198, 23 × 18 m, h 7.6 m | blurred, LoD2 11 and 13 m, Koszykowa Street View | fixed: warm brick with hipped roof at 12.8 m |
| South yard north kiosk at -1908, 1510 | -1908, 1510, 15 × 5 m, h 4 m | blurred, OSM only, earlier block envelope | fixed: 3.9 m cap |
| Central service hall at -1964, 1411 | -1964, 1411, 19 × 22 m, h 12 m | blurred, LoD2 10 m band, crowns up to 11.5 m above terrain | fixed: 9 m deck with a short 11.4 m crown |
| Long south yard range at -1898, 1489 | -1898, 1489, 35 × 8 m, h 6 m | blurred, LoD2 5 m, shallow pitched planes | fixed: 4 m eave, 5.5 m ridge |
| South central utility block at -1969, 1435 | -1969, 1435, 15 × 13 m, h 5 m | blurred, OSM only, previous 5 m envelope | fixed: 5 m cap |
| Southwest boiler/service range at -2096, 1568 | -2096, 1568, 43 × 10 m, h 11 m | blurred, LoD2 10 m, shallow transverse fall | fixed: 9.4 m cap |
| South central pavilion at -1962, 1509 | -1962, 1509, 16 × 16 m, h 14 m | blurred, LoD2 Y 19–21 m above terrain around Y 15 m | fixed: 5.7 m cap instead of 14 m tag |
| Technical building 1 at -1891, 1239 | -1891, 1239, 50 × 45 m, h 17 m | blurred, LoD2 8, 10, 14 and 16 m, heritage plan identifies the paired range east of the tower | fixed: joined brick shell with separate lower bays, high northwest wing and south tail |
| Northeast covered reservoir at -1759, 1240 | -1759, 1240, 115 × 78 m, h 2.5 m | blurred, lawn field, OSM 2.5 m outline and photographed slope | fixed: separate grass plateau kept above the mapped paths |
| Southeast covered settling bed at -1917, 1585 | -1917, 1585, 101 × 99 m, h 2.5 m | blurred, lawn field, OSM 2.5 m outline and photographed slope | fixed: separate grass plateau kept above the mapped paths |
| Southwest covered settling bed at -2055, 1590 | -2055, 1590, 98 × 96 m, h 2.5 m | blurred, lawn field, OSM 2.5 m outline and photographed slope | fixed: separate grass plateau kept above the mapped paths |
| West outer slow-filter lawn at -2187, 1358 | -2187, 1358, 178 × 173 m, h 2.5 m | blurred, lawn field, OSM 2.5 m outline and photographed slope | fixed: separate grass plateau kept above the mapped paths |
| Northwest covered reservoir at -2206, 1177 | -2206, 1177, 191 × 84 m, h 2.5 m | blurred, lawn field, OSM 2.5 m outline and photographed slope | fixed: separate grass plateau kept above the mapped paths |
| Zakład Filtrów Pospiesznych at -1744, 1601 | -1744, 1601, 117 × 39 m, h 7.6 m | blurred, LoD2 Y 19.5 m deck, intermediate pitch up to Y 25 m, west head up to Y 31 m, south Street View and NID | fixed: 5.1 m broad deck, raised longitudinal roof to 10 m and west head to 15.8 m |
| Rapid works north companion at -1781, 1557 | -1781, 1557, 42 × 18 m, h 10.9 m | blurred, LoD2 11, 13 and 16 m, paired pitched planes | fixed: 10.4 m eaves, 16.2 m gable ridge |
| Southwest industrial hall at -2131, 1535 | -2131, 1535, 164 × 102 m, h 7.6 m | blurred, LoD2 8, 10 and 13 m, stepping up across the plan | fixed: broad 9 m deck, 13 m longitudinal raised strip and low north crosswing |
| West transverse service range at -2049, 1467 | -2049, 1467, 73 × 18 m, h 15 m | blurred, LoD2 near 0, 3 and 8 m from uneven base, sampled planes cluster at Y 21, 24 and 29 m | fixed: 6.5 m main roof and 14.2 m central tower |
| Museum / technical building 2 at -2017, 1227 | -2017, 1227, 31 × 44 m, h 17 m | blurred, LoD2 9, 10, 13 and 16 m, MPWiK identifies the old steam-pump and boiler-house museum | fixed: joined brick shell with separate lower bays, high east wing and low tail |
| Southwest stepped plant hall at -2046, 1511 | -2046, 1511, 85 × 26 m, h 27 m | blurred, LoD2 11, 17, 18 and 28 m | fixed: 11 m west hall, 17.4 m central nave and 27 m east head |
| West inner slow-filter lawn at -2060, 1359 | -2060, 1359, 174 × 74 m, h 2.5 m | blurred, lawn field, OSM 2.5 m outline and photographed slope | fixed: separate grass plateau kept above the mapped paths |
| South yard annex 1 at -1943, 1520 | -1943, 1520, 17 × 10 m, h 12 m | blurred, OSM only, earlier block envelope | fixed: 5.2 m cap |
| South yard annex 4 at -1895, 1526 | -1895, 1526, 10 × 5 m, h 10 m | blurred, OSM only, earlier block envelope | fixed: 3.8 m cap |
| South yard annex 2 at -1929, 1522 | -1929, 1522, 11 × 11 m, h 11 m | blurred, OSM only, earlier block envelope | fixed: 5.3 m cap |
| Southeast yard pavilion at -1837, 1540 | -1837, 1540, 10 × 10 m, h 4 m | blurred, OSM only, earlier block envelope | fixed: 3.5 m roof |
| Krzywickiego sentry/utility shelter at -1654, 1539 | -1654, 1539, 11 × 6 m, h 4.3 m | blurred, LoD2 4 m | fixed: 4 m flat cap |
| West covered connector at -2209, 1493 | -2209, 1493, 21 × 19 m, h 7.6 m | blurred, OSM elevated part and former block shell | fixed: raised 3.3–7.6 m connection to west hall |
| 1886 water tower at -1950, 1207 | -1950, 1207, 4 × 4 m, h 42 m | blurred, OSM maps only 4 m top fitting, current Street View and MPWiK measure the reconstructed shaft | fixed: 42 m including roof fitting, about 40 m masonry |
| Northeast service house at -1663, 1208 | -1663, 1208, 25 × 14 m, h 4.3 m | blurred, LoD2 short coverage and Y 21.5–22.3 m roof above local terrain | fixed: 6.6 m deck |
| West Koszykowa gatehouse at -1967, 1175 | -1967, 1175, 7 × 5 m, h 6 m | blurred, Street View twin, OSM 6 m | fixed: 6.4 m hip over brick house |
| SW reservoir south headhouse east at -2021, 1635 | -2021, 1635, 12 × 6 m, h 4 m | blurred, LoD2 roof Y 17.5–17.8 m and earlier low envelope | fixed: 2.4 m deck |
| SW reservoir south headhouse west at -2065, 1633 | -2065, 1633, 12 × 6 m, h 3.5 m | blurred, LoD2 3 m band | fixed: 2.6 m deck |
| West inner lawn north headhouse at -2054, 1278 | -2054, 1278, 12 × 6 m, h 4 m | blurred, LoD2 4 m, flat | fixed: 3.4 m cap |
| East technical yard kiosk at -1838, 1249 | -1838, 1249, 5 × 5 m, h 5 m | blurred, OSM only, earlier block envelope | fixed: 3.8 m low cap |
| West outer lawn headhouse east at -2099, 1274 | -2099, 1274, 12 × 5 m, h 4.3 m | blurred, LoD2 4 m, flat | fixed: 3.2 m cap |
| West outer lawn headhouse centre at -2182, 1267 | -2182, 1267, 7 × 10 m, h 4.3 m | blurred, LoD2 4 m, flat | fixed: 3.3 m cap |
| West outer lawn headhouse west at -2260, 1261 | -2260, 1261, 11 × 5 m, h 4.3 m | blurred, LoD2 4 m, flat | fixed: 3.3 m cap |
| West outer lawn southwest headhouse at -2286, 1430 | -2286, 1430, 11 × 6 m, h 6 m | blurred, LoD2 7 m band from surveyed foot, terrain already raised nearby | fixed: 5.4 m cap |
| Museum forecourt shed at -2060, 1216 | -2060, 1216, 8 × 3 m, h 3 m | blurred, OSM only, earlier block envelope | fixed: 3 m cap |
| East outer lawn headhouse west at -1820, 1297 | -1820, 1297, 11 × 5 m, h 4 m | blurred, LoD2 4 m, flat | fixed: 3.2 m cap |
| East outer lawn headhouse centre at -1737, 1303 | -1737, 1303, 7 × 10 m, h 4.3 m | blurred, LoD2 4 m, flat | fixed: 3.2 m cap |
| East outer lawn headhouse east at -1649, 1311 | -1649, 1311, 11 × 6 m, h 4.3 m | blurred, LoD2 4 m, flat | fixed: 3.2 m cap |
| East cross lane kiosk at -1800, 1495 | -1800, 1495, 10 × 4 m, h 10 m | blurred, OSM only, prior local mass was 2.8 m | fixed: 2.8 m cap |
| East small transverse range at -1686, 1498 | -1686, 1498, 30 × 8 m, h 5 m | blurred, LoD2 4 m, shallow pitched planes | fixed: 4.2 m cap |
| East inner lawn north headhouse at -1859, 1293 | -1859, 1293, 11 × 5 m, h 4.3 m | blurred, LoD2 one flat level, Y 17.8–18.1 m | fixed: 3 m cap |
| Koszykowa service kiosk at -1909, 1177 | -1909, 1177, 5 × 4 m, h 4.3 m | blurred, OSM only, prior low profile | fixed: 3.6 m cap |
| East Koszykowa gatehouse at -1928, 1179 | -1928, 1179, 6 × 6 m, h 10 m | blurred, Street View twin with short grey roof over red brick | fixed: 6.4 m hip for the tower entrance twin |
| SE reservoir south substation at -1898, 1640 | -1898, 1640, 12 × 7 m, h 3 m | blurred, OSM only, 3 m and earlier block envelope | fixed: 3 m cap |
| SE reservoir south headhouse at -1942, 1638 | -1942, 1638, 12 × 7 m, h 3 m | blurred, LoD2 4 m band, roof Y 17.5–17.8 m | fixed: 2.6 m cap |
| East inner slow-filter lawn at -1867, 1374 | -1867, 1374, 168 × 74 m, h 2.5 m | blurred, lawn field, OSM 2.5 m outline and photographed slope | fixed: separate grass plateau kept above the mapped paths |
| Filter vestibule at -1858, 1429 | -1858, 1429, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1861, 1458 | -1861, 1458, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1856, 1400 | -1856, 1400, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1854, 1371 | -1854, 1371, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1851, 1342 | -1851, 1342, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1849, 1314 | -1849, 1314, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1643, 1330 | -1643, 1330, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1646, 1359 | -1646, 1359, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1648, 1388 | -1648, 1388, 7 × 6 m, h 4.3 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1655, 1475 | -1655, 1475, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1653, 1446 | -1653, 1446, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1650, 1417 | -1650, 1417, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1750, 1485 | -1750, 1485, 6 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1836, 1401 | -1836, 1401, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1831, 1344 | -1831, 1344, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1829, 1315 | -1829, 1315, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1834, 1373 | -1834, 1373, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1838, 1430 | -1838, 1430, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -1841, 1459 | -1841, 1459, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| East outer slow-filter lawn at -1742, 1395 | -1742, 1395, 180 × 175 m, h 2.5 m | blurred, lawn field, OSM 2.5 m outline and photographed slope | fixed: separate grass plateau kept above the mapped paths |
| Filter vestibule at -2080, 1440 | -2080, 1440, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2078, 1411 | -2078, 1411, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2076, 1382 | -2076, 1382, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2073, 1353 | -2073, 1353, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2071, 1324 | -2071, 1324, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2068, 1295 | -2068, 1295, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2286, 1422 | -2286, 1422, 7 × 5 m, h 4.3 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2283, 1393 | -2283, 1393, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2281, 1365 | -2281, 1365, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2100, 1438 | -2100, 1438, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2098, 1409 | -2098, 1409, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2095, 1380 | -2095, 1380, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2093, 1351 | -2093, 1351, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2091, 1322 | -2091, 1322, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2088, 1294 | -2088, 1294, 7 × 5 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2274, 1278 | -2274, 1278, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2276, 1307 | -2276, 1307, 7 × 6 m, h 4 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Filter vestibule at -2278, 1336 | -2278, 1336, 7 × 6 m, h 4.3 m | blurred, OSM footprint and repeat spacing, NID/Commons vestibule photographs and previous block envelope | fixed: low brick and dark shallow cap with a clipped end |
| Koszykowa neighbour at -2069, 1121 | separate OSM outline | blurred, LoD2 20 and 22 m | not ours: north of Koszykowa |
| Koszykowa neighbour at -2040, 1126 | separate OSM outline | blurred, LoD2 21–25 m | not ours: north of Koszykowa |
| Koszykowa neighbour at -2003, 1134 | separate OSM outline | blurred, OSM 14 m, street photo | not ours: modern building across Koszykowa |
| Koszykowa neighbour at -2024, 1142 | separate OSM outline | blurred, OSM 4.3 m | not ours: street-side part north of the precinct |
| Tower shaft | tower centre from previous survey model | 2026 Street View and renovation record give Ø10.5 m base, slight taper and narrow shaft | fixed: pale plinth, tapered shaft to 33.5 m |
| Tower crown and cap | inside tower centre | 2026 photos show a broad dark gallery band near the top and a low lid | fixed: stepped red crown with grey cap to 40 m and short upper fitting |
| Museum lower bay west | west half of broad part | blurred, surveyed northern and southern slopes point east and west | fixed: north–south zinc-grey ridge to 11.1 m over the west bay |
| Museum lower bay east | next bay east | blurred, same sampled roof cycle on adjacent bay | fixed: parallel ridge to 11.1 m |
| Museum high wing | east crosswing around −2002, 1221 | blurred, LoD2 13 and 16 m | fixed: hipped wing to 16.5 m |
| Museum east tail | behind the high wing | blurred, survey reads about Y 22–23 m | fixed: low deck at main eaves |
| East technical wing north | technical 1 northwest end | blurred, LoD2 14 and 16 m | fixed: high hipped wing to 16.2 m |
| East technical wing south | technical 1 west-side tail | blurred, LoD2 pitch to about Y 25 m | fixed: lower continuous north–south ridge to 10.4 m |
| East technical lower bay west | technical 1 east arm, bay nearest the tower | blurred, LoD2 8 and 10 m with repeating slopes | fixed: north–south grey ridge to 11.1 m |
| East technical lower bay east | technical 1 east arm, outer bay | blurred, LoD2 8 and 10 m with repeating slopes | fixed: parallel grey ridge to 11.1 m |
| Rapid-filter west head | west end of 117 m long outline | blurred, surveyed tall west cluster reaches Y 31 m | fixed: loftier west block with shallow red hip at 15.8 m |
| Rapid-filter roof clerestory | set in on main deck, west-to-east | blurred, long surveyed pitched spine sits between flat bands | fixed: set-back long grey ridge to 10 m |
| West hall longitudinal spine | survey band running north to south | blurred, LoD2 about 13 m | fixed: raised dark-grey strip over the main roof |
| West hall northern wing | north projection of large hall | blurred, lower continuous survey band around Y 21 m | fixed: 6.5 m north wing below the main deck |
| West transverse tower | central third of transverse range | blurred, local roof Y 28–30 m | fixed: grey service tower to 14.2 m |
| Plant hall west return | broad west end | blurred, LoD2 11 m | fixed: lower service return |
| Plant hall central volume | main east-west bar | blurred, LoD2 17 and 18 m | fixed: broad middle roof to 17.4 m |
| Plant hall east head | far eastern 17 m | blurred, LoD2 28 m | fixed: taller head volume at 27 m |
| West lodge annex | south portion of west lodge | blurred, LoD2 lower group 4 m | fixed: shallow south annex |
| North central annex | south portion of central service house | blurred, LoD2 lower group 3 m | fixed: shallow south annex |
| Central service roof crown | over main central service hall | blurred, 10 m on the slab and surveyed crown above it | fixed: small raised roof to 11.4 m |
| Vent shafts, northwest reservoir | unmapped small repeats | archive block shows a short row of pale vents and two higher brick heads | fixed: five low caps and two brick stacks |
| Vent shafts, northeast reservoir | unmapped small repeats | Koszykowa photo and previous mesh show repeated shafts | fixed: 20 paler capped shafts |
| Vent shafts, west outer lawn | unmapped small repeats | aerial evidence shows organised lines, earlier lawn block shows two low rows and one higher row | fixed: two low rows of ten and one tall row of nine |
| Vent shafts, west inner lawn | unmapped small repeats | earlier lawn block shows ten medium brick and nine pale vents | fixed: 19 shafts along the long axis |
| Vent shafts, east inner lawn | unmapped small repeats | aerial layout and earlier lawn block show a dense grid | fixed: reduce regular grid density for game scale |
| Vent shafts, east outer lawn | unmapped small repeats | current east-side photos and earlier lawn block show a tall central row amid a dense grid | fixed: retain tall row and reduce density of low grid |
| Vent shafts, southwest settling bed | unmapped small repeats | earlier lawn block shows a pale row at the south end | fixed: six caps in a row |
| Vent shafts, southeast settling bed | unmapped small repeats | earlier lawn block shows a pale row at the south end | fixed: six caps in a row |
| Koszykowa gates | two surveyed gaps west and east of the central fence | Mapillary gate and 2026 Street View show pale piers, masonry returns and dark iron | fixed: paired entrances with masonry gate returns and simple gate frames |
| Perimeter masonry and rail | mapped wall lines at the four street edges | photos show pale pier-and-rail runs and screened stretches | match: shared city barrier runs continue around the gate volumes |
| Starynkiewicz bust | established point −1937, 1226 | MPWiK records the reconstructed bust near the tower | match: pale plinth and bronze silhouette about 3 m tall |

## 3. Facade

The tower has a sandstone plinth and arch into the courtyard, two staggered
levels of narrow shaft windows, a corbelled belt below the tank, a ring of
twelve small tank windows, and four projecting brick pilasters at the crown.
The zinc cap and upper fitting follow the signed volume.

| Front | Rhythm and treatment |
| --- | --- |
| Koszykowa gatehouses | `[-0.6, 1, 1, -0.6]`, two sash windows and a pale edge under each hip. The side doors face the gate. |
| Koszykowa administration | `[-1.3, 1, 1, -1.3]` above the projection. The street photo shows a blind arch beside the glazed one over a pale band. |
| Paired technical ranges | `[-0.42, 1, 1, -0.55, 1, 1, -0.42]` on the low north faces. Tall brick arches have pale transomed sash. The high wings each have a shorter pair, `[-0.8, 1, 1, -0.8]`. The museum entrance faces the tower court. |
| Filtrowa rapid hall | Three groups of four glazed bays on the long brick wall, with slim pale mullions and a pale string course. The Filtrowa photo shows squared group glazing. The west head gets three taller round-headed brick openings. Trees mask several bays in the street view, so the full run is estimated. |
| Western halls | Five arches on the big west elevation and three each on the south faces of the stepped hall and transverse range. The screened elevations use a simplified rhythm. |
| Filter vestibules | One dark door panel on each repeated small chamber. The vent caps and tall brick vents carry the lawn pattern. |

The September 2026 Koszykowa and April 2026 Filtrowa frames are in
`refs/filtry/streetview/`. The heritage gallery identifies the exhibition
building, vestibules and rapid-filter plant. [NID gallery](https://zabytek.pl/pl/obiekty/warszawa-warszawa-zespol-stacji-filtrow-williama-lindleya)

## 4. Roof

The 1 m LoD2 height plot resolves two repeated pitched ridges beside
each high technical wing, the office hip pitched on four sides, the
rapid hall deck and raised gabled spine, and the stepped industrial
roofs southwest of the filter lanes. The darker west head roof of the
rapid hall is distinct from the grey deck. The two gatehouses have
shallow grey hip roofs. The tower cap is dark grey and shallow with a
small raised fitting. There is no evidence for the previous long
freestanding mast. Keep modern deck roofs simple except for the
raised strips seen in the survey and the Sokrates roof garden
described by the operator. [MPWiK plant description](https://mpwik.com.pl/view/suw-filtry)

## 5. Colour and material

Brick wall `#a4543b`, pale stone accent `#d7cab1`, and dark painted
frame `#3d4745`. The workshop roof palette is muted zinc `#606b6b`,
terracotta `#854838` at the rapid plant's west head, and warmer
brown `#984d3a` on the main shaft. Utility roofs are cool grey and
grass `#78994e` with a darker shoulder. The roofs, ground and brick details
use shared `M_STONE`. The window sash is pale painted grey `#b9b9aa`
over charcoal glass.

## 6. Ground

Read each lawn's grade locally from the terrain and rise from its
edges to an inset cap. Model small capped vent shafts and the larger
brick ventilation towers on the turf. Each mapped chamber occupies
its own footprint at the service lane. Keep the access gaps in the
city's mapped walls. The twin main entrances get their own piers,
short masonry returns and standing iron gate frames. The perimeter
outside the entrances uses the existing shared wall and rail runs.
Give the buildings and tower local collision outlines. The bust
stands on a pale plinth southeast of the tower.

## 7. Night and hours

Night check: no night photo (the operator's holiday LEDs are seasonal and the available Raszyńska night frame is screened), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | tower from its foot to the crown | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |
| edges | lamps on the street face of the four Koszykowa gate piers | warm cream | dusk to dawn | kit_edge_line (M_LAMP) |
| flood | museum entrance arch surround | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |
| lobby | museum visitor entrance | warm neutral | dusk through evening | kit_lobby with closing hours |

By day and in rain: Low west sun warms the brick of the technical buildings. At night the gate lamps and visitor door read above the wall wash. The kit washes the brick and stone surfaces through the shared building material. The reflective paving depends on the surrounding street scene.

The city lists the tower's decorative illumination. The cream wash, gate
lamp tones and museum closing schedule follow the game profile.
[Warsaw 19115 lighting register](https://warszawa19115.pl/web/guest/-/oswietlenie-budynkow-i-mostow-w-warszawie)

## 8. Detail level and budget

L2 triangle budget 7600 for the whole site. The precinct has 96 mapped
parts, including eight plateau outlines and their repeated vents.
The precinct is a budget exception to the single-building L2 range because it
represents a whole enclosure. The 6662-triangle pre-build allowance
includes the assembled roofs, plateau banks, tall shafts, gate and
tower, with no extra draw call per detail.

```sh
python3 -I tools/facade_budget.py --base=3650 chimney:249 gateway:2 --budget=7600
```

The facade pass spends the remaining allowance primarily on the tower,
technical ranges and Koszykowa frontage. The estimate groups the ring,
solid trim, lamps, lobby and the simple Filtrowa and shaft casements with
the base. The pane count includes 37 vestibule panels and two quads for
each square lodge door. The kit's twenty-triangle estimate is used for
the mix of plain and barred arches. Lights and glazing use existing
codes in the same site mesh.

```sh
python3 -I tools/facade_budget.py --base=6777 casement:12 casement_dressed:4 tenement_window:28 gateway:2 panes:41 shade:3 lesenes:1:7 --budget=7600
```

Render the whole-site turntable and inspect the two reference tops
at their respective scales. Use the daytime Koszykowa views for the
tower and entrance proportions, and the 1 m survey plot for the
southern plant volumes outside the tile frame.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| tower | tapered round shaft and crown | 10.5 m base diameter, 40 m masonry cap, 42 m fitting | −1951, 1206 | M_STONE brick, pale plinth, grey cap | slender outline rises above the low precinct |
| museum and technical 1 | separate stepped brick shells and parallel pitched bays | 31 × 44 m and 50 × 45 m envelopes, ridges to 16.5 and 16.2 m | either side of tower garden | M_STONE brick and zinc | paired workshop roofs flank the tower |
| administration and lodges | single hipped office and paired gatehouse roofs | 12.8 m office and 6.4 m gates | Koszykowa frontage | M_STONE brick, zinc and stone | low entrance silhouettes with taller administrative end |
| rapid works | broad deck, raised long ridge, hipped west head and separate north building | 117 × 39 m, 15.8 m head and 16.2 m companion ridge | southeast | M_STONE cream and brick, grey and clay roofs | Art Deco industrial mass |
| western works | green industrial roof and separate stepped grey production and service halls | 150 × 82 m Sokrates, adjoining range up to 164 m long and plant head to 27 m | Raszyńska and south of the west filter lanes | M_STONE brick, grass and grey roofs | later low industrial group |
| lawn caps | terrain-following margins and eight raised caps | mapped plans, roughly 2.5 m above the approach | north, centre and south reservoirs and beds | M_STONE grass | breaks up the broad green rectangles at driving height |
| ventilation | capped short shafts and taller brick towers | about 0.8–1.2 m low and 3.6–4.3 m tall above turf | on the lawn caps | M_STONE brick, pale stone and charcoal | visible repeats across the buried filter chambers |
| chambers and kiosks | low clipped or rectangular shells and solid tops | typically 7 × 5 m and 2–4 m high | along the lanes and at the heads of the lawns | M_STONE brick and dark roofs | separate volumes beside the slopes |
| enclosure and gates | twin masonry entrances with iron frames, shared perimeter barrier runs | two roughly 4 m openings | four streets and main Koszykowa access | M_STONE and shared barrier materials | pale piers and continuous boundary |
| bust | three stacked solids | about 3 m | −1937, 1226 | M_STONE stone and dark bronze | historic statue near the tower |
