#!/usr/bin/env python3
"""Bake three bare-ground pilots from a north-up GUGiK BMP and its sibling ortho.json.

    python3 -I tools/classify_ground.py /path/to/ortho.bmp [--map-dir game/map] [--curve]

Uses only the standard library. Coordinates are map metres, +X east and +Z south.
The orthophoto is a read-only input. The output contains vectors and validation counts.
"""
import argparse
from bisect import bisect_left, bisect_right
from collections import Counter, defaultdict
from dataclasses import dataclass, field
from heapq import nsmallest
import json
import math
from pathlib import Path
import struct
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bake_lots import (CANDIDATES, GROUND_POC, PROTECTED, ROOT, at_ground, bounds,
                       edges, entry_outline, footprint, path_segments, points, read, road_shapes,
                       parked_cars, record_lines)
from bake_osm import ORTHO, point_in_poly, project, ring_area, stitch
from bake_sectors import SECTOR, BoxIndex


MAP = ROOT / "game/map"
OUTPUT = ROOT / "game/data/ground_classes.json"
SAMPLES = ROOT / "tools/ground_samples.json"
PILOTS = {
    "konopnickiej": (0, 500, 140, 660),
    "wojtowska": (-1250, -2420, -1050, -2240),
    "praga": (1400, -2350, 1650, -2150),
}
# The supplied crop ends at z=1736, north of Mokotów. The third training
# area uses the southern courtyards near Mokotowska within that extent.
TRAINING_BOXES = {
    "ochota": (-3020, 1360, -2680, 1660),
    "southcentre": (-1260, 1160, -920, 1460),
    "mokotowska": (-460, 1400, -100, 1720),
}
CLASSES = ("lawn", "paving", "asphalt", "dirt")
UNKNOWN = "unknown"
LABELS = (UNKNOWN, *CLASSES)
MIN_AREA = 30.0
SIMPLIFY = 0.8
SNAP = 1.0
EPS = 0.00001
VALIDATION_BLOCK = 20
MIN_PREDICTIONS = 5
MIN_BLOCKS = 2
CONFIDENCE = 0.25


class Photo:
    def __init__(self, path):
        self.bmp = path.read_bytes()
        offset, dib, width, height, planes, bits, compression = struct.unpack_from("<IIiiHHI", self.bmp, 10)
        self.offset = offset
        self.width, self.height = width, abs(height)
        self.bottom_up = height > 0
        self.stride = (width * 3 + 3) & ~3
        meta = read(path.with_suffix(".json"))
        if (self.bmp[:2] != b"BM" or dib < 40 or width != meta["width"] or self.height != meta["height"]
                or planes != 1 or bits != 24 or compression or offset + self.stride * self.height > len(self.bmp)):
            raise ValueError("expected the 24-bit BMP named by ortho.json")
        south, west, north, east = meta["bbox"]
        self.x0, self.z0 = project(north, west)
        x1, z1 = project(south, east)
        self.dx, self.dz = (x1 - self.x0) / width, (z1 - self.z0) / self.height
        if not all(0.84 <= step <= 0.90 for step in (self.dx, self.dz)):
            raise ValueError("orthophoto resolution differs from the native 0.87 m grid")
        usable = (self.x0 + 4 * self.dx, self.z0 + 4 * self.dz, x1 - 4 * self.dx, z1 - 4 * self.dz)
        if any(not in_box(usable, box) for box in (*PILOTS.values(), *TRAINING_BOXES.values())):
            raise ValueError("orthophoto must cover the pilots and their texture windows")

    def pixel(self, x, z):
        return math.floor((x - self.x0) / self.dx), math.floor((z - self.z0) / self.dz)

    def rgb(self, i, j):
        y = self.height - 1 - j if self.bottom_up else j
        k = self.offset + y * self.stride + i * 3
        b, g, r = self.bmp[k:k + 3]
        return r, g, b


def rectangle(box):
    x0, z0, x1, z1 = box
    return [(x0, z0), (x1, z0), (x1, z1), (x0, z1)]


def intersects(a, b):
    return min(a[2], b[2]) - max(a[0], b[0]) > EPS and min(a[3], b[3]) - max(a[1], b[1]) > EPS


def in_box(outer, inner):
    return (outer[0] - EPS <= inner[0] and outer[1] - EPS <= inner[1]
            and inner[2] <= outer[2] + EPS and inner[3] <= outer[3] + EPS)


def in_shape(p, outer, holes=()):
    return point_in_poly(*p, outer) and not any(point_in_poly(*p, h) for h in holes)


def shape_area(outer, holes=()):
    return abs(ring_area(outer)) - sum(abs(ring_area(h)) for h in holes)


