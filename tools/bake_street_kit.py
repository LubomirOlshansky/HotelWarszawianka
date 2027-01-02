"""Place the four-corridor street kit from the finished map and credited observations.

    python3 -I tools/bake_street_kit.py [--check] [--walls=FILE]
    python3 -I tools/bake_street_kit.py --distill=refs/kit/features.json

The default bake preserves the surveyed wall rows. --walls replaces them with the output of
find_kit_walls.gd, including an empty survey if no face qualified. --check regenerates the ground
rows in memory. The Godot check supplies per-row local mesh bounds for a second clearance pass.
"""
import argparse
from collections import Counter
from datetime import date
import json
import math
from pathlib import Path
import sys

TOOLS = Path(__file__).resolve().parent
ROOT = TOOLS.parent
sys.path.insert(0, str(TOOLS))
sys.dont_write_bytecode = True
import bake_sectors as Sectors  # noqa: E402
import bake_street_details as Details  # noqa: E402
import bake_street_pois as P  # noqa: E402
import bake_street_seats as Seats  # noqa: E402
import snap_props as Snap  # noqa: E402

MAP = ROOT / "game/map/centrum.json"
LOTS = ROOT / "game/map/lots.json"
OUT = ROOT / "game/data/street_kit.json"
SEEN = TOOLS / "street_kit_seen.json"
RULES = ROOT / "game/data/street_kit_rules.json"
FIRST_SEEN = "2018-01-01"
ROUTES = (
    ("Marszałkowska", [(-1337, -615), (-1166, -465), (-1091, -256), (-977, 53), (-872, 411), (-750, 669), (-594, 1095)]),
    ("Aleje Jerozolimskie", [(-1700, 700), (-1300, 560), (-872, 411), (-711, 426), (-433, 330), (-195, 253)]),
    ("Nowy Świat", [(-195, 253), (-300, 0), (-430, -330)]),
    ("Świętokrzyska", [(-1181, -94), (-1060, -230), (-700, -300), (-430, -330)]),
)
SIGNS = {
    "information--pedestrians-crossing--g1": "D-6",
    "information--parking--g1": "D-18",
    "information--parking--g2": "D-18",
    "information--parking--g5": "D-18",
    "regulatory--go-straight--g1": "C-5",
    "regulatory--turn-right-ahead--g1": "C-2",
    "regulatory--no-stopping--g1": "B-36",
    "regulatory--no-entry--g1": "B-2",
    "regulatory--one-way-straight--g1": "D-3",
    "regulatory--priority-road--g1": "D-1",
    "regulatory--keep-right--g1": "C-9",
    "regulatory--no-left-turn--g2": "B-21",
    "regulatory--no-right-turn--g1": "B-22",
    "regulatory--maximum-speed-limit-30--g1": "B-33",
}
WALL = ("pipe", "ac", "number")
CELL = 256
KIND_ORDER = ("sign", "locker", "bike", "cafe", "post", *WALL)
# Bounding rectangles in local X/Z. The Godot check tests the actual vertices against these.
BOX = {
    "sign": (-0.330, -0.330, 0.330, 0.330),
    "locker": (-1.201, -0.326, 1.201, 0.341),
    "bike": (-0.241, -0.891, 0.241, 0.891),
    "cafe": (-0.811, -0.966, 0.811, 0.966),
    "post": (-0.251, -0.106, 0.251, 0.041),
    "pipe": (-0.075, 0, 0.075, 0.29),
    "ac": (-0.401, 0, 0.401, 0.306),
    "number": (-0.226, 0, 0.226, 0.037),
}
MIN_WALK = 1.5
SAMPLE = 0.22


def read(path):
    return json.loads(Path(path).read_text(encoding="utf-8"))


def route(x, z):
    return min((Details.line_dist(x, z, pts), i) for i, (_, pts) in enumerate(ROUTES))


def in_reach(x, z):
    return route(x, z)[0] <= 30.0


def near_route(a, b, margin=0):
    return route(*a)[0] <= 30 + margin + math.dist(a, b) or route(*b)[0] <= 30 + margin + math.dist(a, b)


def triples(data, key, stride=3):
    rows = data.get(key, [])
    return (rows[i:i + stride] for i in range(0, len(rows), stride))


def distill(raw):
    """Drop near-identical sightings. Merge neighbouring placements once the kerb is known."""
    accepted = []
    relevant = [r for r in raw if r[0] in SIGNS and r[4] >= FIRST_SEEN and in_reach(*r[1:3])]
    for value, x, z, heading, seen in sorted(relevant, key=lambda r: (r[4], r[0], r[1], r[2], -1 if r[3] is None else r[3]), reverse=True):
        kind = SIGNS[value]
        if any(kind == r[0] and math.dist((x, z), r[1:3]) <= 1.5
               and (heading is None or r[3] is None or abs(math.remainder(heading - r[3], 360)) <= 45)
               for r in accepted):
            continue
        accepted.append([kind, x, z, round(heading % 360, 3) if heading is not None else None, seen])
    rows = sorted(accepted, key=lambda r: (r[0], r[1], r[2]))
    lines = ['{', '  "_about": "Mapillary map features, CC BY-SA 4.0 (https://www.mapillary.com/). '
             'Supported Warsaw signs last seen on or after 2018-01-01, newest first when merging duplicates in game metres. Rows are '
             '[kind, x, z, aligned direction clockwise from north, last seen].",', '  "rows": [']
    lines.append(",\n".join("    " + json.dumps(r, ensure_ascii=False) for r in rows))
    SEEN.write_text("\n".join(lines + ["  ]", "}", ""]), encoding="utf-8")
    print(f"street kit evidence: {len(rows)} retained from {len(relevant)} recent supported detections in reach")


