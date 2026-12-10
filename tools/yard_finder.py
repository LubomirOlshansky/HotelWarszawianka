"""Find Warsaw courtyards in an Overpass JSON export, in map metres (+x east, +z south).

Usage:
    python3 -I tools/yard_finder.py [OSM.json] [--lod2 footprints.json]
        [--region X0,Z0,X1,Z1] [--out yards.json] [--svg review.svg]
    python3 -I tools/yard_finder.py --selftest
    python3 -I tools/yard_finder.py --benchmark

The default input is data/work/demo_corner/osm_demo.json. JSON goes to stdout
unless --out is given. The text summary goes to stderr. LoD2 input is a list
of polygons, each a flat [x,z,...] ring or a list of [x,z] pairs.

We report complete yards inside the region, with a 100 m collar for road-block
and street connectivity. A 0.5 m cell-centre raster approximates the 0.75 m
closing radius. Open yards need a bounded road block and at least 60% wall
contact on a recess inside the convex hull of a building group or of the
block's buildings. A return wall distinguishes a recess from a strip between
parallel facades. Ground-level carriageways and pedestrian streets define
blocks. Access spurs, building passages and paths can run inside a yard.

p is the unclosed outer contour. Optional holes use the same flat format
(e.g. a freestanding shed). Area and enclosure use the original cell count
and exposed cell edges before 0.3 m Douglas-Peucker simplification. Gap gates
are midpoints along openings connected to street space or the exterior.
car_access records mapped service/driveway geometry reaching the yard.
Contents are OSM references with their tags. Era hints are distinct raw tag
values from footprints sharing a yard edge. IDs use the first cell in map
scan order. Missing member geometry is never joined across a missing node.
"""
import argparse
from collections import Counter, defaultdict, deque
import json
import math
from pathlib import Path
import sys
from time import perf_counter

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bake_osm
from bake_roads import simplify
from pocket_finder import Runs

DEFAULT_OSM = Path(__file__).resolve().parents[1] / "data/work/demo_corner/osm_demo.json"
REGION = (-1706.12, -2775.4, -450.0, -2045.62)
CELL = 0.5
MIN_AREA = 60
MIN_CONTACT = 0.60
ERA = ("building", "building:levels", "start_date")
STREET_WIDTH = {**bake_osm.DRIVABLE, "pedestrian": 5.0, "road": 5.5}
BINARY = bytes.maketrans(b"01", b"\x00\x01")


def span(a, b):
    """Set columns in the half-open interval [a,b)."""
    return ((1 << (b - a)) - 1) << a


def merge(dst, src):
    for r, bits in src.items():
        dst[r] = dst.get(r, 0) | bits


def lower(bits):
    return (bits & -bits).bit_length() - 1


def components(rows):
    """4-connected sparse bit masks. Crop before labelling small local masks."""
    rows = {r: bits for r, bits in rows.items() if bits}
    if not rows:
        return []
    top, bottom = min(rows), max(rows)
    left = min(map(lower, rows.values()))
    width = max(bits.bit_length() for bits in rows.values()) - left
    scan = (format(rows.get(r, 0) >> left, f"0{width}b")[::-1].encode().translate(BINARY)
            for r in range(top, bottom + 1))
    runs = Runs(list(scan))
    groups = defaultdict(dict)
    for i, row in runs.rows_of():
        group = groups[runs.label[i]]
        r = row + top
        group[r] = group.get(r, 0) | span(left + runs.s[i], left + runs.e[i])
    return groups.values()


def overlap(a, b):
    if len(a) > len(b):
        a, b = b, a
    return any(bits & b.get(r, 0) for r, bits in a.items())


def touches_edge(rows, grid):
    sides = 1 | (1 << (grid.w - 1))
    return 0 in rows or grid.h - 1 in rows or any(bits & sides for bits in rows.values())


