"""Bake surface parking, whole painted bays and tree/car edits from staged OSM.

Usage: python3 -I tools/bake_lots.py [--min-run N] [osm_demo.json]
Writes game/map/lots.json and the raw-derived tools/lot_candidates.json CI fixture.
The latter includes protected and overlapping candidates so smoke can check coverage
without a raw OSM download. Each output lot stores its row frame, surface `s`, runs
`r` (row, first column, end column exclusive), and paint segments `m` (two endpoints
in bay columns and row-depth metres). The document keeps lot records in `lots` and
one `tree_edits` list of [index] drops and [index, x, z] moves. Lot records keep
`c` for dropped cars and `cm` (index, x, z, yaw) for realigned cars.
Street tree pits store [x, z, angle] at each retained sidewalk tree. The sector
split applies the edits before filing the points. centrum.json stays the source
for each run.
"""
import argparse
from collections import Counter, defaultdict
from itertools import groupby
import json
import math
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bake_ground_mix import Grid, MAP, OSM, ROOT, paint, points
from bake_osm import (CAR_COLOURS, PARKED_FILL, centroid, clip_polygon, inside,
                      point_in_poly, project, ring_area, stitch)
from bake_roads import offset_line
from map_shape import Shape
from bake_sectors import BoxIndex, apply_lot_edits, grow
from port_bridge import LOT as PORT_LOT

OUTPUT = MAP / "lots.json"
CANDIDATES = ROOT / "tools/lot_candidates.json"
PROTECTED = ROOT / "game/data/ground_skip.json"
PKIN = ROOT / "game/data/pkin_grounds.json"
GROUND_POC = ROOT / "game/data/ground_poc.json"
OVERLAP_RULES = ("pkin_grounds", "port_bridge", "areas", "roads")
MAX_OVERLAP = 0.20
ROUND_JOIN = [(math.cos(i * math.tau / 16), math.sin(i * math.tau / 16)) for i in range(16)]
GRAVEL = {"gravel", "fine_gravel", "compacted", "dirt", "ground", "unpaved"}
PAVERS = {"paving_stones", "sett"}
GREEN = {"grass", "park", "pitch"}
BAY_CLEARANCE = 0.5
BAY_WIDTH = 2.5
BAY_DEPTH = 5
ROW_PITCH = 16
MIN_RUN = 4
LOT_JOIN = 1.0
GRID_CLEARANCE = 3.0
GRID_ALIGNMENT_COS = math.cos(math.radians(5))
CAR_MOVE_LIMIT = 8.0
TREE_DEPTH = 2.0
TREE_EDGE = 1.2
TREE_SPACING = 3.0
PATH_TREE_SPACING = 2.5
PATH_CLEARANCE = 1.2
# World coordinates are stored to six decimals in lots.json.
POSITION_EPSILON = 0.00001
TREE_PATH_KINDS = ("foot", "cycle", "cyclecross", "zebra", "traced walk")
TREE_PATH_PRIORITY = {"zebra": 0, "traced walk": 1}
SIDEWALK_TREE_INSET = 0.9
SIDEWALK_TREE_SPACING = 4.0
TREE_PIT_HALF = 0.6


def lot_surface(tag):
    if tag in GRAVEL:
        return "gravel"
    if tag in PAVERS:
        return "pavers"
    return "asphalt"  # Includes concrete, untagged lots and nonspecific `paved`.


def read(path):
    return json.loads(path.read_bytes())


def record_lines(records):
    return ",\n".join(json.dumps(record, separators=(",", ":")) for record in records)


def write_records(path, records):
    with path.open("w", encoding="utf-8") as dest:
        dest.write("[\n" + record_lines(records) + "\n]\n")


def parked_cars(city):
    flat = city["parked"]
    return list(zip(flat[::4], flat[1::4], flat[2::4], flat[3::4]))


def osm_parking(path):
    """Same way and outer-ring selection as bake_osm.bake_extras."""
    elements = read(path)["elements"]
    nodes = {e["id"]: (e["lat"], e["lon"]) for e in elements if e["type"] == "node"}
    ways = {e["id"]: e for e in elements if e["type"] == "way"}
    for ident, way in ways.items():
        tags = way.get("tags", {})
        ids = way.get("nodes", [])
        if tags.get("amenity") == "parking" and ids and ids[0] == ids[-1]:
            yield f"way/{ident}", tags, [project(*nodes[i]) for i in ids[:-1] if i in nodes], []
    for relation in elements:
        tags = relation.get("tags", {})
        if relation["type"] != "relation" or tags.get("amenity") != "parking":
            continue
        rings = defaultdict(list)
        for m in relation.get("members", []):
            if m["type"] == "way" and m["ref"] in ways:
                rings[m.get("role")].append(ways[m["ref"]]["nodes"])
        outer = rings["outer"]
        holes = [[project(*nodes[i]) for i in ring[:-1] if i in nodes] for ring in stitch(rings["inner"])]
        for index, ring in enumerate(stitch(outer)):
            poly = [project(*nodes[i]) for i in ring[:-1] if i in nodes]
            yield f"relation/{relation['id']}/{index}", tags, poly, [
                h for h in holes if len(h) >= 3 and point_in_poly(*h[0], poly)]


def lot_frame(poly):
    """The longest edge, extrema and row origin used by bake_osm.bake_extras."""
    a, b = max(zip(poly, poly[1:] + poly[:1]), key=lambda e: math.hypot(e[1][0] - e[0][0], e[1][1] - e[0][1]))
    length = math.hypot(b[0] - a[0], b[1] - a[1])
    ux, uz = (b[0] - a[0]) / length, (b[1] - a[1]) / length
    vx, vz = -uz, ux
    us = [(x - a[0]) * ux + (z - a[1]) * uz for x, z in poly]
    vs = [(x - a[0]) * vx + (z - a[1]) * vz for x, z in poly]
    o = [a[0] + ux * min(us) + vx * min(vs), a[1] + uz * min(us) + vz * min(vs)]
    return a, (ux, uz), o, (min(us), max(us), min(vs), max(vs))


