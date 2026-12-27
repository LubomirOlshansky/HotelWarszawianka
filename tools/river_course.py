#!/usr/bin/env python3
"""Bake Puchar Wisły from the city water map. Usage: python3 -I tools/river_course.py [--check]."""

import argparse
import bisect
import json
import math
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "game/data/river_race.json"
STEP = 4
# The straight frame of the water sheet and of every distance below: `along` runs down the left bank from
# Most Poniatowskiego to the Old Town, `across` from the bank towards the middle of the river.
BANK_ORIGIN = (1080, 40)
BANK_ALONG = (-1430, -1730)
BANK_START = -160
BANK_END = 2228
# The retaining wall behind the sloping beach at Bulwary. Match the model's survey.
RETAINING = [(791.45, -450.9), (652.88, -640.6), (638.6, -654.2)]
# Reviewed against landmarks/shared.gd BBC_BARGES. The ring and 1.5 m stand-off are the city's.
BBC = (
    ("Barkas", (705, -562), 42, 10),
    ("Kalmar", (592, -712), 38, 12),
    ("Zanurzenie", (470, -800), 22, 7.4),
    ("Wirek", (455, -880), 26, 8.6),
)
# landmarks/river.gd _bs_boats: bridge-side and Warsaw Mermaid hulls in their surveyed frames.
SYRENKA = (
    ("Syrenka tender", "S", 33.8, 32.6, 10, 2.5),
    ("Syrenka tent barge", "S", 33.8, 24.3, 9.8, 5.3),
    ("Syrenka small boats W83", "W", 83, 23.2, 2.9, 2.9 * .34),
    ("Syrenka small boats W101", "W", 101, 23, 2.4, 2.4 * .34),
    ("Syrenka small boats S94", "S", 94, 26, 6.4, 6.4 * .34),
    ("Syrenka small boats S93", "S", 93, 21.8, 2.6, 2.6 * .34),
    ("Syrenka small boats S-5", "S", -5, 19.5, 11, 1.2),
)
# The ships of the left bank's rebuild (summer 2026 panoramas), as world boxes: centre, axis, half length and width.
LEFT_BANK = [
    ("Red ship", "landmarks/bulwar_kopernik.gd BK_SHIP", 271.3, -1047.4, .7133, .7009, 19, 3.5),
    ("Party barge", "landmarks/bulwar_kopernik.gd BK_BARGE", 314.4, -1009.3, .7133, .7009, 18, 4),
    ("Solec barges", "landmarks/bulwar_solec.gd _build_barki_solec", 912.9, -291.9, .5592, .829, 37, 9.1),
    ("Solec pontoon", "landmarks/bulwar_solec.gd _build_barki_solec", 856.4, -362.4, .5592, .829, 11, 2.4),
]
FRAMES = {
    "S": ((656, -616.5), (.5899, .8075), (.8075, -.5899)),
    "W": ((536.45, -767.64), (.6564, .7545), (.7545, -.6564)),
}
# The racing line: metres along the bank, metres across, half widths towards the bank and the river.
# It swings between the quay and the middle of the first bridge span, so there is a bend every two or three
# seconds, and it runs between the piers at both arches and at the railway.
ROUTE = [
    (-60, 30, 9, 9), (20, 34, 9, 9), (85, 43, 9, 9), (145, 54, 9, 9), (205, 79, 9, 10),
    (262, 72, 10, 9), (326, 105, 9, 9), (388, 103, 9, 9), (430, 98, 9, 9), (478, 99, 9, 9),
    (528, 96, 9, 8), (554, 99.2, 8, 7), (578, 113, 8, 9), (610, 128, 9, 9), (662, 122, 9, 9), (734, 145, 9, 9), (788, 119, 10, 10),
    (842, 140, 9, 9), (902, 131, 9, 9), (957, 125, 10, 10), (1008, 109, 10, 9), (1060, 136, 9, 9),
    (1108, 115, 9, 9), (1152, 97, 10, 9), (1186, 92, 10, 9), (1226, 88, 10, 9), (1262, 87, 10, 9), (1318, 110, 9, 9),
    (1362, 92, 9, 9), (1418, 59, 10, 9), (1476, 82, 9, 9), (1536, 39, 10, 9), (1598, 59, 9, 9),
    (1652, 20, 10, 9), (1712, 34, 9, 9), (1770, 5, 10, 9), (1820, -0.3, 9, 9), (1862, -0.3, 9, 9),
    (1920, 13, 9, 9), (1976, -17, 10, 9), (2030, -16, 9, 9), (2080, -4, 10, 10), (2125, 0, 10, 10),
    (2170, 2, 10, 10), (2212, 2, 10, 10),
]


