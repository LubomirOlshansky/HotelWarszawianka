#!/usr/bin/env python3
"""Krakowskie Przedmieście by Copernicus: pale slabs to the kerbs, the orbit plaza, the brick car park.

    python3 -I tools/krakowskie_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/krakowskie_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

Read off the open GUGiK orthophoto (0.137 m a pixel) and checked on Street View of June 2026 (local
refs/ only). The map had pale slabs on the street's west side only; everything east of the roadway and
the whole square before Pałac Staszica was bare grey ground. This pass lays:
- EAST: the same pale slabs on the east pavement, from Hotel Bristol's corner to Oboźna;
- SQUARE: greyer granite slabs before the palace and along both sides of Nowy Świat to Świętokrzyska;
- PLAZA: the round red-brown plaza of Copernicus with its pale orbit rings (the statue stands on the
  circle's south side, as in the photo; the statue itself is the landmark `staszic`);
- LANES: the brick yard east of the car park, towards Kopernika (the car park's own lane is a map road);
- YARDS (F, 2026-12-26: the yards between the houses too): the Finance Ministry's front court, car court and east
  forecourt in their pale concrete, the brick yard behind Dom bez Kantów, the light setts of the university's oval court;
  a yard's own drives take its tone; the ministry's car court is asphalt, its lawns and the oval's stay green;
  the university's square and the forecourt of the Visitationist church are one stone, lanes and walks included;
- CARS: full bays by Copernicus and the kerbs of Królewska, Czackiego and Kopernika (a free bay here and there);
- TREES: the crowns the laser scan missed in the ministry's gardens, the park behind Pałac Zamoyskich and south of the church.
bake_osm.py and check_post_passes.py call `apply`. Standard library only, deterministic.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
MAP = os.path.join(os.path.dirname(HERE), "game", "map", "centrum.json")
STAMP = "krakowskie_ground"
CARS_KEY = "krakowskie_cars"
TAG = "kpg"
VERSION = 3
TREES_KEY = "krakowskie_trees"
MORE_KEY = "krakowskie_trees_3"   # version 3's, so that a map with version 2 gains them too

GREY = "#c4c0b9"
RED = "#a98b84"
RING = "#d9cfc7"
BRICK = "#a5817b"
EAST = [
    (-519.4, -734.3), (-480.1, -633.7), (-442.4, -534.8), (-438.1, -522.1), (-434.7, -509.5), (-432.3, -493.6),
    (-431.9, -487.5), (-411.6, -487.5), (-412.3, -497.9), (-413.6, -499.8), (-423.4, -522.2), (-426.5, -530.7),
    (-439.3, -570.5), (-455.3, -616.3), (-455.1, -617.0), (-459.7, -630.7), (-457.6, -631.6), (-465.6, -652.5),
    (-468.8, -651.1), (-477.1, -671.5), (-481.7, -681.9), (-482.5, -682.1), (-486.5, -691.3), (-487.3, -693.3),
    (-507.4, -739.1)]
SQUARE = [
    # before the palace and down its west side
    [(-399.6, -474.0), (-400.0, -478.8), (-398.0, -484.3), (-398.0, -487.5), (-431.9, -487.5), (-430.4, -465.2),
     (-429.4, -465.3), (-417.0, -378.9), (-410.9, -379.8), (-416.1, -412.2), (-416.7, -412.7), (-421.0, -431.2),
     (-410.1, -435.5), (-399.0, -439.6), (-383.7, -445.1), (-380.6, -445.4), (-378.1, -448.5), (-394.7, -466.4),
     (-397.2, -469.6)],
    [(-406.4, -353.4), (-410.9, -379.8), (-417.0, -378.9), (-412.9, -351.7), (-410.4, -341.7), (-402.4, -344.0),
     (-404.8, -353.7)],
    # the pavement of the long west row
    [(-443.8, -468.2), (-442.8, -457.4), (-438.8, -429.4), (-435.4, -411.7), (-431.3, -412.2), (-438.6, -464.3),
     (-438.0, -469.4)],
    [(-422.9, -338.0), (-419.4, -339.0), (-422.1, -350.1), (-431.3, -412.2), (-435.4, -411.6), (-432.9, -392.5),
     (-430.6, -377.2), (-426.1, -347.1), (-429.7, -345.9), (-427.7, -338.0)],
]
PLAZA = (-413.3, -466.6)
PLAZA_R = 13.0
RINGS = [4.3, 6.8, 9.0, 11.0, 12.75]    # radii of the orbits' pale lines
RING_W = 0.4
SEGMENTS = 40
LANES = [((-345.6, -463.6), (-329.4, -470.6), 9.0)]
COURT = "#cbc5bb"
CAR_COURT = "#55595f"    # asphalt, like the street's (3D view), its bays in white
LATTICE = "#bcbbb5"
PINK = "#b48e83"
IVORY = "#d8d3c6"
CAMPUS = "#bdbab4"
CHURCH = "#cdc3b8"
LAWN = "#8fbd58"
# A yard: its outline, its tone, and the box (x0, z0, x1, z1) whose drives (and walks, WALKED) take that tone.
YARDS = [
    ([(-588.0, -385.0), (-505.0, -412.0), (-480.0, -334.0), (-507.0, -325.0), (-541.0, -314.0), (-561.0, -307.0)], COURT,
     (-579.0, -393.0, -494.0, -311.0)),
    ([(-619.0, -526.5), (-598.5, -530.6), (-579.3, -534.0), (-561.6, -534.0), (-554.0, -514.9), (-536.3, -514.9),
      (-528.8, -495.7), (-521.2, -491.0), (-546.5, -478.0), (-601.2, -458.8), (-606.0, -483.4)], CAR_COURT,
     (-612.0, -545.0, -529.0, -462.0)),
    ([(-527.0, -466.0), (-505.0, -473.0), (-491.5, -430.0), (-501.0, -430.0), (-517.0, -425.0)], LATTICE,
     (-528.0, -473.0, -500.0, -424.0)),
    ([(-659.0, -666.5), (-538.0, -693.0), (-545.5, -675.0), (-584.0, -676.7), (-617.0, -665.0), (-596.5, -644.8),
      (-627.0, -629.5), (-651.0, -629.5)], PINK, (-670.0, -700.0, -540.0, -625.0)),
    ([(-479.4, -752.0), (-459.6, -756.0), (-448.0, -724.7), (-434.3, -728.8), (-420.6, -706.9), (-437.0, -705.5),
      (-445.0, -721.0), (-472.6, -717.8), (-485.0, -728.8)], IVORY, None),
    # the university's square at the end of the gate avenue, one grey with the lanes that meet on it
    ([(-407.5, -675.5), (-402.5, -684.5), (-394.5, -698.5), (-391.5, -705.5), (-387.0, -702.5), (-376.5, -687.0),
      (-371.0, -675.5), (-368.5, -665.5), (-361.5, -664.5), (-357.5, -659.5), (-376.0, -648.5), (-385.0, -655.8),
      (-394.5, -657.5), (-401.5, -661.5)], CAMPUS, (-470.0, -790.0, -250.0, -572.0)),
    # before the Visitationist church
    ([(-520.5, -755.5), (-487.5, -749.8), (-471.5, -755.5), (-466.5, -771.5), (-480.5, -794.5), (-494.0, -803.5),
      (-507.5, -795.0), (-515.0, -782.0)], CHURCH, (-532.0, -806.0, -466.0, -748.0)),
]
WALKED = (CAMPUS, CHURCH)   # tones whose mapped walks lie in the same stone, no pale ribbons
# Lawns that a yard's paving would cover (OpenStreetMap's own outlines; the oval's edge is the orthophoto's).
OVAL = ((-467.6, -731.2), 7.4, 9.9)
LAWNS = [
    [(-514.0, -365.5), (-496.0, -371.8), (-486.4, -345.0), (-504.0, -339.0)],
    [(-549.0, -337.0), (-546.0, -325.0), (-567.0, -319.0), (-574.0, -347.0), (-554.0, -352.0)],
    [(-569.0, -387.5), (-564.0, -383.0), (-559.0, -366.0), (-557.0, -360.5), (-576.0, -355.0)],
    [(-520.0, -378.0), (-516.0, -373.4), (-498.0, -380.0), (-508.0, -407.0), (-525.0, -401.0)],
    [(-567.0, -535.5), (-558.0, -537.5), (-550.0, -537.0), (-544.0, -532.0), (-542.0, -524.0), (-552.0, -521.0)],
    [(-482.0, -725.0), (-480.0, -721.0), (-483.0, -719.8), (-478.6, -710.2), (-474.0, -712.0), (-480.0, -726.0)],
]
# A row of bays: the first and the last car's middle, how many, the cars' own direction (x, z).
BAYS = [
    ((-377.0, -480.6), (-367.5, -460.0), 8, (0.91, -0.41)), ((-366.8, -486.7), (-349.4, -448.4), 15, (0.91, -0.41)),
    ((-387.6, -456.0), (-374.8, -441.6), 7, (-0.75, 0.66)),
    # Kopernika: the brick yard, then the kerbs
    ((-337.7, -467.5), (-321.4, -474.2), 8, (0.33, 0.94)), ((-341.5, -462.3), (-338.2, -455.2), 4, (0.93, -0.36)),
    ((-336.3, -452.5), (-324.4, -457.1), 6, (0.35, 0.94)), ((-320.6, -460.4), (-313.1, -462.4), 4, (0.35, 0.94)),
    ((-345.9, -443.6), (-326.4, -442.0), 5, (0.99, 0.08)), ((-360.4, -437.0), (-322.3, -433.4), 15, (0.5, 0.87)),
    ((-318.9, -492.8), (-314.7, -482.1), 3, (0.35, 0.94)), ((-313.2, -497.8), (-302.2, -471.0), 6, (0.35, 0.94)),
    # Królewska, both kerbs
    ((-649.4, -715.6), (-561.2, -737.7), 36, (0.66, 0.75)), ((-653.2, -727.1), (-643.6, -729.2), 4, (0.6, 0.8)),
    ((-639.2, -729.2), (-621.7, -733.3), 7, (0.6, 0.8)), ((-614.9, -735.6), (-596.8, -740.2), 7, (0.6, 0.8)),
    ((-592.7, -741.8), (-583.7, -743.6), 4, (0.6, 0.8)),
    # Czackiego: the ministry's kerb, then the houses'
    ((-644.5, -526.6), (-640.4, -509.8), 6, (1.0, -0.05)), ((-638.2, -503.2), (-635.0, -489.5), 6, (1.0, -0.05)),
    ((-636.4, -485.4), (-622.8, -423.0), 12, (0.21, 0.98)), ((-615.4, -401.8), (-602.9, -351.3), 20, (0.98, -0.18)),
    ((-599.9, -337.5), (-596.4, -320.2), 8, (0.98, -0.18)), ((-652.9, -522.0), (-646.5, -495.7), 6, (0.24, 0.97)),
    ((-643.1, -480.4), (-634.5, -442.5), 8, (0.22, 0.98)), ((-631.6, -430.5), (-624.5, -401.0), 7, (0.23, 0.97)),
    ((-617.2, -369.1), (-613.8, -355.4), 3, (0.24, 0.97)), ((-609.9, -337.9), (-607.4, -326.8), 3, (0.22, 0.98)),
    # the ministry's courts, the lane by the church, the yard on Sewerynów
    ((-556.8, -378.2), (-556.2, -375.4), 2, (0.96, 0.26)), ((-532.6, -342.6), (-528.1, -346.7), 2, (0.95, -0.3)),
    ((-516.7, -356.3), (-510.3, -337.4), 4, (0.95, -0.3)), ((-569.8, -500.3), (-562.3, -509.4), 2, (0.95, -0.3)),
    ((-532.2, -550.4), (-528.1, -536.8), 5, (0.93, 0.37)), ((-332.3, -605.2), (-325.7, -603.9), 2, (0.95, -0.3)),
    ((-315.7, -605.9), (-310.4, -594.3), 5, (0.95, -0.3)),
]
# [x, z, height, crown radius]; the crown's base is at 0.32 of the height.
TREES = [
    # the ministry's inner garden, its front court, the corner on Czackiego
    (-572.5, -446.5, 8, 2.6), (-564.3, -443.8, 9, 3.2), (-556.0, -444.5, 8, 2.8), (-548.6, -452.7, 9, 3.4),
    (-547.5, -440.5, 9, 3.2), (-571.0, -433.5, 7, 2.4), (-564.0, -428.5, 10, 3.6), (-551.5, -431.5, 8, 2.6),
    (-541.5, -428.0, 9, 3.2), (-569.8, -381.0, 10, 3.8), (-570.0, -368.6, 7, 2.6), (-560.4, -364.5, 10, 3.8),
    (-558.8, -346.7, 11, 4.2), (-566.0, -341.5, 9, 3.4), (-549.0, -331.6, 10, 3.6), (-508.3, -363.8, 11, 4.2),
    (-499.4, -348.1, 15, 5.8), (-514.4, -374.0, 10, 3.6), (-612.0, -428.8, 15, 5.0), (-606.7, -410.0, 14, 4.8),
    (-597.5, -409.0, 13, 4.4), (-604.0, -438.0, 11, 3.8),
    # the park behind Pałac Zamoyskich
    (-494.6, -472.5, 9, 3.4), (-479.5, -465.7, 10, 3.6), (-476.8, -485.6, 8, 2.8), (-487.7, -452.0, 12, 4.2),
    (-478.2, -449.3, 13, 4.6), (-465.9, -447.9, 15, 5.2), (-482.3, -437.0, 12, 4.2), (-474.0, -428.8, 11, 3.8),
    (-463.0, -432.9, 15, 5.2), (-472.7, -458.0, 11, 3.8), (-464.0, -391.0, 13, 4.4), (-465.0, -378.2, 11, 3.8),
    (-460.0, -366.0, 10, 3.4),
    # south of the church, and between it and the car court
    (-506.0, -494.6, 13, 4.6), (-498.7, -494.4, 14, 4.8), (-490.5, -493.4, 14, 4.8), (-482.3, -496.5, 13, 4.6),
    (-474.0, -499.0, 13, 4.4), (-495.5, -487.0, 11, 3.8), (-537.0, -515.5, 12, 4.0), (-532.9, -508.0, 12, 4.2),
    (-528.8, -499.8, 12, 4.2), (-524.7, -492.8, 11, 3.8), (-534.2, -524.5, 13, 4.4), (-539.7, -532.7, 13, 4.6),
    (-550.0, -535.5, 12, 4.2), (-598.5, -546.0, 15, 5.4), (-580.7, -545.5, 14, 4.8),
    # courts of the row on Krakowskie, the yard on Kopernika
    (-404.3, -542.8, 12, 4.8), (-394.7, -541.5, 11, 4.2), (-378.3, -553.0, 13, 5.2), (-387.9, -514.0, 11, 4.4),
    (-393.4, -566.0, 11, 4.0), (-318.2, -452.6, 14, 5.6), (-326.5, -450.6, 10, 3.6),
]
# Places where the car park bake (bake_lots.py) finds no free bay: it would drop these cars again.
NO_BAY = {(-333.92, -453.42), (-336.3, -452.5), (-311.72, -597.2)}
MORE_TREES = [
    # gaps in the two rows of the gate avenue, the grove behind Audytoryjny
    (-454.2, -650.9, 9.5, 2.9), (-424.6, -664.8, 9.5, 2.9), (-413.6, -669.3, 9.5, 2.9), (-455.2, -639.3, 9.5, 2.9),
    (-443.2, -644.8, 9.5, 2.9), (-413.4, -659.0, 9.5, 2.9), (-415.5, -786.5, 17, 5.0), (-404.5, -789.0, 15, 4.4),
    (-391.0, -734.0, 18, 5.2), (-386.0, -725.5, 17, 5.0), (-386.5, -706.8, 15, 4.4), (-365.5, -707.5, 13, 3.8),
]
AVENUE = (-464.0, -675.0, -404.0, -634.0)   # its scanned limes were saplings; their crowns meet now (orthophoto)
AVENUE_TREE = (9.5, 2.9, 3.0)
TREE_ROOM = 4.2     # a scanned tree this near already is that tree
# OSM draws the walks to the statue as ribbons across the orbits; there the plaza itself is the walk, so each
# ends at the plaza's edge: a point of the old line -> the new line.
SPOKES = [((-407.4, -477.7), [(-407.4, -477.7), (-406.9, -478.8)]),
          ((-423.2, -466.0), [(-427.0, -466.0), (-426.0, -466.0)]),
          ((-423.1, -474.1), [(-401.8, -472.7), (-400.7, -473.4)])]
STATUE = (-413.0, -465.8)
# A mapped walk that lies whole in this box is part of the grey slabs, not a pale ribbon on them.
WALKS = (-430.0, -486.0, -380.0, -429.0)
EMPTY = 6           # one bay in EMPTY stays free
PAINTS = 10
CLEAR = 3.0         # from a car that already stands there


def _flat(points):
    return [round(v, 2) for p in points for v in p]


def _circle(r):
    step = 2.0 * math.pi / SEGMENTS
    return [(PLAZA[0] + r * math.cos(i * step), PLAZA[1] + r * math.sin(i * step)) for i in range(SEGMENTS)]


def _rings():
    """The orbits as half rings (one closed band would need a hole)."""
    half = SEGMENTS // 2
    for r in RINGS:
        out, inn = _circle(r + RING_W * 0.5), _circle(r - RING_W * 0.5)
        yield out[:half + 1] + inn[half::-1]
        yield out[half:] + out[:1] + inn[:1] + inn[:half - 1:-1]


def _lane(a, b, w):
    d = math.dist(a, b)
    nx, nz = -(b[1] - a[1]) / d * w * 0.5, (b[0] - a[0]) / d * w * 0.5
    return [(a[0] - nx, a[1] - nz), (b[0] - nx, b[1] - nz), (b[0] + nx, b[1] + nz), (a[0] + nx, a[1] + nz)]


def surfaces():
    rows = [{"k": "paving", "p": _flat(EAST)}]
    rows += [{"k": "paving", "p": _flat(s), "tone": GREY} for s in SQUARE]
    rows.append({"k": "granite", "p": _flat(_circle(PLAZA_R)), "tone": RED})
    rows += [{"k": "setts", "p": _flat(r), "tone": RING} for r in _rings()]
    rows += [{"k": "paving", "p": _flat(p), "tone": tone} for p, tone, _box in YARDS]
    (x, z), rx, rz = OVAL
    oval = [(x + rx * math.cos(i * math.pi / 12), z + rz * math.sin(i * math.pi / 12)) for i in range(24)]
    rows += [{"k": "garden", "p": _flat(p), "tone": LAWN} for p in LAWNS + [oval]]
    rows += [{"k": "setts", "p": _flat(_lane(*x)), "tone": BRICK} for x in LANES]
    for r in rows:
        r[TAG] = 1
    return rows


def _here(out):
    return any(b.get("n") == "Pałac Staszica" or b.get("name") == "Pałac Staszica"
               for b in out.get("buildings", []) + out.get("landmarks", []))


def _near(x, z):
    return -670 < x < -290 and -760 < z < -300


def _drives(out):
    """The drives inside a yard in the yard's own tone (a thoroughfare keeps its asphalt)."""
    for road in out["roads"]:
        p = road["p"]
        for _ring, tone, box in YARDS:
            if box and road["k"] == "service" and all(box[0] <= x <= box[2] and box[1] <= z <= box[3]
                                                      for x, z in zip(p[::2], p[1::2])):
                road["tone"] = tone
    for path in out["paths"]:
        p = path["p"]
        for _ring, tone, box in YARDS:
            if tone in WALKED and path["k"] == "foot" and all(box[0] <= x <= box[2] and box[1] <= z <= box[3]
                                                              for x, z in zip(p[::2], p[1::2])):
                path["tone"] = tone