def has_parked_car(poly, rect, frame, neighbours):
    """Match an extras bay to a surviving parked car, including a move by parked_thin."""
    (ax, az), (ux, uz), _, (umin, umax, vmin, vmax) = frame
    vx, vz = -uz, ux
    v = vmin + 2.5
    row = 0
    while v < vmax - 2.5:
        u = umin + 1.25
        yaw = round(math.atan2(-vx, -vz) + (math.pi if row % 2 else 0.0), 2)
        while u < umax - 1.25:
            cx, cz = ax + ux * u + vx * v, az + uz * u + vz * v
            h = (math.sin(cx * 3.1 + cz * 1.7) * 43758.5453) % 1.0
            if h < PARKED_FILL:
                colour = int(h * 1000) % CAR_COLOURS
                hits = neighbours.get((math.floor(cx), math.floor(cz)), ())
                if any(c == colour and abs(yaw - angle) < 0.011 and math.hypot(cx - x, cz - z) <= 0.7
                       for x, z, angle, c in hits):
                    corners = [(cx + ux * du + vx * dv, cz + uz * du + vz * dv)
                               for du in (-1.1, 1.1) for dv in (-2.3, 2.3)]
                    if all(point_in_poly(x, z, poly) and inside(rect, x, z) for x, z in corners):
                        return True
            u += 2.5
        row += 1
        v += 5.0 if row % 2 else 11.0
    return False


def from_osm(path, city):
    # The city's own outline (centrum.json bounds and outside), not bake_osm.map_shape(): that
    # still leaves out the north-east rectangle grafted on 5 Dec (#1319), so its lots were dropped.
    rect = Shape(city["bounds"], city.get("outside", []))
    neighbours = defaultdict(list)
    for car in parked_cars(city):
        x, z = car[:2]
        for i in range(math.floor(x - 0.7), math.floor(x + 0.7) + 1):
            for j in range(math.floor(z - 0.7), math.floor(z + 0.7) + 1):
                neighbours[i, j].append(car)
    candidates = []
    counts = Counter()
    for ident, tags, poly, holes in osm_parking(path):
        if tags.get("parking", "surface") != "surface":
            counts["parking type"] += 1
        elif len(poly) < 3 or abs(ring_area(poly)) < 60.0:
            counts["under 60 m²"] += 1
        elif not inside(rect, *centroid(poly)):
            counts["outside map"] += 1
        else:
            frame = lot_frame(poly)
            if not has_parked_car(poly, rect, frame, neighbours):
                counts["no surviving car"] += 1
                continue
            outline = clip_polygon(poly, rect)
            lot = {"p": [round(c, 3) for point in outline for c in point],
                   "o": [round(c, 6) for c in frame[2]], "u": [round(c, 9) for c in frame[1]],
                   "s": lot_surface(tags.get("surface"))}
            inner = [h for hole in holes if len(h := clip_polygon(hole, rect)) >= 3]
            if inner:
                lot["h"] = [[round(c, 3) for p in ring for c in p] for ring in inner]
            candidates.append([ident, list(centroid(poly)), lot])
    return candidates, counts


def local(x, z, origin, axis):
    x, z = x - origin[0], z - origin[1]
    ux, uz = axis
    return x * ux + z * uz, -x * uz + z * ux


def protected_box(centre, boxes):
    for name, box in boxes.items():
        x, z = local(*centre, box["o"], box["u"]) if "o" in box else centre
        left, top, right, bottom = box["rect"]
        if left <= x <= right and top <= z <= bottom:
            return name
    return None


def bounds(poly):
    xs, zs = zip(*poly)
    return min(xs), min(zs), max(xs), max(zs)


def edges(poly):
    return list(zip(poly, poly[1:] + poly[:1]))


def closest_point(p, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    length_sq = dx * dx + dz * dz
    if not length_sq:
        return a
    t = max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / length_sq))
    return a[0] + t * dx, a[1] + t * dz


def point_distance(p, segments):
    return min(math.dist(p, closest_point(p, a, b)) for a, b in segments)


def segment_distance(a, b, c, d):
    def side(p, q, r):
        return (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0])

    if (side(a, b, c) * side(a, b, d) <= 0 and side(c, d, a) * side(c, d, b) <= 0
            and all(max(a[k], b[k]) >= min(c[k], d[k]) and max(c[k], d[k]) >= min(a[k], b[k])
                    for k in (0, 1))):
        return 0.0
    return min(math.dist(a, closest_point(a, c, d)), math.dist(b, closest_point(b, c, d)),
               math.dist(c, closest_point(c, a, b)), math.dist(d, closest_point(d, a, b)))


def meets_edges(a, b, clearance):
    return any(segment_distance(p, q, r, s) <= clearance for p, q in a for r, s in b)


def polygon_hits(poly, poly_edges, other, other_edges, clearance=0.0):
    return (point_in_poly(*poly[0], other) or point_in_poly(*other[0], poly)
            or meets_edges(poly_edges, other_edges, clearance))


def footprint(centre, axis, half_width, half_length):
    x, z = centre
    ux, uz = axis
    return [(x + ux * u - uz * v, z + uz * u + ux * v)
            for u, v in [(-half_width, -half_length), (half_width, -half_length),
                         (half_width, half_length), (-half_width, half_length)]]


def row_start(row):
    return row // 2 * ROW_PITCH + row % 2 * BAY_DEPTH


def world(lot, u, v):
    x, z = lot["o"]
    ux, uz = lot["u"]
    return x + ux * u - uz * v, z + uz * u + ux * v


def bay_outline(lot, col, row):
    u, v = (col + 0.5) * BAY_WIDTH, row_start(row) + BAY_DEPTH / 2
    return footprint(world(lot, u, v), lot["u"], BAY_WIDTH / 2, BAY_DEPTH / 2)