# What the lane is built from, by metres along the bank (offsets are metres right of the racing line).
START, FINISH = 42, 2094
# Hulls and pier noses that the old race's pier list misses: along, across and radius, as world points.
PIERS = []
# Ramps: along, offset, width, length, height of the lip.
RAMPS = [(104, 0, 7, 11, 1.5), (492, -1, 7, 11, 1.9), (786, -1, 8, 13, 2.5), (1136, 0, 7, 11, 1.7),
         (1196, 0, 7, 12, 2.1), (1361, -4, 5, 9, 1.3), (1800, 0, 7, 12, 1.9), (2004, 0, 8, 13, 2.6)]
# Trains of big waves: from, to, height, length, speed towards the boats.
SWELLS = [(392, 470, .62, 23, 3.0), (862, 938, .75, 27, 3.4), (1222, 1290, .66, 24, 3.0), (1822, 1886, .85, 29, 3.6)]
# Golden sprats to collect: first one along, offset, metres to the next, how many, height of the arc.
SPRATS = [(62, 0, 5, 4, 0), (108, 0, 6, 6, 2.6), (226, -4, 7, 5, 0), (292, 4, 7, 5, 0), (352, -5, 7, 5, 0),
          (498, -1, 6, 6, 3.0), (586, 4, 7, 6, 0), (648, -5, 7, 5, 0), (704, 4, 7, 5, 0), (793, -1, 6, 7, 3.8),
          (880, 0, 7, 5, 0), (990, -5, 7, 5, 0), (1046, 5, 7, 5, 0), (1142, 1, 6, 5, 2.7), (1202, 0, 6, 6, 3.3),
          (1304, 5, 7, 5, 0), (1366, -4, 5, 4, 1.5), (1392, -5, 7, 6, 0), (1460, 5, 7, 5, 0), (1520, -5, 7, 5, 0), (1582, 5, 7, 5, 0),
          (1636, -5, 7, 5, 0), (1696, 5, 7, 5, 0), (1806, 0, 6, 6, 3.0), (1906, 5, 7, 5, 0), (1960, -5, 7, 5, 0),
          (2011, 0, 6, 7, 4.0)]
# Inflatable flamingos that throw a boat back.
BUMPERS = [(248, 5), (344, -2), (616, -4), (690, 6), (844, 0), (1008, 6), (1088, 0), (1330, -5), (1440, 0),
           (1500, 6), (1556, 0), (1616, -6), (1674, 6), (1740, 0), (1932, 6), (1950, -4)]
# Boars swimming across.
BOARS = [446, 1284, 1760]
GATES = [("arch", 42, "START"), ("sprat", 930, "PASZCZA"), ("sprat", 1262, "PASZCZA"), ("arch", 2094, "META")]
# Things that float beside the lane: kind, along, across, lean against the bank's line.
SETS = [("grill", 318, 130, 0), ("wedding", 470, 118, 0), ("sauna", 1058, 116, 0), ("ferry", 846, 163, 0),
        ("fireboat", 1240, 112, 0), ("dj", 1474, 63, 0), ("kebab", 1598, 38, 0), ("wedding", 1712, 58, 0),
        ("sauna", 1920, -8, 0), ("dj", 2036, 12, 0)]