def trapezoids(outer, holes=()):
    """Partition straight rings into convex pieces in each horizontal strip."""
    events = defaultdict(list)
    for ring in (outer, *holes):
        for a, b in edges(ring):
            if a[1] == b[1]:
                continue
            if a[1] > b[1]:
                a, b = b, a
            edge = (a, b, (b[0] - a[0]) / (b[1] - a[1]))
            events[a[1]].append(edge)
            events[b[1]].append(edge)

    def x_at(edge, z):
        return edge[0][0] + (z - edge[0][1]) * edge[2]

    active = set()
    levels = sorted(events)
    for top, bottom in zip(levels, levels[1:]):
        for edge in events[top]:
            if edge[0][1] == top:
                active.add(edge)
            else:
                active.remove(edge)
        mid = (top + bottom) / 2
        ordered = sorted(active, key=lambda edge: x_at(edge, mid))
        for left, right in zip(ordered[::2], ordered[1::2]):
            if x_at(right, mid) - x_at(left, mid) > EPS:
                yield [(x_at(left, top), top), (x_at(right, top), top),
                       (x_at(right, bottom), bottom), (x_at(left, bottom), bottom)]


def convex_overlap(a, b):
    """Positive-area intersection of two clockwise-in-image convex pieces."""
    for ring, other in ((a, b), (b, a)):
        for (x, z), (u, v) in edges(ring):
            dx, dz = u - x, v - z
            if abs(dx) + abs(dz) > EPS:
                if max(dx * (qz - z) - dz * (qx - x) for qx, qz in other) <= EPS * math.hypot(dx, dz):
                    return False
    return True


class PixelIndex(BoxIndex):
    CELL = 8.0


class Obstructions:
    def __init__(self, shapes):
        self.pieces = [(name, piece, bounds(piece)) for name, outer, holes in shapes
                       for piece in trapezoids(outer, holes)]
        self.index = PixelIndex([box for _, _, box in self.pieces])

    def hit(self, poly):
        box = bounds(poly)
        for i in self.index.meeting(box):
            name, piece, other = self.pieces[i]
            if intersects(box, other) and convex_overlap(poly, piece):
                return name
        return None

    def overlap(self, outer, holes=()):
        return next((name for piece in trapezoids(outer, holes) if (name := self.hit(piece))), None)


def ring_pairs(item, hole_key="h"):
    holes = item.get(hole_key, item.get("holes", []))
    if not isinstance(holes, list):  # OSM buildings use h for their height.
        holes = item.get("holes", [])
    return points(item["p"]), [points(h) for h in holes]


def local_shape(ring, margin=0):
    if not ring:
        return False
    a, b, c, d = bounds(ring)
    return any(x - margin <= c and a <= u + margin and z - margin <= d and b <= v + margin
               for x, z, u, v in PILOTS.values())


def ring_key(ring):
    return frozenset((round(x, 1), round(z, 1)) for x, z in ring)


def osm_courtyards(path, city):
    """Recover inner members of baked OSM building relations from the staged extract."""
    if not path.is_file():
        return []
    known = {ring_key(points(b["p"])): b["p"] for b in city["buildings"] if local_shape(points(b["p"]))}
    elements = read(path)["elements"]
    relations = [e for e in elements if e["type"] == "relation" and e.get("tags", {}).get("type") == "multipolygon"
                 and any(k in e["tags"] for k in ("building", "building:part"))
                 and any(m.get("role") == "inner" for m in e["members"])]
    refs = {m["ref"] for e in relations for m in e["members"] if m["type"] == "way"}
    ways = {e["id"]: e["nodes"] for e in elements if e["type"] == "way" and e["id"] in refs}
    refs = {i for ids in ways.values() for i in ids}
    nodes = {e["id"]: tuple(round(v, 1) for v in project(e["lat"], e["lon"]))
             for e in elements if e["type"] == "node" and e["id"] in refs}
    recovered = []
    for relation in relations:
        rings = {}
        for role in ("outer", "inner"):
            rings[role] = [[nodes[i] for i in ids[:-1]] for ids in stitch(
                [ways[m["ref"]] for m in relation["members"]
                 if m["type"] == "way" and m.get("role") == role and m["ref"] in ways])
                if len(ids) >= 4 and all(i in nodes for i in ids)]
        for outer in rings["outer"]:
            match = known.get(ring_key(outer))
            if match:
                holes = [flatten(h) for h in rings["inner"] if all(point_in_poly(*p, outer) for p in h)]
                if holes:
                    recovered.append({"p": match, "holes": holes})
    return recovered


def load_inputs(map_dir):
    city = read(map_dir / "centrum.json")
    lots = read(map_dir / "lots.json")
    lod2_path = map_dir / "lod2.json"
    return city, lots, read(lod2_path) if lod2_path.is_file() else {}