class Grid:
    def __init__(self, region):
        self.x = math.floor((region[0] - 100) / CELL)
        self.z = math.floor((region[1] - 100) / CELL)
        self.w = math.ceil((region[2] + 100) / CELL) - self.x
        self.h = math.ceil((region[3] + 100) / CELL) - self.z
        self.full = (1 << self.w) - 1

    def cell(self, pt):
        return math.floor(pt[0] / CELL) - self.x, math.floor(pt[1] / CELL) - self.z

    def point(self, c, r):
        return (self.x + c) * CELL, (self.z + r) * CELL

    def fill(self, rings):
        """Even-odd scan conversion of one polygon including all its rings."""
        cuts = defaultdict(list)
        for ring in rings:
            for i, (x, z) in enumerate(ring):
                xx, zz = ring[i - 1]
                if zz == z:
                    continue
                slope = (xx - x) / (zz - z)
                start = max(0, math.ceil(min(z, zz) / CELL - 0.5) - self.z)
                stop = min(self.h, math.ceil(max(z, zz) / CELL - 0.5) - self.z)
                for r in range(start, stop):
                    height = (self.z + r + 0.5) * CELL
                    c = math.ceil((x + (height - z) * slope) / CELL - 0.5) - self.x
                    cuts[r].append(max(0, min(self.w, c)))
        rows = {}
        for r, xs in cuts.items():
            xs.sort()
            bits = 0
            for a, b in zip(xs[::2], xs[1::2]):
                bits |= span(a, b)
            if bits:
                rows[r] = bits
        return rows

    def road(self, rows, line, radius):
        for (x, z), (xx, zz) in zip(line, line[1:]):
            length = math.hypot(xx - x, zz - z)
            if length:
                dx, dz = (z - zz) * radius / length, (xx - x) * radius / length
                merge(rows, self.fill([[(x + dx, z + dz), (xx + dx, zz + dz),
                                        (xx - dx, zz - dz), (x - dx, z - dz)]]))
        for x, z in line:
            merge(rows, self.fill([[(x + radius * math.cos(i * math.pi / 8),
                                     z + radius * math.sin(i * math.pi / 8)) for i in range(16)]]))

    def complement(self, rows):
        return {r: self.full ^ rows.get(r, 0) for r in range(self.h)}


def close_walls(rows, grid):
    # Cell centres within 0.75 m form a 3x3 neighbourhood (diagonal 0.707 m).
    def dilate(src):
        wide = {r: (bits | bits << 1 | bits >> 1) & grid.full for r, bits in src.items()}
        return {r: wide.get(r - 1, 0) | wide.get(r, 0) | wide.get(r + 1, 0)
                for r in range(grid.h)}
    return grid.complement(dilate(grid.complement(dilate(rows))))


def hull_mask(grid, rows):
    """Only the two extreme cell edges per scanline can contribute to its hull."""
    points = set()
    for r, bits in rows.items():
        a, b = lower(bits), bits.bit_length()
        points.update(((a, r), (a, r + 1), (b, r), (b, r + 1)))
    points = sorted(points)

    def chain(seq):
        out = []
        for x, y in seq:
            while len(out) >= 2:
                (a, b), (c, d) = out[-2:]
                if (c - a) * (y - b) > (d - b) * (x - a):
                    break
                out.pop()
            out.append((x, y))
        return out[:-1]
    hull = chain(points) + chain(reversed(points))
    return grid.fill([[grid.point(*pt) for pt in hull]])


def way_points(el, nodes):
    refs = el.get("nodes", [])
    if refs and all(n in nodes for n in refs):
        return [nodes[n] for n in refs]
    geometry = el.get("geometry", [])
    if geometry and all(p and "lat" in p and "lon" in p for p in geometry):
        return [bake_osm.project(p["lat"], p["lon"]) for p in geometry]
    return []


def is_building(tags):
    return tags.get("building", "no") != "no"


def content_keys(tags, area):
    keys = []
    for key, value in (("leisure", "playground"), ("amenity", "bench"),
                       ("amenity", "waste_basket"), ("amenity", "parking"),
                       ("natural", "tree"), ("landuse", "grass")):
        if tags.get(key) == value:
            keys.append(value)
    if area and "surface" in tags:
        keys.append("surface")
    return keys


def is_passage(tags):
    return tags.get("tunnel") == "building_passage" or (
        tags.get("covered") == "yes" and tags.get("highway") in ("service", "footway"))


def block_streets(ways, lines):
    """Peel service dead ends. A chain of service ways linking streets still divides blocks."""
    fixed = set()
    links = defaultdict(set)
    segments = {}
    for i, way in ways.items():
        tags = way.get("tags", {})
        highway = tags.get("highway")
        pts = lines[i]
        if (len(pts) < 2 or highway not in STREET_WIDTH or is_passage(tags)
                or tags.get("bridge", "no") != "no" or tags.get("tunnel", "no") != "no"):
            continue
        if highway != "service":
            fixed.update(pts)
        elif tags.get("service") not in ("driveway", "parking_aisle", "drive-through", "emergency_access"):
            for j, (a, b) in enumerate(zip(pts, pts[1:])):
                if a != b:
                    edge = (i, j)
                    segments[edge] = (a, b)
                    links[a].add(edge)
                    links[b].add(edge)
    queue = deque(p for p, edges in links.items() if len(edges) == 1 and p not in fixed)
    while queue:
        edges = links[queue.popleft()]
        if len(edges) == 1:
            edge = next(iter(edges))
            for p in segments.pop(edge):
                links[p].remove(edge)
                if len(links[p]) == 1 and p not in fixed:
                    queue.append(p)
    return segments