# The audience afloat: small craft just outside the lane, in knots of three with a gap. How far outside the rollers
# they lie, the metres between two of a knot and to the next knot, and how many kinds there are.
FANS_OUT, FANS_NEAR, FANS_NEXT, FAN_KINDS = 3.3, 7, 27, 7
BRIDGES = [(178, 232), (528, 562), (944, 972), (1690, 1702), (2100, 2134)]


def sub(a, b):
    return (a[0] - b[0], a[1] - b[1])


def add(a, b, scale=1):
    return (a[0] + b[0] * scale, a[1] + b[1] * scale)


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1]


def unit(a):
    length = math.hypot(*a)
    return (a[0] / length, a[1] / length)


def right(a):
    return (-a[1], a[0])


def points(flat):
    return list(zip(flat[::2], flat[1::2]))


def inside(p, ring):
    x, z = p
    return sum((a[1] > z) != (b[1] > z) and
               x < a[0] + (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1])
               for a, b in zip(ring, ring[1:] + ring[:1])) % 2


class Water:
    def __init__(self):
        self.raw = (ROOT / "game/map/water.bin").read_bytes()
        self.w, self.h, self.x, self.z, self.pixel = struct.unpack_from("<IIfff", self.raw)

    def wet(self, p):
        x = math.floor((p[0] - self.x) / self.pixel)
        z = math.floor((p[1] - self.z) / self.pixel)
        return (0 <= x < self.w and 0 <= z < self.h and
                self.raw[20 + 4 * (x + self.w * z)] != 0)


def box(name, source, centre, axis, hu, hv):
    return [name, source, *centre, *axis, hu, hv]


def hulls(city):
    ring = points(max((a["p"] for a in city["areas"] if a["k"] == "water"), key=len))
    result = []
    for name, at, length, width in BBC:
        i = min(range(len(ring)), key=lambda k: math.dist(ring[k], at))
        ends = []
        for step in (-1, 1):
            j, distance = i, 0
            while distance < 20:
                k = (j + step) % len(ring)
                distance += math.dist(ring[j], ring[k])
                j = k
            ends.append(ring[j])
        axis = unit(sub(ends[1], ends[0]))
        shore = add(ends[0], axis, dot(sub(at, ends[0]), axis))
        across = right(axis)
        sign = 1 if inside(add(shore, across, 4), ring) else -1
        centre = add(shore, across, sign * (1.5 + width / 2))
        result.append(box(name, "landmarks/shared.gd BBC_BARGES", centre, axis, length / 2, width / 2))
    ring = points(next(row["p"] for row in city["buildings"] if row.get("name") == "Kaskada" and row.get("kind") == "boat"))
    # The rectangular envelope of landmarks/river.gd's rounded hull (_barge_frame).
    candidates = []
    for a, b in zip(ring, ring[1:] + ring[:1]):
        if math.dist(a, b) < .5:
            continue
        u = unit(sub(b, a))
        v = right(u)
        ux = [dot(p, u) for p in ring]
        vx = [dot(p, v) for p in ring]
        hu, hv = (max(ux) - min(ux)) / 2, (max(vx) - min(vx)) / 2
        centre = add(add((0, 0), u, min(ux) + hu), v, min(vx) + hv)
        candidates.append((hu * hv, box("Kaskadka", "centrum.json Kaskada / landmarks/river.gd BARGE_STYLE", centre, u, hu, hv)))
    result.append(min(candidates)[1])
    # The water station's landing stage (landmarks/river.gd _build_dworzec_wodny) is mapped as a
    # building, but its deck stands in the river beside the lane, so the water must stay under it.
    ring = points(next(row["p"] for row in city["buildings"] if row.get("name") == "Dworzec Wodny"))
    u = unit(sub(ring[0], ring[-1]))
    v = right(u)
    ux = [dot(p, u) for p in ring]
    vx = [dot(p, v) for p in ring]
    hu, hv = (max(ux) - min(ux)) / 2, (max(vx) - min(vx)) / 2
    centre = add(add((0, 0), u, min(ux) + hu), v, min(vx) + hv)
    result.append(box("Dworzec Wodny", "centrum.json building / landmarks/river.gd", centre, u, hu, hv))
    for name, key, along, across, hu, hv in SYRENKA:
        origin, u, v = FRAMES[key]
        result.append(box(name, "landmarks/river.gd _bs_boats", add(add(origin, u, along), v, across), u, hu, hv))
    return result + [box(name, source, (x, z), (ux, uz), hu, hv) for name, source, x, z, ux, uz, hu, hv in LEFT_BANK]


