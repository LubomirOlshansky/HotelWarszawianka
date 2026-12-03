"""Lay Warszawa Centralna's asphalt, granite, parking paint and lamps on the baked map.

    python3 -I tools/centralna_ground.py [MAP_DIR] [--check]

MAP_DIR defaults to game/map. Apply once to centrum.json, or use --check to
verify the stamped features without writing. bake_osm calls apply on its final
data. The pass uses the baked hall, walls, paving, parking rows and bus islands.
Rebake the light maps and sectors after applying it.
"""
import argparse
import json
import math
from pathlib import Path
import re
import sys
import tempfile

TOOLS = Path(__file__).resolve().parent
ROOT = TOOLS.parent
sys.path.insert(0, str(TOOLS))
from bake_osm import point_in_poly
from bake_roads import POLE_CLEAR
from check_streets import pole_tests

STAMP = "centralna_ground"
VERSION = 3
STRIP = 6.0
KERB_STEP = 0.5
# A point under the hall: the trackless railway land round the station (OSM landuse=railway
# over the tunnel) is gravel there; the real ground is paving (F, 2026-12-03, "not integrated").
HALL_LAND = (-1440.0, 580.0)
# The station apron's own greys (Astra + Opus consilium on F's aerial, 2026-12-03): the real
# forecourt's worn asphalt sits only ~35 brightness levels under its concrete, ours was ~215.
STATION_PAVE = "#b0aeac"
LOT_ASPHALT = "#8a8783"
LOT_AISLE = "#7f7c79"
MOSTLY = 0.7
BAY_WIDTH = 2.5
BAY_DEPTH = 4.5


def pairs(flat):
    return list(zip(flat[::2], flat[1::2]))


def feature(data, key, anchors, **tags):
    """Select by geographic anchors instead of list offsets that change on rebake."""
    matches = []
    for item in data[key]:
        if not all(item.get(k) == v for k, v in tags.items()):
            continue
        points = pairs(item["p"])
        if all(any(math.dist(anchor, p) < 0.8 for p in points) for anchor in anchors):
            matches.append(points)
    if len(matches) != 1:
        raise ValueError(f"{key} near {anchors}: expected one outline, found {len(matches)}")
    return matches[0]


class StationFrame:
    """Metres along the roof's long edge and perpendicular to it, positive south."""

    def __init__(self, roof):
        self.origin = (-1420.0, 600.0)
        a, b = max(zip(roof, roof[1:] + roof[:1]), key=lambda ab: math.dist(*ab))
        a, b = sorted((a, b))
        length = math.dist(a, b)
        self.cos = (b[0] - a[0]) / length
        self.sin = (b[1] - a[1]) / length

    def local(self, p):
        x, z = p[0] - self.origin[0], p[1] - self.origin[1]
        return (x * self.cos + z * self.sin, -x * self.sin + z * self.cos)

    def world(self, p):
        s, t = p
        x, z = self.origin
        return (round(x + s * self.cos - t * self.sin, 3),
                round(z + s * self.sin + t * self.cos, 3))

    def flat(self, ring):
        return [v for point in ring for v in self.world(point)]


def rect(s0, t0, s1, t1):
    return [(s0, t0), (s1, t0), (s1, t1), (s0, t1)]


def section(ring, s):
    """Intersections of a line perpendicular to the station with the outline."""
    return sorted(a[1] + (s - a[0]) * (b[1] - a[1]) / (b[0] - a[0])
                  for a, b in zip(ring, ring[1:] + ring[:1]) if (a[0] > s) != (b[0] > s))


def face(hall, north):
    extreme = (min if north else max)(t for _, t in hall)
    edge = [(s, t) for s, t in hall if abs(t - extreme) < (1.3 if north else 0.5)]
    return min(s for s, _ in edge), max(s for s, _ in edge), sum(t for _, t in edge) / len(edge)