def bay_slots(lot, poly):
    local_poly = [local(*p, lot["o"], lot["u"]) for p in poly]
    _, _, right, bottom = bounds(local_poly)
    lot_edges = edges(poly)
    for row in range(math.ceil(bottom / ROW_PITCH) * 2):
        for col in range(math.ceil(right / BAY_WIDTH)):
            bay = bay_outline(lot, col, row)
            if polygon_hits(bay, edges(bay), poly, lot_edges):
                yield col, row, bay


def bay_runs(slots):
    """Group sorted (column, row) slots, with a missing column ending a run."""
    for row, row_slots in groupby(slots, key=lambda slot: slot[1]):
        columns = (col for col, _ in row_slots)
        first = last = next(columns)
        for col in columns:
            if col != last + 1:
                yield [row, first, last + 1]
                first = col
            last = col
        yield [row, first, last + 1]


def row_paint(runs):
    """Each row has two rims and all its dividers. Merge the shared paint once."""
    horizontal = defaultdict(list)
    vertical = defaultdict(list)
    for row, first, end in runs:
        front, back = row_start(row), row_start(row) + BAY_DEPTH
        horizontal[front].append((first, end))
        horizontal[back].append((first, end))
        for col in range(first, end + 1):
            vertical[col].append((front, back))
    for lines, along in ((vertical, False), (horizontal, True)):
        for fixed, intervals in sorted(lines.items()):
            start, end = min(intervals)
            for a, b in sorted(intervals)[1:]:
                if a > end:
                    yield [start, fixed, end, fixed] if along else [fixed, start, fixed, end]
                    start = a
                end = max(end, b)
            yield [start, fixed, end, fixed] if along else [fixed, start, fixed, end]


def car_outline(car):
    # The parked body's footprint (map_builder.gd PARKED_FOOT), with its baked yaw.
    yaw = car[2]
    return footprint(car[:2], (math.cos(yaw), -math.sin(yaw)), 0.9, 2.1)


def trunk_radius(tree):
    # The lower trunk in map_builder.gd. Using unscaled height is conservative.
    return 0.3 * min(1.7, max(0.6, 0.55 + tree[2] / 28.0))


def indexed(shapes):
    return shapes, BoxIndex([bounds(shape) for shape in shapes])


class PathSegment:
    def __init__(self, a, b, length, width, kind, cap=None):
        self.a = a
        self.axis = ((b[0] - a[0]) / length, (b[1] - a[1]) / length)
        self.length = length
        self.half_width = width / 2
        self.cap = self.half_width if cap is None else cap
        self.kind = kind
        self.box = grow(bounds([a, b]), math.sqrt(2) * self.half_width)

    def hits(self, p, clearance):
        along, lateral = local(*p, self.a, self.axis)
        beyond = max(-along, along - self.length, 0.0)
        centre_distance = math.hypot(beyond, lateral)
        # Check the centreline clearance and the corners of the renderer's square caps.
        cap_distance = math.hypot(max(0.0, beyond - self.cap),
                                  max(0.0, abs(lateral) - self.half_width))
        if centre_distance < self.half_width + clearance or cap_distance < clearance:
            return centre_distance
        return None

    def targets(self, p):
        _, lateral = local(*p, self.a, self.axis)
        offset = math.copysign(self.half_width + PATH_CLEARANCE, lateral)
        ux, uz = self.axis
        for side in (offset, -offset):
            shift = side - lateral
            yield round(p[0] - uz * shift, 6), round(p[1] + ux * shift, 6)


class TreePaths:
    def __init__(self, city, walks):
        lines = [(points(path["p"]), path["w"], path["k"]) for path in city.get("paths", [])
                 if path["k"] in TREE_PATH_KINDS]
        lines.extend((walk["p"], walk["w"], "traced walk") for walk in walks)
        self.segments = []
        for line, width, kind in lines:
            cap = None
            if kind == "cyclecross":
                # _build_crossings: 2.2 m strip, 0.4 m squares centred 1.1 m off-axis.
                width, cap = 2.6, 1.1
            elif kind == "zebra":
                # map_builder.gd _zebra_bar uses the drawn bars, without extended caps.
                width, cap = max(3.6, width - 0.4), 0.0
            for a, b in zip(line, line[1:]):
                length = math.dist(a, b)
                if length >= 0.01:
                    self.segments.append(PathSegment(a, b, length, width, kind, cap))
        self.index = BoxIndex([segment.box for segment in self.segments])

    def hits(self, p):
        clearance = PATH_CLEARANCE - POSITION_EPSILON
        for i in self.index.meeting(grow(bounds([p]), clearance)):
            segment = self.segments[i]
            distance = segment.hits(p, clearance)
            if distance is not None:
                priority = TREE_PATH_PRIORITY.get(segment.kind, 2)
                yield priority, distance, i

    def offender(self, p):
        hit = min(self.hits(p), default=None)
        return None if hit is None else self.segments[hit[2]]

    def targets(self, path, p):
        # A traced ribbon can run over a slightly wider mapped one. Offer both
        # outer edges on the nearer side before trying the other side.
        near, _ = path.targets(p)
        side = local(*near, path.a, path.axis)[1]
        candidates = set()
        for _, _, i in self.hits(p):
            segment = self.segments[i]
            if abs(sum(a * b for a, b in zip(path.axis, segment.axis))) >= 0.95:
                candidates.update(segment.targets(p))
        return sorted(candidates, key=lambda q: (local(*q, path.a, path.axis)[1] * side < 0,
                                                  math.dist(p, q), q))