def box_distance(p, hull):
    _, _, x, z, ux, uz, hu, hv = hull
    off = sub(p, (x, z))
    u = abs(dot(off, (ux, uz))) - hu
    v = abs(dot(off, (-uz, ux))) - hv
    return math.hypot(max(0, u), max(0, v)) + min(0, max(u, v))


def leg(nodes, first, last):
    tangent = [first]
    tangent.extend(unit(sub(nodes[i + 1], nodes[i - 1])) for i in range(1, len(nodes) - 1))
    tangent.append(last)
    result = [nodes[0]]
    for i, (a, b) in enumerate(zip(nodes, nodes[1:])):
        reach = math.dist(a, b)
        for j in range(1, 65):
            t = j / 64
            p = add((0, 0), a, (1 + 2 * t) * (1 - t)**2)
            p = add(p, b, t * t * (3 - 2 * t))
            p = add(p, tangent[i], reach * t * (1 - t)**2)
            result.append(add(p, tangent[i + 1], reach * t * t * (t - 1)))
    return result


def chain(path):
    length = [0.]
    for a, b in zip(path, path[1:]):
        length.append(length[-1] + math.dist(a, b))
    return length


def point_at(path, distance, metres):
    i = max(1, bisect.bisect_left(distance, metres))
    t = (metres - distance[i - 1]) / (distance[i] - distance[i - 1])
    return add(path[i - 1], sub(path[i], path[i - 1]), t)


def river_banks(city):
    """Trace the two outer banks from the mapped polygon, including beneath bridge decks."""
    along = unit(BANK_ALONG)
    across = right(along)

    def local(p):
        delta = sub(p, BANK_ORIGIN)
        return dot(delta, along), dot(delta, across)

    raw = max((a["p"] for a in city["areas"] if a["k"] == "water"), key=len)
    ring = [local(p) for p in points(raw)]
    retaining = [local(p) for p in RETAINING]
    left, right_bank = [], []
    for s in range(BANK_START, BANK_END + 1, STEP):
        hits = [y + (v - y) * (s - x) / (u - x)
                for (x, y), (u, v) in zip(ring, ring[1:] + ring[:1])
                if x <= s < u or u <= s < x]
        if len(hits) < 2:
            raise ValueError(f"missing Vistula bank profile at {s} m")
        wall = min(hits)
        first, last = retaining[0][0], retaining[-1][0]
        if first <= s <= last:
            (x, y), (u, v) = retaining[1:] if s > retaining[1][0] else retaining[:2]
            surveyed = y + (v - y) * (s - x) / (u - x) + .19
            wall = wall + (surveyed - wall) * min(1, (s - first) / 12, (last - s) / 12)
        if not -128.0 < wall < max(hits):
            raise ValueError(f"Vistula bank profile is outside the texture range at {s} m")
        origin = add(BANK_ORIGIN, along, s)
        left.append(add(origin, across, wall))
        # Inner intersections are islands and harbour arms. Their geometry covers the sheet.
        right_bank.append(add(origin, across, min(max(hits), 505.0)))
    return left, right_bank


def shared(row, at):
    """Linear blend of a table's columns at a distance along the bank."""
    i = max(1, min(len(row) - 1, bisect.bisect([r[0] for r in row], at)))
    a, b = row[i - 1], row[i]
    t = max(0.0, min(1.0, (at - a[0]) / (b[0] - a[0])))
    return [u + (v - u) * t for u, v in zip(a, b)]