def east_aisles(paving, frame):
    # The mapped paving wraps round the lot. Follow the entire inside kerb from
    # its south-east corner, through the north end, to the rounded south-west tip.
    start = nearest(paving, (-1309.0, 573.4))
    end = nearest(paving, (-1333.5, 566.2))
    count = (end - start) % len(paving) + 1
    edge = [frame.local(paving[(start + i) % len(paving)]) for i in range(count)]
    # The rounded nose protrudes into the head bay. Join its southern tip
    # directly to the inside kerb and retain the rest of the pedestrian ring.
    tip = nearest(paving, (-1331.9, 570.7))
    edge.append(frame.local(paving[tip]))
    count = (end - tip) % len(paving) + 1
    trimmed = [paving[(tip + i) % len(paving)] for i in range(count)]
    # The entry has no enclosing kerb. Close along the far edge of the loop's
    # southern aisle, with room for the rank's head bay by the west kerb.
    return edge + [(edge[-1][0], edge[0][1] - 0.3)], trimmed


def nearest(points, anchor):
    return min(range(len(points)), key=lambda i: math.dist(points[i], anchor))


def ranks(frame):
    """Use the same head, direction, spacing and count as the visible taxis."""
    source = (ROOT / "game/scripts/centralna_taxis.gd").read_text(encoding="utf-8")
    spacing = float(re.search(r"const TAXI_SPACING := ([\d.]+)", source)[1])
    for name in ("SOUTH", "EAST"):
        head = re.search(rf"const {name}_HEAD := Vector2\(([-\d.]+), ([-\d.]+)\)", source)
        yaw = math.radians(float(re.search(rf"const {name}_YAW := deg_to_rad\(([-\d.]+)\)", source)[1]))
        n = int(re.search(rf"_rank\(taxis, {name}_HEAD, {name}_YAW, (\d+)\)", source)[1])
        x, z = map(float, head.groups())
        along = math.sin(yaw), math.cos(yaw)
        side = along[1], -along[0]

        def at(distance, across=0.0):
            return frame.local((x + along[0] * distance + side[0] * across,
                                z + along[1] * distance + side[1] * across))

        edges = [-3.25] + [(i + 0.5) * spacing for i in range(n)]
        left = [at(d, -BAY_WIDTH / 2) for d in edges]
        right = [at(d, BAY_WIDTH / 2) for d in edges]
        paint = [*zip(left, right), (left[0], left[-1]), (right[0], right[-1])]
        px, pz = frame.world(at(-2.66))
        yield paint, left + right[::-1], {"k": "taxi", "x": px, "z": pz, "d": [-along[0], -along[1]]}


def bay_row(points, transpose=False, reach=0.0):
    """Bay lines in phase with the parked cars, `reach` m on past the row's ends: the real lot is
    painted along its whole frontage, not only under the cars (consilium, 2026-12-03)."""
    along, across = zip(*((t, s) if transpose else (s, t) for s, t in points))
    extra = round(reach / BAY_WIDTH)
    count = round((max(along) - min(along)) / BAY_WIDTH) + 1 + 2 * extra
    phase = sum(a - round((a - min(along)) / BAY_WIDTH) * BAY_WIDTH for a in along) / len(along)
    middle = sum(across) / len(across)
    for i in range(count + 1):
        a = phase + (i - 0.5 - extra) * BAY_WIDTH
        ends = [(a, middle - BAY_DEPTH / 2), (a, middle + BAY_DEPTH / 2)]
        yield [(t, s) for s, t in ends] if transpose else ends


def local_cars(data, frame, s0, t0, s1, t1):
    cars = [frame.local(p) for p in zip(data["parked"][::4], data["parked"][1::4])]
    return [p for p in cars if s0 < p[0] < s1 and t0 < p[1] < t1]


def stations(lo, hi, spacing):
    count = max(1, round((hi - lo) / spacing))
    return [(lo + hi) / 2 + (i - (count - 1) / 2) * spacing for i in range(count)]