class Sidewalks:
    """Ground-level paved areas alongside the right side of baked kerbs."""

    def __init__(self, city):
        # map_builder.gd draws these from their mapped outlines. Width varies
        # along the street. The road's w/wv describes carriageway asphalt.
        surfaces = (a for a in city.get("surfaces", [])
                    if a["k"] == "paving" and a.get("dk", -1) < 0)
        self.paving, self.paving_index = indexed(
            [poly for a in surfaces if len(poly := points(a["p"])) >= 3])
        self.kerbs = []
        for run, kerb in enumerate(city.get("kerbs", [])):
            if kerb.get("dk", -1) >= 0:
                continue
            line = points(kerb["p"])
            station = 0.0
            for a, b in zip(line, line[1:]):
                length = math.dist(a, b)
                if length >= 0.02:
                    self.kerbs.append((run, station, PathSegment(a, b, length, 0.0, "kerb")))
                station += length
        index = BoxIndex([segment.box for _, _, segment in self.kerbs])
        self.near_paving = [sorted(index.meeting(grow(bounds(poly), SIDEWALK_TREE_INSET)))
                            for poly in self.paving]

    def matches(self, p):
        for paving in self.paving_index.meeting(bounds([p])):
            poly = self.paving[paving]
            if not point_in_poly(*p, poly):
                continue
            perimeter = edges(poly)
            for i in self.near_paving[paving]:
                run, station, segment = self.kerbs[i]
                along, lateral = local(*p, segment.a, segment.axis)
                if not (0.0 <= along <= segment.length and lateral >= 0.0):
                    continue
                ux, uz = segment.axis
                x, z = segment.a[0] + ux * along, segment.a[1] + uz * along
                q = x - uz * SIDEWALK_TREE_INSET, z + ux * SIDEWALK_TREE_INSET
                # Match only pavement that reaches this kerb along the trunk's
                # perpendicular. The granite extends 0.3 m into the pavement.
                if lateral <= SIDEWALK_TREE_INSET or (
                        point_in_poly(*q, poly) and not meets_edges([(p, q)], perimeter, 0.0)):
                    yield lateral, run, station + along, i, q, paving

    def hit(self, p):
        return min(self.matches(p), default=None)


class LotShape:
    def __init__(self, lot):
        self.outline = points(lot["p"])
        self.holes = [points(h) for h in lot.get("h", [])]
        self.edges = [edge for ring in [self.outline, *self.holes] for edge in edges(ring)]

    def contains(self, p):
        return point_in_poly(*p, self.outline) and not any(point_in_poly(*p, h) for h in self.holes)

    def depth(self, p):
        return point_distance(p, self.edges)

    def meets(self, other, clearance):
        return (self.contains(other.outline[0]) or other.contains(self.outline[0])
                or meets_edges(self.edges, other.edges, clearance))

    def hits_bay(self, bay, perimeter):
        return (self.contains(bay[0]) or point_in_poly(*self.outline[0], bay)
                or meets_edges(perimeter, self.edges, 0.0))

    def area(self):
        return abs(ring_area(self.outline)) - sum(abs(ring_area(hole)) for hole in self.holes)


def lot_shapes(lots):
    shapes = [LotShape(lot) for lot in lots]
    return shapes, BoxIndex([bounds(shape.outline) for shape in shapes])


def lot_neighbours(lot_index):
    """Visit nearby lots by decreasing paved area, with source order breaking ties."""
    shapes, index = lot_index
    areas = [shape.area() for shape in shapes]
    order = sorted(range(len(shapes)), key=lambda i: (-areas[i], i))
    priority = {i: rank for rank, i in enumerate(order)}
    for i in order:
        shape = shapes[i]
        neighbours = sorted(index.meeting(grow(bounds(shape.outline), LOT_JOIN)), key=priority.get)
        yield i, [j for j in neighbours if priority[j] < priority[i] and shape.meets(shapes[j], LOT_JOIN)]


def axes_differ(a, b):
    return abs(a[0] * b[0] + a[1] * b[1]) < GRID_ALIGNMENT_COS


def aligned_frames(shape, anchor):
    # Translate by full grid periods so aligned lots also share the grid's phase.
    left, top, _, _ = bounds([local(*p, anchor["o"], anchor["u"]) for p in shape.outline])
    for u, v in ((math.floor(left / BAY_WIDTH) * BAY_WIDTH, math.floor(top / ROW_PITCH) * ROW_PITCH),
                 (left, top)):
        yield {"o": [round(c, 6) for c in world(anchor, u, v)], "u": anchor["u"]}


def nearby(shapes_index, box):
    shapes, index = shapes_index
    return (shapes[i] for i in index.meeting(box))


class LotObstacles:
    def __init__(self, city, lod2_footprints, proof_beds, walks=()):
        self.walks = walks
        lines = (points(line["p"]) for line in city.get("lines", [])
                 if line["k"] in {"fence", "wall", "hedge"} and line.get("ty") != "removed")
        self.barriers = indexed([segment for line in lines for segment in zip(line, line[1:])])
        buildings = [points(b["p"]) for b in city.get("buildings", [])]
        buildings.extend(points(fp) for fp in lod2_footprints)
        self.buildings = indexed([poly for poly in buildings if len(poly) >= 3])
        green = [points(a["p"]) for a in city.get("areas", []) if a["k"] in GREEN]
        green.extend(points(a["p"]) for a in city.get("islands", []))
        green.extend(points(a["p"]) for a in city.get("surfaces", []) if a["k"] in {"flowerbed", "garden"})
        self.green = indexed([poly for poly in green + proof_beds if len(poly) >= 3])
        paths = (path for path in city.get("paths", []) if path["k"] not in {"cyclecross", "zebra"}
                 and path.get("dk", -1) < 0 and not path.get("bridge"))
        strips = []
        for path in paths:
            poly = points(path["p"])
            radius = path["w"] / 2
            for (ax, az), (bx, bz) in zip(poly, poly[1:]):
                length = math.hypot(bx - ax, bz - az)
                if length >= 0.01:
                    # Ground paths are drawn as square-capped strips.
                    strips.append(footprint(((ax + bx) / 2, (az + bz) / 2),
                                            ((bx - ax) / length, (bz - az) / length),
                                            length / 2 + radius, radius))
        self.paths = indexed(strips)

    def green_at(self, p):
        return any(point_in_poly(*p, poly) for poly in nearby(self.green, bounds([p])))

    def bay_conflict(self, bay, shape, trunks):
        perimeter = edges(bay)
        box = grow(bounds(bay), BAY_CLEARANCE)
        if (not shape.contains(bay[0]) or meets_edges(perimeter, shape.edges, BAY_CLEARANCE)
                or any(point_in_poly(*h[0], bay) for h in shape.holes)):
            return "edge"
        if any(point_in_poly(*a, bay) or meets_edges(perimeter, [(a, b)], BAY_CLEARANCE)
               for a, b in nearby(self.barriers, box)):
            return "barrier"
        if any(polygon_hits(bay, perimeter, poly, edges(poly), BAY_CLEARANCE)
               for poly in nearby(self.buildings, box)):
            return "building"
        if footprint_has_trunk(bay, perimeter, trunks, BAY_CLEARANCE):
            return "trunk"
        if any(polygon_hits(bay, perimeter, poly, edges(poly)) for poly in nearby(self.green, box)):
            return "green"
        if any(polygon_hits(bay, perimeter, poly, edges(poly)) for poly in nearby(self.paths, box)):
            return "path"
        return None


