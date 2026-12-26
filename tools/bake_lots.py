"""Bake surface parking, whole painted bays and tree/car edits from staged OSM.

Usage: python3 -I tools/bake_lots.py [--min-run N] [osm_demo.json]
Writes game/map/lots.json and the raw-derived tools/lot_candidates.json CI fixture.
The latter includes protected and overlapping candidates so smoke can check coverage
without a raw OSM download. Each output lot stores its row frame, surface `s`, runs
`r` (row, first column, end column exclusive), and paint segments `m` (two endpoints
in bay columns and row-depth metres). Independently aligned runs have `frames`
[x, z, ux, uz, parallel] indexed by row, with a fifth paint value identifying
the frame. The document keeps lot records in `lots` and
one `tree_edits` list of [index] drops and [index, x, z] moves. Lot records keep
`c` for dropped cars and `cm` (index, x, z, yaw) for realigned cars.
Asphalt lots store through-road fill cuts in `q`. The document's `lot_entries`
list stores the swept mouths shared by the visible and felt street kerbs.
Street tree pits store [x, z, angle] at each retained sidewalk tree. The sector
split applies the edits before filing the points. centrum.json stays the source
for each run.
"""
import argparse
from collections import Counter, defaultdict, deque
from dataclasses import dataclass
from itertools import groupby
import json
import math
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bake_ground_mix import Grid, MAP, OSM, ROOT, paint, points
from bake_osm import (CAR_COLOURS, DRIVABLE, PARKED_FILL, centroid, clip_polygon, inside,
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
OVERLAP_RULES = ("pkin_grounds", "port_bridge", "areas", "through roads")
MAX_OVERLAP = 0.20
ROUND_JOIN = [(math.cos(i * math.tau / 16), math.sin(i * math.tau / 16)) for i in range(16)]
GRAVEL = {"gravel", "fine_gravel", "compacted", "dirt", "ground", "unpaved"}
PAVERS = {"paving_stones", "sett"}
GREEN = {"grass", "park", "pitch"}
BAY_CLEARANCE = 0.5
BAY_WIDTH = 2.5
BAY_DEPTH = 5
ACCESS_REACH = 3.0
AISLE_WIDTH = 6.0
PAINT_INSET = 0.07  # Hold the full 0.13 m rim inside the lot.
TURN_RADIUS = 4.5  # Allow room for the outside front corner at a driveway mouth.
ROW_PITCH = 16
MIN_RUN = 4
LOT_JOIN = 1.0
GRID_CLEARANCE = 3.0
GRID_ALIGNMENT_COS = math.cos(math.radians(5))
CAR_MOVE_LIMIT = 8.0
CAR_HALF_WIDTH = 0.9
CAR_HALF_LENGTH = 2.1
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
# Rows set by hand from photos on a wide square (map keys written by their ground passes), not scanned
# street trees: one at least SQUARE_TREE_KERB from every kerb keeps its place instead of moving to the kerb.
SQUARE_TREE_KEYS = ("mdm_square_trees", "zbawiciela_trees", "pkin_trees", "marszalkowska_trees")
SQUARE_TREE_KERB = 2.0


# Lots whose mapped surface is wrong, from photos: way -> the surface it has.
SURFACE_FIXES = {
    "way/1021108488": "gravel",  # behind the Supreme Court: bare sand between the trees (3D view, plac Krasińskich reel 2026-12-23)
    "way/256928180": "pavers",    # the POLIN museum's car park: pale setts, orthophoto (2026-12-24)
}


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
    flat = city.get("parked", [])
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
                   "s": SURFACE_FIXES.get(ident) or lot_surface(tags.get("surface"))}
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


def row_geometry(lot, row):
    if "frames" in lot:
        x, z, ux, uz, parallel = lot["frames"][row]
        return (x, z), (ux, uz), parallel
    return world(lot, 0, row_start(row)), lot["u"], False


def bay_pose(lot, col, row):
    (x, z), (ux, uz), parallel = row_geometry(lot, row)
    width, depth = (BAY_DEPTH, BAY_WIDTH) if parallel else (BAY_WIDTH, BAY_DEPTH)
    distance = (col + 0.5) * width
    centre = (x + ux * distance - uz * depth / 2, z + uz * distance + ux * depth / 2)
    return centre, (-uz, ux) if parallel else (ux, uz)


def bay_outline(lot, col, row):
    centre, axis = bay_pose(lot, col, row)
    return footprint(centre, axis, BAY_WIDTH / 2, BAY_DEPTH / 2)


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
    return footprint(car[:2], (math.cos(yaw), -math.sin(yaw)), CAR_HALF_WIDTH, CAR_HALF_LENGTH)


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

    def outline(self):
        middle = (self.a[0] + self.axis[0] * self.length / 2,
                  self.a[1] + self.axis[1] * self.length / 2)
        return footprint(middle, self.axis, self.length / 2 + self.cap, self.half_width)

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


def path_segments(line, width, kind):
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
            yield PathSegment(a, b, length, width, kind, cap)


class TreePaths:
    def __init__(self, city, walks):
        lines = [(points(path["p"]), path["w"], path["k"]) for path in city.get("paths", [])
                 if path["k"] in TREE_PATH_KINDS]
        lines.extend((walk["p"], walk["w"], "traced walk") for walk in walks)
        self.segments = [piece for line, width, kind in lines for piece in path_segments(line, width, kind)]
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
        self.square_trees = {tuple(p) for key in SQUARE_TREE_KEYS for p in city.get(key, [])}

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
        found = min(self.matches(p), default=None)
        if found is not None and tuple(p) in self.square_trees and found[0] >= SQUARE_TREE_KERB:
            return None
        return found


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


