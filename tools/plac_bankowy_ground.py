#!/usr/bin/env python3
"""Lay the surveyed yards around Plac Bankowy from plac_bankowy/*.json.

    python3 -I tools/plac_bankowy_ground.py [MAP] [--dry | --check]
    python3 -I tools/plac_bankowy_ground.py [MAP] --plot=AREA OUT.png

Selectors use a feature's first vertex or its interior (a point within 0.25 m
for a flat prop row). Use the first vertex to distinguish neighbouring ways.
Car endpoints are the first and last centres of a row. Gaps are zero-based.
Yaw in area files is in degrees. The base map stores yaw in radians.
"""
import argparse
from collections import Counter
import json
import math
from pathlib import Path
import re
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from check_streets import HATCH, offset, visible
from object_audit import crosses, inside, NO_ROOM, pts, seg_d, STRIDE, TRACK
from object_types import LOOKS, FAMILY_CLASS
import parked_thin

MAP = HERE.parent / "game/map/centrum.json"
AREAS = HERE / "plac_bankowy"
STAMP = "plac_bankowy_ground"
VERSION = 1
TAG = "plac_bankowy"
TONE = re.compile(r"#[0-9a-fA-F]{6}")
# map_builder.gd SURFACE_LIFT (millimetres), including its tone-only garden kind.
LIFT = {"paving": 0, "ballast": 2, "concrete": 4, "parking": 5, "granite": 6,
        "setts": 8, "construction": 8, "playground": 8, "flowerbed": 10, "garden": 10,
        "fountain": 12, "wet": 14}
WALKS = {"foot", "cycle"}
PROPS = {"bench": "benches", "bin": "bins", "lamp": "lamps", "bike": "bikes",
         "bike_rack": "bikes", "column": "columns", "shelter": "shelters"}
LISTS = {"surfaces", "paths", "roads", "areas", "lines", "parked", *PROPS.values()}
OPERATIONS = {"remove", "retone", "surfaces", "walks", "cars", "trees", "take_trees", "fences", "things"}
RETONABLE = {"surfaces", "paths", "roads"}
KINDS = {"benches": "bench", "bins": "bin", "lamps": "lamp", "bikes": "bike_rack",
         "columns": "column", "shelters": "shelter", "parked": "car"}
PAINT = (3, 0, 6, 9, 2, 1, 4, 3, 9, 5, 6, 0, 3, 1, 2, 8, 9, 4, 3, 0, 6, 2, 5, 9)
EPS = 1e-6


def flat(points):
    return [v for p in points for v in p]


def bounds(points):
    return (min(p[0] for p in points), min(p[1] for p in points),
            max(p[0] for p in points), max(p[1] for p in points))


def in_box(p, box, pad=0):
    return box[0] - pad <= p[0] <= box[2] + pad and box[1] - pad <= p[1] <= box[3] + pad


def boxes_near(a, b, pad=0):
    return a[0] < b[2] + pad and b[0] < a[2] + pad and a[1] < b[3] + pad and b[1] < a[3] + pad


def edges(poly):
    return zip(poly, poly[1:] + poly[:1])


def area(poly):
    return sum(a[0] * b[1] - a[1] * b[0] for a, b in edges(poly)) / 2


def distance(p, poly):
    return 0.0 if inside(p, poly) else min(seg_d(p, a, b)[0] for a, b in edges(poly))


def segment_gap(a, b, c, d):
    if crosses(a, b, c, d):
        return 0.0
    return min(seg_d(a, c, d)[0], seg_d(b, c, d)[0], seg_d(c, a, b)[0], seg_d(d, a, b)[0])


def line_hits(line, poly, width=0):
    gap = max(width, EPS)
    return (any(inside(p, poly) for p in line)
            or any(segment_gap(a, b, c, d) < gap for a, b in zip(line, line[1:]) for c, d in edges(poly)))


def overlaps(a, b):
    """Positive-area overlap, allowing neighbouring surfaces to share a boundary."""
    if not boxes_near(bounds(a), bounds(b)):
        return False
    if any(crosses(p, q, r, s) and min(seg_d(p, r, s)[0], seg_d(q, r, s)[0],
                                       seg_d(r, p, q)[0], seg_d(s, p, q)[0]) > EPS
           for p, q in edges(a) for r, s in edges(b)):
        return True
    # An intersection at a vertex or along a shared edge may have no proper
    # crossing. Split each edge at those vertices and test just inside it.
    for poly, other in ((a, b), (b, a)):
        side = 1 if area(poly) > 0 else -1
        for p, q in edges(poly):
            dx, dz = q[0] - p[0], q[1] - p[1]
            length = math.hypot(dx, dz)
            if length < EPS:
                continue
            cuts = sorted({0.0, 1.0, *(t for d, t in (seg_d(r, p, q) for r in other) if d < EPS)})
            for u, v in zip(cuts, cuts[1:]):
                t = (u + v) / 2
                probe = (p[0] + t * dx - side * dz * EPS / length,
                         p[1] + t * dz + side * dx * EPS / length)
                if inside(probe, other) and min(seg_d(probe, r, s)[0] for r, s in edges(other)) > EPS / 4:
                    return True
    return False