def source_data(osm, lod2, grid):
    """Read full element geometry first so relation/element order is immaterial."""
    elements = osm["elements"]
    nodes = {e["id"]: bake_osm.project(e["lat"], e["lon"]) for e in elements
             if e["type"] == "node" and "lat" in e and "lon" in e}
    ways = {e["id"]: e for e in elements if e["type"] == "way"}
    lines = {i: way_points(e, nodes) for i, e in ways.items()}
    footprints, contents, access = [], [], []
    roads, consumed = {}, set()
    through_service = block_streets(ways, lines)

    def polygon(rings, tags, ref):
        mask = grid.fill(rings)
        if mask and is_building(tags):
            footprints.append((mask, tags))
        keys = content_keys(tags, True)
        if mask and keys:
            contents.append((mask, keys, ref, tags))

    for rel in sorted((e for e in elements if e["type"] == "relation"), key=lambda e: e["id"]):
        tags = rel.get("tags", {})
        if tags.get("type") != "multipolygon":
            continue
        parts = defaultdict(list)
        outer_ids = []
        for m in rel.get("members", []):
            role = m.get("role") or "outer"
            if m["type"] != "way" or role not in ("inner", "outer"):
                continue
            line = lines.get(m["ref"]) or way_points(m, nodes)
            parts[role].append(line)
            if role == "outer":
                outer_ids.append(m["ref"])
        # Old-style multipolygons keep the building tags on the outer ways.
        if is_building(tags) or not any(k in tags for k in ("building", "landuse", "natural", "amenity", "leisure", "highway")):
            for i in sorted(outer_ids):
                member_tags = ways.get(i, {}).get("tags", {})
                if is_building(member_tags):
                    tags = {**member_tags, **tags}
                    break
        if not (is_building(tags) or content_keys(tags, True)):
            continue
        outers = bake_osm.stitch(parts["outer"])
        inners = bake_osm.stitch(parts["inner"])
        if (not outers or any(not p for role in parts.values() for p in role)
                or sum(len(r) - 1 for r in inners) != sum(len(p) - 1 for p in parts["inner"])
                or sum(len(r) - 1 for r in outers) != sum(len(p) - 1 for p in parts["outer"])):
            continue
        if is_building(tags):
            consumed.update(outer_ids)
        polygon(outers + inners, tags, f"relation/{rel['id']}")

    for i, way in sorted(ways.items()):
        tags = way.get("tags", {})
        pts = lines[i]
        if not tags or len(pts) < 2:
            continue
        ref = f"way/{i}"
        closed = len(pts) >= 4 and pts[0] == pts[-1]
        area = closed and tags.get("area") != "no" and (not tags.get("highway") or tags.get("area") == "yes")
        if closed and i not in consumed and (is_building(tags) or (area and content_keys(tags, True))):
            polygon([pts], tags, ref)
        highway = tags.get("highway")
        service = highway in ("service", "driveway") or tags.get("service") == "driveway"
        passage = is_passage(tags)
        above_or_below = tags.get("bridge", "no") != "no" or tags.get("tunnel", "no") != "no"
        if passage or (service and not above_or_below):
            access.append((pts, ref, tags, passage, service))
        if passage or above_or_below or highway == "driveway":
            continue
        width = STREET_WIDTH.get(highway)
        if width:
            if area:
                merge(roads, grid.fill([pts]))
            elif highway == "service":
                for j in range(len(pts) - 1):
                    if (i, j) in through_service:
                        grid.road(roads, pts[j:j + 2], width / 2)
            else:
                grid.road(roads, pts, width / 2)

    for e in elements:
        if e["type"] == "node" and e["id"] in nodes:
            tags = e.get("tags", {})
            keys = content_keys(tags, False)
            if keys:
                c, r = grid.cell(nodes[e["id"]])
                if 0 <= c < grid.w and 0 <= r < grid.h:
                    contents.append(({r: 1 << c}, keys, f"node/{e['id']}", tags))
    for ring in lod2:
        if ring and isinstance(ring[0], (float, int)):
            if len(ring) % 2:
                raise ValueError("LoD2 ring needs pairs of coordinates")
            ring = list(zip(ring[::2], ring[1::2]))
        mask = grid.fill([ring])
        if mask:
            footprints.append((mask, {}))
    return footprints, roads, contents, access


def boundary(rows):
    """Directed cell edges, clockwise around occupied cells in (+x,+z)."""
    edges = set()
    for r, bits in rows.items():
        sides = (bits & ~rows.get(r - 1, 0), bits & ~(bits >> 1),
                 bits & ~rows.get(r + 1, 0), bits & ~(bits << 1))
        for d, side in enumerate(sides):
            while side:
                c = lower(side)
                side &= side - 1
                edges.add((c + (d in (1, 2)), r + (d in (2, 3)), d))
    return edges