def exclusions(city, lots, lod2, courtyards):
    recovered = {ring_key(points(b["p"])): [points(h) for h in b["holes"]] for b in courtyards}
    for item in city["buildings"]:
        outer, holes = ring_pairs(item, "holes")
        if local_shape(outer):
            yield "OSM building", outer, holes or recovered.get(ring_key(outer), [])
    for fp in lod2.get("footprints", []):
        outer, holes = ring_pairs(fp) if isinstance(fp, dict) else (points(fp), [])
        if local_shape(outer):
            yield "LoD2 building", outer, holes or recovered.get(ring_key(outer), [])
    for key in ("areas", "surfaces", "landmarks", "sand", "sandbars", "platforms", "islands", "asphalt_fills", "tram_noses"):
        for item in city.get(key, []):
            if "p" in item and len(item["p"]) >= 6 and at_ground(item):
                yield key, *ring_pairs(item)
    for poly in road_shapes(city, square_caps=True):
        yield "road", poly, []
    for key in ("paths", "steps", "trams", "rails"):
        for item in city.get(key, []):
            if at_ground(item):
                width = item.get("w", 7.0 if key in ("trams", "rails") else 2.4)
                for segment in path_segments(points(item["p"]), width, item.get("k", key)):
                    yield key, segment.outline(), []
    for lot in [*lots["lots"], *(row[2] for row in read(CANDIDATES))]:
        yield "lot", *ring_pairs(lot)
    for entry in lots.get("lot_entries", []):
        yield "lot mouth", points(entry), []
    for site in read(PROTECTED).values():
        ring = rectangle(site["rect"])
        if "o" in site:
            ox, oz = site["o"]
            dx, dz = site["u"]
            ring = [(ox + dx * x - dz * z, oz + dz * x + dx * z) for x, z in ring]
        yield "protected site", ring, []
    proof = read(GROUND_POC)
    for bed in proof["beds"]:
        yield "traced bed", [tuple(p) for p in bed], []
    for walk in proof["walks"]:
        for segment in path_segments([tuple(p) for p in walk["p"]], walk["w"], "traced walk"):
            yield "traced walk", segment.outline(), []
    for entry in proof["entries"]:
        if ring := entry_outline(entry):
            yield "traced entry", ring, []


def tree_crowns(city):
    for x, z, _, radius, _, _ in zip(*[iter(city.get("trees3d", []))] * 6):
        if local_shape([(x - radius, z - radius), (x + radius, z + radius)], 2):
            yield x, z, radius
    for x, z, radius, _ in zip(*[iter(city.get("trees", []))] * 4):
        if local_shape([(x - radius, z - radius), (x + radius, z + radius)], 2):
            yield x, z, radius


def photo_masks(city, samples):
    # Rows of vehicles visible on the flight date can differ from the baked city.
    for ring in samples["car_masks"]:
        yield "photo car", points(ring), []
    # Roof overhangs and painted play equipment visible outside mapped footprints.
    for ring in samples["occlusions"]:
        yield "photo occlusion", points(ring), []
    for x, z, yaw, _ in parked_cars(city):
        if local_shape([(x - 3, z - 3), (x + 3, z + 3)]):
            yield "car", footprint((x, z), (math.sin(yaw), math.cos(yaw)), 2.1, 0.95), []


def snap_edges(city):
    for p in city["paths"]:
        if p["k"] == "foot" and at_ground(p) and local_shape(points(p["p"]), 6):
            for seg in path_segments(points(p["p"]), p["w"], p["k"]):
                # The long sides of the capped path strip are the walk edges.
                a, b, c, d = seg.outline()
                yield a, b
                yield c, d
    for kerb in city.get("kerbs", []):
        line = points(kerb["p"])
        if at_ground(kerb) and local_shape(line, 2):
            yield from zip(line, line[1:])


def features(photo, i, j):
    """Scaled k-NN coordinates. Normalised chroma retains colour in the shade."""
    r, g, b = photo.rgb(i, j)
    total = max(1, r + g + b)
    small, large = [], []
    for z in range(j - 4, j + 5):
        for x in range(i - 4, i + 5):
            value = sum(photo.rgb(x, z)) / 3
            large.append(value)
            if abs(x - i) <= 1 and abs(z - j) <= 1:
                small.append(value)

    def texture(window):
        mean = sum(window) / len(window)
        return math.sqrt(sum((value - mean) ** 2 for value in window) / len(window))

    # Give green chroma more weight than a change of illumination. The two
    # luminance deviations separate rough worn ground from smooth drives.
    return (r / total * 44, g / total * 70, (2 * g - r - b) / 14,
            total / 3 / 36, texture(small) / 18, texture(large) / 30)


class Classifier:
    def __init__(self, photo, seeds):
        self.examples = [(features(photo, *photo.pixel(s["x"], s["z"])), LABELS.index(s["class"]))
                         for s in seeds]

    def votes(self, photo, i, j):
        probe = features(photo, i, j)
        near = nsmallest(15, ((math.dist(probe, v), label) for v, label in self.examples))
        return Counter(label for _, label in near)


@dataclass
class Raster:
    x: list
    z: list
    labels: list
    bare: float
    confidence: list = field(default_factory=list)

    def at(self, x, z):
        i, j = bisect_right(self.x, x) - 1, bisect_right(self.z, z) - 1
        if 0 <= j < len(self.labels) and 0 <= i < len(self.labels[j]):
            return self.labels[j][i]
        return 0

    def threshold(self, minimum):
        labels = [[label if conf >= minimum else 0 for label, conf in zip(row, scores)]
                  for row, scores in zip(self.labels, self.confidence)]
        return Raster(self.x, self.z, labels, self.bare)