def footprint_has_trunk(poly, perimeter, trunks, clearance=0.0):
    box = grow(bounds(poly), clearance + 0.51)  # maximum radius of a rendered trunk
    return any(point_in_poly(*p, poly) or point_distance(p, perimeter) <= clearance + radius
               for p, radius in nearby_trunks(trunks, box))


def trunk_index(city):
    flat = city.get("trees3d", [])
    trees = [tuple(flat[i:i + 6]) for i in range(0, len(flat), 6)]
    return trees, BoxIndex([bounds([tree[:2]]) for tree in trees])


def nearby_trunks(trunks, box):
    trees, index = trunks
    return ((trees[i][:2], trunk_radius(trees[i])) for i in index.meeting(box))


def deep_lots(p, lots):
    shapes, index = lots
    return [i for i in sorted(index.meeting(bounds([p])))
            if shapes[i].contains(p) and shapes[i].depth(p) > TREE_DEPTH]


def tree_edge_target(p, shape):
    # Distance to the boundary decreases exactly along the ray to the nearest edge.
    # This gives the closest 1.2 m inset even at an inward corner of a concave lot.
    q = min((closest_point(p, a, b) for a, b in shape.edges), key=lambda q: math.dist(p, q))
    ratio = TREE_EDGE / math.dist(p, q)
    return tuple(round(v + (u - v) * ratio, 6) for u, v in zip(p, q))


def edit_trees(lot_index, obstacles, trunks, car_index, path_hits):
    trees, index = trunks
    moved = defaultdict(list)
    edits = {}
    for i, tree in enumerate(trees):
        if i in path_hits:
            continue
        p = tree[:2]
        inside = deep_lots(p, lot_index)
        if not inside or obstacles.green_at(p):
            continue
        lot = min(inside, key=lambda j: lot_index[0][j].depth(p))
        q = tree_edge_target(p, lot_index[0][lot])
        box = bounds([q])
        close = grow(box, TREE_SPACING)
        cell_x, cell_z = math.floor(q[0] / TREE_SPACING), math.floor(q[1] / TREE_SPACING)
        moved_near = (t for x in range(cell_x - 1, cell_x + 2) for z in range(cell_z - 1, cell_z + 2)
                      for t in moved[x, z])
        radius = trunk_radius(tree)
        blocked = (any(j != i and math.dist(q, trees[j][:2]) <= TREE_SPACING for j in index.meeting(close))
                   or any(math.dist(q, t) <= TREE_SPACING for t in moved_near)
                   or any(point_in_poly(*q, car) or point_distance(q, edges(car)) <= radius
                          for car in nearby(car_index, grow(box, radius)))
                   or any(point_distance(q, [line]) <= radius
                          for line in nearby(obstacles.barriers, grow(box, radius)))
                   or any(point_in_poly(*q, poly) for poly in nearby(obstacles.buildings, box))
                   or (deep_lots(q, lot_index) and not obstacles.green_at(q)))
        if blocked:
            edits[i] = ()
        else:
            edits[i] = q
            moved[cell_x, cell_z].append(q)
    return edits


def tree_edit_list(edits):
    return [[i, *edits[i]] for i in sorted(edits)]