def plan(data):
    roof = feature(data, "buildings", [(-1496.2, 554.0), (-1343.2, 591.7)], kind="roof")
    frame = StationFrame(roof)
    hall = feature(data, "buildings", [(-1461.6, 614.4), (-1478.4, 566.2)], mh=0.0)
    hall = [frame.local(p) for p in hall]
    south = face(hall, north=False)
    north = face(hall, north=True)
    wall = feature(data, "lines", [(-1481.4, 638.5), (-1327.2, 606.5)], k="wall")
    edge = [frame.local(p) for p in wall]
    if edge[0][0] > edge[-1][0]:
        edge.reverse()
    turn = feature(data, "surfaces", [(-1492.6, 631.5), (-1466.4, 632.4)], k="paving")
    turn_s, turn_t = map(max, zip(*(frame.local(p) for p in turn)))
    # The west entrance's narrow paved kerb turns off the station axis.
    # Start the asphalt beside it, then extend west to the retaining edge.
    south_lot = [(turn_s, south[2] + STRIP), (edge[-1][0], south[2] + STRIP)] + edge[::-1]
    south_lot += [(edge[0][0], turn_t), (turn_s, turn_t)]
    paving = feature(data, "surfaces", [(-1307.0, 579.1), (-1333.5, 566.2), (-1331.9, 570.7)], k="paving")
    east_lot, trimmed = east_aisles(paving, frame)
    surfaces = [
        ("south forecourt", "parking", south_lot),
        ("south hall frontage", "granite", rect(south[0], south[2], south[1], south[2] + STRIP)),
        ("east car park", "parking", east_lot),
        ("north hall frontage", "granite", rect(north[0], north[2] - STRIP, north[1], north[2])),
    ]
    # Each well is in a notch between the retaining edge and its parallel rail.
    # Use the turns in the retaining edge as the inner side of the landing.
    for name, anchors in (
        ("west stair well", [(-1415.2, 634.6), (-1441.3, 643.7)]),
        ("east stair well", [(-1366.7, 618.0), (-1374.4, 620.7)]),
    ):
        rail = sorted(frame.local(p) for p in feature(data, "lines", anchors, k="wall"))
        ends = [min((p for p in edge if abs(p[0] - s) <= 0.35), key=lambda p: p[1])
                for s, _ in rail]
        surfaces.append((name, "granite", ends + [(s, t + 0.8) for s, t in rail[::-1]]))

    asphalt, raised = pole_tests(data)

    def on_road(p):
        x, z = frame.world(p)
        return asphalt(x, z) and not raised(x, z)

    def clear(p):
        s, t = p
        return not on_road(p) and all(not on_road((s + POLE_CLEAR * math.cos(a * math.tau / 8),
                                                 t + POLE_CLEAR * math.sin(a * math.tau / 8)))
                                      for a in range(8))

    taxi_boxes, symbols, rank_lines = [], [], []
    for lot, (rank_paint, box, symbol) in zip((south_lot, east_lot), ranks(frame)):
        if not all(point_in_poly(*p, lot) for p in box):
            raise ValueError("a taxi bay is outside its asphalt")
        taxi_boxes.append(box)
        rank_lines.extend(rank_paint)
        symbols.append(symbol)

    paint = []
    for lot, transpose, box in (
        (south_lot, False, (-37, 25, 43, 29)),
        (east_lot, True, (103, -43, 107, 0)),
        (east_lot, True, (118, -51, 123, 9)),
    ):
        cars = local_cars(data, frame, *box)
        for line in bay_row(cars, transpose, reach=60.0):
            if all(point_in_poly(*p, lot) and not on_road(p)
                   and not any(point_in_poly(*p, box) for box in taxi_boxes) for p in line):
                paint.append(line)
    paint.extend(rank_lines)

    south_cars = local_cars(data, frame, -74, 6, 87, 37)
    masts = []
    for s in stations(edge[0][0], edge[-1][0], 30.0):
        # On the granite frontage by the lot's kerb, not in the aisle (consilium, 2026-12-03).
        p = (s, south[2] + STRIP - 0.8)
        if (south[0] + 2.0 < s < south[1] - 2.0 and clear(p)
                and all(math.dist(p, car) >= 3.0 for car in south_cars)
                and all(not point_in_poly(*p, box) for box in taxi_boxes)):
            masts.append(p)
    for anchors in (
        [(-1492.2, 544.7), (-1363.0, 501.6)],
        [(-1489.6, 552.5), (-1355.1, 510.5)],
    ):
        island = [frame.local(p) for p in feature(data, "platforms", anchors)]
        values = [s for s, _ in island]
        for s in stations(min(values) + 4, max(values) - 4, 25.0):
            low, high = section(island, s)
            p = (s, (low + high) / 2)
            if clear(p):
                masts.append(p)

    kerbs = [line for lot in (south_lot, east_lot) for line in kerb_lines(lot, on_road)]
    def surface(kind, poly):
        out = {"k": kind, "p": frame.flat(poly)}
        if kind == "parking":
            out["tone"] = LOT_ASPHALT
        return out

    return (
        [(name, surface(kind, poly)) for name, kind, poly in surfaces],
        [{"k": "parking_bay", "p": frame.flat(line)} for line in paint]
        + [{"k": "lotkerb", "p": frame.flat(line)} for line in kerbs],
        symbols,
        [frame.world(p) for p in masts],
        ([v for p in paving for v in p], [v for p in trimmed for v in p]),
    )