def strip(line, half, centres=None):
    """Quads of a mitred road or path ribbon, with optional per-vertex widths and offsets."""
    unit = [(q[0] - p[0], q[1] - p[1]) for p, q in zip(line, offset(line, 1.0))]
    if centres is None:
        centres = [0.0] * len(line)
    if isinstance(half, (int, float)):
        half = [half] * len(line)
    left = [(x + dx * (c - w), z + dz * (c - w))
            for (x, z), (dx, dz), w, c in zip(line, unit, half, centres)]
    right = [(x + dx * (c + w), z + dz * (c + w))
             for (x, z), (dx, dz), w, c in zip(line, unit, half, centres)]
    return [[a, b, d, c] for a, b, c, d in zip(left, left[1:], right, right[1:])]


def path_strips(line, width, extend=True):
    half = width / 2
    for a, b in zip(line, line[1:]):
        length = math.dist(a, b)
        if length < EPS:
            continue
        dx, dz = (b[0] - a[0]) / length, (b[1] - a[1]) / length
        reach = half if extend else 0
        run = [(a[0] - dx * reach, a[1] - dz * reach), (b[0] + dx * reach, b[1] + dz * reach)]
        yield from strip(run, half)


def road_strips(road):
    if "wv" not in road:
        for run in visible(road):
            yield from strip(offset(run, road.get("c", 0.0)), road["w"] / 2)
        return
    line = pts(road["p"])
    walked = 0.0
    quads = strip(line, [w / 2 for w in road["wv"]], road["cv"])
    for a, b, quad in zip(line, line[1:], quads):
        end = walked + math.dist(a, b)
        if not any(lo <= walked and end <= hi for lo, hi in road.get("hide", [])):
            yield quad
        walked = end


def require(ok, message):
    if not ok:
        raise ValueError(message)


def number(n):
    return type(n) in (int, float) and math.isfinite(n)


def coord(n):
    return number(n) and abs(n - round(n, 1)) < EPS


def point(p, box):
    require(isinstance(p, list) and len(p) == 2 and all(map(coord, p)), "expected [x, z] in tenths of a metre")
    require(in_box(p, box), f"{p} is outside box {box}")


def tone(value):
    require(isinstance(value, str) and TONE.fullmatch(value), "expected tone #rrggbb")


def row_count(row):
    step = 3.1 if row["nose"] else 5.9
    return 1 + int((math.dist(row["a"], row["b"]) + EPS) / step)


def target(row):
    key, kind = row["list"], row["k"]
    if key == "furniture":
        key = PROPS.get(kind, "")
    return ("lines" if key == "barriers" else key), ("bike_rack" if kind == "bike" else kind)


def validate_row(group, row, box):
    if group in ("trees", "take_trees"):
        require(isinstance(row, list) and len(row) == (4 if group == "trees" else 2), "wrong tree row length")
        point(row[:2], box)
        if group == "trees":
            require(all(coord(v) and v > 0 for v in row[2:]), "tree height and radius must be positive tenths")
        return
    require(isinstance(row, dict), "expected an object")
    if group in ("surfaces", "walks", "fences"):
        line = row["p"]
        require(isinstance(line, list) and len(line) >= (3 if group == "surfaces" else 2), "too few points")
        for p in line:
            point(p, box)
        require(all(a != b for a, b in zip(line, line[1:])), "consecutive points coincide")
    if group == "surfaces":
        require(row["k"] in LIFT, f"unknown surface kind {row['k']!r}")
        tone(row["tone"])
        ring = row["p"][:-1] if row["p"][0] == row["p"][-1] else row["p"]
        require(len({tuple(p) for p in ring}) == len(ring) and abs(area(ring)) > EPS, "degenerate polygon")
        sides = list(edges(ring))
        require(not any(segment_gap(*a, *b) < EPS for i, a in enumerate(sides)
                        for j, b in enumerate(sides) if i + 1 < j and (i, j) != (0, len(sides) - 1)),
                "polygon intersects itself")
    if group == "walks":
        require(row["k"] in WALKS, f"unknown walk kind {row['k']!r}")
        require(number(row["w"]) and row["w"] > 0, "walk width must be positive")
        tone(row["tone"])
    if group == "fences":
        require(row["type"] in LOOKS and LOOKS[row["type"]]["family"] != "ghost",
                f"unknown drawable barrier type {row['type']!r}")
    if group == "cars":
        point(row["a"], box)
        point(row["b"], box)
        require(type(row["nose"]) is bool, "nose must be true or false")
        require(row["a"] != row["b"], "row endpoints must give a heading")
        gaps = row.get("gaps", [])
        require(isinstance(gaps, list) and all(type(gap) is int and 0 <= gap < row_count(row) for gap in gaps)
                and len(set(gaps)) == len(gaps), "gaps must be distinct zero-based indices within the row")
    if group in ("remove", "retone", "things"):
        point(row["at"], box)
        key = "kind" if group == "things" else "k"
        require(isinstance(row[key], str) and row[key].strip(), f"expected {key}")
    if group in ("remove", "retone"):
        key, _ = target(row)
        require(key in (RETONABLE if group == "retone" else LISTS), f"unsupported {group} list/kind")
        if group == "retone":
            tone(row["tone"])
        else:
            require(isinstance(row["why"], str) and row["why"].strip(), "removal needs a reason")
    if group == "things":
        require(number(row["yaw"]), "expected yaw in degrees")