def crown_fill(xs, zs, crowns, labels, confidence):
    """Only open, eligible ground can vote. Read every ring before filling any crown."""
    lawn, paving, asphalt = (LABELS.index(k) for k in ("lawn", "paving", "asphalt"))
    covered = {}
    for x, z, radius in crowns:
        reach = radius + 4
        votes = Counter()
        inside = []
        for j in range(max(0, bisect_right(zs, z - reach) - 1), min(len(zs) - 1, bisect_left(zs, z + reach))):
            for i in range(max(0, bisect_right(xs, x - reach) - 1), min(len(xs) - 1, bisect_left(xs, x + reach))):
                distance = math.hypot((xs[i] + xs[i + 1]) / 2 - x, (zs[j] + zs[j + 1]) / 2 - z)
                if distance <= radius and labels[j][i] == -1:
                    inside.append((i, j, distance / radius))
                if radius + 2 <= distance <= reach and labels[j][i] > 0:
                    votes[labels[j][i]] += 1
        hard = votes[paving] + votes[asphalt]
        winner = lawn
        if 2 * hard > sum(votes.values()):
            winner = paving if votes[paving] >= votes[asphalt] else asphalt
        for i, j, relative in inside:
            if (i, j) not in covered or relative < covered[i, j][0]:
                covered[i, j] = relative, winner
    for (i, j), (_, label) in covered.items():
        labels[j][i], confidence[j][i] = label, 1.0


def rasterize(photo, box, fixed, objects, crowns, model):
    x0, z0, x1, z1 = box
    i0, j0 = photo.pixel(x0, z0)
    i1, j1 = photo.pixel(x1, z1)
    xs = [max(x0, photo.x0 + photo.dx * i) for i in range(i0, i1 + 1)] + [x1]
    zs = [max(z0, photo.z0 + photo.dz * j) for j in range(j0, j1 + 1)] + [z1]
    xs, zs = sorted(set(xs)), sorted(set(zs))
    local = [(x, z, r) for x, z, r in crowns if intersects(box, (x - r, z - r, x + r, z + r))]
    labels = [[0] * (len(xs) - 1) for _ in zs[:-1]]
    confidence = [[0.0] * len(row) for row in labels]
    votes = {}
    bare = 0.0
    for j, (a, b) in enumerate(zip(zs, zs[1:])):
        for i, (c, d) in enumerate(zip(xs, xs[1:])):
            pixel = rectangle((c, a, d, b))
            if fixed.hit(pixel):
                continue
            bare += (b - a) * (d - c)
            if objects.hit(pixel):
                continue
            if any(math.hypot((c + d) / 2 - x, (a + b) / 2 - z) <= r for x, z, r in local):
                labels[j][i] = -1
            else:
                votes[i, j] = model.votes(photo, i0 + i, j0 + j)

    # A soft majority over 3×3. Excluded pixels, cars and crowns never cast a vote.
    for i, j in votes:
        tally = Counter()
        for z in range(j - 1, j + 2):
            for x in range(i - 1, i + 2):
                tally.update(votes.get((x, z), ()))
        label, count = tally.most_common(1)[0]
        labels[j][i] = label
        confidence[j][i] = count / sum(tally.values())
    crown_fill(xs, zs, local, labels, confidence)
    return majority(Raster(xs, zs, labels, bare, confidence), votes)


def majority(raster, open_pixels):
    """Confidence-weighted vote within three pixels (~2.6 m) of each open pixel.

    Divide by all contributing cells, so a split neighbourhood and uncertain
    neighbours both lower support. Keep crown decisions and hard masks intact.
    """
    output = Raster(raster.x, raster.z, [row.copy() for row in raster.labels],
                    raster.bare, [row.copy() for row in raster.confidence])
    height, width = len(raster.labels), len(raster.labels[0])
    for i, j in open_pixels:
        tally = Counter()
        count = 0
        for z in range(max(0, j - 3), min(height, j + 4)):
            for x in range(max(0, i - 3), min(width, i + 4)):
                label = raster.labels[z][x]
                if label:
                    tally[label] += raster.confidence[z][x]
                    count += 1
        label, weight = tally.most_common(1)[0]
        output.labels[j][i] = label
        output.confidence[j][i] = weight / count
    return output


def components(labels):
    """Four-connected patches. Diagonal contact alone does not join two patches."""
    todo = {(i, j): label for j, row in enumerate(labels) for i, label in enumerate(row) if label}
    while todo:
        start = next(iter(todo))
        label = todo.pop(start)
        cells = [start]
        for i, j in cells:
            for p in ((i - 1, j), (i + 1, j), (i, j - 1), (i, j + 1)):
                if todo.get(p) == label:
                    del todo[p]
                    cells.append(p)
        yield label, cells