def station_land(data):
    """Indices of the trackless ballast under the hall, to be paved (Varso's rule agrees)."""
    found = []
    for i, surface in enumerate(data["surfaces"]):
        if surface["k"] not in ("ballast", "paving"):
            continue
        ring = pairs(surface["p"])
        if not point_in_poly(*HALL_LAND, ring):
            continue
        for key in ("rails", "trams"):
            for line in data[key]:
                points = pairs(line["p"])
                if any(point_in_poly((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, ring)
                       for a, b in zip(points, points[1:])):
                    raise ValueError(f"the ballast under the hall holds {key}; keep it")
        found.append(i)
    if len(found) != 1:
        raise ValueError(f"expected one surface under the hall, found {len(found)}")
    return found


def mostly_in(flat, rings):
    points = pairs(flat)
    inside = sum(1 for p in points if any(point_in_poly(*p, ring) for ring in rings))
    return points and inside >= MOSTLY * len(points)


def tones(data, lots):
    """(list key, index, colour) for every feature that takes the apron's greys."""
    land = station_land(data)[0]
    rings = [pairs(data["surfaces"][land]["p"])] + lots
    out = [("surfaces", land, STATION_PAVE)]
    for key in ("carriage", "roads"):
        for i, c in enumerate(data[key]):
            if c["k"] in ("service", "living_street") and mostly_in(c["p"], lots):
                out.append((key, i, LOT_AISLE))
    for i, p in enumerate(data["paths"]):
        if p["k"] == "foot" and mostly_in(p["p"], rings):
            out.append(("paths", i, STATION_PAVE))
    return out


def kerb_lines(lot, on_road):
    """Concrete kerb lines round a car park, open where a driveway's asphalt crosses the edge."""
    runs, run = [], []
    for a, b in zip(lot, lot[1:] + lot[:1]):
        steps = max(1, round(math.dist(a, b) / KERB_STEP))
        for i in range(steps + 1):
            p = (a[0] + (b[0] - a[0]) * i / steps, a[1] + (b[1] - a[1]) * i / steps)
            if on_road(p):
                if len(run) > 1:
                    runs.append(run)
                run = []
            elif not run or math.dist(run[-1], p) > 1e-6:
                run.append(p)
    if len(run) > 1:
        runs.append(run)
    if len(runs) > 1 and runs[0][0] == lot[0] and runs[-1][-1] == lot[0]:
        runs[0] = runs.pop() + runs[0][1:]
    # Keep the corners only: points on a straight run add nothing to the strip.
    out = []
    for run in runs:
        if sum(math.dist(a, b) for a, b in zip(run, run[1:])) < 1.0:
            continue
        keep = [run[0]]
        for prev, p, nxt in zip(run, run[1:], run[2:]):
            cross = (p[0] - prev[0]) * (nxt[1] - p[1]) - (p[1] - prev[1]) * (nxt[0] - p[0])
            if abs(cross) > 1e-4:
                keep.append(p)
        keep.append(run[-1])
        out.append(keep)
    return out


def area_centre(surface):
    points = pairs(surface["p"])
    edges = list(zip(points, points[1:] + points[:1]))
    weights = [x * zz - xx * z for (x, z), (xx, zz) in edges]
    total = sum(weights)
    centre = tuple(sum((a[i] + b[i]) * w for (a, b), w in zip(edges, weights)) / (3 * total)
                   for i in range(2))
    return abs(total) / 2, *centre


def describe(surfaces, markings, symbols, lamps):
    for name, surface in surfaces:
        area, x, z = area_centre(surface)
        print(f"  {name}: {surface['k']}, {area:.1f} m², centre ({x:.1f}, {z:.1f})")
    kerbs = [m for m in markings if m["k"] == "lotkerb"]
    print(f"  {len(kerbs)} kerb lines, {sum(len(m['p']) // 2 - 1 for m in kerbs)} kerb segments")
    print(f"  {len(markings) - len(kerbs)} paint lines, {len(symbols)} TAXI symbols, {len(lamps)} lamps")


def apply(data):
    if data.get(STAMP) == VERSION:
        print("centralna_ground: already applied")
        return False
    if STAMP in data:
        raise ValueError("an older pass is applied: re-bake centrum.json (bake_osm.py) first")
    for i in station_land(data):
        data["surfaces"][i]["k"] = "paving"
    surfaces, markings, symbols, lamps, (paving, trimmed) = plan(data)
    existing = pairs(data["lamps"])
    if any(math.dist(new, old) < 2.0 for new in lamps for old in existing):
        raise ValueError("a new mast is too close to a mapped lamp")
    old = next(s for s in data["surfaces"] if s["k"] == "paving" and s["p"] == paving)
    old["p"] = trimmed
    data["surfaces"].extend(surface for _, surface in surfaces)
    data["markings"].extend(markings)
    data["symbols"].extend(symbols)
    data["lamps"].extend(v for point in lamps for v in point)
    lots = [pairs(surface["p"]) for _, surface in surfaces if surface["k"] == "parking"]
    toned = tones(data, lots)
    for key, i, colour in toned:
        data[key][i]["tone"] = colour
    print(f"  toned: {', '.join(f'{sum(1 for t in toned if t[0] == k)} {k}' for k in ('surfaces', 'carriage', 'roads', 'paths'))}")
    data[STAMP] = VERSION
    print("centralna_ground: applied")
    describe(surfaces, markings, symbols, lamps)
    return True


def check(data):
    if data.get(STAMP) != VERSION:
        raise ValueError(f"centrum.json is missing the pass stamp {VERSION}")
    if data["surfaces"][station_land(data)[0]]["k"] != "paving":
        raise ValueError("the hall still stands on ballast")
    surfaces, markings, symbols, lamps, (paving, trimmed) = plan(data)
    if paving != trimmed:
        raise ValueError("east taxi bay still overlaps the nose of the old pavement")
    for key, wanted, actual in (
        ("surfaces", [surface for _, surface in surfaces], data["surfaces"]),
        ("markings", markings, data["markings"]),
        ("symbols", symbols, data["symbols"]),
        ("lamps", lamps, pairs(data["lamps"])),
    ):
        if any(actual.count(item) != 1 for item in wanted):
            raise ValueError(f"{key}: expected every Centralna addition exactly once")
    lots = [pairs(surface["p"]) for _, surface in surfaces if surface["k"] == "parking"]
    for key, i, colour in tones(data, lots):
        if data[key][i].get("tone") != colour:
            raise ValueError(f"{key} {i} lacks the apron's tone")
    print("centralna_ground: OK")
    describe(surfaces, markings, symbols, lamps)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("map_dir", type=Path, nargs="?", default=ROOT / "game/map")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    path = args.map_dir / "centrum.json"
    try:
        with path.open(encoding="utf-8") as f:
            data = json.load(f)
        if args.check:
            check(data)
        elif apply(data):
            with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent, delete=False) as f:
                tmp = Path(f.name)
                try:
                    json.dump(data, f, ensure_ascii=False, separators=(",", ":"))
                    f.flush()
                    tmp.chmod(path.stat().st_mode & 0o777)
                    tmp.replace(path)
                finally:
                    tmp.unlink(missing_ok=True)
    except (OSError, ValueError) as e:
        print(f"centralna_ground: FAIL: {e}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