def read_areas():
    areas = {}
    for path in sorted(AREAS.glob("*.json")):
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
            require(isinstance(data, dict), "expected an area object")
            require(isinstance(data["area"], str) and data["area"].strip(), "expected an area name")
            box = data["box"]
            require(isinstance(box, list) and len(box) == 4 and all(map(coord, box))
                    and box[0] < box[2] and box[1] < box[3], "expected box [x0,z0,x1,z1]")
            require(not set(data) - OPERATIONS - {"area", "box"}, "unknown area fields")
            for group in sorted(OPERATIONS):
                rows = data.get(group, [])
                require(isinstance(rows, list), f"{group} must be a list")
                for i, row in enumerate(rows):
                    try:
                        validate_row(group, row, box)
                    except (KeyError, TypeError, ValueError) as exc:
                        raise ValueError(f"{group}[{i}]: {exc}") from exc
            areas[path.stem] = data
        except (KeyError, TypeError, ValueError) as exc:
            raise ValueError(f"{path.name}: {exc}") from exc
    return areas


def local(out, key, box, pad=0):
    for item in out.get(key, []):
        poly = pts(item.get("p", []))
        if poly and boxes_near(bounds(poly), box, pad + EPS):
            yield poly, item


def grade(item):
    return item.get("dk", -1) < 0 and not item.get("tunnel") and not item.get("bridge")


def unpack(values, stride):
    require(len(values) % stride == 0, f"map point list is out of step (stride {stride})")
    return [values[i:i + stride] for i in range(0, len(values), stride)]


def pick(rows, key, at, kind, box):
    if key in STRIDE:
        candidates = [i for i, row in enumerate(rows)
                      if KINDS[key] == kind and math.dist(at, row[:2]) <= 0.25]
    else:
        candidates = []
        starts = []
        for i, row in enumerate(rows):
            if kind not in (row.get("k"), row.get("ty")):
                continue
            poly = pts(row["p"])
            if not poly or not any(in_box(p, box) for p in poly):
                continue
            if math.dist(at, poly[0]) <= 0.25:
                starts.append(i)
            if key in {"surfaces", "areas"} and distance(at, poly) <= 0.1:
                candidates.append(i)
            if key in {"paths", "lines", "roads"} and any(seg_d(at, a, b)[0] <= 0.25 for a, b in zip(poly, poly[1:])):
                candidates.append(i)
        candidates = starts or candidates
    require(len(candidates) == 1, f"{key} {kind} at {at}: {'ambiguous selector' if candidates else 'no matching row in the box'}")
    return candidates[0]


def is_near(p, points, reach):
    return any(math.dist(p, q[:2]) < reach for q in points)


def take_rows(rows, owned):
    counts = Counter(tuple(row) for row in owned)
    kept = []
    for row in reversed(rows):
        key = tuple(row)
        if counts[key]:
            counts[key] -= 1
        else:
            kept.append(row)
    return kept[::-1]


def undo(out):
    """Return a working map. Features owned by this pass are removed before replay."""
    work = dict(out)
    stamp = work.pop(STAMP, {})
    require(isinstance(stamp, dict), f"invalid {STAMP} stamp")
    line_styles = {}
    for key in ("surfaces", "paths", "lines", "roads"):
        rows = []
        for item in out.get(key, []):
            if item.get(TAG) == "added":
                if key == "lines":
                    line_styles[(item["ty"], tuple(item["p"]))] = item
                continue
            if TAG in item:
                item = dict(item)
                original = item.pop(TAG)
                if original is None:
                    item.pop("tone", None)
                else:
                    item["tone"] = original
            rows.append(item)
        if key in out:
            work[key] = rows

    trees = unpack(work.get("trees3d", []), 6)
    crowns = work.get("trees3d_crown", [])
    require(len(trees) == len(crowns), "trees3d and trees3d_crown are out of step")
    tree_rows = take_rows([row + [c] for row, c in zip(trees, crowns)], stamp.get("trees3d", []))
    for key, owned in stamp.get("points", {}).items():
        work[key] = flat(take_rows(unpack(work.get(key, []), STRIDE[key]), owned))

    for key, index, row in reversed(stamp.get("removed", [])):
        if key == "trees3d":
            tree_rows.insert(index, row)
        elif key in STRIDE:
            stride = STRIDE[key]
            values = work.get(key, [])[:]
            values[index * stride:index * stride] = row
            work[key] = values
        else:
            rows = work.get(key, [])[:]
            rows.insert(index, row)
            work[key] = rows
    return work, tree_rows, line_styles