def contours(cells):
    """Directed pixel boundaries, with occupied cells on the right."""
    border = set()
    steps = ((1, 0), (0, 1), (-1, 0), (0, -1))
    for i, j in cells:
        corners = ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))
        for a, b in edges(corners):
            if (b, a) in border:
                border.remove((b, a))
            else:
                border.add((a, b))
    outgoing = defaultdict(set)
    for a, b in sorted(border):
        outgoing[a].add(steps.index((b[0] - a[0], b[1] - a[1])))
    while outgoing:
        start = p = next(iter(outgoing))
        direction = min(outgoing[p])
        ring = []
        while True:
            ring.append(p)
            outgoing[p].remove(direction)
            if not outgoing[p]:
                del outgoing[p]
            dx, dz = steps[direction]
            p = p[0] + dx, p[1] + dz
            if p == start:
                break
            direction = next(d % 4 for d in (direction + 1, direction, direction - 1, direction + 2)
                             if d % 4 in outgoing[p])
        yield from simple_loops(ring)


def simple_loops(ring):
    """Separate loops at a repeated vertex, including holes that touch at a corner."""
    seen = {}
    for i, p in enumerate(ring):
        if p in seen:
            k = seen[p]
            yield from simple_loops(ring[k:i])
            yield from simple_loops(ring[:k] + ring[i:])
            return
        seen[p] = i
    yield ring


def cross(a, b, c):
    return (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])


def collinear(ring):
    return [p for i, p in enumerate(ring) if abs(cross(ring[i - 1], p, ring[(i + 1) % len(ring)])) > EPS]


def rings_for(cells, xs, zs):
    outers, holes = [], []
    for ring in contours(cells):
        ring = collinear([(xs[i], zs[j]) for i, j in ring])
        (outers if ring_area(ring) > 0 else holes).append(ring)
    for outer in outers:
        owned = []
        for hole in holes:
            a, b = hole[:2]
            midpoint = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
            if point_in_poly(*midpoint, outer):
                owned.append(hole)
        yield outer, owned


