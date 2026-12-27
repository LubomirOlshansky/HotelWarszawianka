#!/usr/bin/env python3
"""The ground of Mariensztat and Bednarska (square G4), as it really is between the houses.

    python3 -I tools/mariensztat_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/mariensztat_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

Evidence (street photos of 2017 to 2026 and straight-down plans of the 3D view laid beside the map metre by
metre, local refs only; docs/areas/mariensztat.md): the market is one field of grey setts under a fine red grid,
a dark slate terrace on its west side and a cobbled lane before the south row; Mariensztat, Garbarska, Sowia and
Boczna are paved in dark blocks and Bednarska in pale setts, none of them asphalt; the walks are grey slabs, not
cream; the car park behind Bednarska is pale slabs under a red lattice; the yards are lawns under big trees;
the plot of the old baths (Dobra, Bednarska, Wybrzeże) is a small wood round a dusty car park, not a building
site; and cars stand nose-in or along the kerb in nearly every street.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool for a baked
map). Every surface is tagged TAG, so a second run first takes out its own:
- FIELDS and their line grids, EDGES, LAWNS, DIRT;
- the walks over the market and the aisles of the car park are not drawn (`hide`: people and cars still use them; HIDES_KEY
  keeps what they had), the flights of one to four steps between them leave the map (STEPS_KEY), every other walk of the place gets the tone of its slabs (TONES_KEY keeps what it was);
- STREET_TONES, AISLES: roads that are paved in blocks or slabs;
- TREES (TREES_KEY) and rows of parked cars (CARS_KEY), placed clear of lanes, houses and crossings.
Standard library only, deterministic. Then run bake_lots.py, bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
MAP = os.path.join(os.path.dirname(HERE), "game", "map", "centrum.json")
STAMP = "mariensztat_ground"
VERSION = 3
TAG = "mariensztat"
TREES_KEY = "mariensztat_trees"
CARS_KEY = "mariensztat_cars"
HIDES_KEY = "mariensztat_hides"
STEPS_KEY = "mariensztat_steps"
TONES_KEY = "mariensztat_tones"
SITE_KEY = "mariensztat_site"
BOX = (-606.0, -1530.0, -188.0, -1176.0)
# The place itself: Nowy Zjazd's south pavement, Bednarska from Krakowskie's houses down, the riverside plot.
PLACE = [(-582.0, -1398.0), (-520.0, -1396.0), (-352.0, -1394.0), (-336.0, -1412.0), (-292.0, -1444.0), (-196.0, -1356.0),
         (-184.0, -1336.0), (-262.0, -1268.0), (-296.0, -1206.0), (-330.0, -1178.0), (-404.0, -1190.0), (-560.0, -1172.0), (-582.0, -1200.0)]

MARKET_FIELD = [(-506.4, -1391.4), (-456.2, -1391.0), (-456.0, -1345.6), (-505.4, -1345.2)]
MARKET_TONE = "#a09f9b"
# The old lattice of walks over the market and its stubs over the terrace: a walk whose middle lies in here is not drawn.
MARKET_WALKS = [(-511.0, -1390.6), (-456.4, -1390.6), (-456.2, -1341.0), (-510.4, -1341.0)]
STEPS_BOX = (-514.0, -1392.0, -456.0, -1336.0)
RED = "#8d5f55"
# The paved car park behind Bednarska: its slabs and the red lattice, turned with the lot.
LOT_FIELD = [(-349.6, -1238.3), (-323.5, -1255.7), (-316.6, -1256.4), (-313.6, -1251.9), (-298.0, -1231.6), (-316.5, -1212.0), (-331.2, -1203.8)]
LOT_TONE = "#c0bab0"
LOT_GROWN = [(-354.0, -1239.0), (-316.0, -1268.5), (-284.0, -1258.0), (-292.0, -1230.0), (-331.0, -1203.0)]
# The coach park under the viaduct: pale slabs for the cars on the west, darker blocks under the coaches.
COACH_TONE = "#aaa498"
COACH_BLOCKS = "#96908a"
COACH_FIELD = [(-488.5, -1414.8), (-476.0, -1420.2), (-470.0, -1419.0), (-462.0, -1423.0), (-448.5, -1420.8), (-452.0, -1427.6), (-470.5, -1454.0),
               (-483.0, -1467.0), (-495.0, -1459.0), (-507.5, -1449.4)]
COACH_EAST = [(-458.5, -1421.8), (-448.5, -1420.8), (-440.6, -1420.8), (-450.6, -1441.0), (-456.5, -1456.5), (-470.5, -1454.0), (-479.5, -1446.0)]
COACH_GROWN = [(-486.0, -1410.0), (-440.0, -1417.0), (-440.0, -1424.0), (-486.0, -1484.0), (-514.0, -1449.0)]
CYCLE_TONE = "#98938c"  # the cycle path by the balustrade is a strip of grey blocks, not red
CYCLE_BOX = [(-458.0, -1399.5), (-440.0, -1399.5), (-440.0, -1375.0), (-458.0, -1375.0)]
SLATE = "#8f8d8b"
COBBLE = "#8d857b"
BRICK = "#b27a6c"
BAY = "#8a8580"
SLAB = "#b7b1a6"
YARD = "#aca79e"
PAINT = "#d9d8d2"  # the bays' white lines
EDGES = [
    ("setts", [(-513.0, -1391.6), (-506.4, -1391.4), (-505.4, -1345.2), (-511.6, -1345.0)], SLATE),    # the west terrace
    ("setts", [(-531.0, -1345.2), (-450.4, -1345.6), (-450.2, -1334.6), (-531.0, -1335.0)], COBBLE),   # the lane before the south row
    ("granite", [(-513.0, -1394.4), (-456.0, -1394.2), (-456.2, -1391.0), (-513.0, -1391.6)], SLAB),   # the walk along the north edge
    ("setts", [(-531.6, -1322.6), (-450.0, -1321.9), (-450.0, -1318.6), (-531.6, -1318.9)], BRICK),    # brick paving on the lane side
    ("setts", [(-453.8, -1389.0), (-448.2, -1389.0), (-448.2, -1350.4), (-453.0, -1350.4)], BAY),      # Garbarska, west bays
    ("setts", [(-443.8, -1388.0), (-436.4, -1388.0), (-435.8, -1350.4), (-443.8, -1350.4)], BAY),      # Garbarska, east bays
    ("setts", [(-323.4, -1260.4), (-317.4, -1263.4), (-313.4, -1256.6), (-319.6, -1253.4)], BRICK),    # the way into Bednarska's car park
    ("granite", [(-339.5, -1441.5), (-307.2, -1468.8), (-306.4, -1479.0), (-312.0, -1484.0), (-336.0, -1463.5), (-346.0, -1449.5)], YARD),   # Dom Schichta's car park
    ("setts", [(-537.0, -1370.4), (-528.0, -1370.4), (-526.0, -1344.6), (-536.8, -1344.6)], BAY),      # the car yard behind the west wing
]
# Red bands across the lane before the south row, every seventh metre as in the photos.
BANDS = [[(x, -1345.3), (x + 0.4, -1345.3), (x + 0.4, -1334.9), (x, -1334.9)] for x in range(-524, -452, 7)]
STRIPS = [[(-487.9, -1391.2), (-486.7, -1391.2), (-486.5, -1345.5), (-487.7, -1345.5)]]                # the low step across the market

GRASS = "#86ab59"
SHADE = "#76994f"
LAWNS = [
    # inside the block Mariensztat, Dobra, Bednarska: the big yard and the kindergarten's garden
    (GRASS, [(-404.0, -1317.0), (-372.0, -1321.0), (-352.5, -1329.0), (-345.0, -1307.0), (-333.0, -1311.0), (-327.0, -1318.5),
             (-330.0, -1326.0), (-324.0, -1318.0), (-312.0, -1299.0), (-338.0, -1284.0), (-392.0, -1262.5), (-398.0, -1271.0),
             (-384.0, -1282.0), (-380.0, -1290.0), (-388.0, -1303.0), (-396.0, -1306.0)]),
    # the triangle of trees west of the kindergarten
    (SHADE, [(-436.0, -1315.5), (-405.0, -1315.5), (-413.0, -1301.0), (-419.0, -1294.5), (-429.0, -1294.5)]),
    # gardens behind Bednarska's north row
    (GRASS, [(-533.0, -1249.0), (-519.0, -1254.0), (-438.0, -1252.5), (-437.0, -1243.5), (-500.0, -1234.5), (-524.0, -1231.5)]),
    # behind Bednarska's south row, above the garden wall
    (GRASS, [(-505.0, -1195.0), (-436.0, -1203.0), (-420.0, -1206.0), (-418.0, -1193.0), (-433.0, -1187.0), (-502.0, -1181.0)]),
    (GRASS, [(-556.0, -1184.0), (-514.0, -1194.0), (-512.0, -1173.0), (-538.0, -1168.5)]),
    # between Bednarska and the car park's wall, and round the music school
    (GRASS, [(-352.0, -1240.6), (-326.0, -1257.4), (-323.4, -1255.8), (-349.4, -1238.4)]),
    # the yard of the corner house at Dobra
    (GRASS, [(-314.0, -1252.0), (-300.0, -1258.0), (-279.0, -1232.0), (-294.0, -1229.0)]),
]
# The riverside plot is a wood with a lawn by the journalists' hall: grass in the map's areas, in the place of the
# building site the map has there (SITE_AT finds it, SITE_KEY keeps it).
SITE_AT = (-275.0, -1400.0)
WOOD = [(-331.0, -1408.0), (-298.0, -1438.0), (-222.0, -1372.0), (-206.0, -1354.0), (-216.0, -1348.0), (-236.0, -1338.5),
        (-262.0, -1326.0), (-284.0, -1317.0), (-293.0, -1330.0), (-311.0, -1362.0)]
# The dusty car park in the wood, its way in from Dobra, the paths to the hall's doors.
DIRT = [
    ("setts", [(-311.0, -1412.0), (-304.0, -1418.0), (-294.0, -1416.0), (-288.0, -1405.0), (-276.0, -1387.0), (-299.0, -1373.0),
               (-304.0, -1380.0), (-316.0, -1399.0)], "#b9ad99"),
    ("setts", [(-311.0, -1364.0), (-307.0, -1361.0), (-252.0, -1389.0), (-254.0, -1393.0), (-276.0, -1384.0), (-299.0, -1372.4)], "#aaa294"),
    ("granite", [(-287.0, -1322.0), (-284.6, -1320.4), (-272.0, -1334.0), (-276.5, -1344.0), (-279.0, -1343.0), (-275.0, -1334.6)], SLAB),
]
STREET_TONES = {"Bednarska": "#9d9a94", "Boczna": "#858481", "Mariensztat": "#737376", "Garbarska": "#737376", "Sowia": "#737376"}
# Nameless roads and walks, by a point on them: the lane behind the south row, the kindergarten's drive, the way into
# the riverside car park, the hall's drive, the car park's way in; the walks along the terrace and the cobbled lane.
UNNAMED = [((-490.0, -1314.7), "#98928a"), ((-424.0, -1318.0), "#8a847d"), ((-307.3, -1361.9), "#aaa294"), ((-287.0, -1320.0), SLAB),
           ((-318.0, -1262.0), LOT_TONE), ((-330.0, -1455.9), YARD), ((-452.5, -1440.3), COACH_BLOCKS), ((-482.0, -1447.0), COACH_TONE), ((-479.0, -1431.0), COACH_TONE),
           ((-492.5, -1436.5), COACH_TONE)]
WALK_TONES = [((-511.7, -1365.0), SLATE)] + [((x, -1339.0), COBBLE) for x in (-518.0, -508.0, -502.0, -494.0, -487.7, -484.8, -481.5, -470.0, -459.0)]
AISLES = LOT_TONE  # the car park's loops lie in its own slabs

# [x, z, height, crown radius, crown base, kind]: crowns seen in the plan that the scan lacks.
TREES = [
    # the big yard
    [-390.0, -1319.5, 13.0, 4.6, 3.6, 0], [-376.0, -1315.0, 15.0, 5.4, 4.0, 0], [-357.0, -1323.0, 14.0, 5.0, 3.8, 0],
    [-349.0, -1311.0, 15.0, 5.6, 4.2, 0], [-362.0, -1303.0, 14.0, 5.2, 4.0, 0], [-381.5, -1296.5, 12.0, 4.4, 3.4, 0],
    [-346.0, -1297.0, 14.0, 5.0, 4.0, 0], [-331.0, -1300.0, 13.0, 4.6, 3.6, 0], [-326.0, -1313.0, 12.0, 4.4, 3.4, 0],
    [-366.0, -1289.0, 13.0, 4.8, 3.8, 0], [-352.0, -1285.0, 10.0, 3.8, 3.0, 0],
    [-339.0, -1326.0, 12.0, 4.4, 3.4, 0],
    # west of the kindergarten
    [-425.0, -1311.0, 15.0, 5.6, 4.2, 0], [-415.0, -1309.0, 14.0, 5.0, 4.0, 0], [-423.0, -1300.0, 13.0, 4.8, 3.6, 0],
    # the garden between the red-roofed house and Dobra's corner
    [-366.0, -1374.0, 12.0, 4.4, 3.4, 0], [-358.0, -1367.0, 11.0, 4.0, 3.2, 0], [-417.0, -1383.0, 12.0, 4.4, 3.4, 0],
    # behind Bednarska
    [-528.0, -1245.0, 14.0, 5.0, 4.0, 0], [-516.0, -1248.0, 13.0, 4.8, 3.6, 0], [-492.0, -1247.0, 15.0, 5.6, 4.2, 0],
    [-479.0, -1244.0, 14.0, 5.0, 4.0, 0], [-462.0, -1247.5, 14.0, 5.0, 4.0, 0], [-448.0, -1247.0, 12.0, 4.4, 3.4, 0],
    [-466.0, -1196.0, 13.0, 5.0, 3.6, 0], [-452.5, -1191.0, 13.0, 5.0, 3.6, 0], [-478.0, -1190.0, 11.0, 4.0, 3.2, 0],
    [-526.0, -1186.0, 12.0, 5.0, 3.4, 0],
    # the bank over the market and the slope by the stairs
    [-503.0, -1398.0, 13.0, 4.6, 3.6, 0], [-473.0, -1399.0, 12.0, 4.4, 3.4, 0],
    [-551.0, -1350.0, 13.0, 4.8, 3.6, 0], [-562.0, -1356.0, 14.0, 5.0, 4.0, 0], [-567.0, -1345.0, 12.0, 4.4, 3.4, 0],
    [-575.0, -1330.0, 14.0, 5.0, 4.0, 0], [-505.0, -1302.0, 11.0, 4.6, 3.0, 0],
    [-517.0, -1395.5, 12.0, 4.4, 3.4, 0], [-463.5, -1398.0, 12.0, 4.2, 3.4, 0], [-490.5, -1402.0, 11.0, 4.0, 3.2, 0],
    # shrubs along the bank
    [-512.0, -1396.5, 2.4, 1.5, 0.3, 0], [-507.0, -1398.5, 2.0, 1.3, 0.3, 0], [-499.5, -1399.5, 2.3, 1.4, 0.3, 0],
    [-493.0, -1398.5, 2.1, 1.5, 0.3, 0], [-488.0, -1396.5, 2.4, 1.5, 0.3, 0], [-481.0, -1397.0, 2.0, 1.3, 0.3, 0],
    [-478.5, -1399.5, 2.3, 1.5, 0.3, 0], [-469.5, -1396.8, 2.2, 1.4, 0.3, 0], [-466.0, -1400.8, 2.0, 1.3, 0.3, 0],
    # by the music school and the car park
    [-341.0, -1213.0, 11.0, 4.0, 3.2, 0],
    # the wood inside the loop of Nowy Zjazd
    [-392.0, -1467.0, 14.0, 5.2, 4.0, 0], [-383.0, -1475.0, 14.0, 5.0, 4.0, 0], [-377.0, -1465.0, 13.0, 4.8, 3.6, 0],
    [-386.0, -1457.0, 13.0, 4.8, 3.6, 0], [-374.0, -1455.0, 14.0, 5.2, 4.0, 0], [-396.0, -1455.0, 12.0, 4.4, 3.4, 0],
    [-364.0, -1462.0, 13.0, 4.8, 3.6, 0], [-388.0, -1446.0, 13.0, 4.8, 3.6, 0], [-370.0, -1445.0, 12.0, 4.4, 3.4, 0],
    [-376.0, -1484.0, 12.0, 4.4, 3.4, 0], [-362.0, -1450.0, 12.0, 4.4, 3.4, 0],
    # the wood round the riverside car park
    [-322.0, -1408.0, 13.0, 4.8, 3.6, 0], [-314.0, -1420.0, 13.0, 4.8, 3.6, 0], [-303.0, -1427.0, 14.0, 5.2, 4.0, 0],
    [-289.0, -1422.0, 14.0, 5.0, 4.0, 0], [-284.0, -1412.0, 13.0, 4.8, 3.6, 0], [-279.0, -1420.0, 13.0, 4.6, 3.6, 0],
    [-272.0, -1413.0, 14.0, 5.0, 4.0, 0], [-266.0, -1402.0, 14.0, 5.2, 4.0, 0], [-271.0, -1395.0, 12.0, 4.4, 3.4, 0],
    [-256.0, -1396.0, 12.0, 4.4, 3.4, 0], [-314.0, -1391.0, 12.0, 4.4, 3.4, 0], [-309.0, -1382.0, 13.0, 4.8, 3.6, 0],
    [-240.0, -1386.0, 13.0, 4.8, 3.6, 0], [-227.0, -1373.0, 13.0, 4.8, 3.6, 0], [-226.0, -1360.0, 12.0, 4.4, 3.4, 0],
    [-218.0, -1364.0, 12.0, 4.4, 3.4, 0], [-297.0, -1364.0, 12.0, 4.6, 3.4, 0], [-290.0, -1356.0, 13.0, 4.8, 3.6, 0],
    [-294.0, -1347.0, 11.0, 4.2, 3.2, 0], [-287.0, -1340.0, 12.0, 4.4, 3.4, 0], [-283.0, -1330.0, 10.0, 3.8, 3.0, 0],
]

# Parked cars beside a street: its name, first and last point beside it, metres of the cars' middles
# from the road's axis, nose-in or along the kerb. Read off the plan; the checks keep them off the lanes.
ROWS = [
    ("Garbarska", (-440.5, -1385.0), (-440.5, -1351.5), 5.6, True),
    ("Garbarska", (-451.5, -1385.0), (-451.5, -1351.5), 5.4, True),
    ("Mariensztat", (-420.0, -1347.5), (-374.0, -1351.0), 3.5, False),
    ("Mariensztat", (-430.0, -1339.5), (-338.0, -1350.0), 3.5, False),
    ("Mariensztat", (-360.0, -1358.5), (-337.0, -1367.5), 5.2, True),
    ("Bednarska", (-396.0, -1244.0), (-296.0, -1286.5), 3.5, False),
    ("Bednarska", (-388.0, -1237.5), (-334.0, -1260.0), 3.5, False),
    ("Bednarska", (-312.0, -1269.0), (-296.0, -1276.0), 3.5, False),
    ("Bednarska", (-560.0, -1201.0), (-440.0, -1221.0), 3.5, False),
    ("Bednarska", (-262.0, -1301.0), (-200.0, -1334.0), 5.4, True),
    ("Bednarska", (-258.0, -1292.0), (-196.0, -1325.0), 5.4, True),
    ("Sowia", (-439.0, -1307.0), (-423.0, -1275.0), 5.3, True),
    ("Furmańska", (-389.0, -1226.0), (-378.0, -1211.0), 6.4, True),
    ("Furmańska", (-399.0, -1217.0), (-389.0, -1202.0), 6.4, True),
    ("Furmańska", (-376.0, -1202.0), (-366.0, -1187.0), 5.6, True),
    ("Dobra", (-318.0, -1335.0), (-308.0, -1318.0), 5.4, False),
]
# Cars in a yard or beside a house: first and last middle, the way they point.
YARD_CARS = [
    ((-333.0, -1462.5), (-311.0, -1482.0), (0.67, 0.74)),
    ((-325.0, -1452.0), (-303.0, -1472.0), (0.67, 0.74)),
    ((-531.8, -1366.0), (-530.6, -1347.0), (1.0, 0.0)),
    ((-300.0, -1376.5), (-280.0, -1388.5), (0.45, 0.9)),
    ((-291.0, -1399.0), (-289.0, -1396.0), (0.9, -0.4)),
    ((-345.0, -1235.0), (-335.0, -1218.5), (0.84, -0.54)),
    ((-331.0, -1247.0), (-325.0, -1251.0), (0.55, 0.84)),
    ((-327.0, -1213.6), (-316.0, -1220.6), (0.55, 0.84)),
    ((-309.0, -1236.0), (-307.0, -1233.5), (0.84, -0.54)),
    ((-343.5, -1238.5), (-337.5, -1242.5), (0.55, 0.84)),
    ((-500.5, -1438.5), (-489.5, -1419.5), (0.88, -0.46)),
    ((-488.5, -1439.5), (-481.5, -1433.5), (0.88, -0.46)),
    ((-535.5, -1376.0), (-533.0, -1373.5), (0.0, 1.0)),
    ((-345.0, -1231.5), (-333.5, -1211.5), (0.86, -0.51)),
    ((-336.0, -1243.5), (-326.0, -1250.0), (0.55, 0.84)),
]
GAPS = {4, 17, 22, 37, 52, 61, 77, 94, 103, 120, 139, 158, 171}


def _flat(pts):
    return [round(c, 2) for p in pts for c in p]


def _pairs(flat):
    return list(zip(flat[0::2], flat[1::2]))


def _inside(p, ring):
    hit = False
    for (ax, az), (bx, bz) in zip(ring, ring[1:] + ring[:1]):
        if (az > p[1]) != (bz > p[1]) and p[0] < (bx - ax) * (p[1] - az) / (bz - az) + ax:
            hit = not hit
    return hit


def _present(out):
    return any(r.get("name") == "Garbarska" for r in out.get("roads", [])) and any(r.get("name") == "Sowia" for r in out.get("roads", []))


def _lines(ring, along, step, half):
    """Strips `step` apart in direction `along`, each cut to the (convex) ring."""
    d = math.hypot(*along)
    ux, uz = along[0] / d, along[1] / d
    nx, nz = -uz, ux
    offs = [x * nx + z * nz for x, z in ring]
    out = []
    k = math.ceil((min(offs) + 0.4) / step)
    while k * step < max(offs) - 0.4:
        c = k * step
        k += 1
        hits = []
        for (ax, az), (bx, bz) in zip(ring, ring[1:] + ring[:1]):
            oa, ob = ax * nx + az * nz - c, bx * nx + bz * nz - c
            if (oa > 0) != (ob > 0):
                t = oa / (oa - ob)
                x, z = ax + (bx - ax) * t, az + (bz - az) * t
                hits.append(x * ux + z * uz)
        if len(hits) < 2 or max(hits) - min(hits) < 1.5:
            continue
        lo, hi = min(hits), max(hits)
        out.append([(ux * s + nx * (c + o), uz * s + nz * (c + o)) for s, o in ((lo, half), (hi, half), (hi, -half), (lo, -half))])
    return out


def _halfway(q):
    """The point halfway along the line `q`."""
    left = sum(math.dist(a, b) for a, b in zip(q, q[1:])) / 2
    for a, b in zip(q, q[1:]):
        d = math.dist(a, b)
        if d >= left and d > 0:
            return a[0] + (b[0] - a[0]) * left / d, a[1] + (b[1] - a[1]) * left / d
        left -= d
    return q[-1]


def _off(p, q):
    """Metres from the point `p` to the line `q`."""
    best = math.inf
    for a, b in zip(q, q[1:]):
        dx, dz = b[0] - a[0], b[1] - a[1]
        t = max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / (dx * dx + dz * dz or 1e-9)))
        best = min(best, math.dist(p, (a[0] + dx * t, a[1] + dz * t)))
    return best


def _market_walk(path):
    return path.get("k") == "foot" and _inside(_halfway(_pairs(path["p"])), MARKET_WALKS)


def _surfaces(out):
    def s(kind, pts, tone):
        return {"k": kind, "p": _flat(pts), "tone": tone, TAG: 1}
    new = [s("garden", p, tone) for tone, p in LAWNS]
    new += [s(kind, p, tone) for kind, p, tone in EDGES + DIRT]
    new += [s("granite", MARKET_FIELD, MARKET_TONE), s("granite", LOT_FIELD, LOT_TONE),
            s("setts", COACH_FIELD, COACH_TONE), s("setts", COACH_EAST, COACH_BLOCKS)]
    for along in ((1.0, 0.004), (-0.004, 1.0)):
        new += [s("garden", p, RED) for p in _lines(MARKET_FIELD, along, 2.35, 0.16)]
    for along in ((45.2, 9.6), (-9.6, 45.2)):   # the lattice lies diagonally over the car park
        new += [s("garden", p, RED) for p in _lines(LOT_FIELD, along, 2.7, 0.15)]
    new += [s("garden", p, PAINT) for p in _bay_lines(out)]
    new += [s("garden", p, RED) for p in BANDS]
    new += [s("garden", p, SLAB) for p in STRIPS]
    return new


def _row_places(out):
    """[(row, x, z, way, nose), ...]: every place of ROWS, free or not."""
    from polin_ground import _nearest
    places = []
    for row, (name, a, b, off, nose) in enumerate(ROWS):
        n = max(1, int(math.dist(a, b) // (3.0 if nose else 5.9)))
        for k in range(n + 1):
            q = (a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n)
            _gap, on, (ux, uz) = _nearest(out, name, q)
            sx, sz = -uz, ux
            if (q[0] - on[0]) * sx + (q[1] - on[1]) * sz < 0:
                sx, sz = -sx, -sz
            places.append((row, on[0] + sx * off, on[1] + sz * off, (ux * 0.3 + sx, uz * 0.3 + sz) if nose else (ux, uz), nose))
    return places


def _bay_lines(out):
    """The white line between every two nose-in places of Garbarska and Sowia."""
    places, lines = _row_places(out), []
    for (row, x, z, way, nose), (other, x1, z1, _way, _nose) in zip(places, places[1:]):
        if row != other or not nose or ROWS[row][0] not in ("Garbarska", "Sowia"):
            continue
        long = math.hypot(*way)
        ux, uz = way[0] / long, way[1] / long
        mx, mz = (x + x1) / 2, (z + z1) / 2
        lines.append([(mx + ux * a - uz * b, mz + uz * a + ux * b) for a, b in ((-2.4, -0.07), (2.4, -0.07), (2.4, 0.07), (-2.4, 0.07))])
    return lines


def _cars(out):
    """[[x, z, yaw, paint], ...]: every place of ROWS and YARD_CARS that is really free."""
    from florian_ground import yaw_along
    from object_audit import World
    from deska_ground import _boxes_meet
    from polin_ground import _crossed, _by_junction
    import parked_thin
    world, lanes = World(out), parked_thin.Lanes(out)
    p = out.get("parked", [])
    others = [p[i:i + 4] for i in range(0, len(p) - 3, 4) if BOX[0] < p[i] < BOX[2] and BOX[1] < p[i + 1] < BOX[3]]
    old = out.get("trees3d", [])
    trees = [t[:2] for t in TREES] + [old[i:i + 2] for i in range(0, len(old) - 5, 6) if BOX[0] < old[i] < BOX[2] and BOX[1] < old[i + 1] < BOX[3]]
    number = 0
    places = [q[1:] for q in _row_places(out)]
    for a, b, way in YARD_CARS:
        n = max(1, int(math.dist(a, b) // 2.9))
        places += [(a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n, way, True) for k in range(n + 1)]
    cars = []
    for x, z, way, nose in places:
        number += 1
        if number in GAPS:
            continue
        x, z = round(x, 2), round(z, 2)
        turn = -1.0 if number % 4 == 0 else 1.0
        car = (x, z, yaw_along(way[0] * turn, way[1] * turn))
        if world.lane_gap((x, z))[0] < (1.7 if nose else 0.9) or world.in_building((x, z), 1.5) or _crossed(out, car) \
                or any(math.dist((x, z), t) < 2.4 for t in trees) \
                or any(math.dist((x, z), c[:2]) < 6.0 and _boxes_meet(car, c[:3]) for c in others + cars) \
                or _by_junction(lanes, car):
            continue
        cars.append([x, z, car[2], (number * 7) % 10])
    return cars


def _site(out):
    """Index of the building site that covers the riverside plot, or None."""
    for i, s in enumerate(out.get("surfaces", [])):
        if s.get("k") == "construction" and _inside(SITE_AT, _pairs(s["p"])):
            return i
    return None


def _toned(out):
    """[(kind, index, tone), ...]: the walks and roads of the place that take a tone of their own."""
    new = []
    for i, path in enumerate(out.get("paths", [])):
        q = _pairs(path["p"])
        if path.get("k") == "foot" and all(_inside(p, PLACE) for p in q):
            new.append(("paths", i, next((tone for at, tone in WALK_TONES if _off(at, q) < 0.8), SLAB)))
        elif path.get("k") == "foot" and "dk" not in path and all(_inside(p, COACH_GROWN) for p in q):
            new.append(("paths", i, COACH_TONE))
        elif path.get("k") == "cycle" and all(_inside(p, CYCLE_BOX) for p in q[1:-1]) and _inside(_halfway(q), CYCLE_BOX):
            new.append(("paths", i, CYCLE_TONE))
    for i, road in enumerate(out.get("roads", [])):
        q = _pairs(road["p"])
        if road.get("name") in STREET_TONES and any(_inside(p, PLACE) for p in q):
            new.append(("roads", i, STREET_TONES[road["name"]]))
        elif not road.get("name"):
            if all(_inside(p, LOT_GROWN) for p in q):
                new.append(("roads", i, AISLES))
            else:
                new += [("roads", i, tone) for at, tone in UNNAMED if _off(at, q) < 1.5][:1]
    return new


def _hidden(out):
    """[(kind, index, hide), ...]: the market's walks and the car park's aisles, whose paving is a field's."""
    new = [("paths", i, 1) for i, p in enumerate(out.get("paths", [])) if _market_walk(p)]
    for i, road in enumerate(out.get("roads", [])):
        q = _pairs(road["p"])
        if not road.get("name") and all(_inside(p, LOT_GROWN) for p in q):
            new.append(("roads", i, [[0.0, round(sum(math.dist(a, b) for a, b in zip(q, q[1:])) + 1.0, 1)]]))
    return new