def _avenue(out):
    """The gate avenue's limes at the size they have now."""
    t = out["trees3d"]
    for i in range(0, len(t) - 5, 6):
        if AVENUE[0] < t[i] < AVENUE[2] and AVENUE[1] < t[i + 1] < AVENUE[3]:
            t[i + 2:i + 5] = [max(a, b) for a, b in zip(t[i + 2:i + 5], AVENUE_TREE)]


def _plant(out, key, trees):
    """The missing crowns, before the trees that other passes keep last (powstancow_square's, deska_ground's)."""
    t, crowns = out["trees3d"], out["trees3d_crown"]
    have = [(t[i], t[i + 1]) for i in range(0, len(t) - 5, 6) if _near(t[i], t[i + 1])]
    import object_audit
    import powstancow_square
    world = object_audit.World(out)
    rows = [[x, z, h, r, round(h * 0.32, 1), 0] for x, z, h, r in trees
            if all(math.dist((x, z), c) > TREE_ROOM for c in have) and not world.on_road((x, z))
            and not world.in_building((x, z), 2.5)]
    last = {(round(x, 2), round(z, 2)) for key in (powstancow_square.TREES_KEY, "deska_trees")
            for x, z in out.get(key, [])}
    at = next((i // 6 for i in range(0, len(t), 6) if (round(t[i], 2), round(t[i + 1], 2)) in last), len(crowns))
    t[at * 6:at * 6] = [v for row in rows for v in row]
    crowns[at:at] = [100] * len(rows)
    out[key] = [[r[0], r[1]] for r in rows]


def _own(items, rows):
    """Puts this pass's rows where its old ones stood (the end on a first run): later passes append."""
    at = next((i for i, s in enumerate(items) if s.get(TAG)), len(items))
    items[:] = [s for s in items if not s.get(TAG)]
    items[at:at] = rows


def car_rows(out):
    """[x, z, yaw, paint] of each bay's car that has room beside the cars and lanes of the map."""
    import parked_thin
    from deska_ground import _boxes_meet
    from bake_osm import point_in_poly
    lanes = parked_thin.Lanes(out)
    houses = [list(zip(h["p"][::2], h["p"][1::2])) for h in out["buildings"]
              if _near(h["p"][0], h["p"][1])]
    p = out.get("parked", [])
    taken = [(p[i], p[i + 1], p[i + 2]) for i in range(0, len(p) - 3, 4)
             if _near(p[i], p[i + 1])]
    old = len(taken)
    t = out.get("trees3d", [])
    trees = [(t[i], t[i + 1]) for i in range(0, len(t) - 5, 6) if _near(t[i], t[i + 1])]
    rows = []
    number = 0
    for a, b, count, (ax, az) in BAYS:
        for i in range(count):
            number += 1
            if number % EMPTY == 4:
                continue
            f = i / (count - 1)
            x, z = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
            if (round(x, 2), round(z, 2)) in NO_BAY:
                continue
            s = -1.0 if number % 4 == 1 else 1.0
            row = [round(x, 2), round(z, 2), round(math.atan2(-ax * s, -az * s), 3), (number * 7 + number // 5) % PAINTS]
            if any(math.dist(row[:2], c[:2]) < (CLEAR if j < old else 1.9) or _boxes_meet(row[:3], c) for j, c in enumerate(taken)):
                continue
            if any(math.dist(row[:2], c) < 2.0 for c in trees) or parked_thin.in_lane(lanes, row[:3]) \
                    or any(point_in_poly(x, z, h) for h in houses):
                continue
            taken.append(tuple(row[:3]))
            rows.append(row)
    # A kerb row that would pinch the lane, or a car by a junction, goes by the city's own rule (parked_thin).
    first = len(p) // 4
    while True:
        drop = parked_thin.plan(dict(out, parked=p + [v for row in rows for v in row]))[0]
        keep = [row for i, row in enumerate(rows) if first + i not in drop]
        if len(keep) == len(rows):
            return rows
        rows = keep


def _walks(out):
    """The walks of the square: none across the orbits, the rest in the slabs' tone."""
    x0, z0, x1, z1 = WALKS
    for path in out["paths"]:
        p = path["p"]
        if path.get("k") != "foot" or not (x0 <= p[0] <= x1 and z0 <= p[1] <= z1):
            continue
        points = list(zip(p[::2], p[1::2]))
        if STATUE in points:
            for spot, line in SPOKES:
                if spot in points:
                    path["p"] = _flat(line)
        q = path["p"]
        if all(x0 <= x <= x1 and z0 <= z <= z1 for x, z in zip(q[::2], q[1::2])):
            path["tone"] = GREY


def _park(out):
    from bake_osm import point_in_poly
    from varso_lot import LOTS
    parked = out["parked"]
    rows = car_rows(out)
    at = len(parked)   # varso_lot keeps its own cars last
    while at and any(point_in_poly(parked[at - 4], parked[at - 3], poly) for poly in LOTS.values()):
        at -= 4
    parked[at:at] = [v for r in rows for v in r]
    out[CARS_KEY] = [[r[0], r[1]] for r in rows]


def apply(out):
    """Puts this pass's ground in; returns a one-line summary. A map without the place (a test fixture,
    a bake of another corner) is left as it is."""
    if not _here(out):
        return "krakowskie_ground: the place is not in this map, nothing done"
    _own(out["surfaces"], surfaces())
    _walks(out)
    _drives(out)
    for key, trees in ((TREES_KEY, TREES), (MORE_KEY, MORE_TREES)):
        if key not in out:   # like the cars: once in, they keep their place in the list
            _plant(out, key, trees)
    _avenue(out)
    if CARS_KEY not in out:   # else they stay where they are: another pass may have appended after them
        _park(out)
    out[STAMP] = VERSION
    return f"krakowskie_ground: {len(surfaces())} surfaces, {len(out[CARS_KEY])} parked cars, {len(out[TREES_KEY]) + len(out[MORE_KEY])} trees"


def check(out):
    """None when the pass is in the map and holds, else what is wrong."""
    if not _here(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if [s for s in out["surfaces"] if s.get(TAG)] != surfaces():
        return "a surface is missing, doubled or changed"
    if any(STATUE in zip(w["p"][::2], w["p"][1::2]) for w in out["paths"]):
        return "a walk crosses the orbits again"
    p = out.get("parked", [])
    have = {(round(p[i], 2), round(p[i + 1], 2)) for i in range(0, len(p) - 3, 4)}
    if any((x, z) not in have for x, z in out.get(CARS_KEY, [])):
        return "a parked car is missing"
    t = out.get("trees3d", [])
    if len(out.get("trees3d_crown", [])) * 6 != len(t):
        return "trees3d and trees3d_crown are out of step"
    have = {(round(t[i], 2), round(t[i + 1], 2)) for i in range(0, len(t) - 5, 6)}
    if any((round(x, 2), round(z, 2)) not in have for x, z in out.get(TREES_KEY, []) + out.get(MORE_KEY, [])):
        return "a tree is missing"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("krakowskie_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