def closest(p, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    length_sq = dx * dx + dz * dz
    if not length_sq:
        return a
    t = ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / length_sq
    t = min(1.0, max(0.0, t))
    return a[0] + t * dx, a[1] + t * dz


def simplify(line, tolerance, blockers):
    if len(line) <= 2:
        return line
    a, b = line[0], line[-1]
    distance, i = max((math.dist(p, closest(p, a, b)), i) for i, p in enumerate(line[1:-1], 1))
    if distance <= tolerance:
        # Refine just the offending shortcut. A single kerb crossing used to
        # force every other edge of a long courtyard back onto the pixel grid.
        for p, q in zip(line[1:], line[2:]):
            turn = cross(a, p, q)
            triangle = (a, p, q) if turn > 0 else (a, q, p)
            if abs(turn) > EPS and any(mask.hit(triangle) for mask in blockers):
                break
        else:
            return [a, b]
    return simplify(line[:i + 1], tolerance, blockers)[:-1] + simplify(line[i:], tolerance, blockers)


def on_border(p, box):
    return p[0] in (box[0], box[2]) or p[1] in (box[1], box[3])


def simplify_ring(ring, tile, tolerance, blockers, locked=()):
    anchors = {i for i, p in enumerate(ring) if on_border(p, tile) or p in locked}
    anchors.update((min(range(len(ring)), key=ring.__getitem__),
                    max(range(len(ring)), key=ring.__getitem__)))
    order = sorted(anchors)
    end = order[0]
    doubled = ring + ring
    return [p for a, b in zip(order, order[1:] + [end + len(ring)])
            for p in simplify(doubled[a:b + 1], tolerance, blockers)[:-1]]


def segments_cross(a, b, c, d):
    """Inclusive for nonadjacent ring edges, so a self-touch also fails."""
    ab = bounds((a, b))
    cd = bounds((c, d))
    if any(ab[i + 2] < cd[i] - EPS or cd[i + 2] < ab[i] - EPS for i in (0, 1)):
        return False
    return cross(a, b, c) * cross(a, b, d) <= EPS and cross(c, d, a) * cross(c, d, b) <= EPS


def simple_ring(ring):
    n = len(ring)
    segments = edges(ring)
    return n >= 3 and len(set(ring)) == n and all(
        not segments_cross(*segments[i], *segments[j])
        for i in range(n) for j in range(i + 2, n) if i != 0 or j != n - 1
    )


def valid_shape(outer, holes):
    if not simple_ring(outer) or ring_area(outer) <= EPS:
        return False
    for h in holes:
        if not simple_ring(h) or ring_area(h) >= -EPS:
            return False
        if Obstructions([("shell", outer, [])]).overlap(h[::-1]) is None:
            return False
        if any(not point_in_poly(*p, outer) and not any(math.dist(p, closest(p, a, b)) <= EPS
                                                       for a, b in edges(outer)) for p in h):
            return False
    expected = shape_area(outer, holes)
    return expected > EPS and abs(sum(ring_area(p) for p in trapezoids(outer, holes)) - expected) < EPS


def nearby_edges(ring, targets):
    x, z, u, v = bounds(ring)
    return [(a, b) for a, b in targets
            if min(a[0], b[0]) <= u + SNAP and max(a[0], b[0]) >= x - SNAP
            and min(a[1], b[1]) <= v + SNAP and max(a[1], b[1]) >= z - SNAP]


def snap_ring(ring, tile, targets):
    targets = nearby_edges(ring, targets)
    result = []
    for p in ring:
        if on_border(p, tile):
            result.append(p)
            continue
        candidates = [closest(p, a, b) for a, b in targets]
        q = min(candidates, key=lambda q: math.dist(p, q), default=p)
        result.append(q if math.dist(p, q) <= SNAP and in_box(tile, (*q, *q)) else p)
    return result


def split_axis(axis, start, end):
    cuts = [start, end]
    cuts.extend(k * SECTOR for k in range(math.floor(start / SECTOR) + 1, math.ceil(end / SECTOR)))
    return sorted(set(axis + cuts))


def flat_point(p):
    return tuple(round(c, 6) for c in p)


def flatten(ring):
    return [c for p in ring for c in flat_point(p)]


def polygons(raster, name, fixed, uncertain, targets, allowed):
    """Filter globally, then share the exact pixel-edge intersection at each sector seam."""
    box = PILOTS[name]
    xs = split_axis(raster.x, box[0], box[2])
    zs = split_axis(raster.z, box[1], box[3])
    raw = []
    for patch, (label, cells) in enumerate(components(raster.labels)):
        kind = LABELS[label]
        if kind not in allowed:
            continue
        area = sum((raster.x[i + 1] - raster.x[i]) * (raster.z[j + 1] - raster.z[j]) for i, j in cells)
        if area < MIN_AREA:
            continue
        tiles = defaultdict(set)
        for i, j in cells:
            for x in range(bisect_left(xs, raster.x[i]), bisect_left(xs, raster.x[i + 1])):
                for z in range(bisect_left(zs, raster.z[j]), bisect_left(zs, raster.z[j + 1])):
                    key = math.floor((xs[x] + xs[x + 1]) / (2 * SECTOR)), math.floor((zs[z] + zs[z + 1]) / (2 * SECTOR))
                    tiles[key].add((x, z))
        for key, tile_cells in tiles.items():
            for outer, holes in rings_for(tile_cells, xs, zs):
                raw.append((patch, kind, key, outer, holes))

    protected = Obstructions(uncertain)
    taken = []
    output = []
    totals = Counter()
    for i, (patch, kind, key, outer, holes) in enumerate(raw):
        sx, sz = (v * SECTOR for v in key)
        tile = (max(sx, box[0]), max(sz, box[1]), min(sx + SECTOR, box[2]), min(sz + SECTOR, box[3]))
        x, z, u, v = bounds(outer)
        vicinity = x - SNAP, z - SNAP, u + SNAP, v + SNAP
        neighbours = Obstructions(
            ("patch", p, h) for p, h in [*taken, *[(p, h) for _, _, _, p, h in raw[i + 1:]]]
            if intersects(vicinity, bounds(p))
        )
        blockers = fixed, protected, neighbours
        choices = []
        for tolerance in (SIMPLIFY, SIMPLIFY / 2):
            simpler = simplify_ring(outer, tile, tolerance, blockers)
            choices.extend((snap_ring(simpler, tile, targets), simpler))
        choices.extend((snap_ring(outer, tile, targets), outer))
        chosen = outer
        for candidate in choices:
            candidate = list(map(flat_point, candidate))
            if not valid_shape(candidate, holes) or not in_box(tile, bounds(candidate)):
                continue
            if any(mask.overlap(candidate, holes) for mask in blockers):
                continue
            chosen = candidate
            break
        taken.append((chosen, holes))
        row = {"pilot": name, "class": kind, "sector": list(key), "patch": patch,
               "p": flatten(chosen), "holes": [flatten(h) for h in holes]}
        totals[patch] += shape_area(*ring_pairs(row, "holes"))
        output.append((row, tile))

    kept = [(row, tile) for row, tile in output if totals[row["patch"]] >= MIN_AREA - EPS]
    return smooth_patches(kept, totals, fixed, protected, targets)


def chaikin(ring, locked, blockers, radius):
    """Round free corners. Clip the swept triangle back to the last safe cut."""
    result = []
    for i, p in enumerate(ring):
        if p in locked:
            result.append(p)
            continue
        a, b = ring[i - 1], ring[(i + 1) % len(ring)]
        # Bound the cut in metres even beside a long straight kerb.
        ta = min(0.25, radius / math.dist(p, a))
        tb = min(0.25, radius / math.dist(p, b))
        for scale in (1.0, 0.5, 0.25, 0.125):
            left = flat_point(tuple(x + (y - x) * ta * scale for x, y in zip(p, a)))
            right = flat_point(tuple(x + (y - x) * tb * scale for x, y in zip(p, b)))
            # Both ring orientations have material on the right. Only a
            # concave cut adds area that could run into an exclusion.
            if cross(left, p, right) < 0 and any(mask.hit((left, right, p)) for mask in blockers):
                continue
            result.extend((left, right))
            break
        else:
            result.append(p)
    return result


def smooth_ring(ring, tile, locked, blockers, tolerance, radius):
    if tolerance:
        simpler = simplify_ring(ring, tile, tolerance, blockers, locked)
        if len(simpler) >= 3:
            ring = simpler
    for _ in range(2):
        ring = chaikin(ring, locked, blockers, radius)
    # Discard nearly collinear subdivisions after cutting the corners.
    simple = simplify_ring(ring, tile, radius * 0.2, blockers, locked)
    return simple if len(simple) >= 3 else ring


def smooth_patches(kept, totals, fixed, protected, targets):
    """Smooth all rings while preserving snapped edges, sector cuts and patch ownership."""
    shapes = [ring_pairs(row, "holes") for row, _ in kept]
    for i, (row, tile) in enumerate(kept):
        outer, holes = shapes[i]
        box = bounds(outer)
        # All cuts and shortcuts stay inside the original bounding box. Neighbours
        # include earlier smoothed patches and the remaining unmodified outlines.
        neighbours = Obstructions(("patch", p, h) for j, (p, h) in enumerate(shapes)
                                  if j != i and intersects(box, bounds(p)))
        blockers = fixed, protected, neighbours
        targets_here = nearby_edges(outer, targets)
        rings = [outer, *holes]
        locked = {p for ring in rings for p in ring if on_border(p, tile)
                  or any(math.dist(p, closest(p, a, b)) <= EPS for a, b in targets_here)}
        patch = row["patch"]
        area = shape_area(outer, holes)
        # On narrow strips reduce the shortcut tolerance before reducing the
        # corner radius. Never discard a patch just because rounding cost area.
        for tolerance, radius in ((1.2, 0.7), (0.6, 0.7), (0, 0.7), (0, 0.35), (0, 0.175)):
            shell, *inner = [smooth_ring(r, tile, locked, blockers, tolerance, radius) for r in rings]
            delta = shape_area(shell, inner) - area
            if abs(delta) > max(1.0, 0.025 * area) or totals[patch] + delta < MIN_AREA:
                continue
            if not valid_shape(shell, inner) or any(mask.overlap(shell, inner) for mask in blockers):
                continue
            shapes[i] = shell, inner
            totals[patch] += delta
            row["p"] = flatten(shell)
            row["holes"] = [flatten(h) for h in inner]
            break
    return [row for row, _ in kept]


def sample_block(sample):
    return math.floor(sample["x"] / VALIDATION_BLOCK), math.floor(sample["z"] / VALIDATION_BLOCK)


def pilot_at(p):
    return next((name for name, box in PILOTS.items() if in_box(box, (*p, *p))), None)


def predict(p, polygons):
    return next((row["class"] for row in polygons if in_shape(p, *ring_pairs(row, "holes"))), UNKNOWN)


def score(samples, predictions):
    result = {}
    for kind in CLASSES:
        positives = [s for s, p in zip(samples, predictions) if p == kind]
        correct = sum(s["class"] == kind for s in positives)
        blocks = len({sample_block(s) for s in positives})
        result[kind] = {"correct": correct, "predicted": len(positives), "blocks": blocks,
                        "precision": round(correct / len(positives), 6) if positives else None}
    return result


def passes(stat):
    return (stat["predicted"] >= MIN_PREDICTIONS and stat["blocks"] >= MIN_BLOCKS
            and stat["correct"] * 10 >= stat["predicted"] * 9)


def validate_samples(doc):
    if {k: tuple(v) for k, v in doc["training_boxes"].items()} != TRAINING_BOXES:
        raise ValueError("training extent changed")
    for group in ("train", "held_out"):
        boxes = PILOTS if group == "held_out" else {**PILOTS, **TRAINING_BOXES}
        counts = Counter()
        seen = set()
        for s in doc[group]:
            p = (s["x"], s["z"])
            name = next((k for k, box in boxes.items() if in_box(box, (*p, *p))), None)
            if p in seen or not name or s["class"] not in LABELS:
                raise ValueError(f"invalid or repeated {group} sample {s}")
            seen.add(p)
            counts[name, s["class"]] += 1
        for kind in CLASSES:
            by_box = [counts[name, kind] for name in boxes]
            if sum(by_box) < (120 if group == "train" else 40) or not all(by_box):
                raise ValueError(f"{group}: too few {kind} labels or missing district")
    train = doc["train"]
    held_out = doc["held_out"]
    if not train or not held_out or {sample_block(s) for s in train} & {sample_block(s) for s in held_out}:
        raise ValueError("training and held-out points must use separate spatial blocks")
    if any(max(abs(a["x"] - b["x"]), abs(a["z"] - b["z"])) < 8 for a in train for b in held_out):
        raise ValueError("training and held-out texture windows are too close")


def bake(photo, map_dir, samples, raw_osm, curve=False):
    city, lots, lod2 = load_inputs(map_dir)
    courtyards = osm_courtyards(raw_osm, city)
    fixed = Obstructions((n, p, h) for n, p, h in exclusions(city, lots, lod2, courtyards) if local_shape(p))
    uncertain = list(photo_masks(city, samples))
    crowns = list(tree_crowns(city))
    objects = Obstructions(uncertain)
    targets = list(snap_edges(city))
    validate_samples(samples)
    model = Classifier(photo, samples["train"])
    rasters = {name: rasterize(photo, box, fixed, objects, crowns, model) for name, box in PILOTS.items()}
    thresholds = (0.0, 0.2, CONFIDENCE, 0.30, 0.35, 0.4, 0.5) if curve else (CONFIDENCE,)
    if curve:
        print("Cutoff | coverage % in pilot order | precision % (pixel/polygon) in class order")
        print("       |", *PILOTS, "|", *CLASSES)
    for threshold in thresholds:
        filtered = {name: raster.threshold(threshold) for name, raster in rasters.items()}
        result = evaluate(filtered, fixed, uncertain, targets, samples["held_out"], courtyards, threshold)
        if threshold == CONFIDENCE:
            selected = result
        if curve:
            areas = result["coverage"].values()
            coverage = [f"{100 * (1 - a['unknown_m2'] / a['bare_m2']):.2f}" for a in areas]
            print(f"{threshold:.2f}   |", *coverage, "|", *curve_precision(result["validation"]), flush=True)
    return selected


def curve_precision(validation):
    for kind in CLASSES:
        stat = validation[kind]
        scores = (stat[stage]["precision"] for stage in ("pixel", "polygon"))
        pair = "/".join("n/a" if p is None else f"{100 * p:.2f}" for p in scores)
        yield pair if stat["emitted"] else pair + " (withheld)"


def evaluate(rasters, fixed, uncertain, targets, held_out, courtyards, threshold):
    vectors = [row for name, raster in rasters.items()
               for row in polygons(raster, name, fixed, uncertain, targets, CLASSES)]
    positions = [(s["x"], s["z"]) for s in held_out]
    raw_prediction = [LABELS[rasters[pilot_at(p)].at(*p)] for p in positions]
    vector_prediction = [predict(p, vectors) for p in positions]
    pixel_score = score(held_out, raw_prediction)
    vector_score = score(held_out, vector_prediction)
    allowed = {k for k in CLASSES if passes(pixel_score[k]) and passes(vector_score[k])}
    vectors = [r for r in vectors if r["class"] in allowed]
    validation = {k: {"pixel": pixel_score[k], "polygon": vector_score[k], "emitted": k in allowed} for k in CLASSES}
    coverage = {}
    for name, raster in rasters.items():
        areas = Counter()
        for row in vectors:
            if row["pilot"] == name:
                areas[row["class"]] += shape_area(*ring_pairs(row, "holes"))
        coverage[name] = {k: round(areas[k], 2) for k in CLASSES}
        # Conservative raster bare area excludes every pixel touched by an authored surface.
        coverage[name]["bare_m2"] = round(raster.bare, 2)
        coverage[name]["unknown_m2"] = round(raster.bare - sum(areas.values()), 2)
    return {"version": 1, "threshold": threshold, "pilots": PILOTS, "validation": validation, "coverage": coverage,
            "osm_courtyards": courtyards, "pixel_predictions": raw_prediction,
            "polygon_predictions": vector_prediction, "polygons": vectors}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ortho", nargs="?", type=Path, default=Path(ORTHO))
    parser.add_argument("--map-dir", type=Path, default=MAP)
    parser.add_argument("--samples", type=Path, default=SAMPLES)
    parser.add_argument("--osm", type=Path, help="staged OSM extract with original courtyard relations")
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--curve", action="store_true", help="print gated coverage and precision at each cutoff")
    args = parser.parse_args()
    try:
        doc = bake(Photo(args.ortho), args.map_dir, read(args.samples),
                   args.osm or args.ortho.with_name("osm_demo.json"), args.curve)
        polygons = doc.pop("polygons")
        header = json.dumps(doc, ensure_ascii=False, indent=2)
        args.output.write_text(header[:-2] + ',\n  "polygons": [\n' + record_lines(polygons) + "\n  ]\n}\n",
                               encoding="utf-8")
    except (OSError, ValueError, KeyError, struct.error) as exc:
        parser.exit(1, f"classify_ground: {exc}\n")
    print(f"classify_ground: {len(polygons)} polygons")
    for kind, stat in doc["validation"].items():
        print(f"  {kind}: {stat}")


if __name__ == "__main__":
    main()