def edit_paved_trees(city, trees, path_hits, paths, sidewalk_hits, sidewalks, lots,
                     lot_index, obstacles, trunks, cars):
    if not path_hits and not sidewalk_hits:
        return {}, {}, []

    bays = indexed([bay_outline(lot, col, row) for lot in lots for row, first, end in lot["r"]
                    for col in range(first, end)])
    roads = indexed(list(road_shapes(city, square_caps=True)))
    moved = defaultdict(list)
    edits = {}
    counts = defaultdict(Counter)
    pits = []

    def free(q, radius):
        if next(paths.hits(q), None) is not None:
            return False
        box = bounds([q])
        if any(math.dist(q, t) < PATH_TREE_SPACING
               for t, _ in nearby_trunks(trunks, grow(box, PATH_TREE_SPACING))):
            return False
        if deep_lots(q, lot_index) and not obstacles.green_at(q):
            return False
        # Painted bays retain the same trunk clearance used when laying out the rows.
        polygons = ((roads, radius), (obstacles.buildings, radius),
                    (cars, radius), (bays, radius + BAY_CLEARANCE))
        return (not any(point_in_poly(*q, poly) or point_distance(q, edges(poly)) <= clearance
                        for shapes, clearance in polygons for poly in nearby(shapes, grow(box, clearance)))
                and not any(point_distance(q, [line]) <= radius
                            for line in nearby(obstacles.barriers, grow(box, radius))))

    # Keep source order along each kerb. Adjacent runs can meet at a way split,
    # so also check nearby pits on the same side across run boundaries.
    for i, (_, run, _, kerb, target, paving) in sorted(sidewalk_hits.items(), key=lambda item: item[1][1:4]):
        q = tuple(round(v, 6) for v in target)
        axis = sidewalks.kerbs[kerb][2].axis
        pit = footprint(q, axis, TREE_PIT_HALF, TREE_PIT_HALF)
        if (all(point_in_poly(*corner, sidewalks.paving[paving]) for corner in pit)
                and free(q, TREE_PIT_HALF)
                and not any(polygon_hits(pit, edges(pit), road, edges(road), POSITION_EPSILON)
                            for road in nearby(roads, bounds(pit)))
                and all(math.dist(q, prev) >= SIDEWALK_TREE_SPACING - POSITION_EPSILON
                        or (run != prev_run and sum(a * b for a, b in zip(axis, prev_axis)) <= 0)
                        for prev, prev_axis, prev_run in pits)):
            edits[i] = q
            pits.append((q, axis, run))
            cx, cz = (math.floor(v / PATH_TREE_SPACING) for v in q)
            moved[cx, cz].append(q)
            counts["sidewalk"]["moved"] += 1
        else:
            edits[i] = ()
            counts["sidewalk"]["dropped"] += 1

    for i, (path, p) in sorted(path_hits.items()):
        radius = trunk_radius(trees[i])
        for q in paths.targets(path, p):
            cx, cz = (math.floor(v / PATH_TREE_SPACING) for v in q)
            neighbours = (t for x in range(cx - 1, cx + 2) for z in range(cz - 1, cz + 2)
                          for t in moved.get((x, z), ()))
            if (any(math.dist(q, t) < PATH_TREE_SPACING for t in neighbours)
                    or not free(q, radius) or sidewalks.hit(q) is not None):
                continue
            edits[i] = q
            moved[cx, cz].append(q)
            counts[path.kind]["moved"] += 1
            break
        else:
            edits[i] = ()
            counts[path.kind]["dropped"] += 1
    return edits, counts, [[*q, math.atan2(axis[1], axis[0])] for q, axis, _ in pits]


def fit_parking_grid(lot, shape, neighbours, obstacles, trunks, min_run):
    counts = Counter()
    slots = {}
    for col, row, bay in bay_slots(lot, shape.outline):
        reason = (obstacles.bay_conflict(bay, shape, trunks) if lot["s"] == "asphalt"
                  else "surface")
        perimeter = edges(bay)
        for other_shape, other_axis, painted, originally_different in neighbours:
            separated = originally_different or axes_differ(lot["u"], other_axis)
            clearance = GRID_CLEARANCE if separated else 0.0
            if reason:
                break
            if ((separated and other_shape.hits_bay(bay, perimeter))
                    or any(polygon_hits(bay, perimeter, other, edges(other), clearance)
                           for other in nearby(painted, grow(bounds(bay), clearance)))):
                reason = "grid"
        if reason:
            counts[reason] += 1
        else:
            slots[col, row] = bay
    runs = []
    kept = {}
    for row, first, end in bay_runs(slots):
        if end - first < min_run:
            counts["short runs"] += 1
            counts["short bays"] += end - first
        else:
            runs.append([row, first, end])
            kept.update(((col, row), slots[col, row]) for col in range(first, end))
    counts["runs"] = len(runs)
    counts["kept"] = len(kept)
    return runs, kept, counts


def realign_cars(lot, bays, owned, cars, car_shapes, dropped):
    """Fit all surviving cars to distinct nearby bays, or keep their original grid."""
    options = {}
    owned = set(owned)
    static = indexed([poly for i, poly in enumerate(car_shapes) if i not in owned and i not in dropped])
    ux, uz = lot["u"]
    yaw = math.atan2(uz, -ux)
    for i in sorted(owned):
        available = []
        for col, row in bays:
            centre = world(lot, (col + 0.5) * BAY_WIDTH, row_start(row) + BAY_DEPTH / 2)
            distance = math.dist(centre, cars[i][:2])
            if distance > CAR_MOVE_LIMIT:
                continue
            angle = yaw + (math.pi if row % 2 else 0)
            target = (*[round(c, 6) for c in centre], round(angle, 6))
            body = car_outline(target)
            if not any(polygon_hits(body, edges(body), other, edges(other))
                       for other in nearby(static, bounds(body))):
                available.append((distance, (col, row), target))
        options[i] = sorted(available)

    matches = {}

    def assign(i, seen):
        for _, bay, target in options[i]:
            if bay in seen:
                continue
            seen.add(bay)
            if bay not in matches or assign(matches[bay][0], seen):
                matches[bay] = [i, *target]
                return True
        return False

    if all(assign(i, set()) for i in sorted(owned, key=lambda i: (len(options[i]), i))):
        return sorted(matches.values())
    return None