def nearby(shapes_index, box):
    shapes, index = shapes_index
    return (shapes[i] for i in index.meeting(box))


class LotObstacles:
    def __init__(self, city, lod2_footprints, proof_beds, walks=(), entries=()):
        self.walks = walks
        self.barriers = indexed([segment for line in city.get("lines", [])
                                 if line["k"] in {"fence", "wall", "hedge"} and line.get("ty") != "removed"
                                 for segment in barrier_segments(line)])
        buildings = [points(b["p"]) for b in city.get("buildings", [])]
        buildings.extend(points(fp) for fp in lod2_footprints)
        self.buildings = indexed([poly for poly in buildings if len(poly) >= 3])
        green = [points(a["p"]) for a in city.get("areas", []) if a["k"] in GREEN]
        green.extend(points(a["p"]) for a in city.get("islands", []))
        green.extend(points(a["p"]) for a in city.get("surfaces", []) if a["k"] in {"flowerbed", "garden"})
        self.green = indexed([poly for poly in green + proof_beds if len(poly) >= 3])
        paths = [(points(path["p"]), path["w"], path["k"]) for path in city.get("paths", [])
                 if at_ground(path)]
        paths.extend((points(step["p"]), 2.4, "steps") for step in city.get("steps", []))
        self.paths = indexed([piece.outline() for line, width, kind in paths
                              for piece in path_segments(line, width, kind)])
        self.traced_walks = indexed([piece.outline() for walk in walks
                                     for piece in path_segments(walk["p"], walk["w"], "traced walk")])
        self.entries = [outline for entry in entries if (outline := entry_outline(entry))]
        self.roads = RoadAccess(city, self.entries, self.barriers, self.buildings)

    def green_at(self, p):
        return any(point_in_poly(*p, poly) for poly in nearby(self.green, bounds([p])))

    def bay_conflict(self, bay, shape, trunks, aisles):
        perimeter = edges(bay)
        box = grow(bounds(bay), BAY_CLEARANCE)
        if (not shape.contains(bay[0]) or meets_edges(perimeter, shape.edges, PAINT_INSET)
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
        for label, strips in (("path", self.paths), ("traced walk", self.traced_walks),
                              ("entry", self.roads.entries), ("road", self.roads.through),
                              ("aisle", aisles), ("road", self.roads.service_pavement)):
            if any(polygon_hits(bay, perimeter, poly, edges(poly), BAY_CLEARANCE)
                   for poly in nearby(strips, box)):
                return label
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


def hits_index(poly, shapes, clearance=0.0):
    perimeter = edges(poly)
    return any(polygon_hits(poly, perimeter, other, edges(other), clearance)
               for other in nearby(shapes, grow(bounds(poly), clearance)))


def point_hits_index(p, shapes, clearance):
    return any(point_in_poly(*p, poly) or point_distance(p, edges(poly)) <= clearance
               for poly in nearby(shapes, grow(bounds([p]), clearance)))


def edit_trees(lot_index, obstacles, trunks, car_index, path_hits, access):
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
        blocked = (point_hits_index(q, access, radius)
                   or any(j != i and math.dist(q, trees[j][:2]) <= TREE_SPACING for j in index.meeting(close))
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
                     lot_index, obstacles, trunks, cars, access):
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
        polygons = ((roads, radius), (access, radius), (obstacles.buildings, radius),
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


def strip_intervals(segments, v, half_depth, margin):
    """Project a polygon into a row. Include its interior and the portions of
    its edges inside the clearance band, even for holes smaller than a bay."""
    lo, hi = v - half_depth - margin, v + half_depth + margin
    crossings = []
    for (x, y), (u, z) in segments:
        if y > z:
            x, y, u, z = u, z, x, y
        if z < lo or y > hi:
            continue
        slope = (u - x) / (z - y) if z > y else 0.0
        left = x + slope * max(0, lo - y)
        right = u - slope * max(0, z - hi)
        yield min(left, right) - margin, max(left, right) + margin
        if y <= v < z:
            crossings.append(x + slope * (v - y))
    crossings.sort()
    yield from zip(crossings[::2], crossings[1::2])


def open_spans(outline, blockers, v, depth, minimum):
    half = depth / 2
    occupied = []
    # The outside boundary blocks only its edges. Test the intervening spans
    # against the outline so a concave lot can have several rows at one depth.
    for edge in edges(outline):
        occupied.extend(strip_intervals([edge], v, half, PAINT_INSET + 0.002))
    for low, high, segments, margin in blockers:
        if low <= v + half and high >= v - half:
            occupied.extend(strip_intervals(segments, v, half, margin))
    end = None
    for left, right in sorted(occupied):
        if end is not None and left - end >= minimum and point_in_poly((left + end) / 2, v, outline):
            yield end, left
        end = max(end, right) if end is not None else right


@dataclass
class Row:
    start: tuple
    axis: tuple
    count: int
    parallel: bool

    @property
    def pitch(self):
        return BAY_DEPTH if self.parallel else BAY_WIDTH

    @property
    def depth(self):
        return BAY_WIDTH if self.parallel else BAY_DEPTH

    def centre(self, along):
        ux, uz = self.axis
        x, z = self.start
        return x + ux * along - uz * self.depth / 2, z + uz * along + ux * self.depth / 2

    def outline(self):
        half = self.count * self.pitch / 2
        return footprint(self.centre(half), self.axis, half, self.depth / 2)

    def lane(self, side):
        """Six metres of manoeuvring space along the open face of a row."""
        half = self.count * self.pitch / 2
        x, z = self.centre(half)
        ux, uz = self.axis
        offset = side * (self.depth + AISLE_WIDTH) / 2
        return footprint((x - uz * offset, z + ux * offset), self.axis, half, AISLE_WIDTH / 2)

    def frame(self):
        x, z = self.start
        ux, uz = self.axis
        return [round(x, 6), round(z, 6), round(ux, 9), round(uz, 9), self.parallel]


def row_obstacles(shape, neighbours, obstacles, trunks, aisles):
    box = grow(bounds(shape.outline), GRID_CLEARANCE)
    for group, margin in ((obstacles.paths, BAY_CLEARANCE), (obstacles.traced_walks, BAY_CLEARANCE),
                          (obstacles.roads.entries, BAY_CLEARANCE), (obstacles.barriers, BAY_CLEARANCE),
                          (obstacles.buildings, BAY_CLEARANCE), (obstacles.green, 0),
                          (obstacles.roads.through, BAY_CLEARANCE), (aisles, BAY_CLEARANCE),
                          (obstacles.roads.service_pavement, BAY_CLEARANCE)):
        for poly in nearby(group, box):
            yield poly, margin
    for hole in shape.holes:
        yield hole, PAINT_INSET
    for p, radius in nearby_trunks(trunks, box):
        yield [p, p], radius + BAY_CLEARANCE
    for other_shape, other_bays in neighbours:
        yield other_shape.outline, 0.0
        for bay in nearby(other_bays, box):
            yield bay, GRID_CLEARANCE


def row_axes(shape, directions):
    """Try both sides of each mapped drive, then the longest usable frontages."""
    seen = []
    for a, b, radius in sorted(directions, key=lambda segment: -math.dist(*segment[:2])):
        length = math.dist(a, b)
        if length >= BAY_DEPTH:
            axis = ((b[0] - a[0]) / length, (b[1] - a[1]) / length)
            yield axis, (a, b), radius
            if len(seen) < 5 and all(axes_differ(axis, other) for other in seen):
                seen.append(axis)
    for a, b in sorted(edges(shape.outline), key=lambda edge: -math.dist(*edge))[:6]:
        length = math.dist(a, b)
        if length < BAY_DEPTH:
            continue
        axis = ((b[0] - a[0]) / length, (b[1] - a[1]) / length)
        if all(abs(axis[0] * x + axis[1] * z) < 0.99985 for x, z in seen):
            seen.append(axis)
    for axis in seen:
        yield axis, None, 0


def row_options(lot, shape, directions, obstacles, cars, min_run):
    """Search continuous spans along an aisle instead of snapping to a lot-wide grid."""
    for axis, anchor, radius in row_axes(shape, directions):
        def project_point(p):
            return local(*p, lot["o"], axis)

        outline = [project_point(p) for p in shape.outline]
        left, top, right, bottom = bounds(outline)
        if right - left < min_run * BAY_WIDTH:
            continue
        blockers = []
        for poly, margin in obstacles:
            projected = [project_point(p) for p in poly]
            x0, z0, x1, z1 = bounds(projected)
            margin += 0.002  # Leave room for serialising the frame and its unit vector.
            if x0 <= right + margin and x1 >= left - margin:
                blockers.append((z0 - margin, z1 + margin, edges(projected), margin))
        projected_cars = [project_point(p) for p in cars]
        for parallel in (False, True):
            pitch, depth = (BAY_DEPTH, BAY_WIDTH) if parallel else (BAY_WIDTH, BAY_DEPTH)
            if right - left < min_run * pitch:
                continue
            if anchor is not None:
                offset = radius + BAY_CLEARANCE + depth / 2 + 0.005
                first, last = map(project_point, anchor)
                depths = [first[1] + sign * offset for sign in (-1, 1)]
            else:
                inset = depth / 2 + PAINT_INSET + 0.01
                depths = [v + sign * inset for _, v in outline for sign in (-1, 1)]
                depths.extend(v for _, v in projected_cars)
                depths.extend(top + inset + j * 0.5 for j in range(int((bottom - top) * 2)))
            seen = set()
            for v in depths:
                if v < top + depth / 2 or v > bottom - depth / 2 or round(v, 2) in seen:
                    continue
                seen.add(round(v, 2))
                for start, end in open_spans(outline, blockers, v, depth, min_run * pitch):
                    if anchor and (start > last[0] or end < first[0]):
                        continue
                    count = int((end - start) / pitch)
                    u = (start + end - count * pitch) / 2
                    corner = world({"o": lot["o"], "u": axis}, u, v - depth / 2)
                    row = Row(corner, axis, count, parallel)
                    # Prefer long, regular runs serving nearby source cars. An
                    # aisle-aligned row takes precedence over a crosswise one.
                    reach = {}
                    for i, (x, z) in enumerate(projected_cars):
                        along = max(u + pitch / 2 - x, x - (u + count * pitch - pitch / 2), 0)
                        distance = math.hypot(along, z - v)
                        if distance < CAR_MOVE_LIMIT:
                            reach[i] = 1 - distance / (CAR_MOVE_LIMIT * 2)
                    score = count + 2 * min(sum(reach.values()), count)
                    if anchor is None and not axes_differ(axis, lot["u"]):
                        score *= 1.5
                    if anchor is not None:
                        sides = (1 if v < first[1] else -1,)
                    else:
                        sides = (1, -1) if v < (top + bottom) / 2 else (-1, 1)
                    yield score, row, reach, sides


def overlaps_row(outline, rows, clearance=0.0):
    x0, z0, x1, z1 = grow(bounds(outline), clearance)
    return any(a <= x1 and b <= z1 and c >= x0 and d >= z0
               and polygon_hits(outline, edges(outline), other, edges(other), clearance)
               for (a, b, c, d), other in rows)


def fit_parking_grid(lot, shape, neighbours, obstacles, trunks, min_run, access, aisles, cars):
    reachable, directions = access
    lot["r"], lot["m"] = [], []
    lot.pop("frames", None)
    if lot["s"] != "asphalt" or not reachable:
        return {}, Counter({"surface" if lot["s"] != "asphalt" else "no access": 1})

    blocks = list(row_obstacles(shape, neighbours, obstacles, trunks, aisles))
    options = row_options(lot, shape, directions, blocks, cars, min_run)
    blocked = {i for i, p in enumerate(cars) if point_hits_index(p, aisles, 0)}

    def priority(option):
        score, _, reach, sides = option
        # Fit the two flanks of each service way first. Prefer a run that
        # can take a car from the aisle over extra distant empty spaces.
        return len(sides), -len(blocked.intersection(reach)), -score

    chosen = []
    covered = set()
    counts = Counter()
    lanes = []
    for _, row, reach, sides in sorted(options, key=priority):
        alongside = len(sides) == 1
        # Leave the remaining open ground for circulation once every local
        # car has a nearby row. Keep the empty rows flanking mapped aisles.
        if chosen and not alongside and covered.issuperset(reach):
            continue
        outline = row.outline()
        if overlaps_row(outline, chosen, 0.15) or overlaps_row(outline, lanes):
            counts["overlap"] += 1
            continue
        # Two facing rows may share a lane. Never let a second row park in
        # the first one's lane, even in open areas with no mapped service way.
        for side in sides:
            lane = row.lane(side)
            if not overlaps_row(lane, chosen):
                break
        else:
            counts["blocked lane"] += 1
            continue
        chosen.append((bounds(outline), outline))
        lanes.append((bounds(lane), lane))
        covered.update(i for i, weight in reach.items() if weight > 0.62)
        index = len(lot["r"])
        lot.setdefault("frames", []).append(row.frame())
        lot["r"].append([index, 0, row.count])
        lot["m"].extend([*line, index] for line in row_paint([[0, 0, row.count]]))
        counts["parallel"] += row.count if row.parallel else 0
        counts["alongside"] += int(alongside)
    bays = {(col, row): bay_outline(lot, col, row) for row, first, end in lot["r"]
            for col in range(first, end)}
    counts["runs"] = len(lot["r"])
    counts["kept"] = len(bays)
    counts["no run"] = int(not bays)
    return bays, counts


def car_fits_bay(car, lot, col, row):
    centre, axis = bay_pose(lot, col, row)
    for corner in car_outline(car):
        u, v = local(*corner, centre, axis)
        if abs(u) > BAY_WIDTH / 2 + POSITION_EPSILON or abs(v) > BAY_DEPTH / 2 + POSITION_EPSILON:
            return False
    return True


def car_owners(cars, lot_index, neighbours, bays_by_lot):
    shapes, index = lot_index
    priority = {i: rank for rank, (i, _) in enumerate(neighbours)}
    for car in cars:
        p = car[:2]
        owner = next((i for i in sorted(index.meeting(bounds([p])), key=priority.get)
                      if shapes[i].contains(p)), None)
        if owner is None:
            body = car_outline(car)
            # A car centred just outside the outline can still straddle a kept bay.
            owner = next((i for i in sorted(index.meeting(bounds(body)), key=priority.get)
                          if hits_index(body, bays_by_lot[i])), None)
        yield owner


def realign_cars(lot, bays, owned, cars, static, aisles):
    """Assign as many cars as fit, with at most one car per kept bay."""
    if not owned or not bays:
        return []
    options = {}
    targets = []
    for col, row in bays:
        centre, (ux, uz) = bay_pose(lot, col, row)
        angle = math.atan2(uz, -ux) + (math.pi if row % 2 else 0)
        target = (*[round(c, 6) for c in centre], round(angle, 6))
        free = car_fits_bay(target, lot, col, row) and not hits_index(car_outline(target), static)
        targets.append(((col, row), target, free))
    positions = BoxIndex([bounds(bays[bay]) for bay, _, _ in targets])
    for i in owned:
        available = []
        source = cars[i][:3]
        source_free = not hits_index(car_outline(source), static)
        for j in positions.meeting(grow(bounds([source[:2]]), CAR_MOVE_LIMIT)):
            bay, target, free = targets[j]
            if source_free and car_fits_bay(source, lot, *bay):
                available.append((0.0, bay, source))
                continue
            distance = math.dist(target[:2], source[:2])
            if distance > CAR_MOVE_LIMIT:
                # The centre may be just out of reach. Project the source
                # onto the rectangle of legal centres inside this bay.
                centre, axis = bay_pose(lot, *bay)
                u, v = local(*source[:2], centre, axis)
                du = BAY_WIDTH / 2 - CAR_HALF_WIDTH - 0.01
                dv = BAY_DEPTH / 2 - CAR_HALF_LENGTH - 0.01
                x, z = world({"o": centre, "u": axis}, min(du, max(-du, u)), min(dv, max(-dv, v)))
                target = round(x, 6), round(z, 6), target[2]
                distance = math.dist(target[:2], source[:2])
                free = distance <= CAR_MOVE_LIMIT and not hits_index(car_outline(target), static)
            if free:
                available.append((distance, bay, target))
        options[i] = sorted(available)

    # Give cars obstructing an aisle first choice. Find the shortest augmenting
    # path so that freeing a bay for a neighbour costs as few extra metres as
    # possible, including the travel saved by vacating a previous assignment.
    matches = {}
    for start in sorted(owned, key=lambda i: (not hits_index(car_outline(cars[i]), aisles), i)):
        queue = deque([start])
        cost = {start: 0.0}
        previous = {}
        best = math.inf
        free = None
        while queue:
            i = queue.popleft()
            for distance, bay, target in options[i]:
                total = cost[i] + distance
                if bay not in matches:
                    if total < best:
                        best, free = total, bay
                        previous[bay] = i, distance, target
                    continue
                other, old_distance, _ = matches[bay]
                change = total - old_distance
                if change < cost.get(other, math.inf) - POSITION_EPSILON:
                    cost[other] = change
                    previous[bay] = i, distance, target
                    queue.append(other)
        while free is not None:
            i, distance, target = previous[free]
            old = next((bay for bay, match in matches.items() if match[0] == i), None)
            matches[free] = i, distance, target
            free = old
    return sorted([i, *target] for i, _, target in matches.values())


def apply_rules(lots, city, obstacles, min_run=MIN_RUN):
    lots = [dict(lot) for lot in lots]
    lot_index = lot_shapes(lots)
    shapes = lot_index[0]
    access, reserved, lot_entries = obstacles.roads.lot_access(shapes)
    for lot, shape in zip(lots, shapes):
        if lot["s"] == "asphalt":
            cuts = obstacles.roads.fill_cuts(shape)
            if cuts:
                lot["q"] = [flat_outline(poly) for poly in cuts]
    cars = parked_cars(city)
    car_shapes = [car_outline(car) for car in cars]
    source = trunk_index(city)
    trees = source[0]
    paths = TreePaths(city, obstacles.walks)
    sidewalks = Sidewalks(city)
    sidewalk_hits = {i: hit for i, tree in enumerate(trees) if (hit := sidewalks.hit(tree[:2])) is not None}
    path_hits = {i: (path, tree[:2]) for i, tree in enumerate(trees)
                 if i not in sidewalk_hits and (path := paths.offender(tree[:2])) is not None}
    lot_edits = edit_trees(lot_index, obstacles, source, indexed(car_shapes),
                           path_hits | sidewalk_hits, reserved)
    # Trunks already at a lot edge can still obstruct a driveway. Path and
    # sidewalk trees move later, using the same keep-clear geometry.
    for i, tree in enumerate(trees):
        if i in path_hits or i in sidewalk_hits or i in lot_edits:
            continue
        p = tree[:2]
        if (lot_index[1].meeting(grow(bounds([p]), TURN_RADIUS))
                and point_hits_index(p, reserved, trunk_radius(tree))):
            lot_edits[i] = ()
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
    bay_counts = Counter()
    bays_by_lot = [None] * len(lots)
    kept_bays = [None] * len(lots)
    source_positions = defaultdict(list)
    surveyed = set(map(tuple, city.get("marszalkowska_cars", [])))
    for car in cars:
        p = car[:2]
        if p in surveyed:
            continue  # these photographed street bays do not seed a lot's grid
        for i in lot_index[1].meeting(bounds([p])):
            if shapes[i].contains(p):
                source_positions[i].append(p)
    for i, near in neighbours:
        lot = lots[i]
        constraints = [(shapes[j], bays_by_lot[j]) for j in near if lots[j]["r"]]
        bays, counts = fit_parking_grid(lot, shapes[i], constraints, obstacles, trunks, min_run,
                                        access[i], reserved, source_positions[i])
        bays_by_lot[i] = indexed(list(bays.values()))
        kept_bays[i] = bays
        bay_counts.update(counts)

    # An accessible asphalt outline that cannot fit even one closed row
    # gets no overlay or kerb cut. Leave its original parked cars in the city.
    retained = [i for i, lot in enumerate(lots)
                if lot["r"] or lot["s"] != "asphalt" or not access[i][0]]
    if len(retained) != len(lots):
        lots = [lots[i] for i in retained]
        kept_bays = [kept_bays[i] for i in retained]
        bays_by_lot = [bays_by_lot[i] for i in retained]
        lot_index = lot_shapes(lots)
        neighbours = list(lot_neighbours(lot_index))
        access, reserved, lot_entries = obstacles.roads.lot_access(lot_index[0])
        # Restore trees cleared solely for a rejected outline. Keep edits near
        # the remaining lots, where paint or a driveway can still need them.
        for i in list(lot_edits):
            if not lot_index[1].meeting(grow(bounds([trees[i][:2]]), TURN_RADIUS)):
                del lot_edits[i]
        corrected = dict(city)
        apply_lot_edits(corrected, {"lots": [], "tree_edits": tree_edit_list(lot_edits | pending_drops)})
        trunks = trunk_index(corrected)

    # Match cars only after all layouts are final. Other lots' bays are already
    # disjoint, so the only external blockers are unmanaged parked cars.
    owned = defaultdict(list)
    placed = []
    for i, owner in enumerate(car_owners(cars, lot_index, neighbours, bays_by_lot)):
        if cars[i][:2] in surveyed or owner is None or lots[owner]["s"] != "asphalt" or not access[owner][0]:
            placed.append(car_shapes[i])
        else:
            owned[owner].append(i)
    static = indexed(placed)
    for i, _ in neighbours:
        lot = lots[i]
        matches = realign_cars(lot, kept_bays[i], owned[i], cars, static, reserved)
        drops = sorted(set(owned[i]) - {move[0] for move in matches})
        moves = [move for move in matches if tuple(move[1:]) != cars[move[0]][:3]]
        if drops:
            lot["c"] = drops
            bay_counts["cars no free nearby bay"] += len(drops)
        if moves:
            lot["cm"] = moves
        placed.extend(car_outline(move[1:]) for move in matches)

    final_cars = indexed(placed)
    paved_edits, tree_counts, pits = edit_paved_trees(city, trees, path_hits, paths, sidewalk_hits,
                                                    sidewalks, lots, lot_index, obstacles, trunks, final_cars,
                                                    reserved)
    tree_counts["lot"] = Counter("moved" if q else "dropped" for i, q in lot_edits.items()
                                 if i not in paved_edits)
    bake = {"lots": lots, "tree_edits": tree_edit_list(lot_edits | paved_edits), "tree_pits": pits,
            "lot_entries": lot_entries}
    corrected = dict(city)
    apply_lot_edits(corrected, bake)
    add_tree_beds(lots, lot_index, trunk_index(corrected), obstacles, final_cars, reserved)
    return bake, bay_counts, tree_counts


def add_tree_beds(lots, lot_index, trunks, obstacles, cars, reserved):
    """Fit a small soil bed around exposed asphalt-edge trunks that have room for one."""
    shapes, index = lot_index
    for tree in trunks[0]:
        p = tree[:2]
        box = bounds([p])
        for i in sorted(index.meeting(box)):
            shape = shapes[i]
            if lots[i]["s"] != "asphalt" or not shape.contains(p) or obstacles.green_at(p):
                continue
            if point_hits_index(p, obstacles.roads.through, 0.0):
                break
            room = min(0.7, shape.depth(p))
            for obstacles_index in (cars, reserved, obstacles.roads.through):
                room = min([room, *(point_distance(p, edges(poly))
                                    for poly in nearby(obstacles_index, grow(box, room)))])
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
    return LotObstacles(city, lod2.get("footprints", []), beds, proof.get("walks", []), proof.get("entries", []))


def at_ground(item):
    return item.get("dk", -1) < 0 and item.get("tn", -1) < 0 and not item.get("bridge")


def is_service(road):
    # The OSM bake preserves highway=service as k. Width is only a fallback
    # for unclassified input with no highway class, since one-way streets can be narrow.
    return road.get("k") == "service" or (not road.get("k") and road.get("w", math.inf) <= 4.5)


def disc(p, radius):
    return [(p[0] + radius * x, p[1] + radius * z) for x, z in ROUND_JOIN]


def road_ribbon(road, minimum=0.0, square_caps=False):
    """Yield a centreline piece, its half-width and its ground polygon."""
    pts = points(road["p"])
    if len(pts) < 2:
        return
    widths = [max(w, minimum) for w in road.get("wv", [road["w"]] * len(pts))]
    offsets = road.get("cv", [road.get("c", 0.0)] * len(pts))
    unit_offsets = offset_line(pts, 1.0)

    def shifted(profile):
        return [(x + c * (mx - x), z + c * (mz - z))
                for (x, z), (mx, mz), c in zip(pts, unit_offsets, profile)]

    centres = shifted(offsets)
    tapered = "wv" in road
    if tapered:
        left = shifted([c - w / 2 for c, w in zip(offsets, widths)])
        right = shifted([c + w / 2 for c, w in zip(offsets, widths)])

    for i, (a, b) in enumerate(zip(centres, centres[1:])):
        length = math.dist(a, b)
        if length < 0.01:
            continue
        wa, wb = widths[i] / 2, widths[i + 1] / 2
        if tapered:
            poly = [left[i], right[i], right[i + 1], left[i + 1]]
        else:
            axis = ((b[0] - a[0]) / length, (b[1] - a[1]) / length)
            poly = footprint(((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), axis, length / 2, wa)
        yield (a, b), max(wa, wb), poly
        if square_caps and i in (0, len(pts) - 2):
            for j in ({i} if i == 0 else set()) | ({i + 1} if i == len(pts) - 2 else set()):
                end, inner = centres[j], centres[1 if j == 0 else j - 1]
                length = math.dist(end, inner)
                radius = widths[j] / 2
                if length >= 0.01:
                    axis = ((end[0] - inner[0]) / length, (end[1] - inner[1]) / length)
                    middle = (end[0] + axis[0] * radius / 2, end[1] + axis[1] * radius / 2)
                    yield (end, end), radius, footprint(middle, axis, radius / 2, radius)
    for p, w in zip(centres, widths):
        yield (p, p), w / 2, disc(p, w / 2)


def road_shapes(city, square_caps=False, include_service=True):
    for road in city.get("roads", []):
        if at_ground(road) and (include_service or not is_service(road)):
            for _, _, poly in road_ribbon(road, square_caps=square_caps):
                yield poly
    for area in city.get("carriage", []):
        if at_ground(area) and len(area["p"]) >= 6 and (include_service or not is_service(area)):
            yield points(area["p"])


def barrier_segments(line):
    """Split solid lines at the gate openings already baked into them."""
    pts = points(line["p"])
    gaps = [(start, start + width) for start, width, _ in line.get("g", [])]
    station = 0.0
    for a, b in zip(pts, pts[1:]):
        length = math.dist(a, b)
        if length < 0.01:
            station += length
            continue
        end = station + length
        ticks = [station]
        for lo, hi in gaps:
            if lo < end and hi > station:
                ticks.extend((max(station, lo), min(end, hi)))
        ticks.append(end)
        for lo, hi in zip(ticks[::2], ticks[1::2]):
            if hi > lo:
                yield tuple((a[0] + (b[0] - a[0]) * (s - station) / length,
                             a[1] + (b[1] - a[1]) * (s - station) / length) for s in (lo, hi))
        station = end


def entry_outline(entry):
    x, z = entry["p"]
    dx, dz = entry["dir"]
    length = math.hypot(dx, dz)
    width = entry["w"]
    if not length or width <= 0:
        return []
    axis = dx / length, dz / length
    # Match the apron used by map_builder._load_ground_details.
    setback, reach = 1.5, width * 1.5
    centre = x + axis[0] * (reach - setback) / 2, z + axis[1] * (reach - setback) / 2
    return footprint(centre, axis, (reach + setback) / 2, width / 2)


def line_contacts(a, b, perimeter):
    """Intersections along a centreline, used to locate the swept mouths."""
    dx, dz = b[0] - a[0], b[1] - a[1]
    for c, d in perimeter:
        ex, ez = d[0] - c[0], d[1] - c[1]
        det = dx * ez - dz * ex
        if abs(det) <= POSITION_EPSILON:
            continue
        px, pz = c[0] - a[0], c[1] - a[1]
        t, u = (px * ez - pz * ex) / det, (px * dz - pz * dx) / det
        if 0.0 <= t <= 1.0 and 0.0 <= u <= 1.0:
            yield a[0] + t * dx, a[1] + t * dz


def trim_turn(poly, p, inward):
    """Stop the kerb cut 0.75 m past the street edge, clear of the far kerb."""
    trimmed = []
    for a, b in edges(poly):
        da, db = ((q[0] - p[0]) * inward[0] + (q[1] - p[1]) * inward[1] - 0.75 for q in (a, b))
        if da <= 0.0:
            trimmed.append(a)
        if (da > 0.0) != (db > 0.0):
            t = da / (da - db)
            trimmed.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
    return trimmed


class RoadAccess:
    """Ground-level strips, aisle directions and turn-ins at the lot edge."""

    def __init__(self, city, entries, barriers=None, buildings=None):
        through = []
        street = []
        service = []
        widened = []
        axes = []
        radii = []
        for road in city.get("roads", []):
            if not at_ground(road):
                continue
            actual = list(road_ribbon(road))
            if is_service(road):
                for (axis, _, poly), (_, radius, wide) in zip(actual, road_ribbon(road, AISLE_WIDTH)):
                    axes.append(axis)
                    radii.append(radius)
                    service.append(poly)
                    widened.append(wide)
            else:
                through.extend(poly for _, _, poly in actual)
                street.extend(poly for _, _, poly in actual)
        for area in city.get("carriage", []):
            if not at_ground(area) or len(area["p"]) < 6:
                continue
            poly = points(area["p"])
            if is_service(area):
                service.append(poly)
                widened.append(poly)
                axes.append(None)
                radii.append(AISLE_WIDTH / 2)
            else:
                through.append(poly)
                if area["k"] in DRIVABLE:
                    street.append(poly)
        self.entries = indexed(entries)
        self.through = indexed(through)
        self.streets = indexed(street)
        self.service_pavement = indexed(service)
        self.widened = widened
        self.axes = axes
        self.radii = radii
        self.barriers = barriers if barriers is not None else indexed([])
        self.buildings = buildings if buildings is not None else indexed([])
        self.kerbs = indexed([segment for k in city.get("kerbs", []) if at_ground(k)
                              for line in [points(k["p"])] for segment in zip(line, line[1:])])

    def blocked(self, axis):
        if axis is None:
            return False
        a, b = axis
        box = grow(bounds(axis), 0.9)
        return (any(segment_distance(a, b, c, d) <= 0.9 for c, d in nearby(self.barriers, box))
                or any(point_in_poly(*a, poly) or meets_edges([axis], edges(poly), 0.9)
                       for poly in nearby(self.buildings, box)))

    def street_turns(self, a, b, roots, radius):
        length = math.dist(a, b)
        if length < 0.01:
            return
        ux, uz = (b[0] - a[0]) / length, (b[1] - a[1]) / length
        # Strip polygons overlap at tapers and joins. Only the outer carriageway
        # edge gets a turn, where the access centreline enters or leaves the street.
        for p in sorted({p for road in roots for p in line_contacts(a, b, edges(road))}):
            x, z = p
            before = point_hits_index((x - 0.2 * ux, z - 0.2 * uz), self.streets, 0.0)
            after = point_hits_index((x + 0.2 * ux, z + 0.2 * uz), self.streets, 0.0)
            if before != after:
                outline = disc(p, max(TURN_RADIUS, radius))
                yield outline, trim_turn(outline, p, (ux, uz) if after else (-ux, -uz))

    def direct_mouth(self, shape, roads):
        """Bridge the gap from a nearby kerb. Prefer a clear, long frontage."""
        choices = []
        for a, b in edges(shape.outline):
            length = math.dist(a, b)
            if length < 0.01:
                continue
            normal = ((a[1] - b[1]) / length, (b[0] - a[0]) / length)
            middle = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
            for road in roads:
                for c, d in edges(road):
                    if segment_distance(a, b, c, d) > ACCESS_REACH:
                        continue
                    # Project in both directions, including the interior of long
                    # parallel edges and a road corner closest to a lot corner.
                    for q in (middle, a, b, closest_point(c, a, b), closest_point(d, a, b),
                              *line_contacts(a, b, [(c, d)])):
                        p = closest_point(q, c, d)
                        gap = math.dist(q, p)
                        if gap > ACCESS_REACH:
                            continue
                        room = min(math.dist(a, q), math.dist(b, q), AISLE_WIDTH / 2)
                        if gap > 0.01:
                            inward = ((p[0] - q[0]) / gap, (p[1] - q[1]) / gap)
                        else:
                            inward = normal
                            if shape.contains((q[0] + normal[0], q[1] + normal[1])):
                                inward = (-normal[0], -normal[1])
                        choices.append(((self.blocked((p, q)), -room, gap, -length, q), p, q, inward))
        if choices:
            _, p, q, inward = min(choices)
            turn = disc(q, TURN_RADIUS)
            # Carry a full-width throat right up to the kerb on separated lots.
            gap = math.dist(p, q)
            middle = (p[0] + q[0]) / 2, (p[1] + q[1]) / 2
            throat = footprint(middle, inward, gap / 2 + 0.75, AISLE_WIDTH / 2)
            return [(turn, trim_turn(turn, p, inward)), (throat, throat)]
        return []

    def for_lot(self, shape):
        box = grow(bounds(shape.outline), ACCESS_REACH)
        service, index = self.service_pavement
        boundary = edges(shape.outline)
        aisles, directions, mouths = [], [], []
        frontage = []
        street_cuts = []
        for i in sorted(index.meeting(box)):
            poly = service[i]
            perimeter = edges(poly)
            near_edge = meets_edges(boundary, perimeter, ACCESS_REACH) or point_in_poly(*shape.outline[0], poly)
            if near_edge:
                frontage.append(poly)
            elif not shape.hits_bay(poly, perimeter):
                continue
            aisles.append(self.widened[i])
            axis = self.axes[i]
            if axis is None or axis[0] == axis[1]:
                continue
            a, b = axis
            directions.append((a, b, self.radii[i]))
            for p in line_contacts(a, b, boundary):
                turn = disc(p, max(TURN_RADIUS, self.radii[i]))
                mouths.append((turn, turn))
            streets = list(nearby(self.streets, bounds(poly)))
            for turn, cut in self.street_turns(a, b, streets, self.radii[i]):
                aisles.append(turn)
                if self.cuts_kerb(cut):
                    street_cuts.append((turn, cut))

        if not mouths:
            frontage.extend(poly for poly in nearby(self.streets, box)
                            if meets_edges(boundary, edges(poly), ACCESS_REACH))
            mouths = self.direct_mouth(shape, frontage)
        aisles.extend(poly for poly, _ in mouths)
        return bool(mouths), aisles, mouths + street_cuts, directions

    def lot_access(self, shapes):
        access = []
        aisles = {tuple(poly) for poly in self.entries[0]}
        cuts = set()
        for shape in shapes:
            reachable, reserved, mouths, directions = self.for_lot(shape)
            access.append((reachable, directions))
            aisles.update(tuple(poly) for poly in reserved)
            for _, cut in mouths:
                if self.cuts_kerb(cut):
                    cuts.add(tuple(flat_outline(cut)))
        return access, indexed(sorted(aisles)), [list(cut) for cut in sorted(cuts)]

    def fill_cuts(self, shape):
        roads, index = self.through
        return [roads[i] for i in sorted(index.meeting(bounds(shape.outline)))
                if shape.hits_bay(roads[i], edges(roads[i]))]

    def cuts_kerb(self, poly):
        perimeter = edges(poly)
        return any(point_in_poly(*a, poly) or meets_edges([(a, b)], perimeter, 0.0)
                   for a, b in nearby(self.kerbs, bounds(poly)))


def flat_outline(poly):
    return [round(c, 6) for p in poly for c in p]


def exclusions(city):
    shapes = (
        (points(lot["p"]) for lot in read(PKIN)["parking"]),
        (poly for area in city.get("surfaces", []) if area["k"] == "parking"
         for poly in [points(area["p"])] if point_in_poly(*PORT_LOT, poly)),
        (points(area["p"]) for area in city["areas"] if area["k"] in {"plaza", "grass", "park", "pitch", "water"}),
        road_shapes(city, include_service=False),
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
                   + record_lines(bake["tree_pits"]) + '\n],\n"lot_entries":[\n'
                   + record_lines(bake["lot_entries"]) + "\n]\n}\n")
    write_records(CANDIDATES, candidates)
    print("lots before overlap: " + describe(counts, ("parking type", "under 60 m²", "outside map", "no surviving car")))
    print(f"lots: {len(lots)} kept of {len(candidates)} with parked cars, skipped {describe_skips(skips)}, "
          f"no whole run {bays['no run']}")
    print("surfaces: " + describe(Counter(lot["s"] for lot in lots), ("asphalt", "gravel", "pavers")))
    print(f"rows: {bays['runs']} runs ({bays['alongside']} beside service ways), "
          f"{bays['kept']} painted bays ({bays['parallel']} parallel spaces)")
    print("other layouts: " + describe(bays, ("surface", "no access", "overlap", "blocked lane")))
    for kind in ("lot", *TREE_PATH_KINDS, "sidewalk"):
        counts = trees.get(kind, Counter())
        print(f"trees ({kind}): {counts['moved']} moved, {counts['dropped']} dropped")
    print(f"cars: {sum(len(lot.get('c', [])) for lot in lots)} dropped, "
          f"{sum(len(lot.get('cm', [])) for lot in lots)} moved")
    print(f"cars without a free bay within {CAR_MOVE_LIMIT:g} m: {bays['cars no free nearby bay']}")


if __name__ == "__main__":
    main()