DIRECTIONS = ((1, 0), (0, 1), (-1, 0), (0, -1))
OUTSIDE = ((0, -1), (0, 0), (-1, 0), (-1, -1))


def contours(edges):
    paths = []
    while edges:
        first = min(edges)
        edge = first
        path = []
        while True:
            edges.remove(edge)
            path.append(edge)
            c, r, d = edge
            dc, dr = DIRECTIONS[d]
            for turn in (1, 0, -1):
                nxt = (c + dc, r + dr, (d + turn) % 4)
                if nxt == first or nxt in edges:
                    break
            else:
                raise ValueError("unclosed cell contour")
            if nxt == first:
                break
            edge = nxt
        # An island can touch the outside at a single corner. Split the two
        # rings at that vertex before simplification so each contour is simple.
        trail, positions = [], {}
        for step in path + path[:1]:
            vertex = step[:2]
            if vertex in positions:
                k = positions[vertex]
                paths.append(trail[k:])
                for old in trail[k:]:
                    del positions[old[:2]]
                del trail[k:]
            positions[vertex] = len(trail)
            trail.append(step)
    return paths


def polygon_points(grid, path):
    # Strip collinear runs before DP. Split a closed contour into two open arcs.
    pts = [grid.point(x, z) for i, (x, z, d) in enumerate(path) if path[i - 1][2] != d]
    split = max(range(len(pts)), key=lambda i: math.dist(pts[0], pts[i]))
    return simplify(pts[:split + 1], 0.3)[:-1] + simplify(pts[split:] + pts[:1], 0.3)[:-1]


def mask_bounds(rows):
    return (min(map(lower, rows.values())), min(rows),
            max(b.bit_length() for b in rows.values()), max(rows) + 1)


def contains(rows, c, r):
    return c >= 0 and bool((rows.get(r, 0) >> c) & 1)


def outer_cell(edge):
    c, r, d = edge
    dx, dz = OUTSIDE[d]
    return c + dx, r + dz


def contact_runs(path, mask):
    flags = [contains(mask, *outer_cell(e)) for e in path]
    if all(flags):
        yield path
        return
    start = flags.index(False)
    run = []
    for j in range(1, len(path) + 1):
        i = (start + j) % len(path)
        if flags[i]:
            run.append(path[i])
        elif run:
            yield run
            run = []


def has_return_wall(outer, walls):
    """Reject the strip between two parallel facades. A recess needs a wall turning back."""
    runs = list(contact_runs(outer, walls))
    if not runs:
        return False

    def end(run):
        c, r, d = run[-1]
        dx, dz = DIRECTIONS[d]
        return c + dx, r + dz

    longest = max(runs, key=len)
    x0, z0, _ = longest[0]
    x1, z1 = end(longest)
    dx, dz = x1 - x0, z1 - z0
    length = math.hypot(dx, dz)
    if not length:
        return True  # continuous closed wall
    # Measure each facade's extent across this axis. Three cells allow for a
    # staircase on a rotated straight wall and a one-cell closing artefact.
    for run in runs:
        across = [dx * z - dz * x for x, z, _ in run]
        x, z = end(run)
        across.append(dx * z - dz * x)
        if max(across) - min(across) > 3 * length:
            return True
    return False


def find_candidates(grid, region, walls, closed, roads):
    accepted, occupied = [], {}

    def consider(rows, semi):
        count = sum(bits.bit_count() for bits in rows.values())
        if count * CELL**2 < MIN_AREA or overlap(rows, occupied):
            return
        a, b, c, d = mask_bounds(rows)
        x, z = grid.point(a, b)
        xx, zz = grid.point(c, d)
        if x < region[0] or z < region[1] or xx > region[2] or zz > region[3]:
            return
        edges = boundary(rows)
        contact = sum(contains(walls, *outer_cell(e)) for e in edges) / len(edges)
        if semi and contact < MIN_CONTACT:
            return
        paths = contours(edges)
        paths.sort(key=lambda path: -bake_osm.ring_area([e[:2] for e in path]))
        if semi:
            outer = paths[0]
            if not has_return_wall(outer, closed):
                return
            if len(paths) > 1 and sum(contains(walls, *outer_cell(e)) for e in outer) < MIN_CONTACT * len(outer):
                return  # isolated sheds cannot supply the enclosing walls of a block
        rings = [[v for pt in polygon_points(grid, path) for v in pt] for path in paths]
        first = min(rows)
        record = {"id": f"yard_{grid.x + lower(rows[first])}_{grid.z + first}",
                  "p": rings[0], "area": count * CELL**2, "enclosure": round(contact, 4),
                  "gates": [], "car_access": False, "contents": {}, "era_hint": {}}
        if len(rings) > 1:
            record["holes"] = rings[1:]
        merge(occupied, rows)
        accepted.append((record, rows, paths))

    for hole in components(grid.complement(closed)):
        if not touches_edge(hole, grid):
            if overlap(hole, roads):
                for part in components({r: b & ~roads.get(r, 0) for r, b in hole.items()}):
                    consider(part, True)
            else:
                consider(hole, False)

    for block in components(grid.complement(roads)):
        if touches_edge(block, grid):
            continue
        buildings = {r: b & closed.get(r, 0) for r, b in block.items() if b & closed.get(r, 0)}
        if not buildings:
            continue

        def recesses(group):
            hull = hull_mask(grid, group)
            ground = {r: bits & block.get(r, 0) & ~closed.get(r, 0) for r, bits in hull.items()}
            for part in components(ground):
                consider(part, True)

        groups = components(buildings)
        for group in groups:
            recesses(group)
        if len(groups) > 1:
            recesses(buildings)
    return accepted, occupied