def racing_line(world):
    """The route's nodes as a smooth line: a spline, then the corners rounded at two metres a point."""
    nodes = [world(row[0], row[1]) for row in ROUTE]
    raw = leg(nodes, unit(sub(nodes[1], nodes[0])), unit(sub(nodes[-1], nodes[-2])))
    distance = chain(raw)
    count = int(distance[-1] / 2)
    path = [point_at(raw, distance, max(.001, i * 2.0)) for i in range(count)]
    for _ in range(40):
        path = [path[0]] + [add(add((0, 0), add(a, c), .25), b, .5)
                            for a, b, c in zip(path, path[1:], path[2:])] + [path[-1]]
    return path


def bake():
    water = Water()
    city = json.loads((ROOT / "game/map/centrum.json").read_text())
    moored = hulls(city)
    left_edge, right_edge = river_banks(city)
    old = json.loads((ROOT / "game/data/boat_race.json").read_text())
    along = unit(BANK_ALONG)
    across = right(along)

    def local(p):
        delta = sub(p, BANK_ORIGIN)
        return dot(delta, along), dot(delta, across)

    def world(row, off):
        return add(add(BANK_ORIGIN, along, row), across, off)

    piers = [p for p in old["piers"] if -80 < local(p)[0] < 2300 and local(p)[1] < 200] + PIERS
    path = racing_line(world)
    distance = chain(path)
    length = math.floor(distance[-1] / STEP - 1) * STEP

    def sample(s):
        return point_at(path, distance, min(max(s, .001), length + 3))

    def heading(s):
        return unit(sub(sample(s + .6), sample(max(.001, s - .6))))

    rows = [local(sample(s))[0] for s in range(0, length + 1)]

    def lane(row):
        """Course distance beside a distance along the bank."""
        return bisect.bisect(rows, row)

    walls = [local(p)[1] for p in left_edge]
    line = []
    for s in range(0, length + 1, STEP):
        p, forward = sample(s), heading(s)
        side = right(forward)
        row = local(p)[0]
        _, _, left, right_width = shared(ROUTE, row)
        wall = 0
        for n in range(4, int(left * 4) + 1):
            edge = add(p, side, -n * .25)
            index = (local(edge)[0] - BANK_START) / STEP
            bank = walls[math.floor(index)]
            if local(edge)[1] < bank + 1.7 or any(box_distance(edge, h) < 1.0 for h in moored):
                left, wall = n * .25, 1
                break
        line.append([*p, left, right_width, wall])
    # The lane narrows and widens by at most a metre in every four.
    for _ in range(3):
        for i in list(range(1, len(line))) + list(range(len(line) - 2, -1, -1)):
            for k in (2, 3):
                near = [line[j][k] for j in (i - 1, i + 1) if 0 <= j < len(line)]
                line[i][k] = min(line[i][k], *(w + 1.0 for w in near))

    for i, p in enumerate(line):
        if min(p[2], p[3]) < 5.5:
            raise ValueError(f"the lane is only {p[2]:.1f} + {p[3]:.1f} m wide at {i * STEP} m, {local(p)}")
        for off in (-p[2] + 1.5, 0, p[3] - 1.5):
            at = add(p, right(heading(i * STEP)), off)
            if not water.wet(at):
                raise ValueError(f"land in the lane at {i * STEP} m: {at}")
            for x, z, radius in piers:
                if math.dist(at, (x, z)) < radius + 1.0:
                    raise ValueError(f"pier in the lane at {i * STEP} m, {local(at)}: {(x, z)}")
            for hull in moored:
                if box_distance(at, hull) < .4:
                    raise ValueError(f"{hull[0]} in the lane at {i * STEP} m, {local(at)}")

    def fans():
        """[kind, course metre, x, z, how it is turned]: only where the water is open all round."""
        result = []
        for side, first in ((-1, 150), (1, 166)):
            s, n = first, 0
            while s < length - 60:
                p, forward = sample(s), heading(s)
                off = side * (line[s // STEP][2 if side < 0 else 3] + FANS_OUT)
                at = add(p, right(forward), off)
                index = int((local(at)[0] - BANK_START) / STEP)
                free = (water.wet(at) and local(at)[1] > walls[index] + 3.4
                        and all(box_distance(at, h) > 3.2 for h in moored)
                        and all(math.dist(at, pier[:2]) > pier[2] + 3.0 for pier in piers)
                        and all(math.dist(at, world(row[1], row[2])) > 12 for row in SETS)
                        and all(math.dist(at, (q[0], q[1])) > q[2 if side < 0 else 3] + 2.2 for q in line))
                if free:
                    result.append([(n * 3 + (side > 0)) % FAN_KINDS, s, *at, round(math.sin(n * 2.4) * .7, 3)])
                n += 1
                s += FANS_NEAR if n % 3 else FANS_NEXT
        return result

    def placed(row, off):
        s = lane(row)
        forward = heading(s)
        return [s, off, *add(sample(s), right(forward), off), *forward]

    data = {"length": float(length), "step": STEP, "start": lane(START), "finish": lane(FINISH),
            "line": line, "piers": piers, "hulls": moored,
            "bank_frame": [*BANK_ORIGIN, *along, BANK_START, STEP],
            "left_edge": left_edge, "right_edge": right_edge,
            "ramps": [[*placed(row, off), width, long, high] for row, off, width, long, high in RAMPS],
            "swells": [[lane(first), lane(last), *add(sample(lane(first)), sub(sample(lane(last)), sample(lane(first))), .5),
                        *unit(sub(sample(lane(last)), sample(lane(first)))), high, long, speed]
                       for first, last, high, long, speed in SWELLS],
            "sprats": [[lane(row), off, step, count, lift] for row, off, step, count, lift in SPRATS],
            "bumpers": [placed(row, off) for row, off in BUMPERS],
            "boars": [placed(row, 0) for row in BOARS],
            "gates": [[kind, *placed(row, 0), word] for kind, row, word in GATES],
            "sets": [[kind, *placed(row, 0)[:1], *world(row, off), *unit(sub(world(row + 4, off + 4 * lean), world(row, off)))]
                     for kind, row, off, lean in SETS],
            "fans": fans(),
            "bridges": [[lane(a), lane(b)] for a, b in BRIDGES],
            "grid": [[0, 5], [-9, -5], [-13, 1], [-22, -2]]}
    # Two ramps close together: the first one throws towards the second, not towards the quay.
    for a, b in zip(data["ramps"], data["ramps"][1:]):
        if b[0] - a[0] < 90:
            a[4:6] = unit(sub(b[2:4], a[2:4]))
    for name in ("ramps", "gates"):
        for row in data[name]:
            s = row[0] if name == "ramps" else row[1]
            if not 0 < s < length:
                raise ValueError(f"{name} beyond the course: {row}")
    return data


def encoded(data):
    def rounded(value):
        return round(value, 4) if isinstance(value, float) else value
    rows = []
    for key, value in data.items():
        if isinstance(value, list):
            values = (json.dumps([rounded(x) for x in row] if isinstance(row, (list, tuple)) else rounded(row),
                                 ensure_ascii=False) for row in value)
            value_text = "[\n    " + ",\n    ".join(values) + "\n  ]"
        else:
            value_text = json.dumps(rounded(value))
        rows.append(f'  "{key}": {value_text}')
    return "{\n" + ",\n".join(rows) + "\n}\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="validate geometry and compare the generated file")
    args = parser.parse_args()
    try:
        data = bake()
        source = encoded(data)
        if args.check:
            if OUTPUT.read_text() != source:
                raise ValueError("game/data/river_race.json is stale")
        else:
            OUTPUT.write_text(source)
    except (ValueError, OSError) as error:
        parser.exit(1, f"river_course: {error}\n")
    print(f"river_course: OK, {data['length']:.1f} m, {len(data['line'])} samples")


if __name__ == "__main__":
    main()
