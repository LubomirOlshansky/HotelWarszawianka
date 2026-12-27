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
BANK_ORIGIN = (795, -444)
BANK_ALONG = (-.657, -.754)
BANK_START = -420
BANK_END = 1300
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
)
FRAMES = {
    "S": ((656, -616.5), (.5899, .8075), (.8075, -.5899)),
    "W": ((536.45, -767.64), (.6564, .7545), (.7545, -.6564)),
}
# Scratch survey in build/codex/river/cps.py, refined against the hulls and pier groups.
QUAY = [
    (793.1, -502.1), (768.5, -535.4), (738.2, -580.9), (713.7, -629.6),
    (669.9, -670.3), (638.7, -703.5), (614.9, -740.4), (607, -763),
    (600, -790), (577, -809), (520.6, -833.1), (490.4, -866.5),
    (457.6, -897.1), (433.2, -936.6), (392.7, -951.3), (367.7, -980.2),
]
OPEN = [
    (385.8, -1040.6), (430.7, -1014.8), (484.2, -987.6), (522.4, -931.5),
    (565.5, -893.6), (601.6, -851.4), (629, -823), (664.7, -783.3),
    (711.9, -752.6), (733.7, -695.9), (780.3, -658.4), (798.8, -596.1),
    (821.5, -552.9), (858, -511),
]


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
    return result


def box_distance(p, hull):
    _, _, x, z, ux, uz, hu, hv = hull
    off = sub(p, (x, z))
    u = abs(dot(off, (ux, uz))) - hu
    v = abs(dot(off, (-uz, ux))) - hv
    return math.hypot(max(0, u), max(0, v)) + min(0, max(u, v))


def arc(centre, start, radius):
    angle = math.atan2(start[1], start[0])
    return [add(centre, (math.cos(angle + math.pi * i / 128),
                         math.sin(angle + math.pi * i / 128)), radius) for i in range(129)]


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


def swell(s, start, end):
    return math.sin(math.pi * (s - start) / (end - start))**2 if start < s < end else 0.0


def shape_legs(quay, open_water):
    # Leave both ends tangent to the surveyed hairpins. Distances here refer to the
    # unshifted survey, before rebuilding the arc-length chain.
    for path, base, bends in (
        (quay, 0.0, [(606, 696, -13), (730, 783, -6)]),
        (open_water, chain(quay)[-1] + math.pi * 24, [(982, 1174, -8), (1320, 1550, 8)]),
    ):
        distances = chain(path)
        original = path[:]
        for i in range(1, len(path) - 1):
            s = base + distances[i]
            offset = sum(amount * swell(s, start, end) for start, end, amount in bends)
            side = right(unit(sub(original[i + 1], original[i - 1])))
            path[i] = add(original[i], side, offset)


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
        if 0 <= s <= 260:
            (x, y), (u, v) = retaining[1:] if s > 242 else retaining[:2]
            surveyed = y + (v - y) * (s - x) / (u - x) + .19
            wall = wall + (surveyed - wall) * min(1, s / 12, (264 - s) / 12)
        if not -128.0 < wall < max(hits) < 512.0:
            raise ValueError(f"Vistula bank profile is outside the texture range at {s} m")
        origin = add(BANK_ORIGIN, along, s)
        left.append(add(origin, across, wall))
        # Inner intersections are islands and harbour arms. Their geometry covers the sheet.
        right_bank.append(add(origin, across, max(hits)))
    return left, right_bank