def gap_gates(grid, path, exterior):
    gates = []
    for run in contact_runs(path, exterior):
        c, r, d = run[len(run) // 2]
        dx, dz = DIRECTIONS[d]
        mid = 0.5 if len(run) % 2 else 0.0
        gates.append({"kind": "gap", "p": list(grid.point(c + mid * dx, r + mid * dz)),
                      "width": len(run) * CELL})
    return gates


class YardIndex:
    """32 m tiles for matching source geometry against the few nearby yards."""
    def __init__(self, yards):
        self.tiles = defaultdict(list)
        self.yards = yards
        self.neighbours = []
        for i, (_, rows, _) in enumerate(yards):
            adjacent = {}
            for r, bits in rows.items():
                for rr, side in ((r, bits << 1 | bits >> 1), (r - 1, bits), (r + 1, bits)):
                    adjacent[rr] = adjacent.get(rr, 0) | side
            self.neighbours.append(adjacent)
            for tile in self.tiles_for(mask_bounds(adjacent)):
                self.tiles[tile].append(i)

    @staticmethod
    def tiles_for(box):
        a, b, c, d = box
        for r in range(b // 64, (d - 1) // 64 + 1):
            for col in range(a // 64, (c - 1) // 64 + 1):
                yield col, r

    def matching(self, rows, adjacent=False):
        nearby = {i for tile in self.tiles_for(mask_bounds(rows)) for i in self.tiles.get(tile, ())}
        for i in sorted(nearby):
            mask = self.neighbours[i] if adjacent else self.yards[i][1]
            if overlap(mask, rows):
                yield self.yards[i][0]

    def at(self, c, r):
        for i in self.tiles.get((c // 64, r // 64), ()):
            if contains(self.yards[i][1], c, r):
                return i
        return None


def way_cells(grid, pts):
    # Probe half a cell beyond endpoints on a facade: the point itself can
    # round to the building side of the line at both ends of a mapped portal.
    points = list(pts)
    for i, j in ((0, 1), (-1, -2)):
        end, near = pts[i], pts[j]
        length = math.dist(end, near)
        if length:
            f = CELL / (2 * length)
            points[i] = (end[0] + (end[0] - near[0]) * f, end[1] + (end[1] - near[1]) * f)
    prev = None
    for a, b in zip(points, points[1:]):
        n = max(1, math.ceil(math.dist(a, b) / (CELL / 2)))
        for j in range(n + 1):
            t = j / n
            cell = grid.cell((a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1])))
            if cell != prev:
                yield cell
                prev = cell


def access_gates(grid, index, walls, ways):
    for pts, ref, tags, passage, service in ways:
        car = service and next((tags[k] for k in ("motorcar", "motor_vehicle", "vehicle", "access")
                                if k in tags), "yes") != "no"
        if not (passage or car):
            continue
        explicit = tags.get("tunnel") == "building_passage"
        previous_cell = previous_yard = None
        crossed_wall = False
        gates = set()
        for cell in way_cells(grid, pts):
            if not explicit and contains(walls, *cell):
                crossed_wall = True
                continue
            yard = index.at(*cell)
            if car and yard is not None:
                index.yards[yard][0]["car_access"] = True
            # A covered path must emerge on the other side. An explicit portal
            # may cross a break already present in the building footprint.
            if passage and previous_cell is not None and previous_yard != yard and (explicit or crossed_wall):
                if previous_yard is not None:
                    gates.add((previous_yard, previous_cell))
                if yard is not None:
                    gates.add((yard, cell))
            previous_cell, previous_yard = cell, yard
            crossed_wall = False
        for yard, (c, r) in sorted(gates):
            index.yards[yard][0]["gates"].append({
                "kind": "building_passage", "osm": ref, "tags": tags,
                "p": list(grid.point(c + 0.5, r + 0.5))})


def analyse(osm, region=REGION, lod2=()):
    grid = Grid(region)
    footprints, roads, contents, access = source_data(osm, lod2, grid)
    walls = {}
    for mask, _ in footprints:
        merge(walls, mask)
    yards, occupied = find_candidates(grid, region, walls, close_walls(walls, grid), roads)
    blocked = dict(walls)
    merge(blocked, occupied)
    exterior = {}
    for part in components(grid.complement(blocked)):
        if touches_edge(part, grid) or overlap(part, roads):
            merge(exterior, part)
    index = YardIndex(yards)
    for record, _, paths in yards:
        for path in paths:
            record["gates"].extend(gap_gates(grid, path, exterior))
    access_gates(grid, index, walls, access)
    for mask, tags in footprints:
        if tags:
            for record in index.matching(mask, adjacent=True):
                for k in ERA:
                    if k in tags:
                        record["era_hint"].setdefault(k, set()).add(tags[k])
    for mask, keys, ref, tags in sorted(contents, key=lambda entry: entry[2]):
        for record in index.matching(mask):
            for key in keys:
                record["contents"].setdefault(key, []).append({"osm": ref, "tags": tags})
    records = sorted((record for record, _, _ in yards), key=lambda rec: rec["id"])
    for record in records:
        record["era_hint"] = {k: sorted(values) for k, values in record["era_hint"].items()}
    return {"region": list(region), "yards": records}, grid, walls


def write_svg(path, result, grid, walls):
    x, z, xx, zz = result["region"]

    def outline(flat):
        return "M" + " ".join(f"{a:g},{b:g}" for a, b in zip(flat[::2], flat[1::2])) + "Z"

    with path.open("w", encoding="utf-8") as out:
        print(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{x} {z} {xx-x} {zz-z}">', file=out)
        # Horizontal raster runs keep overlapping buildings and MP holes exact.
        print('<path fill="#888" d="', file=out)
        for r, bits in sorted(walls.items()):
            while bits:
                a = lower(bits)
                b = a + lower(~(bits >> a))
                px, pz = grid.point(a, r)
                width = (b - a) * CELL
                print(f'M{px:g},{pz:g}h{width:g}v{CELL}h{-width:g}Z', file=out)
                bits &= ~span(a, b)
        print('"/>', file=out)
        for i, yard in enumerate(result["yards"]):
            d = " ".join(map(outline, [yard["p"], *yard.get("holes", [])]))
            colour = ("#79b899", "#8fbada", "#e7bc73")[i % 3]
            print(f'<path id="{yard["id"]}" d="{d}" fill="{colour}" fill-rule="evenodd"/>', file=out)
        for yard in result["yards"]:
            for gate in yard["gates"]:
                a, b = gate["p"]
                print(f'<circle cx="{a}" cy="{b}" r="1" fill="#c00"/>', file=out)
        print("</svg>", file=out)


class Fixture:
    """Build real Overpass node references, including shared ring endpoints."""
    def __init__(self):
        self.elements = []
        self.ids = {}

    def node(self, x, z, **tags):
        if (x, z) not in self.ids:
            el = {"type": "node", "id": len(self.elements) + 1,
                  "lat": bake_osm.LAT0 - z / bake_osm.M_PER_DEG_LAT,
                  "lon": bake_osm.LON0 + x / bake_osm.M_PER_DEG_LON}
            self.ids[x, z] = el
            self.elements.append(el)
        el = self.ids[x, z]
        if tags:
            el.setdefault("tags", {}).update(tags)
        return el["id"]

    def way(self, pts, **tags):
        refs = [self.node(*p) for p in pts]
        i = len(self.elements) + 1
        self.elements.append({"type": "way", "id": i, "nodes": refs, "tags": tags})
        return i

    def relation(self, members, **tags):
        i = len(self.elements) + 1
        self.elements.append({"type": "relation", "id": i, "tags": dict(type="multipolygon", **tags),
                              "members": [{"type": "way", "ref": ref, "role": role} for role, ref in members]})
        return i

    def osm(self):
        return {"elements": self.elements}


def rect(x, z, xx, zz):
    return [(x, z), (xx, z), (xx, zz), (x, zz), (x, z)]


def selftest():
    f = Fixture()
    region = (0, 0, 240, 100)
    f.way(rect(2, 2, 238, 98), highway="residential")
    for x in (55, 105, 155, 205):
        f.way([(x, 2), (x, 98)], highway="residential")

    # Split/reversed outer members with an old-style building tag and two holes.
    outer = rect(10, 10, 50, 48)
    a = f.way(outer[:3], building="apartments")
    b = f.way(outer[2:][::-1])
    inner = f.way(rect(14, 16, 34, 36))
    well = f.way(rect(40, 16, 45, 21))
    f.relation([("inner", well), ("outer", b), ("inner", inner), ("outer", a)],
               start_date="1910", **{"building:levels": "4"})
    f.node(27, 25, amenity="bench")
    f.node(22, 25, amenity="waste_basket")
    f.node(28, 26, natural="tree")
    f.node(21, 22, natural="tree")  # inside the LoD2 shed
    f.node(42, 18, amenity="bench")  # inside the rejected light well
    f.way([(18, 22), (22, 22)], highway="footway", covered="yes")  # ends at the shed
    f.way(rect(17, 27, 31, 32), landuse="grass", surface="grass")
    # This polygon covers the yard, even though its own vertices lie outside.
    f.relation([("outer", f.way(rect(12, 14, 36, 38)))], leisure="playground")
    f.way(rect(28, 18, 31, 21), amenity="parking")

    # A U, a closed yard with a portal, and another with a 1 m slit and LoD2 wing.
    f.way([(61, 20), (96, 20), (96, 50), (90, 50), (90, 26),
           (67, 26), (67, 50), (61, 50), (61, 20)], building="residential")
    f.way([(70, 10), (70, 28)], highway="footway", covered="yes")
    f.way([(72, 50), (72, 34)], highway="footway", covered="yes")  # touches no wall
    f.way(rect(112, 16, 148, 22), building="yes")
    f.way(rect(112, 22, 118, 46), building="yes")
    f.way(rect(142, 22, 148, 46), building="yes")
    f.way(rect(112, 46, 148, 52), building="yes")
    f.way([(130, 2), (130, 30)], highway="service", service="driveway", tunnel="building_passage")
    f.way(rect(162, 16, 196, 22), building="yes")
    f.way(rect(162, 22, 168, 48), building="yes")
    f.way(rect(168, 42, 179, 48), building="yes")
    f.way(rect(180, 42, 190, 48), building="yes")
    # A public street between facing buildings; plus an empty road-enclosed block.
    f.way(rect(61, 72, 96, 77), building="yes")
    f.way(rect(61, 85, 96, 90), building="yes")
    f.way([(55, 81), (105, 81)], highway="residential")
    lod2 = [rect(190, 22, 196, 48), [20, 20, 24, 20, 24, 24, 20, 24]]
    result, _, _ = analyse(f.osm(), region, lod2)
    yards = sorted(result["yards"], key=lambda y: min(y["p"][::2]))
    assert len(yards) == 4, [(y["area"], y["p"]) for y in yards]
    enclosed, semi, portal, slit = yards
    assert enclosed["area"] == 384 and enclosed["enclosure"] == 1 and not enclosed["gates"]
    assert len(enclosed["holes"]) == 1 and not enclosed["car_access"]
    assert enclosed["era_hint"] == {"building": ["apartments"], "building:levels": ["4"], "start_date": ["1910"]}
    assert {k: len(v) for k, v in enclosed["contents"].items()} == {
        k: 1 for k in ("bench", "waste_basket", "tree", "grass", "surface", "playground", "parking")}
    assert semi["area"] == 23 * 24 and 0.7 < semi["enclosure"] < 0.8
    assert [g["kind"] for g in semi["gates"]] == ["gap", "building_passage"]
    assert semi["gates"][0]["width"] == 23 and not semi["car_access"]
    assert portal["enclosure"] == 1 and portal["car_access"]
    assert [g["kind"] for g in portal["gates"]] == ["building_passage"]
    assert [g["width"] for g in slit["gates"]] == [1.0] and slit["enclosure"] > 0.98
    assert analyse({"elements": f.elements[::-1]}, region, lod2)[0] == result
    assert not analyse(f.osm(), (19, 23, 30, 30), lod2)[0]["yards"]  # region edge cannot close walls
    # Disjoint wings in one road block, with a service spur ending inside the yard.
    other = Fixture()
    other.way(rect(-10, -10, 60, 60), highway="residential")
    for ring in (rect(0, 0, 40, 5), rect(0, 7, 5, 35), rect(35, 7, 40, 35)):
        other.way(ring, building="yes")
    other.way([(20, 60), (20, 25)], highway="service")
    open_yard, = analyse(other.osm(), (-20, -20, 80, 80))[0]["yards"]
    assert open_yard["car_access"] and sorted(g["width"] for g in open_yard["gates"]) == [2, 2, 30]

    # Two long parallel facades with a pedestrian path between them form a
    # through corridor, even when their share of the perimeter exceeds 60%.
    alley = Fixture()
    alley.way(rect(-10, -10, 60, 60), highway="residential")
    alley.way(rect(0, 0, 45, 5), building="yes")
    alley.way(rect(0, 15, 45, 20), building="yes")
    alley.way([(-10, 10), (60, 10)], highway="footway")
    assert not analyse(alley.osm(), (-20, -20, 80, 80))[0]["yards"]

    # A 1.5 m opening stays open. With no surrounding streets it cannot qualify
    # as a semi-open yard. Narrowing it by one cell makes a 60 m² enclosed yard.
    walls = [rect(0, 0, 14, 2), rect(0, 2, 2, 10), rect(12, 2, 14, 10),
             rect(2, 8, 6, 10), rect(7.5, 8, 12, 10)]
    small_region = (-5, -5, 20, 20)
    assert not analyse({"elements": []}, small_region, walls)[0]["yards"]
    walls[-1] = rect(7, 8, 12, 10)
    threshold, = analyse({"elements": []}, small_region, walls)[0]["yards"]
    assert threshold["area"] == 60 and threshold["gates"][0]["width"] == 1

    print("yard_finder selftest: OK")


def benchmark():
    f = Fixture()
    region = (0, 0, 2000, 1000)
    for i in range(31):
        x = i * 66 + 10
        f.way([(x, 0), (x, 1000)], highway="residential")
    for i in range(26):
        z = i * 39 + 10
        f.way([(0, z), (2000, z)], highway="residential")
    for col in range(30):
        for row in range(25):
            x, z = col * 66 + 17, row * 39 + 17
            for ring in (rect(x, z, x + 50, z + 5), rect(x, z + 5, x + 5, z + 24),
                         rect(x + 45, z + 5, x + 50, z + 24),
                         rect(x + (0, 6, 20)[(col + row) % 3], z + 24, x + 50, z + 29)):
                f.way(ring, building="apartments", **{"building:levels": "4"})
            f.node(x + 24, z + 12, natural="tree")
    start = perf_counter()
    result, _, _ = analyse(f.osm(), region)
    elapsed = perf_counter() - start
    assert len(result["yards"]) == 750
    assert all("tree" in y["contents"] for y in result["yards"])
    print(f"2 km², 3000 building ways, 57 street ways, 750 trees, 750 yards: {elapsed:.2f} s analysis")


def parse_region(value):
    region = tuple(map(float, value.split(",")))
    if len(region) != 4 or not all(map(math.isfinite, region)) or region[0] >= region[2] or region[1] >= region[3]:
        raise argparse.ArgumentTypeError("expected increasing finite X0,Z0,X1,Z1 bounds")
    return region


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("osm", type=Path, nargs="?", default=DEFAULT_OSM)
    parser.add_argument("--lod2", type=Path)
    parser.add_argument("--out", type=Path)
    parser.add_argument("--svg", type=Path)
    parser.add_argument("--region", type=parse_region, default=REGION)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--selftest", action="store_true")
    mode.add_argument("--benchmark", action="store_true")
    # argparse treats a comma-separated value beginning with '-' as another option.
    argv = list(argv)
    if "--region" in argv:
        i = argv.index("--region")
        if i + 1 < len(argv) and "," in argv[i + 1]:
            argv[i:i + 2] = ["--region=" + argv[i + 1]]
    args = parser.parse_args(argv)
    if args.selftest:
        return selftest()
    if args.benchmark:
        return benchmark()
    try:
        osm = json.loads(args.osm.read_text(encoding="utf-8"))
        lod2 = json.loads(args.lod2.read_text(encoding="utf-8")) if args.lod2 else []
        result, grid, walls = analyse(osm, args.region, lod2)
        output = json.dumps(result, ensure_ascii=False, sort_keys=True, indent=1) + "\n"
        if args.out:
            args.out.write_text(output, encoding="utf-8")
        else:
            sys.stdout.write(output)
        if args.svg:
            write_svg(args.svg, result, grid, walls)
    except (OSError, ValueError, KeyError, TypeError) as err:
        parser.exit(1, f"yard_finder: {err}\n")
    yards = result["yards"]
    gates = Counter(g["kind"] for y in yards for g in y["gates"])
    print(f'Yards {len(yards)} | Area {sum(y["area"] for y in yards):g} m² | '
          f'Gaps {gates["gap"]} | Passages {gates["building_passage"]} | '
          f'Mapped car access {sum(y["car_access"] for y in yards)}', file=sys.stderr)


if __name__ == "__main__":
    main(sys.argv[1:])