def draw_type(ty):
    if ty.startswith("hedge"):
        return "hedge"
    if ty.startswith(("wall", "parapet", "gabion", "low_wall", "stone_", "precast_", "plaster_", "balustrade", "basin_", "island_edge", "garden_ring", "pkin_wall")):
        return "wall"
    return "fence"


def drop_targets(work, data, tree_rows, stamp):
    box = data["box"]
    for group in ("remove", "retone"):
        for row in data.get(group, []):
            key, kind = target(row)
            stride = STRIDE.get(key)
            rows = unpack(work.get(key, []), stride) if stride else work.get(key, [])[:]
            i = pick(rows, key, row["at"], kind, box)
            item = rows[i]
            if key == "parked":
                require(not is_near(item[:2], unpack(work.get("parked_authored", []), 2), 0.15),
                        f"parked car at {row['at']} is already authored")
            if group == "remove":
                stamp["removed"].append([key, i, rows.pop(i)])
            else:
                require(TAG not in item, f"{key} {kind} at {row['at']} was already retoned")
                rows[i] = {**item, TAG: item.get("tone"), "tone": row["tone"]}
            work[key] = flat(rows) if stride else rows
    for p in data.get("take_trees", []):
        # The scan sometimes contains exact duplicates. A take removes each trunk at the spot.
        indices = [i for i, row in enumerate(tree_rows) if math.dist(row[:2], p) <= 0.08]
        require(indices, f"no scanned tree at {p}")
        for i in reversed(indices):
            stamp["removed"].append(["trees3d", i, tree_rows.pop(i)])


class Site:
    """Collision geometry for the ground level of one area."""
    def __init__(self, work, box, lanes):
        self.box = box
        self.lanes = lanes
        self.blocks = []
        self.walks = []
        for poly, row in local(work, "buildings", box, 5):
            if row.get("kind") not in NO_ROOM and row.get("mh", 0) <= 1.5:
                self.block(poly, "building", row)
        for key, name in (("carriage", "carriageway"), ("areas", "water")):
            for poly, row in local(work, key, box, 10):
                if grade(row) and (row.get("k") not in HATCH if key == "carriage" else row.get("k") == "water"):
                    self.block(poly, name, row)
        for line, road in local(work, "roads", box, 20):
            if grade(road):
                for poly in road_strips(road):
                    self.block(poly, "drive" if road.get("k") == "service" else "road", road)
        for i, (ax, az, bx, bz, fr, to, ei) in enumerate(lanes.segs):
            road = lanes.edges[ei]
            line = [(ax, az), (bx, bz)]
            if boxes_near(bounds(line), box, 18) and lanes.on_level(i, ax, az):
                for poly in strip(line, (to - fr) / 2, [(to + fr) / 2] * 2):
                    self.block(poly, "lane", road)
        for line, row in local(work, "trams", box, 5):
            if grade(row):
                for poly in strip(line, TRACK):
                    self.block(poly, "tram track", row)
        for line, row in local(work, "paths", box, 10):
            if grade(row) and not row.get("hide"):
                self.path(line, row)
        self.surfaces = [(poly, row, bounds(poly)) for poly, row in local(work, "surfaces", box, 1) if grade(row)]
        self.planted = [(poly, bounds(poly)) for poly, row in local(work, "areas", box, 4)
                        if row.get("k") == "grass" and grade(row)]
        for m in work.get("medians", []):
            line = pts(m["s"])
            if m.get("k") == "grass" and grade(m) and line and boxes_near(bounds(line), box, 4):
                for a, b, c, d in zip(line[::2], line[1::2], line[2::2], line[3::2]):
                    poly = [a, b, d, c]
                    self.planted.append((poly, bounds(poly)))
        self.fences = [(line, bounds(line)) for line, row in local(work, "lines", box, 5)
                       if row.get("k") in {"fence", "hedge", "wall"}]
        self.cars = [row for row in unpack(work.get("parked", []), 4) if in_box(row, box, 6)]
        self.props = [row[:2] for k in KINDS if k != "parked"
                      for row in unpack(work.get(k, []), STRIDE[k]) if in_box(row, box, 4)]

    def block(self, poly, name, row):
        b = bounds(poly)
        if boxes_near(b, self.box, 6) and abs(area(poly)) > EPS:
            p = row.get("p", [])[:2]
            self.blocks.append((poly, b, f"{name} {row.get('name') or p}"))

    def path(self, line, row):
        if row.get("k") in WALKS | {"zebra", "cyclecross"}:
            for poly in path_strips(line, row.get("w", 2.0), row["k"] in WALKS):
                self.walks.append((poly, bounds(poly), row["k"]))

    def polygon_fault(self, poly):
        box = bounds(poly)
        for other, b, name in self.blocks:
            if boxes_near(box, b) and overlaps(poly, other):
                return f"overlaps {name}"
        for walk, b, kind in self.walks:
            if kind in ("zebra", "cyclecross") and boxes_near(box, b) and overlaps(poly, walk):
                return f"overlaps {kind}"
        return None

    def point_fault(self, p, tree=False):
        for poly, box, name in self.blocks:
            clearance = (1.5 if name.startswith("building") else 1.2) if tree else 0.05
            if in_box(p, box, clearance) and distance(p, poly) < clearance - EPS:
                return f"within {clearance:g} m of {name}"
        for poly, b, kind in self.walks:
            if (tree or kind in ("zebra", "cyclecross")) and in_box(p, b) and inside(p, poly):
                return f"on {kind}"
        return None

    def surface_fault(self, poly, kind):
        if problem := self.polygon_fault(poly):
            return problem
        box = bounds(poly)
        for other, row, b in self.surfaces:
            if LIFT[kind] == LIFT.get(row["k"], 0) and boxes_near(box, b) and overlaps(poly, other):
                return f"coplanar with {row['k']} at {row['p'][:2]}"
        if kind in ("garden", "flowerbed"):
            for walk, b, pk in self.walks:
                if boxes_near(box, b) and overlaps(poly, walk):
                    return f"overlaps {pk} at {walk[0]}"
        return None

    def car_fault(self, car, trees):
        poly = parked_thin.box_points(*car[:3])[:4]
        if not all(in_box(p, self.box) for p in poly):
            return "overhangs box"
        if problem := self.polygon_fault(poly):
            return problem
        gaps = parked_thin.lane_gaps(self.lanes, car[:3])
        if gaps and min(gaps)[0] < parked_thin.JUNCTION_EDGE and self.lanes.near_junction(*car[:2], parked_thin.JUNCTION_R):
            return "by junction"
        b = bounds(poly)
        for walk, wbox, kind in self.walks:
            if kind in ("cycle", "foot") and boxes_near(b, wbox) and overlaps(poly, walk):
                return f"overlaps {kind} at {walk[0]}"
        if any(boxes_near(b, bed, EPS) and overlaps(poly, garden) for garden, bed in self.planted):
            return "overlaps lawn or median"
        for surface, row, sb in self.surfaces:
            if row.get("k") in {"garden", "flowerbed", "fountain"} and boxes_near(b, sb) and overlaps(poly, surface):
                return f"overlaps {row['k']} at {row['p'][:2]}"
        for other in self.cars:
            if math.dist(car[:2], other[:2]) < 5 and parked_thin.boxes_meet(car, other):
                return f"overlaps car at {other[:2]}"
        if any(in_box(t, b, 0.4) and distance(t, poly) < 0.4 for t in self.props):
            return "overlaps furniture"
        if any(in_box(t, b, 0.3) and distance(t[:2], poly) < 0.3 for t in trees):
            return "overlaps tree trunk"
        if any(boxes_near(b, fbox, EPS) and line_hits(line, poly) for line, fbox in self.fences):
            return "overlaps barrier"
        return None