def apply_rules(lots, city, obstacles, min_run=MIN_RUN):
    lots = [dict(lot) for lot in lots]
    lot_index = lot_shapes(lots)
    cars = parked_cars(city)
    car_shapes = [car_outline(car) for car in cars]
    source = trunk_index(city)
    trees = source[0]
    paths = TreePaths(city, obstacles.walks)
    sidewalks = Sidewalks(city)
    sidewalk_hits = {i: hit for i, tree in enumerate(trees) if (hit := sidewalks.hit(tree[:2])) is not None}
    path_hits = {i: (path, tree[:2]) for i, tree in enumerate(trees)
                 if i not in sidewalk_hits and (path := paths.offender(tree[:2])) is not None}
    lot_edits = edit_trees(lot_index, obstacles, source, indexed(car_shapes), path_hits | sidewalk_hits)
    for i, q in lot_edits.items():
        if not q:
            continue
        if (hit := sidewalks.hit(q)) is not None:
            sidewalk_hits[i] = hit
        elif (path := paths.offender(q)) is not None:
            path_hits[i] = path, q

    # Lay out the lot with trees that already have final positions. Every path
    # offender must vacate its old position, and its new one must respect the paint.
    corrected = dict(city)
    pending_drops = dict.fromkeys(path_hits | sidewalk_hits, ())
    apply_lot_edits(corrected, {"lots": [], "tree_edits": tree_edit_list(lot_edits | pending_drops)})
    trunks = trunk_index(corrected)

    neighbours = list(lot_neighbours(lot_index))
    priority = {i: rank for rank, (i, _) in enumerate(neighbours)}
    owned = defaultdict(list)
    dropped = set()
    # Unpainted cars can stay if their own body fits. In overlaps the larger lot
    # owns the car, so realigning the smaller grid doesn't move it.
    for i, (car, poly) in enumerate(zip(cars, car_shapes)):
        p = car[:2]
        perim = edges(poly)
        for j in sorted(lot_index[1].meeting(bounds([p])), key=priority.get):
            if not point_in_poly(*p, lot_index[0][j].outline):
                continue
            if (any(point_in_poly(*a, poly) or meets_edges(perim, [(a, b)], 0.0)
                    for a, b in nearby(obstacles.barriers, bounds(poly)))
                    or footprint_has_trunk(poly, perim, trunks)):
                lots[j].setdefault("c", []).append(i)
                dropped.add(i)
            else:
                owned[j].append(i)
            break

    bay_counts = Counter()
    painted = {}
    shapes = lot_index[0]
    original_axes = [lot["u"] for lot in lots]
    for i, near in neighbours:
        lot = lots[i]
        larger = [(j, axes_differ(original_axes[i], original_axes[j]))
                  for j in near if lots[j]["s"] == "asphalt"]
        constraints = [(shapes[j], lots[j]["u"], painted[j], different)
                       for j, different in larger]
        runs, bays, counts = fit_parking_grid(lot, shapes[i], constraints, obstacles, trunks, min_run)
        if lot["s"] == "asphalt":
            anchor = next((lots[j] for j, different in larger
                           if different or axes_differ(lot["u"], lots[j]["u"])), None)
            for frame in aligned_frames(shapes[i], anchor) if anchor else ():
                aligned = dict(lot, **frame)
                trial_runs, trial_bays, trial_counts = fit_parking_grid(
                    aligned, shapes[i], constraints, obstacles, trunks, min_run)
                if trial_runs:
                    moves = realign_cars(aligned, trial_bays, owned[i], cars, car_shapes, dropped)
                    if moves is not None:
                        lot.update(aligned)
                        runs, bays, counts = trial_runs, trial_bays, trial_counts
                        counts["aligned lots"] += 1
                        if moves:
                            lot["cm"] = moves
                        for index, x, z, angle in moves:
                            car_shapes[index] = car_outline((x, z, angle))
                        break
        lot["r"] = runs
        lot["m"] = list(row_paint(runs))
        painted[i] = indexed(list(bays.values()))
        bay_counts.update(counts)

    final_cars = indexed([poly for i, poly in enumerate(car_shapes) if i not in dropped])
    paved_edits, tree_counts, pits = edit_paved_trees(city, trees, path_hits, paths, sidewalk_hits,
                                                    sidewalks, lots, lot_index, obstacles, trunks, final_cars)
    tree_counts["lot"] = Counter("moved" if q else "dropped" for i, q in lot_edits.items()
                                 if i not in paved_edits)
    bake = {"lots": lots, "tree_edits": tree_edit_list(lot_edits | paved_edits), "tree_pits": pits}
    corrected = dict(city)
    apply_lot_edits(corrected, bake)
    add_tree_beds(lots, lot_index, trunk_index(corrected), obstacles, final_cars)
    return bake, bay_counts, tree_counts


def add_tree_beds(lots, lot_index, trunks, obstacles, cars):
    """Fit a small soil bed around exposed asphalt-edge trunks that have room for one."""
    shapes, index = lot_index
    for tree in trunks[0]:
        p = tree[:2]
        box = bounds([p])
        for i in sorted(index.meeting(box)):
            shape = shapes[i]
            if lots[i]["s"] != "asphalt" or not shape.contains(p) or obstacles.green_at(p):
                continue
            room = min(0.7, shape.depth(p))
            room = min([room, *(point_distance(p, edges(car))
                                for car in nearby(cars, grow(box, room)))])
            room = min([room, *(point_distance(p, [line])
                                for line in nearby(obstacles.barriers, grow(box, room)))])
            if room >= trunk_radius(tree) + 0.12:
                lots[i].setdefault("g", []).append([*p, math.floor(room * 100) / 100])
            break


def read_obstacles(city):
    lod2_path = MAP / "lod2.json"
    lod2 = read(lod2_path) if lod2_path.exists() else {}
    proof = read(GROUND_POC) if GROUND_POC.exists() else {}
    beds = [list(map(tuple, bed)) for bed in proof.get("beds", [])]
    return LotObstacles(city, lod2.get("footprints", []), beds, proof.get("walks", []))


def road_shapes(city, square_caps=False):
    """Road strips with their baked width and lateral offset, including tapered edges."""
    for road in city.get("roads", []):
        pts = points(road["p"])
        offsets = road.get("cv", [road.get("c", 0.0)] * len(pts))
        widths = road.get("wv", [road["w"]] * len(pts))
        segments = [(a, b, ca, cb, wa, wb)
                    for a, b, ca, cb, wa, wb in zip(pts, pts[1:], offsets, offsets[1:], widths, widths[1:])
                    if a != b]
        for i, (a, b, ca, cb, wa, wb) in enumerate(segments):
            length = math.dist(a, b)
            nx, nz = (a[1] - b[1]) / length, (b[0] - a[0]) / length
            if square_caps and i == 0:
                a = a[0] - nz * wa / 2, a[1] + nx * wa / 2
            if square_caps and i == len(segments) - 1:
                b = b[0] + nz * wb / 2, b[1] - nx * wb / 2
            yield [(x + nx * offset, z + nz * offset)
                   for (x, z), offset in [(a, ca - wa / 2), (a, ca + wa / 2),
                                          (b, cb + wb / 2), (b, cb - wb / 2)]]
        # The ribbon joins and ends are round like the asphalt in the builder.
        centres = offset_line(pts, road.get("c", 0.0))
        for (x, z), width in zip(centres, widths):
            r = width * 0.5
            yield [(x + r * nx, z + r * nz) for nx, nz in ROUND_JOIN]
    for area in city.get("carriage", []):
        if area.get("tn", -1) < 0:
            yield points(area["p"])