def bake():
    water = Water()
    city = json.loads((ROOT / "game/map/centrum.json").read_text())
    moored = hulls(city)
    left_edge, right_edge = river_banks(city)
    old = json.loads((ROOT / "game/data/boat_race.json").read_text())
    piers = [p for p in old["piers"] if 500 < p[0] < 930 and -900 < p[1] < -420]
    rail = arc((848.4, -472.2), unit((.62, -.78)), 20)
    sprat = arc((356.94, -1039.46), unit((-.78, .62)), 24)
    quay = leg([rail[-1], *QUAY, sprat[0]], unit(sub(rail[-1], rail[-2])), unit(sub(sprat[1], sprat[0])))
    open_water = leg([sprat[-1], *OPEN, rail[0]], unit(sub(sprat[-1], sprat[-2])), unit(sub(rail[1], rail[0])))
    shape_legs(quay, open_water)
    path = quay + sprat[1:] + open_water[1:] + rail[1:]
    distance = chain(path)
    length = distance[-1]
    left_turn, right_turn = distance[len(quay) - 1], distance[len(path) - len(rail)]

    def sample(s):
        return point_at(path, distance, s % length)

    def heading(s):
        return unit(sub(sample(s + .35), sample(s - .35)))

    bank_along = unit(BANK_ALONG)
    bank_across = right(bank_along)
    bank_cuts = [(dot(sub(a, BANK_ORIGIN), bank_across), dot(sub(b, BANK_ORIGIN), bank_across))
                 for a, b in zip(left_edge, right_edge)]

    def bank_at(p):
        relative = sub(p, BANK_ORIGIN)
        row = (dot(relative, bank_along) - BANK_START) / STEP
        index = math.floor(row)
        if not 0 <= index < len(bank_cuts) - 1:
            raise ValueError(f"course point beyond the water sheet at {p}")
        west, east = add(bank_cuts[index], sub(bank_cuts[index + 1], bank_cuts[index]), row - index)
        return dot(relative, bank_across) - west, east - dot(relative, bank_across)

    # These are the actual baked chords followed by the game. Sample at half a metre to inspect
    # them as well as the analytic path, including the short seam at the lap line.
    marks = list(range(0, math.ceil(length), STEP))
    line = []
    for s in marks:
        p = sample(s)
        forward = heading(s)
        side = right(forward)
        left, right_width = 14.0, 15.0
        landward = 24 < s < left_turn
        if landward:
            # Trace the quay and the moored hulls, stopping on the water side of the first face.
            for n in range(1, 69):
                edge = add(p, side, -n * .5)
                if not water.wet(edge) or any(box_distance(edge, h) < .6 for h in moored):
                    left = min(22.0, n * .5 - 1.0)
                    break
            # Keep the second bridge pier inside the fork and allow space for the right span.
            if 380 < s < 480:
                left += 21 * math.sin(math.pi * (s - 380) / 100)**2
            if 285 < s < 404:
                right_width += 9 * min(1.0, (s - 285) / 36, (404 - s) / 26)**2
            close = max(swell(s, 606, 680), swell(s, 724, 777))
            along_wall = max(0.0, min(1.0, (s - 601) / 16.0, (778 - s) / 27.0))
            survey = dot(sub(p, BANK_ORIGIN), bank_along)
            raised = max(swell(survey, 246, 273), swell(survey, 589, 620), swell(survey, 674, 729))
            stand_off = 5.0 + 1.35 * min(1.0, raised * 1.9)
            if close > 0:
                # At the two open reaches, widen towards the wall up to the five-metre stand-off.
                # A mapped hull always takes precedence over that target.
                edge = left
                for n in range(1, 57):
                    probe = add(p, side, -n * .5)
                    if (bank_at(probe)[0] < stand_off or not water.wet(probe)
                            or any(box_distance(probe, h) < 1.2 for h in moored)):
                        edge = n * .5 - .5
                        break
                left += (edge - left) * min(1.0, close * 3.0)
            clearance = max(5.0 * along_wall, stand_off if raised > 0.01 else 0.0)
            while clearance > 0 and bank_at(add(p, side, -left))[0] < clearance:
                left -= .1
            # The city tenders off Kalmar sit just outside this boom. Leave room for
            # their cabin sides and the plank even where the boom pieces span a bend.
            left -= 2.0 * max(0.0, min(1.0, (s - 304) / 16, (376 - s) / 16))
        elif left_turn + 85 < s < right_turn - 36:
            left, right_width = 15.0, 17.0
            neck = max(swell(s, 990, 1090), swell(s, 1362, 1458))
            neck = min(neck * 1.1, 1.0)
            left -= 4.0 * neck
            right_width -= 6.0 * neck
        # Keep the outside float inside the row of short pier noses before the railway.
        right_width -= 6.0 * min(1.0, swell(s, right_turn - 63, right_turn + 11) * 1.9)
        line.append([*p, left, right_width, int(landward)])

    # Limit width change in both directions. The quay envelope is conservative across its corners.
    for _ in range(2):
        for i in range(len(line)):
            for j in (i, -i - 1):
                row = line[j]
                for k in (2, 3):
                    row[k] = min(row[k], line[(j - 1) % len(line)][k] + 1.5,
                                 line[(j + 1) % len(line)][k] + 1.5)
    def placement(kind, s, offset):
        forward = heading(s)
        return [kind, s, *add(sample(s), right(forward), offset), *forward]

    def nearest(p, start, end):
        return min(range(start, end), key=lambda s: math.dist(sample(s), p))

    fork = nearest((581, -788), 300, 580)
    tram = nearest((612, -724), 280, fork)
    # Features use the same frames for props, approach markers and simulation gates.
    props = [
        ["sprat", left_turn + 37.7, 356.94, -1039.46, *heading(left_turn + 37.7)],
        placement("water_tram", tram, 9),
        placement("pontoon", fork, -31),
        placement("jetty", 593, 0),
        placement("dredger", 940, 34),
        placement("sandbank", 1258, 17),
        placement("start_pontoon", 23, 19),
    ]
    obstacles = [["water_tram", 12, 3], ["pontoon", 9, 2.5], ["sandbank", 12, 2.5]]
    prop_boxes = [box(kind, "Puchar Wisły race fixture", tuple(prop[2:4]), tuple(prop[4:6]), hu, hv)
                  for kind, hu, hv in obstacles for prop in props if prop[0] == kind]
    for i, p in enumerate(line):
        q = line[(i + 1) % len(line)]
        for j in range(9):
            at = add(p, sub(q, p), j / 8)
            if not water.wet(at):
                raise ValueError(f"land on centreline at {i * STEP + j / 2:g} m: {at}")
            if min(bank_at(at)) <= 0:
                raise ValueError(f"centreline crosses the water sheet's bank at {at}")
            for x, z, radius in piers:
                if math.dist(at, (x, z)) <= radius + 1.5:
                    raise ValueError(f"pier at {i * STEP + j / 2:g} m: {at}, {(x, z)}")
            for hull in moored + prop_boxes:
                if box_distance(at, hull) <= 1.5:
                    raise ValueError(f"{hull[0]} at {i * STEP + j / 2:g} m: {at}")

    gaps = [["tram", tram, 0, 11], ["fork", fork, -23, 12], ["sand", 1258, 8.5, 8]]
    crests = [[*sample(s), *heading(s)] for s in (916, 939, 962)]
    boards = [["right", left_turn - 105], ["right", left_turn - 63],
              ["right", right_turn - 105], ["right", right_turn - 63], ["fork", fork - 105],
              ["fork", tram - 65], ["left", 545], ["fork", 1165]]
    # These intervals are observable steering decisions: changes of line, approach to a marked
    # feature, and the two braking zones. The guard measures the time between them.
    decisions = [35, 115, 208, tram - 65, tram, fork - 105, fork, 545, 593, 685, left_turn - 45,
                 916, 962, 1070, 1165, 1258, 1320, 1430, right_turn - 105, right_turn - 30, right_turn + 25]
    return {"length": length, "step": STEP, "line": line, "piers": piers, "hulls": moored,
            "bank_frame": [*BANK_ORIGIN, *unit(BANK_ALONG), BANK_START, STEP],
            "left_edge": left_edge, "right_edge": right_edge,
            "props": props, "gaps": gaps, "crests": crests, "boards": boards, "decisions": sorted(decisions),
            "arches": [[0, "START / META", "#d64928"], [860, "GAZ DO DNA", "#146379"],
                       [1390, "RYBY PATRZĄ", "#ba8021"]],
            "obstacles": obstacles,
            "hairpins": [[left_turn, left_turn + math.pi * 24, 24], [right_turn, length, 20]],
            "bridges": [[fork - 14, fork + 14], [1180, 1215], [right_turn - 10, length]],
            "low_boom": [[410, 455], [1170, 1240]],
            "grid": [[0, 0], [-7, 5], [-10, -4], [-17, 5]]}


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