def row_cars(row):
    a, b = row["a"], row["b"]
    dx, dz = b[0] - a[0], b[1] - a[1]
    n = row_count(row)
    yaw = math.atan2(dz, -dx) if row["nose"] else math.atan2(-dx, -dz)
    for i in range(n):
        if i not in row.get("gaps", []):
            t = i / (n - 1) if n > 1 else 0.5
            yield [round(a[0] + dx * t, 1), round(a[1] + dz * t, 1), round(yaw, 5), PAINT[i % len(PAINT)]]


def lay_area(work, data, trees, stamp, line_styles, lanes):
    box = data["box"]
    site = Site(work, box, lanes)
    counts = Counter()
    deferred = Counter()
    dropped = Counter()
    nearby_trees = [t for t in trees if in_box(t, box, 6)]
    for group in ("walks", "surfaces", "fences", "trees", "things", "cars"):
        for i, row in enumerate(data.get(group, [])):
            try:
                if group == "walks":
                    line = [tuple(p) for p in row["p"]]
                    for poly in path_strips(line, row["w"]):
                        require(all(in_box(p, box) for p in poly), "walk overhangs box")
                        require(not (fault := site.polygon_fault(poly)), fault)
                    path = {k: row[k] for k in ("k", "w", "tone")} | {"p": flat(line), TAG: "added"}
                    work["paths"] = work.get("paths", []) + [path]
                    site.path(line, path)
                elif group == "surfaces":
                    poly = [tuple(p) for p in row["p"]]
                    if poly[0] == poly[-1]:
                        poly.pop()
                    require(not (fault := site.surface_fault(poly, row["k"])), fault)
                    surface = {"k": row["k"], "tone": row["tone"], "p": flat(poly), TAG: "added"}
                    work["surfaces"] = work.get("surfaces", []) + [surface]
                    site.surfaces.append((poly, surface, bounds(poly)))
                elif group == "fences":
                    line = [tuple(p) for p in row["p"]]
                    require(not any(boxes_near(bounds(line), b, EPS) and line_hits(line, p)
                                    for p, b, _ in site.blocks), "barrier crosses a building, road or track")
                    require(not any(boxes_near(bounds(line), b, EPS) and line_hits(line, p)
                                    for p, b, _ in site.walks), "barrier crosses a walk or zebra")
                    require(not any(in_box(car, bounds(line), 3)
                                    and line_hits(line, parked_thin.box_points(*car[:3])[:4])
                                    for car in site.cars), "barrier crosses a parked car")
                    ty = row["type"]
                    fence = line_styles.get((ty, tuple(flat(line))))
                    if fence is None:
                        look = LOOKS[ty]
                        fence = {"k": draw_type(ty), "ty": ty, "p": flat(line), "tc": "override",
                                 "sc": FAMILY_CLASS[look["family"]], TAG: "added"}
                        if "h" in look:
                            fence["hs"] = look["h"]
                    work["lines"] = work.get("lines", []) + [fence]
                    site.fences.append((line, bounds(line)))
                elif group == "trees":
                    require(not (fault := site.point_fault(row[:2], tree=True)), fault)
                    require(not is_near(row[:2], nearby_trees, 1.5), "duplicates an existing tree trunk within 1.5 m")
                    require(not any(math.dist(row[:2], car[:2]) < 3
                                    and distance(row[:2], parked_thin.box_points(*car[:3])[:4]) < 0.3
                                    for car in site.cars), "on a parked car")
                    require(not is_near(row[:2], site.props, 0.5), "on furniture")
                    x, z, h, r = row
                    tree = [x, z, h, r, round(h / 3, 1), 0, 100]
                    trees.append(tree)
                    nearby_trees.append(tree)
                    stamp["trees3d"].append(tree)
                elif group == "things":
                    require(not (fault := site.point_fault(row["at"])), fault)
                    key = PROPS.get(row["kind"])
                    if key is None:
                        deferred[row["kind"]] += 1
                        continue
                    stride = STRIDE[key]
                    require(not is_near(row["at"], site.props, 0.5), "overlaps another prop")
                    require(not is_near(row["at"], nearby_trees, 0.5), "on a tree trunk")
                    require(not any(parked_thin.in_box(row["at"], car[:3]) for car in site.cars), "on a parked car")
                    site.props.append(row["at"])
                    item = row["at"] + ([round(math.radians(row["yaw"]), 5)] if stride == 3 else [])
                    work[key] = work.get(key, []) + item
                    stamp["points"].setdefault(key, []).append(item)
                elif group == "cars":
                    for car in row_cars(row):
                        if fault := site.car_fault(car, nearby_trees):
                            dropped[fault.split(" at ")[0]] += 1
                            continue
                        site.cars.append(car)
                        stamp["points"].setdefault("parked", []).append(car)
                        counts["cars"] += 1
                    continue
                counts[group] += 1
            except ValueError as exc:
                position = row.get("at", row.get("p", [None])[0]) if isinstance(row, dict) else row[:2]
                raise ValueError(f"{group}[{i}] at {position}: {exc}") from exc
    return counts, dropped, deferred