def exclusions(city):
    shapes = (
        (points(lot["p"]) for lot in read(PKIN)["parking"]),
        (poly for area in city.get("surfaces", []) if area["k"] == "parking"
         for poly in [points(area["p"])] if point_in_poly(*PORT_LOT, poly)),
        (points(area["p"]) for area in city["areas"] if area["k"] in {"plaza", "grass", "park", "pitch", "water"}),
        road_shapes(city),
    )
    groups = [[poly for poly in group if len(poly) >= 3] for group in shapes]
    return [(group, BoxIndex([bounds(poly) for poly in group])) for group in groups]


def overlap_shares(rings, box, nearby, px):
    """Measure intersection with the union of the obstructing surfaces at texel centres."""
    left, top, right, bottom = box
    grid = Grid(math.ceil((right - left) / px), math.ceil((bottom - top) / px), left, top, px)
    lot = bytearray(grid.size)
    paint(lot, grid.polygon(rings), 1)
    total = lot.count(1)
    shares = []
    union = bytearray(grid.size)
    for polygons in nearby:
        cover = bytearray(grid.size)
        for shape in polygons:
            spans = list(grid.polygon([shape]))
            paint(cover, spans, 1)
            paint(union, spans, 1)
        shares.append(sum(a & b for a, b in zip(lot, cover)) / total)
    return shares + [sum(a & b for a, b in zip(lot, union)) / total]


def skip_rule(centre, lot, boxes, indexed):
    protected = protected_box(centre, boxes)
    if protected:
        return "protected " + protected
    poly = points(lot["p"])
    rings = [poly, *(points(h) for h in lot.get("h", []))]
    box = bounds(poly)
    nearby = [[group[i] for i in index.meeting(box)] for group, index in indexed]
    if not any(nearby):
        return None
    shares = overlap_shares(rings, box, nearby, 0.25)
    if any(abs(share - MAX_OVERLAP) < 0.025 for share in shares):
        shares = overlap_shares(rings, box, nearby, 0.0625)
    for rule, share in zip((*OVERLAP_RULES, "combined overlap"), shares):
        if share > MAX_OVERLAP:
            return rule
    return None


def select(candidates, city):
    boxes = read(PROTECTED)
    indexed = exclusions(city)
    kept = []
    skips = Counter()
    for ident, centre, lot in candidates:
        rule = skip_rule(centre, lot, boxes, indexed)
        if rule:
            skips[rule] += 1
        else:
            kept.append(dict(lot, id=ident))
    return kept, skips


def describe(counts, rules):
    return ", ".join(f"{rule} {counts[rule]}" for rule in rules)


def describe_skips(skips):
    rules = (*OVERLAP_RULES, "combined overlap", *("protected " + name for name in read(PROTECTED)))
    return describe(skips, rules)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("osm", type=Path, default=OSM, nargs="?")
    parser.add_argument("--min-run", type=int, default=MIN_RUN)
    args = parser.parse_args()
    if args.min_run < 1:
        parser.error("--min-run must be positive")
    # The lots read LoD2 footprints and terrain from the map pack; a stale pack bakes a
    # lots.json that CI's fresh bake can't reproduce (2026-12-13, #1343). Check it first.
    import map_pack
    if not map_pack.have_pack(map_pack.load_manifest()):
        sys.exit("bake_lots: game/map is not map pack %d (python3 -I tools/map_pack.py fetch)"
                 % map_pack.load_manifest()["version"])
    city = read(MAP / "centrum.json")
    candidates, counts = from_osm(args.osm, city)
    kept, skips = select(candidates, city)
    bake, bays, trees = apply_rules(kept, city, read_obstacles(city), args.min_run)
    lots = bake["lots"]
    with OUTPUT.open("w", encoding="utf-8") as dest:
        dest.write('{\n"lots":[\n' + record_lines(lots) + '\n],\n"tree_edits":[\n'
                   + record_lines(bake["tree_edits"]) + '\n],\n"tree_pits":[\n'
                   + record_lines(bake["tree_pits"]) + "\n]\n}\n")
    write_records(CANDIDATES, candidates)
    print("lots before overlap: " + describe(counts, ("parking type", "under 60 m²", "outside map", "no surviving car")))
    print(f"lots: {len(kept)} kept of {len(candidates)} with parked cars, skipped {describe_skips(skips)}")
    print("surfaces: " + describe(Counter(lot["s"] for lot in lots), ("asphalt", "gravel", "pavers")))
    print(f"rows: {bays['runs']} runs, {bays['kept']} bays kept, "
          f"{bays['short runs']} short runs dropped ({bays['short bays']} bays, minimum {args.min_run})")
    print("other bays dropped: " + describe(bays, ("edge", "barrier", "building", "trunk", "green", "path", "surface", "grid")))
    for kind in ("lot", *TREE_PATH_KINDS, "sidewalk"):
        counts = trees.get(kind, Counter())
        print(f"trees ({kind}): {counts['moved']} moved, {counts['dropped']} dropped")
    print(f"cars: {sum(len(lot.get('c', [])) for lot in lots)} dropped, "
          f"{sum(len(lot.get('cm', [])) for lot in lots)} moved across {bays['aligned lots']} realigned lots")


if __name__ == "__main__":
    main()
