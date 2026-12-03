"""Bake painted surface parking bays from the staged OSM and the existing parked cars.

Usage: python3 -I tools/bake_lots.py [osm_demo.json]
Writes game/map/lots.json and the raw-derived tools/lot_candidates.json CI fixture.
The latter includes protected and overlapping candidates so smoke can check coverage
without a raw OSM download.
"""
import argparse
from collections import Counter, defaultdict
import json
import math
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bake_ground_mix import Grid, MAP, OSM, ROOT, paint, points
from bake_osm import (CAR_COLOURS, PARKED_FILL, centroid, clip_polygon, inside, map_shape,
                      point_in_poly, project, ring_area, stitch)
from bake_roads import offset_line
from bake_sectors import BoxIndex
from port_bridge import LOT as PORT_LOT

OUTPUT = MAP / "lots.json"
CANDIDATES = ROOT / "tools/lot_candidates.json"
PROTECTED = ROOT / "game/data/ground_skip.json"
PKIN = ROOT / "game/data/pkin_grounds.json"
OVERLAP_RULES = ("pkin_grounds", "port_bridge", "areas", "roads")
MAX_OVERLAP = 0.20
ROUND_JOIN = [(math.cos(i * math.tau / 16), math.sin(i * math.tau / 16)) for i in range(16)]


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
            yield f"way/{ident}", tags, [project(*nodes[i]) for i in ids[:-1] if i in nodes]
    for relation in elements:
        tags = relation.get("tags", {})
        if relation["type"] != "relation" or tags.get("amenity") != "parking":
            continue
        outer = [ways[m["ref"]]["nodes"] for m in relation.get("members", [])
                 if m["type"] == "way" and m.get("role") == "outer" and m["ref"] in ways]
        for index, ring in enumerate(stitch(outer)):
            yield f"relation/{relation['id']}/{index}", tags, [project(*nodes[i]) for i in ring[:-1] if i in nodes]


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
    for ident, tags, poly in osm_parking(path):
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
            candidates.append([ident, list(centroid(poly)),
                               {"p": [round(c, 3) for point in outline for c in point],
                                "o": [round(c, 6) for c in frame[2]], "u": [round(c, 9) for c in frame[1]]}])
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


def overlap_shares(poly, box, nearby, px):
    """Measure intersection with the union of the obstructing surfaces at texel centres."""
    left, top, right, bottom = box
    grid = Grid(math.ceil((right - left) / px), math.ceil((bottom - top) / px), left, top, px)
    lot = bytearray(grid.size)
    paint(lot, grid.polygon([poly]), 1)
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
    box = bounds(poly)
    nearby = [[group[i] for i in index.meeting(box)] for group, index in indexed]
    if not any(nearby):
        return None
    shares = overlap_shares(poly, box, nearby, 0.25)
    if any(abs(share - MAX_OVERLAP) < 0.025 for share in shares):
        shares = overlap_shares(poly, box, nearby, 0.0625)
    for rule, share in zip((*OVERLAP_RULES, "combined overlap"), shares):
        if share > MAX_OVERLAP:
            return rule
    return None


def select(candidates, city):
    boxes = read(PROTECTED)
    indexed = exclusions(city)
    kept = []
    skips = Counter()
    for _, centre, lot in candidates:
        rule = skip_rule(centre, lot, boxes, indexed)
        if rule:
            skips[rule] += 1
        else:
            kept.append(lot)
    return kept, skips


def describe(counts, rules):
    return ", ".join(f"{rule} {counts[rule]}" for rule in rules)


def describe_skips(skips):
    rules = (*OVERLAP_RULES, "combined overlap", *("protected " + name for name in read(PROTECTED)))
    return describe(skips, rules)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("osm", type=Path, default=OSM, nargs="?")
    args = parser.parse_args()
    city = read(MAP / "centrum.json")
    candidates, counts = from_osm(args.osm, city)
    kept, skips = select(candidates, city)
    write_records(OUTPUT, kept)
    write_records(CANDIDATES, candidates)
    print("lots before overlap: " + describe(counts, ("parking type", "under 60 m²", "outside map", "no surviving car")))
    print(f"lots: {len(kept)} kept of {len(candidates)} with parked cars, skipped {describe_skips(skips)}")


if __name__ == "__main__":
    main()