def _market_step(step):
    x, z = _halfway(_pairs(step["p"]))
    return STEPS_BOX[0] < x < STEPS_BOX[2] and STEPS_BOX[1] < z < STEPS_BOX[3]


def _undo(out):
    from polin_ground import _take_out
    out["surfaces"] = [s for s in out.get("surfaces", []) if s.get(TAG) != 1]
    out["areas"] = [a for a in out.get("areas", []) if a.get(TAG) != 1]
    for at, site in out.pop(SITE_KEY, []):
        out["surfaces"].insert(at, site)
    trees, gone = _take_out(out.get("trees3d", []), 6, out.pop(TREES_KEY, []))
    out["trees3d"] = trees
    out["trees3d_crown"] = [c for i, c in enumerate(out.get("trees3d_crown", [])) if i not in gone]
    out["parked"], _gone = _take_out(out.get("parked", []), 4, out.pop(CARS_KEY, []))
    for at, step in out.pop(STEPS_KEY, []):
        out["steps"].insert(at, step)
    for kind, i, was in out.pop(HIDES_KEY, []):
        if was is None:
            out[kind][i].pop("hide", None)
        else:
            out[kind][i]["hide"] = was
    for kind, i, was in out.pop(TONES_KEY, []):
        if was is None:
            out[kind][i].pop("tone", None)
        else:
            out[kind][i]["tone"] = was