def project(p, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    length = math.hypot(dx, dz)
    t = max(0, min(length, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / length))
    return (a[0] + t * dx / length, a[1] + t * dz / length), (dx / length, dz / length), t, length


def unit(yaw):
    return math.sin(yaw), math.cos(yaw)


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1]


def delta(a, b):
    return a[0] - b[0], a[1] - b[1]


def move(a, vec, t):
    return a[0] + vec[0] * t, a[1] + vec[1] * t


def across(vec):
    return vec[1], -vec[0]


def row_at(kind, at, yaw, arg):
    return [kind, round(at[0], 3), round(at[1], 3), round(yaw, 4), arg]


def footprint(row, box):
    f = unit(row[3])
    r = across(f)
    x0, z0, x1, z1 = box
    return [move(move(row[1:3], r, x), f, z) for x, z in [(x0, z0), (x1, z0), (x1, z1), (x0, z1)]]


def box_for(row):
    kind, _, _, _, arg = row[:5]
    if kind == "sign":
        x = max(0.035, *(0.325 * abs(math.cos(a)) + 0.014 for _, a in arg))
        z = max(0.065, *(0.325 * abs(math.sin(a)) + 0.014 for _, a in arg))
        return -x, -z, x, z
    if kind == "cafe" and arg == "closed":
        return -0.351, -0.965, 0.351, 0.965
    return BOX[kind]


def samples(lo, hi):
    n = max(1, math.ceil((hi - lo) / SAMPLE))
    return [lo + (hi - lo) * i / n for i in range(n + 1)]


def probe(p, t, n, u, v):
    return move(move(p, t, u), n, v)


def segment_box(p, poly):
    """Distance to a convex footprint, including its interior."""
    if P.point_in_poly(*p, poly):
        return 0.0
    return min(P.seg_dist(*p, a, b) for a, b in zip(poly, poly[1:] + poly[:1]))


def wall_hit(a, b, p, q):
    d, e = delta(b, a), delta(q, p)
    normal = across(e)
    denom = dot(d, normal)
    if abs(denom) < 1e-8:
        return None
    t = dot(delta(p, a), normal) / denom
    u = dot(delta(p, a), across(d)) / denom
    return t if 0 <= t <= 1 and 0 <= u <= 1 else None


def zone_shape(zone):
    if "rect" in zone:
        a, b, c, d = zone["rect"]
        return zone["name"], [(a, b), (c, b), (c, d), (a, d)], zone.get("buffer", 0), True
    return zone["name"], P.pairs(zone.get("polygon", zone.get("line"))), zone.get("buffer", 0), "polygon" in zone


def hull_exclusion(hull, zones):
    for name, line, margin, polygon in zones:
        if any(segment_box(p, hull) <= margin + 0.001 for p in line):
            return name
        ring = line + line[:1] if polygon else line
        for a, b in zip(ring, ring[1:]):
            for c, d in zip(hull, hull[1:] + hull[:1]):
                if (wall_hit(a, b, c, d) is not None
                        or min(P.seg_dist(*c, a, b), P.seg_dist(*d, a, b)) <= margin + 0.001):
                    return name
        if polygon and P.point_in_poly(*hull[0], line):
            return name
    return None


