"""Bake surface parking, whole painted bays and local tree/car edits from staged OSM.

Usage: python3 -I tools/bake_lots.py [--min-run N] [osm_demo.json]
Writes game/map/lots.json and the raw-derived tools/lot_candidates.json CI fixture.
The latter includes protected and overlapping candidates so smoke can check coverage
without a raw OSM download. Each output lot stores its row frame, surface `s`, runs
`r` (row, first column, end column exclusive), and paint segments `m` (two endpoints
in bay columns and row-depth metres). Optional source-row edits are `t` for trunks,
`c` for dropped cars and `cm` (index, x, z, yaw) for realigned cars.
The sector split applies those edits before filing the points. centrum.json stays
the source for each run.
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
from bake_osm import (CAR_COLOURS, PARKED_FILL, centroid, clip_polygon, inside, map_shape,
                      point_in_poly, project, ring_area, stitch)
from bake_roads import offset_line
from bake_sectors import BoxIndex, apply_lot_edits, grow
from port_bridge import LOT as PORT_LOT

OUTPUT = MAP / "lots.json"
CANDIDATES = ROOT / "tools/lot_candidates.json"
PROTECTED = ROOT / "game/data/ground_skip.json"
PKIN = ROOT / "game/data/pkin_grounds.json"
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


def lot_surface(tag):
    if tag in GRAVEL:
        return "gravel"
    if tag in PAVERS:
        return "pavers"
    return "asphalt"  # Includes concrete, untagged lots and nonspecific `paved`.


def read(path):
    return json.loads(path.read_bytes())


def write_records(path, records):
    with path.open("w", encoding="utf-8") as dest:
        dest.write("[\n" + ",\n".join(json.dumps(record, separators=(",", ":")) for record in records) + "\n]\n")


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
    rect = map_shape()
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
    def __init__(self, city, lod2_footprints, proof_beds):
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


def edit_trees(lots, lot_index, obstacles, trunks, car_index):
    trees, index = trunks
    moved = defaultdict(list)
    counts = Counter()
    for i, tree in enumerate(trees):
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
            lots[lot].setdefault("t", []).append([i])
            counts["dropped"] += 1
        else:
            lots[lot].setdefault("t", []).append([i, *q])
            moved[cell_x, cell_z].append(q)
            counts["moved"] += 1
    return counts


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
    tree_counts = edit_trees(lots, lot_index, obstacles, trunk_index(city), indexed(car_shapes))
    corrected = dict(city)
    apply_lot_edits(corrected, lots)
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

    add_tree_beds(lots, lot_index, trunks, obstacles, car_shapes)
    return lots, bay_counts, tree_counts


def add_tree_beds(lots, lot_index, trunks, obstacles, car_shapes):
    """Fit a small soil bed around exposed asphalt-edge trunks that have room for one."""
    removed = {i for lot in lots for i in lot.get("c", [])}
    cars = indexed([shape for i, shape in enumerate(car_shapes) if i not in removed])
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
    proof = ROOT / "game/data/ground_poc.json"
    beds = [list(map(tuple, bed)) for bed in read(proof)["beds"]] if proof.exists() else []
    return LotObstacles(city, lod2.get("footprints", []), beds)


def road_shapes(city):
    """Road strips with their baked width and lateral offset, including tapered edges."""
    for road in city["roads"]:
        pts = points(road["p"])
        offsets = road.get("cv", [road.get("c", 0.0)] * len(pts))
        widths = road.get("wv", [road["w"]] * len(pts))
        for a, b, ca, cb, wa, wb in zip(pts, pts[1:], offsets, offsets[1:], widths, widths[1:]):
            length = math.dist(a, b)
            if not length:
                continue
            nx, nz = (a[1] - b[1]) / length, (b[0] - a[0]) / length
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
    city = read(MAP / "centrum.json")
    candidates, counts = from_osm(args.osm, city)
    kept, skips = select(candidates, city)
    lots, bays, trees = apply_rules(kept, city, read_obstacles(city), args.min_run)
    write_records(OUTPUT, lots)
    write_records(CANDIDATES, candidates)
    print("lots before overlap: " + describe(counts, ("parking type", "under 60 m²", "outside map", "no surviving car")))
    print(f"lots: {len(kept)} kept of {len(candidates)} with parked cars, skipped {describe_skips(skips)}")
    print("surfaces: " + describe(Counter(lot["s"] for lot in lots), ("asphalt", "gravel", "pavers")))
    print(f"rows: {bays['runs']} runs, {bays['kept']} bays kept, "
          f"{bays['short runs']} short runs dropped ({bays['short bays']} bays, minimum {args.min_run})")
    print("other bays dropped: " + describe(bays, ("edge", "barrier", "building", "trunk", "green", "path", "surface", "grid")))
    print(f"trees: {trees['moved']} moved, {trees['dropped']} dropped, "
          f"cars: {sum(len(lot.get('c', [])) for lot in lots)} dropped, "
          f"{sum(len(lot.get('cm', [])) for lot in lots)} moved across {bays['aligned lots']} realigned lots")


if __name__ == "__main__":
    main()