def apply(out):
    """Puts this pass's ground in (its old items out first); returns a one-line summary. A map without
    the place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not _present(out):
        return f"{STAMP}: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return f"{STAMP}: already in place"
    _undo(out)
    import bake_osm
    from varso_lot import LOTS
    out[TONES_KEY] = []
    for kind, i, tone in _toned(out):
        out[TONES_KEY].append([kind, i, out[kind][i].get("tone")])
        out[kind][i]["tone"] = tone
    out[HIDES_KEY] = []
    for kind, i, hide in _hidden(out):
        out[HIDES_KEY].append([kind, i, out[kind][i].get("hide")])
        out[kind][i]["hide"] = hide
    out[STEPS_KEY] = [[i, p] for i, p in enumerate(out["steps"]) if _market_step(p)]
    out["steps"] = [p for p in out["steps"] if not _market_step(p)]
    at = _site(out)
    if at is not None:
        out[SITE_KEY] = [[at, out["surfaces"].pop(at)]]
    out["areas"].append({"k": "grass", "p": _flat(WOOD), TAG: 1})
    out["surfaces"] += _surfaces(out)
    rows = [v for t in TREES for v in t]
    # Before the trees that other passes take out and put back last (as krakowskie_ground does), or those drift.
    import powstancow_square
    t, crowns = out["trees3d"], out["trees3d_crown"]
    last = {(round(x, 2), round(z, 2)) for key in (powstancow_square.TREES_KEY, "deska_trees") for x, z in out.get(key, [])}
    first = next((i // 6 for i in range(0, len(t), 6) if (round(t[i], 2), round(t[i + 1], 2)) in last), len(crowns))
    out["trees3d"] = t[:first * 6] + rows + t[first * 6:]
    out["trees3d_crown"] = crowns[:first] + bake_osm.crown_scales(rows, out.get("roads", [])) + crowns[first:]
    out[TREES_KEY] = [t[:2] for t in TREES]
    cars = _cars(out)
    parked = out["parked"]
    at = len(parked)   # before the cars varso_lot puts last (lots.json numbers the rows)
    while at and any(bake_osm.point_in_poly(parked[at - 4], parked[at - 3], poly) for poly in LOTS.values()):
        at -= 4
    out["parked"] = parked[:at] + [v for c in cars for v in c] + parked[at:]
    out[CARS_KEY] = [c[:2] for c in cars]
    out[STAMP] = VERSION
    mine = sum(1 for s in out["surfaces"] if s.get(TAG) == 1)
    return f"{STAMP}: {mine} surfaces, {len(out[HIDES_KEY])} walks and aisles hidden, {len(out[STEPS_KEY])} steps out, {len(out[TONES_KEY])} toned, {len(TREES)} trees, {len(cars)} parked cars"


def check(out):
    """None when the pass is in the map and its layout holds, else what is wrong."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for s in out["surfaces"] if s.get(TAG) == 1) < len(LAWNS) + len(EDGES) + len(DIRT) + 60:
        return "surfaces are missing"
    if any(p.get("hide") != 1 for p in out["paths"] if _market_walk(p)) or any(_market_step(p) for p in out["steps"]):
        return "a walk of the old lattice is back on the market"
    if _site(out) is not None:
        return "the building site is back on the riverside plot"
    trees = out["trees3d"]
    if len(out["trees3d_crown"]) * 6 != len(trees):
        return "trees3d and trees3d_crown are out of step"
    import object_audit
    from deska_ground import _boxes_meet
    world = object_audit.World(out)
    near = {(trees[i], trees[i + 1]) for i in range(0, len(trees) - 5, 6) if BOX[0] < trees[i] < BOX[2] and BOX[1] < trees[i + 1] < BOX[3]}
    for t in TREES:
        if (t[0], t[1]) not in near:
            return f"the tree at ({t[0]}, {t[1]}) is missing"
        if world.in_building((t[0], t[1]), 0.0) or world.lane_gap((t[0], t[1]))[0] < 1.0:
            return f"the tree at ({t[0]}, {t[1]}) stands in a building or a lane"
    p = out["parked"]
    cars = [tuple(p[i:i + 3]) for i in range(0, len(p) - 3, 4) if BOX[0] < p[i] < BOX[2] and BOX[1] < p[i + 1] < BOX[3]]
    mine = {tuple(c) for c in out.get(CARS_KEY, [])}
    if len(mine) < 100 or not mine <= {c[:2] for c in cars}:
        return f"parked cars are missing ({len(mine)} of at least 100)"
    for i, a in enumerate(cars):
        if a[:2] in mine and any(j != i and math.dist(a[:2], b[:2]) < 5.0 and _boxes_meet(a, b) for j, b in enumerate(cars)):
            return f"the parked car at ({a[0]}, {a[1]}) overlaps another"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    if "--check" in argv:
        err = check(data)
        print(f"{STAMP}: " + (err or "OK"))
        return 1 if err else 0
    print(apply(data))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(data, f, separators=(",", ":"), ensure_ascii=False)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