class World:
    def __init__(self, data, details):
        self.data = data
        self.details = details
        self.solids = Details.Placer(data).solids  # shared map furniture, ramp, polygon and POI clearances
        self.roads = P.Segs()
        self.kerbs = Snap.Grid()
        self.road_edges = Snap.Grid()
        self.walls = Snap.Grid()
        self.lanes = Snap.Grid()
        self.crossings = Snap.Grid()
        self.crossing_edges = P.Segs()
        self.mouths = Snap.Grid()
        rules = read(RULES)
        self.zones = [zone_shape(z) for z in rules["zones"]]
        self.wall_omit = [zone_shape(z) for z in rules["wall_omit"]]
        self.kit_cells = set(map(tuple, rules["cells"]))
        for edge in data.get("graph", {}).get("edges", []):
            if edge.get("dk", -1) >= 0 or edge.get("tn", -1) >= 0 or edge.get("br"):
                continue
            pts = P.pairs(edge["p"])
            for a, b in zip(pts, pts[1:]):
                if a != b and near_route(a, b, 25):
                    self.lanes.add_seg(a, b, edge, 12)
        for path in data.get("paths", []):
            if path["k"] not in ("zebra", "cyclecross") or not near_route(tuple(path["p"][:2]), tuple(path["p"][-2:]), 22):
                continue
            pts = P.pairs(path["p"])
            centre = ((pts[0][0] + pts[-1][0]) * 0.5, (pts[0][1] + pts[-1][1]) * 0.5)
            for a, b in zip(pts, pts[1:]):
                if a != b:
                    self.crossings.add_seg(a, b, (path["w"], path["k"], centre), 24)
            self.crossing_edges.add_line(pts, path["w"] * 0.5 + 0.14, "crossing")
            for end in (pts[0], pts[-1]):
                self.crossing_edges.add(end, end, 1.15, "kerb ramp")
        mouths = []
        for road in data["roads"]:
            if not road.get("oneway") or road.get("bridge") or "dk" in road or "tn" in road:
                continue
            pts = P.pairs(road["p"])
            for end, inside, entering in [(pts[0], pts[1], True), (pts[-1], pts[-2], False)]:
                if end != inside and route(*end)[0] <= 43:
                    t = project(end, end, inside)[1]
                    mouths.append((end, t if entering else move((0, 0), t, -1), entering, road.get("name")))
        for p, direction, entering, name in mouths:
            if not any(other != entering and name == named and math.dist(p, q) < 2.5 and dot(direction, t) > 0.8
                       for q, t, other, named in mouths):
                self.mouths.add_seg(p, p, (direction, entering), 12)
        self.paving = P.Polys()
        self.green = P.Polys()
        self.doors = P.Segs()
        self.stop_exclusions = P.Segs()
        self.sign_exclusions = P.Segs()
        self.existing = P.Segs()
        self.taken = Snap.Grid()
        self.placed = []
        self.trial = []
        self.rejected = Counter()
        self.stats = Counter()
        self.live_cells = {(int(x // CELL), int(z // CELL)) for kind, x, z, _, arg in details
                           if kind != "bollards" and (kind != "ball_bollard" or arg)}
        self.racks = [r for r in triples(data, "bikes") if in_reach(*r[:2])]
        for road in data["roads"]:
            pts = P.pairs(road["p"])
            widths = road.get("wv", [road["w"]] * len(pts))
            offsets = road.get("cv", [road.get("c", 0)] * len(pts))
            # Solids' scooter road margins are replaced here by physical road widths. Its
            # carriageway polygons and the separately drawn tram/crossing masks still apply.
            for i, (a, b) in enumerate(zip(pts, pts[1:])):
                if a != b and near_route(a, b, 24):
                    _, t, _, _ = project(a, a, b)
                    n = (-t[1], t[0])
                    a = move(a, n, offsets[i])
                    b = move(b, n, offsets[i + 1])
                    half = max(widths[i:i + 2]) * 0.5
                    self.roads.add(a, b, half, "carriageway")
                    if not road.get("bridge") and not road.get("hide") and "dk" not in road and "tn" not in road:
                        for side in (-1, 1):
                            self.road_edges.add_seg(move(a, n, side * half), move(b, n, side * half), None, 28.0)
        for kerb in data["kerbs"]:
            pts = P.pairs(kerb["p"])
            for a, b in zip(pts, pts[1:]):
                if a != b and near_route(a, b, 24):
                    self.kerbs.add_seg(a, b, None, 28.0)
        for building in data["buildings"]:
            pts = P.pairs(building["p"])
            for a, b in zip(pts, pts[1:] + pts[:1]):
                if a != b and near_route(a, b, 16):
                    self.walls.add_seg(a, b, None, 24.0)
        for layer in ("surfaces", "areas"):
            for a in data[layer]:
                if a["k"] in ("paving", "setts", "granite", "concrete", "plaza"):
                    self.paving.add(P.pairs(a["p"]), "paving")
                if a["k"] in ("garden", "grass", "park", "pitch"):
                    self.green.add(P.pairs(a["p"]), "green")
        for poi in data["pois"]:
            if "door" in poi and poi["k"] not in ("locker", "scooter"):
                door = tuple(poi["door"][:2])
                if in_reach(*door):
                    facade = self.frontage(poi)
                    entry = facade[0] if facade else door
                    self.doors.add(entry, entry, 0.85, "door")
            if poi["k"] == "subway_entrance" and in_reach(poi["x"], poi["z"]):
                self.doors.add((poi["x"], poi["z"]), (poi["x"], poi["z"]), 2.5, "door")
        for key, stride in [("signals", 3), ("furniture_signs", 7)]:
            for x, z, *_ in triples(data, key, stride):
                self.sign_exclusions.add((x, z), (x, z), 3.0, key)
                if key == "furniture_signs":
                    self.existing.add((x, z), (x, z), 0.20, key)
        for key, stride in [("furniture", 7), ("lamp_fixtures", 4)]:
            for x, z, *_ in triples(data, key, stride):
                if in_reach(x, z):
                    self.existing.add((x, z), (x, z), 0.46, key)
        for kerb in data.get("kerb_drops", []):
            p = (kerb["x"], kerb["z"])
            if in_reach(*p):
                self.existing.add(p, p, 1.15, "kerb ramp")
        for kind, x, z, _, _ in details:
            p = (x, z)
            radius = Details.RADIUS.get(kind, 0.25)
            self.existing.add(p, p, radius, kind)
            if kind == "parking_sign":
                self.sign_exclusions.add(p, p, 3.0, kind)
            elif kind == "post":
                self.stop_exclusions.add(p, p, 15.0, kind)
        for x, z, _ in triples(data, "shelters"):
            self.stop_exclusions.add((x, z), (x, z), 15.0, "shelter")

    def road(self, p, margin=0.0):
        return self.roads.near(*p, margin) or self.solids.polys.inside(*p) == "carriageway"

    def obstacle(self, p, margin, rack=None, wall=False, walkers=False, ignore=None, crossing_sign=False):
        if not self.solids.shape.contains(*p):
            return "map edge"
        if self.road(p, margin):
            return "carriageway"
        skip = ("carriageway", "kerb") + (("building",) if wall else ())
        if crossing_sign:
            # The scooter mask reserves the approach well outside the painted
            # envelope. A crossing plate needs that approach, so use the actual
            # strip and ramp envelopes plus the independent mapped ramp points.
            if not walkers and (hit := self.crossing_edges.near(*p, margin)):
                return hit[0]
            skip += ("crossing", "kerb ramp")
        poly = self.solids.polys.inside(*p)
        if poly and not (wall and poly == "building"):
            return poly
        for a, b, clear, kind in self.solids.segs.cells.get((int(p[0] // P.Segs.CELL), int(p[1] // P.Segs.CELL)), ()):
            if kind in skip or (kind == "bike rack" and a == rack):
                continue
            # Use a tight rack bound plus exact clearance against any other rack near the item.
            if P.seg_dist(*p, a, b) < clear + margin:
                return kind
        if hit := self.solids.cycle.near(*p, margin):
            return hit[0]
        if hit := self.existing.near(*p, margin, skip=("kerb ramp",) if walkers and crossing_sign else ()):
            return hit[0]
        if not walkers and (hit := self.doors.near(*p, margin)):
            return hit[0]
        if self.green.inside(*p) and not self.paving.inside(*p):
            return "unpaved"
        for row, poly in [*(item for _, _, item in self.taken.near(*p)), *self.trial]:
            if row is not ignore and segment_box(p, poly) < margin:
                return "kit item"
        return None

    def curb_frame(self, p, reach=25.0):
        """A kerb or drawn road edge, with carriageway inward and pavement outward."""
        choices = []
        for a, b, _ in (*self.kerbs.near(*p), *self.road_edges.near(*p)):
            q, t, _, _ = project(p, a, b)
            distance = math.dist(p, q)
            if distance <= reach:
                choices.append((distance, q, t))
        for distance, q, t in sorted(choices):
            n = across(t)
            for direction in (1, -1):
                out = move((0, 0), n, direction)
                if self.road(move(q, out, -0.30)) and not self.road(move(q, out, 0.47)):
                    if dot(delta(p, q), out) >= -0.35:
                        return distance, q, t, out
        return None

    def frontage(self, poi):
        """Commerce POIs give a road-side approach. Intersect that approach with the façade."""
        door = tuple(poi["door"][:2])
        shop = (poi["x"], poi["z"])
        if math.dist(shop, door) < 0.20:
            return None
        hit = []
        for a, b, _ in (*self.walls.near(*shop), *self.walls.near(*door)):
            k = wall_hit(shop, door, a, b)
            if k is not None:
                q, t, _, _ = project(move(shop, delta(door, shop), k), a, b)
                hit.append((k, q, t))
        if hit:
            _, q, t = max(hit)
            return q, t
        close = self.nearest_wall(shop, 2.0)
        return close[1:] if close else None

    def nearest_wall(self, p, reach=12.0):
        best = None
        for a, b, _ in self.walls.near(*p):
            q, t, u, length = project(p, a, b)
            d = math.dist(p, q)
            if 0.0 < d <= reach and 0.0 < u < length and (best is None or d < best[0]):
                best = d, q, t
        return best

    def walk(self, row, box):
        """Test a continuous strip alongside the object, on the land side of a surveyed kerb."""
        at = row[1:3]
        poly = footprint(row, box)
        width = 1.8 if row[0] == "cafe" else MIN_WALK
        crossing_sign = row[0] == "sign" and any(code == "D-6" for code, _ in row[4])
        frame = self.curb_frame(at)
        if frame is None:
            # Deep terraces and forecourts can be proved by a mapped paved polygon instead.
            f = delta(poly[1], poly[0])
            t = move((0, 0), f, 1 / math.hypot(*f))
            n = across(t)
            q = at
            paved = True
        else:
            _, q, t, n = frame
            paved = False
        us = [dot(delta(p, q), t) for p in poly]
        vs = [dot(delta(p, q), n) for p in poly]
        for lo, hi in [(min(vs) - width - 0.15, min(vs) - 0.15), (max(vs) + 0.15, max(vs) + width + 0.15)]:
            if not paved and lo < 0.12:
                continue
            strip = (probe(q, t, n, u, v) for u in samples(min(us) - 0.22, max(us) + 0.22) for v in samples(lo, hi))
            if all(not self.obstacle(p, 0.08, walkers=True, ignore=row, crossing_sign=crossing_sign) and (not paved or self.paving.inside(*p)) for p in strip):
                return True
        return False

    def clear(self, row, box=None, rack=None):
        kind, x, z, yaw, arg = row[:5]
        if not in_reach(x, z):
            return "outside corridor"
        key = (int(x // CELL), int(z // CELL))
        if key not in self.kit_cells or key not in self.live_cells:
            return "no existing cell mesh"
        box = box_for(row) if box is None else box
        x0, z0, x1, z1 = box
        f = unit(yaw)
        wall = kind in WALL
        crossing_sign = kind == "sign" and any(code == "D-6" for code, _ in arg)
        if kind == "sign":
            if self.sign_exclusions.near(x, z):
                return "existing sign or signal"
            frame = self.curb_frame((x, z), 0.85)
            if not frame or not 0.50 - 0.002 <= frame[0] <= 0.80 + 0.002:
                return "kerb setback"
        if kind == "post" and self.stop_exclusions.near(x, z):
            return "existing shelter or post"
        if zone := hull_exclusion(footprint(row, box), self.zones + (self.wall_omit if wall else [])):
            return "excluded: " + zone
        for u in samples(x0, x1):
            for v in samples(z0, z1):
                p = probe((x, z), across(f), f, u, v)
                if hit := self.obstacle(p, 0.08, rack, wall, walkers=wall and kind != "pipe", ignore=row, crossing_sign=crossing_sign):
                    return hit
        if kind not in ("ac", "number") and not self.walk(row, box):
            return "walk"
        return None

    def available(self, row, rack=None, group=()):
        """Keep the previous pieces' walking strips clear too. A café is tried as a group."""
        self.trial = [(other, footprint(other, box_for(other))) for other in (*group, row)]
        try:
            if hit := self.clear(row, rack=rack):
                return hit
            for other in (*self.placed, *group):
                if (other[0] not in ("ac", "number") and math.dist(row[1:3], other[1:3]) < 6.0
                        and not self.walk(other, box_for(other))):
                    return "neighbour's walk"
        finally:
            self.trial = []
        return None

    def add(self, row, box=None):
        poly = footprint(row, box_for(row) if box is None else box)
        self.taken.add_seg(poly[0], poly[2], (row, poly), 2.2)
        self.placed.append(row)

    def placements(self, evidence, chains):
        rows = []
        for batch in (self.lockers(chains), self.bikes(), self.cafes(), self.signs(evidence), self.posts()):
            for row in batch:
                self.add(row)
                rows.append(row)
        return rows

    def sign_kerbs(self, p, reach):
        """Kerb frames with asphalt inward and clear ground immediately outward."""
        result = {}
        for a, b, _ in (*self.kerbs.near(*p), *self.road_edges.near(*p)):
            q, t, _, _ = project(p, a, b)
            d = math.dist(q, p)
            if d > reach:
                continue
            for n in (across(t), move((0, 0), across(t), -1)):
                if self.road(move(q, n, -0.30)) and not self.road(move(q, n, 0.47)):
                    key = tuple(round(v, 2) for v in (*q, *n))
                    result[key] = d, q, t, n
        return result.values()

    def traffic_at(self, q, axis, outward):
        """Nearest forward kerb lane on this side, with the pavement on its right."""
        lanes = []
        for a, b, edge in self.lanes.near(*q):
            foot, along, _, _ = project(q, a, b)
            right = (-along[1], along[0])
            if dot(right, outward) < 0.65 or abs(dot(axis, along)) < 0.76:
                continue
            lane = move(foot, right, edge["o"] + edge["lw"] * (edge["n"] - 1))
            side = dot(delta(q, lane), outward)
            distance = math.dist(q, lane)
            if -0.35 <= side <= 8.0 and distance <= 8.5:
                lanes.append((distance, along))
        return min(lanes)[1] if lanes else None

    def crossing_at(self, q, along):
        """Distance upstream from the near edge of the stripes on this approach."""
        best = None
        for a, b, (width, kind, centre) in self.crossings.near(*q):
            if kind != "zebra":
                continue
            end, axis, _, _ = project(q, a, b)
            if abs(dot(axis, along)) > 0.60 or math.dist(end, q) > 7.0:
                continue
            upstream = dot(delta(end, q), along) - width * 0.5
            if 0.60 - 0.004 <= upstream <= 1.50 + 0.004:
                metric = math.dist(end, q)
                if best is None or metric < best[0]:
                    best = metric, centre
        return best

    def oneway_at(self, q, face, code):
        for end, _, (along, entering) in self.mouths.near(*q):
            if entering != (code == "D-3"):
                continue
            expected = move((0, 0), along, -1) if entering else along
            # A D-3 accompanies a legal right-hand entrance. B-2 addresses an
            # attempted entry from the end, on the right of that approach.
            right = (expected[1], -expected[0])
            displacement = delta(q, end)
            if (dot(face, expected) >= 0.85 and -4.0 <= dot(displacement, along) <= 5.0
                    and 1.0 <= dot(displacement, right) <= 9.0):
                return True
        return False

    def sign_rule(self, row):
        p = row[1:3]
        frame = self.curb_frame(p, 0.85)
        if frame is None:
            return "kerb setback"
        _, q, axis, outward = frame
        along = None
        for code, turn in row[4]:
            face = unit(row[3] + turn)
            if code in ("B-2", "D-3"):
                if not self.oneway_at(p, face, code):
                    return "one-way mouth or facing"
                continue
            if along is None:
                along = self.traffic_at(q, axis, outward)
            if along is None or dot(face, along) > -0.85:
                return "no oncoming kerb lane"
            if code == "D-6" and self.crossing_at(p, along) is None:
                return "crossing approach"
        return None

    def _sign_poses(self, code, p, bearing):
        seeds = sorted(self.sign_kerbs(p, 12.0),
                       key=lambda f: f[0] + 3.0 * (1.0 - abs(dot(f[2], bearing))))
        # Distinct candidate positions on the same physical kerb can come from
        # many short map segments. Try each position only once.
        tested = set()
        for slide in (0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7, 8, -8):
            for reach, q, axis, outward in seeds:
                probe_at = move(move(q, axis, slide), outward, 0.67)
                frame = self.curb_frame(probe_at, 1.3) if slide else (reach, q, axis, outward)
                if frame is None or dot(frame[3], outward) < 0.75:
                    continue
                _, edge, tangent, n = frame
                key = tuple(round(v, 1) for v in (*edge, *n))
                if key in tested:
                    continue
                tested.add(key)
                here = move(edge, n, 0.76)
                along = self.traffic_at(edge, tangent, n)
                if code in ("B-2", "D-3"):
                    faces = (tangent, move((0, 0), tangent, -1))
                    for face in sorted(faces, key=lambda f: -dot(f, bearing)):
                        yield here, face, n, tangent
                elif along is not None:
                    yield here, move((0, 0), along, -1), n, tangent

    def _crossing_poses(self, p, bearing):
        # Start from the nearest stripes, not the centre of a long zebra. The
        # approach interval is shorter than the ordinary kerb slide increment.
        edges = sorted(self.sign_kerbs(p, 12.0), key=lambda f: f[0] + 3 * (1 - abs(dot(f[2], bearing))))
        crossings = {}
        for a, b, (w, kind, centre) in self.crossings.near(*p):
            if kind == "zebra":
                crossings.setdefault(centre, []).append((a, b, w))
        if not crossings:
            return
        def distance(parts):
            return min(P.seg_dist(*p, a, b) for a, b, _ in parts)

        nearest = min(crossings.values(), key=distance)
        if distance(nearest) > 20.0:
            return
        for _, q, axis, outward in edges:
            along = self.traffic_at(q, axis, outward)
            if along is None:
                continue
            for a, b, w in nearest:
                stripe, cross_axis, _, _ = project(q, a, b)
                if abs(dot(cross_axis, along)) > 0.60 or math.dist(stripe, q) > 22.0:
                    continue
                on_axis = move(q, along, dot(delta(stripe, q), along))
                for step in (1.40, 1.17, 0.90, 0.65, 1.49):
                    trial = move(move(on_axis, along, -w * 0.5 - step), outward, 0.76)
                    frame = self.curb_frame(trial, 1.4)
                    if frame is None or dot(frame[3], outward) < 0.75:
                        continue
                    _, edge, tangent, n = frame
                    if math.dist(edge, q) > 8.02:
                        continue
                    here = move(edge, n, 0.76)
                    travel = self.traffic_at(edge, tangent, n)
                    if travel is not None and self.crossing_at(here, travel):
                        yield here, move((0, 0), travel, -1), n, tangent

    def signs(self, evidence):
        occupied = []
        for code, x, z, compass, _ in sorted(evidence, key=lambda r: (r[0] == "D-6", r[4]), reverse=True):
            heading = math.radians(compass) if compass is not None else 0.0
            bearing = (math.sin(heading), -math.cos(heading)) if compass is not None else (0, 0)
            p = (x, z)
            poses = self._crossing_poses(p, bearing) if code == "D-6" else self._sign_poses(code, p, bearing)
            why = "crossing approach" if code == "D-6" else "no matching kerb within detection error"
            for at, face, outward, axis in poses:
                row = row_at("sign", at, math.atan2(*face), [[code, 0]])
                if issue := self.sign_rule(row):
                    why = issue
                    continue
                # Deduplicate on the same kerb, independently of the noisy original coordinates.
                matched = [other for other, normal, _ in occupied
                           if math.dist(other[1:3], at) <= 12.0 and dot(normal, outward) > 0.85
                           and abs(dot(delta(other[1:3], at), outward)) < 1.65]
                if any(any(plate[0] == code for plate in other[4]) for other in matched):
                    self.rejected["sign", "duplicate on kerb"] += 1
                    break
                stack = next((other for other in matched if math.dist(other[1:3], at) < 1.1 and len(other[4]) < 4
                              and abs(math.cos(row[3] - other[3])) > 0.999), None)
                if stack:
                    delta_yaw = round(math.remainder(row[3] - stack[3], math.tau), 4)
                    stack[4].append([code, delta_yaw])
                    if not self.sign_rule(stack) and not self.clear(stack):
                        self.stats["stacked plates"] += 1
                        break
                    stack[4].pop()
                if issue := self.available(row):
                    why = issue
                    continue
                occupied.append((row, outward, axis))
                yield row
                break
            else:
                self.rejected["sign", why] += 1

    def lockers(self, chains):
        for p in self.data["pois"]:
            if p["k"] != "locker" or not in_reach(p["x"], p["z"]):
                continue
            self.stats["locker in reach"] += 1
            if "yaw" not in p:
                self.rejected["locker", "no yaw"] += 1
                continue
            yaw, at = p["yaw"], (p["x"], p["z"])
            word = chains.get(p.get("c"), {}).get("name", "")
            f = unit(yaw)
            slides = (0, 0.35, -0.35, 0.70, -0.70, 1.2, -1.2, 2.0, -2.0)
            for along, out in sorted(((u, v) for u in (*slides, 3.3, -3.3) for v in (*slides, 2.8, 3.6, 4.4, 5.2, 6, 6.8)),
                                     key=lambda a: math.hypot(*a)):
                row = row_at("locker", probe(at, across(f), f, along, out), yaw, word)
                why = self.available(row)
                if not why:
                    yield row
                    break
            else:
                self.rejected["locker", why] += 1

    def bikes(self):
        self.stats["rack in reach"] = len(self.racks)
        for x, z, angle in sorted(self.racks, key=lambda r: Details.h01("kit rack", *r[:2])):
            if self.stats["racks filled"] >= (len(self.racks) + 1) // 2:
                break
            count = 0
            want = 1 + int(Details.h01("kit bikes", x, z) * 3)
            f = unit(angle)
            for slot in sorted((-0.60, 0, 0.60), key=lambda s: Details.h01("kit slot", x, z, s)):
                for drift in (0.04, -0.27, 0.29, -0.60, 0.62):
                    yaw = angle + (math.pi / 2 if slot <= 0 else -math.pi / 2)
                    paint = int(Details.h01("kit paint", x, z, slot) * 4)
                    row = row_at("bike", probe((x, z), across(f), f, drift, slot), yaw, paint)
                    why = self.available(row, rack=(x, z))
                    if not why:
                        yield row
                        count += 1
                        break
                if count >= want:
                    break
            if not count:
                self.rejected["rack", why] += 1
            else:
                self.stats["racks filled"] += 1

    def cafes(self):
        existing = [(x, z) for kind, x, z, _, _ in self.details if kind == "cafe"]
        new = []
        candidates = [p for p in self.data["pois"] if p["k"] == "food" and "door" in p and not p.get("lv")
                      and (in_reach(*p["door"][:2]) or in_reach(p["x"], p["z"]))]
        def priority(p):
            at = p["door"][:2]
            # The eastern end of the surveyed Chmielna centreline (planted_trees.py).
            return (math.dist(at, (-312.3, 74.6)) > 45, {0: 0, 3: 0, 2: 1, 1: 2}[route(*at)[1]],
                    p.get("t") != "cafe", p["x"], p["z"])

        for p in sorted(candidates, key=priority):
            door = tuple(p["door"][:2])
            if min((math.dist(door, q) for q in existing), default=math.inf) < 12.0:
                self.rejected["cafe", "existing cafe"] += 1
                continue
            wall = self.frontage(p)
            curb = self.curb_frame(wall[0]) if wall else None
            if not wall or not curb:
                self.rejected["cafe", "unproved pavement"] += 1
                continue
            base, axis = wall
            if min((math.dist(base, q) for q in new), default=math.inf) < 4.25:
                self.rejected["cafe", "same frontage"] += 1
                continue
            _, edge, _, land = curb
            face = across(axis)
            if dot(delta(edge, base), face) < 0:
                face = move((0, 0), face, -1)
            if dot(face, land) > -0.60 or dot(delta(base, edge), land) < 3.5:
                self.rejected["cafe", "pavement under 3.5 m"] += 1
                continue
            found = []
            want = 2 + int(Details.h01("kit cafe size", *door) * 2)
            for shift in (1.95, -1.95, 4.05, -4.05, 6.15, -6.15, 2.55, -2.55, 3.1, -3.1, 5.1, -5.1):
                options = [(1.22, face, "open"), (1.48, face, "open"), (0.88, axis, "closed"),
                           (1.14, axis, "closed"), (1.48, axis, "closed"), (1.75, axis, "closed"),
                           (2.01, axis, "closed"), (2.28, axis, "closed"), (2.54, axis, "closed")]
                if found and Details.h01("kit parasol", *base, shift) >= 0.45:
                    options = options[2:] + options[:2]
                for out, normal, shade in options:
                    at = probe(base, axis, face, shift, out)
                    row = row_at("cafe", at, math.atan2(*normal), shade)
                    if (min((math.dist(at, q) for q in existing), default=math.inf) >= 12.0
                            and all(math.dist(at, r[1:3]) >= 1.95 for r in found)
                            and not self.available(row, group=found)):
                        found.append(row)
                        break
                if len(found) >= want:
                    break
            if found:
                yield from found
                new.append(base)
                self.stats["cafe groups"] += 1
                if len(found) == 1:
                    self.stats["one-table cafes"] += 1
            else:
                self.rejected["cafe", "no table with clear walk"] += 1

    def posts(self):
        # The baked P-17 bus stops are produced only from shelters (tools/bus_stops.py).
        # If a map batch supplies unsheltered stop points, handle that layer too.
        for stop in self.data.get("bus_stops", []):
            x, z, yaw = stop[:3]
            if in_reach(x, z):
                row = row_at("post", (x, z), yaw, "")
                if not self.available(row):
                    yield row
        self.stats["mapped shelters in reach"] = sum(in_reach(x, z) for x, z, _ in triples(self.data, "shelters"))
        self.stats["independent bus stop points"] = len(self.data.get("bus_stops", []))


def validate_evidence(evidence):
    prior = []
    for row in evidence:
        kind, x, z, compass, seen = row
        if kind not in SIGNS.values() or not in_reach(x, z) or (compass is not None and not 0 <= compass < 360) or date.fromisoformat(seen) < date.fromisoformat(FIRST_SEEN):
            raise ValueError(f"bad sign evidence: {row}")
        if any(kind == r[0] and math.dist((x, z), r[1:3]) <= 1.5
               and (compass is None or r[3] is None or abs(math.remainder(compass - r[3], 360)) <= 45)
               for r in prior):
            raise ValueError(f"duplicate evidence: {row}")
        prior.append(row)


def clearance_selftest():
    """Break the same geometry and proximity rules used by the check, one fixture at a time."""
    d = {
        "bounds": [-1100, -100, -850, 200],
        "roads": [{"p": [-1001, 20, -1001, 90], "w": 4.0}],
        "kerbs": [{"p": [-999, 20, -999, 90]}],
        "buildings": [], "areas": [], "surfaces": [], "pois": [],
    }
    existing = [["parking_sign", -1012, 50, 0, ""]]
    def fixture():
        world = World(d, existing)
        world.kit_cells = world.live_cells
        return world

    good = ["sign", -998.34, 50, 0, [["D-18", 0]]]
    at = tuple(good[1:3])
    w = fixture()
    if w.clear(good):
        raise ValueError("clearance selftest's unbroken sign does not fit")
    off = row_at("sign", (-998.02, 50), 0, good[4])
    if w.clear(off) != "kerb setback" or w.clear(row_at("bike", (-1001, 50), 0, 0)) != "carriageway":
        raise ValueError("kerb or road guard accepted a broken row")
    if w.clear(row_at("bike", (-950, 255), 0, 0)) != "outside corridor":
        raise ValueError("corridor guard accepted a broken row")
    for name in ("crossing", "tram track", "ballast", "platform", "pole", "tree", "bench"):
        w = fixture()
        if name in ("ballast", "platform"):
            w.solids.polys.add([move(at, (-1, -1), 0.30), move(at, (1, -1), 0.30),
                                move(at, (1, 1), 0.30), move(at, (-1, 1), 0.30)], name)
        else:
            w.solids.segs.add(at, at, 0.3, name)
        if w.clear(good) != name:
            raise ValueError(f"{name} guard accepted a broken row")
    w = fixture()
    w.sign_exclusions.add(move(at, (0, 1), 2.95), move(at, (0, 1), 2.95), 3.0, "signal")
    if w.clear(good) != "existing sign or signal":
        raise ValueError("signal guard accepted a broken row")
    w = fixture()
    w.doors.add(at, at, 0.85, "door")
    if w.clear(good) != "door":
        raise ValueError("door guard accepted a broken row")
    w = fixture()
    w.stop_exclusions.add(move(at, (0, 1), 14.9), move(at, (0, 1), 14.9), 15.0, "shelter")
    if w.clear(row_at("post", at, 0, "")) != "existing shelter or post":
        raise ValueError("bus shelter guard accepted a broken row")
    w = fixture()
    w.solids.segs.add((-997.35, 47), (-997.35, 53), 0.15, "building")
    if w.clear(good) != "walk":
        raise ValueError("walking-strip guard accepted a broken row")
    w = fixture()
    w.lanes.add_seg((-1001, 90), (-1001, 20), {"o": 0.9, "lw": 2.0, "n": 1}, 12)
    w.crossings.add_seg((-1003, 46.7), (-999, 46.7), (4.0, "zebra", (-1001, 46.7)), 24)
    northbound = row_at("sign", at, 0, [["D-6", 0]])
    wrong = row_at("sign", at, math.pi, [["D-6", 0]])
    if w.sign_rule(northbound) or w.sign_rule(wrong) != "no oncoming kerb lane":
        raise ValueError("crossing sign direction fixture failed")
    if w.sign_rule(row_at("sign", (-998.34, 51.1), 0, [["D-6", 0]])) != "crossing approach":
        raise ValueError("crossing sign setback fixture failed")
    mouth = (-1001, 53.0)
    w.mouths.add_seg(mouth, mouth, ((0, -1), True), 12)
    if w.sign_rule(row_at("sign", at, 0, [["D-3", 0]])) or w.sign_rule(row_at("sign", at, 0, [["B-2", 0]])) != "one-way mouth or facing":
        raise ValueError("one-way sign fixture failed")
    print("street kit clearance selftest: corridor, kerb, lane, crossing, rail, platform, obstacles, door, stop and walk")


def mesh_check(world, rows, bounds):
    """Check every emitted envelope with all the other pieces in place."""
    if len(rows) != len(bounds):
        raise ValueError("Godot did not measure every kit row")
    for row, measured in zip(rows, bounds):
        kind = row[0]
        box = box_for(row)
        if len(measured) != 4 or any(v < box[i] - 0.002 if i < 2 else v > box[i] + 0.002 for i, v in enumerate(measured)):
            raise ValueError(f"{kind} mesh extends beyond its checked bounds: {row[1:3]} {measured}, expected {box}")
        world.add(row, measured)
    for row, measured in zip(rows, bounds):
        kind = row[0]
        rack = None
        if kind == "bike":
            r = min(world.racks, key=lambda r: math.dist(row[1:3], r[:2]))
            if math.dist(row[1:3], r[:2]) <= 0.88:
                rack = tuple(r[:2])
        hit = world.clear(row, measured, rack)
        if not hit and kind == "sign":
            hit = world.sign_rule(row)
        if hit:
            raise ValueError(f"{kind} at {row[1:3]}: {hit}")


def triangle_limit(row):
    kind, _, _, _, arg = row[:5]
    if kind == "sign":
        return 12 + sum({"D-6": 21, "D-18": 12, "D-3": 7, "D-1": 6, "B-2": 22,
                         "B-36": 34, "C-5": 23, "C-9": 23, "C-2": 25, "B-21": 37,
                         "B-22": 37, "B-33": 44}[code] for code, _ in arg)
    if kind == "number":
        return 16 + 36 * len(arg)
    if kind == "cafe":
        return 132 if arg == "open" else 120
    return {"locker": 256, "bike": 70, "post": 48, "pipe": 48, "ac": 80}[kind]


def cell_of(row):
    return int(row[1] // CELL), int(row[2] // CELL)


def drawn_map():
    """The map as the sectors draw it: lots.json moves or drops trees and parked cars after centrum.json, and lights.bin adds
    street lamps. Read from centrum.json alone, a sign went into a moved tree's trunk on Marszałkowska."""
    data = read(MAP)
    Sectors.apply_lot_edits(data, read(LOTS))
    lamps = Seats.street_lamps()
    data["lamps"] = data.get("lamps", []) + [v for i in range(0, len(lamps) - 2, 3) for v in lamps[i:i + 2]]
    return data


def ordered_rows(rows):
    return sorted(rows, key=lambda r: (KIND_ORDER.index(r[0]), r[1], r[2], r[3]))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--distill")
    parser.add_argument("--walls", type=Path)
    parser.add_argument("--mesh-bounds")
    args = parser.parse_args()
    if args.distill:
        distill(read(args.distill))
    evidence = read(SEEN)["rows"]
    validate_evidence(evidence)
    current = read(OUT) if OUT.is_file() else []
    walls = read(args.walls) if args.walls else [r for r in current if r[0] in WALL]
    if any(r[0] not in WALL or len(r) != 6 or not in_reach(*r[1:3]) for r in walls):
        raise ValueError("invalid finder output")
    data = drawn_map()
    details = read(Details.OUT)["items"]
    world = World(data, details)
    chains = read(ROOT / "game/data/chains.json")["chains"]
    ground = world.placements(evidence, chains)
    placed_walls = []
    estimates = Counter()
    for row in ground:
        estimates[cell_of(row)] += triangle_limit(row)
    estimated_total = sum(estimates.values())
    # Keep small, low wall features ahead of the higher ACs when a cell fills.
    for wall in sorted(walls, key=lambda r: (r[0] == "ac", r[5], r[1], r[2])):
        cost = triangle_limit(wall)
        cell = cell_of(wall)
        if estimates[cell] + cost > 5000 or estimated_total + cost > 30000:
            world.rejected[wall[0], "triangle budget"] += 1
            continue
        if why := world.available(wall):
            world.rejected[wall[0], why] += 1
        else:
            world.add(wall)
            placed_walls.append(wall)
            estimates[cell] += cost
            estimated_total += cost
    rows = ordered_rows(ground + placed_walls)
    if args.check:
        if current != rows:
            raise ValueError("stale street_kit.json: run python3 -I tools/bake_street_kit.py")
        if args.mesh_bounds:
            clearance_selftest()
            world.taken = Snap.Grid()
            world.placed.clear()
            mesh_check(world, current, json.loads(args.mesh_bounds))
    else:
        body = ",\n".join("  " + json.dumps(row, ensure_ascii=False, separators=(",", ":")) for row in rows)
        OUT.write_text("[\n" + body + "\n]\n", encoding="utf-8")
    counts = Counter(r[0] for r in rows)
    print(f"street kit: {'checked' if args.check else 'baked'} {len(rows)} rows {dict(counts)}")
    print("street kit sources:", dict(world.stats))
    print("street kit omissions:", dict(sorted(world.rejected.items())))


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError) as error:
        sys.exit(f"street kit: {error}")