def present(out, box):
    # Small corner bakes may omit these yards. A box with no local ground
    # roads or buildings does not have the source rows this pass needs.
    return any(local(out, "roads", box)) and any(local(out, "buildings", box))


def apply(out):
    """Validate and replace this pass's rows as one operation."""
    areas = {name: data for name, data in read_areas().items() if present(out, data["box"])}
    if not areas and STAMP not in out:
        return f"{STAMP}: no surveyed areas in this map"
    work, tree_rows, line_styles = undo(out)
    stamp = {"v": VERSION, "areas": {}, "removed": [], "trees3d": [], "points": {}}
    lanes = parked_thin.Lanes({"graph": work.get("graph", {"edges": [], "nodes": []})})
    for name, data in areas.items():
        try:
            drop_targets(work, data, tree_rows, stamp)
        except ValueError as exc:
            raise ValueError(f"{name}.json: {exc}") from exc
    reports = []
    cars = []
    for name, data in areas.items():
        try:
            counts, dropped, deferred = lay_area(work, data, tree_rows, stamp, line_styles, lanes)
        except ValueError as exc:
            raise ValueError(f"{name}.json: {exc}") from exc
        stamp["areas"][name] = dict(counts)
        detail = ", ".join(f"{value} {key}" for key, value in sorted(counts.items()))
        reasons = ", ".join(f"{n} {why}" for why, n in sorted(dropped.items()))
        later = ", ".join(f"{n} {k}" for k, n in sorted(deferred.items()))
        reports.append(f"{name}: {detail or 'no additions'}, {sum(dropped.values())} cars dropped"
                       + (f" ({reasons})" if dropped else "") + (f"; deferred {later}" if deferred else ""))
        # Cars from earlier areas are obstacles for the next area.
        area_cars = stamp["points"].pop("parked", [])
        cars.extend(area_cars)
        work["parked"] = work.get("parked", []) + flat(area_cars)
    if cars:
        from varso_lot import LOTS
        parked = work["parked"][:-4 * len(cars)]
        at = next((i for i in range(0, len(parked), 4)
                   if any(inside(parked[i:i + 2], poly) for poly in LOTS.values())), len(parked))
        work["parked"] = parked[:at] + flat(cars) + parked[at:]
        stamp["points"]["parked"] = cars

    if stamp["trees3d"]:
        own = stamp["trees3d"]
        del tree_rows[-len(own):]
        deska = {tuple(p) for p in work.get("deska_trees", [])}
        at = next((i for i, tree in enumerate(tree_rows) if tuple(tree[:2]) in deska), len(tree_rows))
        tree_rows[at:at] = own
        # Other passes add their trees after these. When nothing changed, keep the order they left.
        laid = [row + [c] for row, c in zip(unpack(out.get("trees3d", []), 6), out.get("trees3d_crown", []))]
        if Counter(map(tuple, laid)) == Counter(map(tuple, tree_rows)):
            tree_rows = laid
    work["trees3d"] = flat([tree[:6] for tree in tree_rows])
    work["trees3d_crown"] = [tree[6] for tree in tree_rows]
    # Keep tagged polygon and line runs at their former position relative to later passes.
    for key in ("surfaces", "paths", "lines"):
        old = out.get(key, [])
        if any(row.get(TAG) == "added" for row in old):
            at = next(i for i, row in enumerate(old) if row.get(TAG) == "added")
            rows = work[key]
            added = [row for row in rows if row.get(TAG) == "added"]
            base = [row for row in rows if row.get(TAG) != "added"]
            work[key] = base[:at] + added + base[at:]
    if areas:
        work[STAMP] = stamp
    out.clear()
    out.update(work)
    return f"{STAMP}: " + (" | ".join(reports) or "removed previous pass")


def check(out):
    """Return the first fault, or None when a replay leaves the map unchanged."""
    wanted = dict(out)
    try:
        apply(wanted)
    except ValueError as exc:
        return str(exc)
    changed = sorted(k for k in wanted.keys() | out.keys() if wanted.get(k) != out.get(k))
    return "reapply the pass (changed: " + ", ".join(changed) + ")" if changed else None


def plot(out, name, path):
    """Draw the audited map in the same north-up coordinates as the reference grid."""
    from html import escape

    areas = read_areas()
    require(name in areas, f"unknown area {name!r} (available: {', '.join(areas)})")
    box = areas[name]["box"]
    require(present(out, box), f"{name} is outside this map")
    apply(out)
    scale, margin = 4, 35
    width = round((box[2] - box[0]) * scale) + 2 * margin
    height = round((box[3] - box[1]) * scale) + 2 * margin

    def pixel(p):
        return (round(margin + (p[0] - box[0]) * scale, 2),
                round(margin + (p[1] - box[1]) * scale, 2))

    try:
        from PIL import Image, ImageDraw
    except ImportError:
        Image = None
    canvas = Image.new("RGB", (width, height), "#d8d0be") if Image else None
    draw = ImageDraw.Draw(canvas) if Image else None
    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}">',
           '<rect width="100%" height="100%" fill="#d8d0be"/>',
           f'<clipPath id="map"><rect x="{margin}" y="{margin}" width="{width-2*margin}" height="{height-2*margin}"/></clipPath>',
           '<g clip-path="url(#map)">']
    if draw:
        draw.rectangle((margin, margin, width - margin, height - margin), fill="#d8d0be")

    def shape(points, color, line_width=0):
        xy = [pixel(p) for p in points]
        if draw:
            if line_width:
                draw.line(xy, fill=color, width=line_width)
            else:
                draw.polygon(xy, fill=color)
        else:
            tag = "polyline" if line_width else "polygon"
            style = f'fill="none" stroke="{color}" stroke-width="{line_width}"' if line_width else f'fill="{color}"'
            svg.append(f'<{tag} points="{" ".join(f"{x},{z}" for x,z in xy)}" {style}/>')

    def marker(p, r, col, outline=None):
        x, z = pixel(p)
        r *= scale
        if draw:
            draw.ellipse((x-r, z-r, x+r, z+r), fill=col, outline=outline)
        else:
            svg.append(f'<circle cx="{x}" cy="{z}" r="{r}" fill="{col}" stroke="{outline or "none"}"/>')

    def label(x, z, msg):
        if draw:
            draw.text((x, z), str(msg), fill="#27241e")
        else:
            svg.append(f'<text x="{x}" y="{z+10}" font-size="12">{escape(str(msg))}</text>')

    area_colors = {"park": "#a6b57e", "grass": "#9eae73", "pitch": "#8fac66", "water": "#7499a2"}
    surf_colors = {"parking": "#a49f97", "flowerbed": "#778d51", "setts": "#b6ada1",
                   "ballast": "#a79b89", "playground": "#c89273", "fountain": "#8fc3d6"}
    for poly, row in local(out, "areas", box):
        if row["k"] in area_colors:
            shape(poly, row.get("tone", area_colors[row["k"]]))
    for m in out.get("medians", []):
        line = pts(m["s"])
        if line and boxes_near(bounds(line), box):
            for i in range(0, len(line) - 3, 2):
                shape([line[i], line[i+1], line[i+3], line[i+2]], "#a3b278")
    for poly, row in local(out, "carriage", box, 1):
        if grade(row):
            shape(poly, "#8f8c87")
    for _, road in local(out, "roads", box, 10):
        if grade(road):
            for poly in road_strips(road):
                shape(poly, road.get("tone", "#8f8c87" if road["k"] != "service" else "#a09a94"))
    for poly, row in sorted(local(out, "surfaces", box), key=lambda it: LIFT.get(it[1]["k"], 0)):
        if grade(row):
            shape(poly, row.get("tone", surf_colors.get(row["k"], "#c6bfb1")))
    for line, row in local(out, "paths", box, 3):
        if grade(row) and not row.get("hide"):
            color = row.get("tone", "#eee9da" if row["k"] == "zebra" else "#c4aaa2" if row["k"] == "cycle" else "#c6bfb4")
            for poly in path_strips(line, row.get("w", 2), row["k"] in WALKS):
                shape(poly, color)
    for line, row in local(out, "trams", box, 3):
        if grade(row):
            shape(line, "#67564a", 2)
    for p, row in local(out, "buildings", box):
        shape(p, "#9b8175" if row.get("h", 0) < 8 else "#897a76")
    for line, row in local(out, "lines", box, 2):
        color = "#4e6739" if row["k"] == "hedge" else "#4f4a42"
        shape(line, color, 3 if row["k"] == "hedge" else 2)
    owned = {tuple(row[:2]) for row in out[STAMP]["points"].get("parked", [])}
    for car in unpack(out.get("parked", []), 4):
        if in_box(car, box, 3):
            shape(parked_thin.box_points(*car[:3])[:4], "#475b78" if tuple(car[:2]) in owned else "#585653")
    planted = {tuple(row[:2]) for row in out[STAMP]["trees3d"]}
    for t in unpack(out.get("trees3d", []), 6):
        if in_box(t, box, 8):
            marker(t, t[3], "#719754" if tuple(t[:2]) in planted else "#7f9b60", "#566f46")
            marker(t, 0.3, "#3d5533")
    for thing in areas[name].get("things", []):
        if thing["kind"] in PROPS:
            marker(thing["at"], 0.6, "#754c35")
    for at in range(math.ceil(box[0] / 20) * 20, math.floor(box[2] / 20) * 20 + 1, 20):
        shape([(at, box[1]), (at, box[3])], "#b4a27c", 1)
    for at in range(math.ceil(box[1] / 20) * 20, math.floor(box[3] / 20) * 20 + 1, 20):
        shape([(box[0], at), (box[2], at)], "#b4a27c", 1)
    svg.append("</g>")
    if draw:
        # Match the SVG clip at the box edge. Keep the margins clear for labels.
        draw.rectangle((0, 0, width, margin-1), fill="#d8d0be")
        draw.rectangle((0, height-margin+1, width, height), fill="#d8d0be")
        draw.rectangle((0, 0, margin-1, height), fill="#d8d0be")
        draw.rectangle((width-margin+1, 0, width, height), fill="#d8d0be")
    label(margin, 3, f"{name}  N up")
    for at in range(math.ceil(box[0] / 20) * 20, math.floor(box[2] / 20) * 20 + 1, 20):
        label(pixel((at, box[1]))[0], margin - 16, at)
    for at in range(math.ceil(box[1] / 20) * 20, math.floor(box[3] / 20) * 20 + 1, 20):
        label(1, pixel((box[0], at))[1], at)
    if canvas:
        canvas.save(path)
    else:
        path = path.with_suffix(".svg")
        path.write_text("\n".join(svg + ["</svg>"]) + "\n", encoding="utf-8")
    return path


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--dry", action="store_true")
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--plot", metavar="AREA")
    parser.add_argument("paths", type=Path, nargs="*", metavar="PATH")
    args = parser.parse_intermixed_args(argv)
    if args.plot:
        if len(args.paths) not in (1, 2):
            parser.error("--plot needs [MAP] OUT.png")
        path, output = (MAP, args.paths[0]) if len(args.paths) == 1 else args.paths
    else:
        if len(args.paths) > 1:
            parser.error("expected one map path")
        path = args.paths[0] if args.paths else MAP
    try:
        out = json.loads(path.read_text(encoding="utf-8"))
        if args.plot:
            print(plot(out, args.plot, output))
        elif args.check:
            fault = check(out)
            if fault:
                raise ValueError(fault)
            print(f"{STAMP}: OK")
        else:
            print(apply(out))
            if not args.dry:
                from bake_furniture import write_map
                write_map(path, out)
    except (OSError, ValueError) as exc:
        print(f"{STAMP}: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
