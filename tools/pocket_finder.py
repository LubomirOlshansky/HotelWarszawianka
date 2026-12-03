"""Find dead-end traps: off-road pockets a car drives into and then cannot easily get out of.

Usage:
    python3 -I tools/pocket_finder.py [--map=game/map/centrum.json] [--out=build] [--top=40]
                                      [--hard] [--sheet=N] [--png=X,Z,HALF ...] [--near=X,Z,R ...]
    python3 -I tools/pocket_finder.py --selftest

The map is rasterised on a 1 m grid (map metres, +x east, +z south, as everywhere):

1. Blocked: everything the car collides with, by the game's own rules (map_builder.gd,
   city_barriers.gd, solidity.gd and game/data/object_palette.json classes): the LoD2 footprints
   (game/map/lod2.json, from tools/setup_map.sh's map pack) and the OSM buildings LoD2 keeps
   (`building`, `small_building`; not the open canopies, not the ones on stilts; every OSM building
   without lod2.json), the lod2_open boxes opened, the SITES below by their own parts; hard barrier
   lines (walls, `stair_wall` balustrades, fences and hedges the bake did not class S,
   game/data/road_objects.json `hard_lines` and its REMOVE/HARD verdicts); the retaining walls
   (`walls`, `struct_wall`), ground guard rails, solid platforms' sides (not the sides by a road),
   the city walls, bridge piers, garage doors, shelters, water and fountains, and the map's edge.
   Passable: soft fences and hedges (sc S: they break) and parked cars (pushed), as a player's game
   has them (`--hard`: solid, as a `--nosave` or `--no-soft` run has them); kerbs, islands,
   medians, steps, trees, lamps and small props (no collider); deck-level guards (on the deck, not
   on the ground under it).
2. Road: the lane graph's carriageways (each edge's lanes, `o` + `lw` * k, on the ground; deck
   and tunnel edges left out).
3. Open ground: the ground a car reaches from the road through passages at least MOUTH_MAX
   (4.5 m) wide. The free cells are eroded by an octagon of radius 2 cells (a cell whose
   neighbourhood of radius ~2.2 m is free), flood-filled from the road cells, and dilated back.
   Pavements, plazas and car parks open to the street are open ground; a yard behind a 3 m gate,
   a metro stairwell's open end or a fenced strip with narrow ends are not.
4. Pockets: each connected region of the remaining drivable cells, AREA_MIN..AREA_MAX m², that
   holds a car (CAR_FIT cells with a free 3 x 3 round them), whose every opening onto open ground
   (an 8-connected run of contact cells, measured across) is under MOUTH_MAX, the widest at least
   MOUTH_MIN (a car gets in), all of them together under MOUTH_TOTAL_MAX. Regions with no contact
   are closed (not traps).
5. Ranked by the distance from the pocket to the story lines (spawn -> KEBAB U KEMALA -> the Palm
   and back, tajny_klient.gd; the night meet's start -> Plac Defilad, street_meet.gd), straight
   lines between the goals, the goals included.

Writes build/pocket_finder.json and build/pocket_finder.csv (gitignored) and prints the top table:
rank, id, centre x,z, area m², mouth m (all openings, "(2x)" when there are two), `--at=` (the
widest opening), nearest street, distance to the story line, and the ids of the hard things
forming its walls, most cells first (L<i> a `lines` entry, M<i> a LoD2 footprint, B<i> an OSM
building, site<i> a SITES part (its OSM building), W<i> a `walls` retaining wall, G<i> a ground
guard rail, P<i> a platform, C<i> a city wall, R<i> a pier, D<i> a garage door, S<i> a shelter,
V<i> a parked car (`--hard`); water, fountain, edge).
`--sheet=N` writes build/pocket_finder_top.png, the first N pockets' 70 m crops in rank order,
five a row. `--png=X,Z,HALF` writes build/pocket_finder_X_Z.png, the grid round a spot (4 px a
metre): buildings dark, lines black, water blue, road grey, open ground white, pockets green with
their openings red, other narrow ground pale yellow. `--near=X,Z,R` prints every region whose middle
is within R m, whatever its size, with its openings and why it is or is not a pocket.
`--selftest` runs a small synthetic map (a yard behind a 3 m gate is found, one behind a 7 m gate
is not) and prints `pocket_finder selftest: OK`.

Runs in about 5 s on the full map (standard library only). The grid is 1 m: a barrier line takes a
whole cell, so an opening between two lines measures up to ~1 m narrower than the real gap; between
building outlines (filled at cell centres) it keeps its width on average.
"""
import array
import bisect
import collections
import csv
import json
import math
import os
import pathlib
import re
import struct
import sys
import time
import zlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
MAP = ROOT / "game" / "map" / "centrum.json"
OUT = ROOT / "build"
ROAD_OBJECTS = ROOT / "game" / "data" / "road_objects.json"

CELL = 1.0
# A pocket's area range (m²) and its mouth's (m): under MOUTH_MIN a car does not get in, from
# MOUTH_MAX on it is open ground. ERODE is the octagon's radius in cells: a passage of 5 free cells
# (~4.5-5 m) keeps a cell whose radius-2 octagon is free, one of 4 does not.
AREA_MIN = 30.0
AREA_MAX = 3000.0
MOUTH_MIN = 2.0
MOUTH_MAX = 4.5
# Every opening under MOUTH_MAX (the brief's "total mouth under 4.5 m" missed the two known traps
# with a narrow opening at each end: PT-65's tram bed, 4.2 + 3.2 m, and the Centralna stair slot,
# 3.0 + 2.4 m), and all of them together under MOUTH_TOTAL_MAX (tuning 2: the first top 20 had
# yards behind colonnades, 7 gaps and 17-21 m of ways out, which nobody is stuck in).
MOUTH_TOTAL_MAX = 9.0
ERODE = 2
# A pocket must hold a car: at least this many of its cells have a free 3 x 3 neighbourhood
# (a car's footprint is 1.8 x 4.2 m, about 8 cells).
CAR_FIT = 8
# A building outline thinner than this (twice its area over its perimeter, m) is drawn along its
# edges too: filled at cell centres alone it would be a dotted line with 1 m holes.
THIN = 2.0
# Line sampling step (m): fine enough that a diagonal line is a closed 8-connected chain.
STEP = 0.35

# city_barriers.gd BARRIER_SOLID_MIN: a barrier drawn lower than this does not collide.
BARRIER_SOLID_MIN = 0.3
# map_builder.gd SOLID_PLATFORM, PLATFORM_ROAD_CLEAR: a platform this high (or a tram island) has
# solid sides, except the sides within a road's half width plus the clearance of its centre line.
SOLID_PLATFORM = 0.5
PLATFORM_ROAD_CLEAR = 1.8
# map_builder.gd: a building's walls collide when it stands lower than this (mh); small_buildings.gd
# OPEN: researched uses with posts only.
BUILDING_MH_SOLID = 2.0
SMALL_OPEN = {"canopy", "bus_tram_shelter", "metro_entrance_roof"}
# map_builder.gd _build_props: a shelter is a 4 m by 1 m box.
SHELTER_LEN = 4.0
SHELTER_DEPTH = 1.0

# The owner codes of blocked cells (the id's kind letter).
KINDS = {1: "B", 2: "L", 3: "W", 4: "G", 5: "P", 6: "C", 7: "R", 8: "D", 9: "S", 10: "M", 11: "site",
         12: "V", 20: "water", 21: "fountain", 22: "edge"}
K_B, K_L, K_W, K_G, K_P, K_C, K_R, K_D, K_S, K_M, K_SITE, K_V = range(1, 13)
K_WATER, K_FOUNTAIN, K_EDGE = 20, 21, 22

# Landmark sites whose model leaves open what the OSM and LoD2 footprints close (landmarks.gd
# `replaces`: the LoD2 and OSM buildings whose middle is in the zone are the site's). Each: name,
# centre (x, z), turn (deg), zone [u0, u1, v0, v1] in the site's axes, and its solid parts' rule.
# Every other site is taken as its footprints (its model fills them, near enough for this).
SITES = [
    # landmarks/railway.gd _find_centralna, _build_centralna: the hall, the wings, the vestibules
    # clear of them and the free pillars collide; the 87-point storey under the hall (h 3.3 m) does
    # not, so the raised forecourt round the hall is drivable ground.
    ("centralna", (-1420.0, 572.5), -19.4, (-73.0, 73.0, -45.5, 46.5), "centralna"),
]

# bake_osm.py's projection (for the story goals given in latitude and longitude).
LAT0, LON0 = 52.2340, 21.0240
M_PER_DEG_LAT = 110574.0
M_PER_DEG_LON = 111320.0 * math.cos(math.radians(LAT0))

T01 = bytes.maketrans(b"\x00\x01", b"01")
TBIN = bytes.maketrans(b"01", b"\x00\x01")
RUN = re.compile(rb"\x01+")


def project(lat, lon):
    return ((lon - LON0) * M_PER_DEG_LON, (LAT0 - lat) * M_PER_DEG_LAT)


def pts_of(flat):
    return [(float(flat[i]), float(flat[i + 1])) for i in range(0, len(flat) - 1, 2)]


def barrier_id(kind, flat):
    """city_barriers.gd barrier_id: the mean of the points, each coordinate rounded to 2 m."""
    n = len(flat) // 2
    cx = sum(float(flat[i * 2]) for i in range(n)) / max(n, 1)
    cz = sum(float(flat[i * 2 + 1]) for i in range(n)) / max(n, 1)
    return "barrier:%s:%d:%d" % (kind, int(math.floor(cx / 2.0 + 0.5)) * 2, int(math.floor(cz / 2.0 + 0.5)) * 2)


def inside(p, poly):
    x, z = p
    hit = False
    j = len(poly) - 1
    for i in range(len(poly)):
        xi, zi = poly[i]
        xj, zj = poly[j]
        if (zi > z) != (zj > z) and x < (xj - xi) * (z - zi) / (zj - zi) + xi:
            hit = not hit
        j = i
    return hit


def centroid(ring):
    n = max(len(ring), 1)
    return (sum(q[0] for q in ring) / n, sum(q[1] for q in ring) / n)


def area_of(ring):
    s = 0.0
    for i in range(len(ring)):
        a, b = ring[i], ring[(i + 1) % len(ring)]
        s += a[0] * b[1] - b[0] * a[1]
    return abs(s) * 0.5


class Site:
    """A landmark site from SITES: its zone and the solid parts its model files."""

    def __init__(self, name, centre, turn, box, rule):
        self.name = name
        self.rule = rule
        a = (math.cos(math.radians(turn)), math.sin(math.radians(turn)))
        b = (-a[1], a[0])
        self.zone = [(centre[0] + a[0] * u + b[0] * v, centre[1] + a[1] * u + b[1] * v)
                     for u, v in ((box[0], box[2]), (box[1], box[2]), (box[1], box[3]), (box[0], box[3]))]

    def has(self, p):
        return inside(p, self.zone)

    def solids(self, data):
        """[(part kind, building index, ring)] of the site's colliders."""
        if self.rule != "centralna":
            return []
        parts = []
        for i, bl in enumerate(data.get("buildings", [])):
            ring = pts_of(bl.get("p", []))
            if len(ring) < 3 or float(bl["h"]) <= float(bl["mh"]) or not self.has(centroid(ring)):
                continue
            parts.append((i, bl, ring))
        hall, wings, small, pillars = [], [], [], []
        for i, bl, ring in parts:
            h, mh = float(bl["h"]), float(bl["mh"])
            xs = [q[0] for q in ring]
            zs = [q[1] for q in ring]
            ar = area_of(ring)
            if abs(h - 15.0) < 0.5 and mh < 0.5 and math.hypot(max(xs) - min(xs), max(zs) - min(zs)) < 3.0:
                pillars.append((i, centroid(ring)))
            elif mh >= 11.0:
                continue  # the roof's tiers and the boxes on the wings' roofs: overhead
            elif h >= 14.5 and ar > 1000.0:
                hall.append((i, ring))
            elif h >= 11.0 and ar > 300.0:
                wings.append((i, ring))
            elif h <= 3.5 and ar < 500.0:
                small.append((i, ring))
        big = [r for _, r in hall + wings]
        out = [("hall", i, r) for i, r in hall] + [("wing", i, r) for i, r in wings]
        out += [("vestibule", i, r) for i, r in small if not any(inside(centroid(r), q) for q in big)]
        for i, p in pillars:
            if not any(inside(p, q) for q in big):
                out.append(("pillar", i, [(p[0] - 0.55, p[1] - 0.55), (p[0] + 0.55, p[1] - 0.55),
                                          (p[0] + 0.55, p[1] + 0.55), (p[0] - 0.55, p[1] + 0.55)]))
        return out


def seg_dist(p, a, b):
    ax, az = a
    dx, dz = b[0] - ax, b[1] - az
    l2 = dx * dx + dz * dz
    t = 0.0 if l2 < 1e-9 else max(0.0, min(1.0, ((p[0] - ax) * dx + (p[1] - az) * dz) / l2))
    return math.hypot(p[0] - ax - t * dx, p[1] - az - t * dz)


def seg_seg_dist(a, b, c, d):
    def cross(o, p, q):
        return (p[0] - o[0]) * (q[1] - o[1]) - (p[1] - o[1]) * (q[0] - o[0])
    d1, d2, d3, d4 = cross(c, d, a), cross(c, d, b), cross(a, b, c), cross(a, b, d)
    if ((d1 > 0) != (d2 > 0)) and ((d3 > 0) != (d4 > 0)):
        return 0.0
    return min(seg_dist(a, c, d), seg_dist(b, c, d), seg_dist(c, a, b), seg_dist(d, a, b))


class Grid:
    """The 1 m raster: `blk` 0/1 bytes (blocked), `own` the blocked cell's owner (kind << 24 | index),
    `road` 0/1 bytes (on a lane graph carriageway)."""

    def __init__(self, x0, z0, x1, z1):
        self.x0 = math.floor(x0)
        self.z0 = math.floor(z0)
        self.w = int(math.ceil(x1)) - self.x0
        self.h = int(math.ceil(z1)) - self.z0
        n = self.w * self.h
        self.blk = bytearray(n)
        self.road = bytearray(n)
        self.own = array.array("i")
        self.own.frombytes(bytes(4 * n))
        self.mask = (1 << self.w) - 1

    # --- writing -------------------------------------------------------------------------------
    def span(self, buf, r, c0, c1, oid=0):
        """Sets row r's cells c0..c1 (inclusive) in `buf` (blk or road); oid > 0 owns them."""
        if r < 0 or r >= self.h:
            return
        c0 = max(c0, 0)
        c1 = min(c1, self.w - 1)
        if c1 < c0:
            return
        a = r * self.w + c0
        n = c1 - c0 + 1
        buf[a:a + n] = b"\x01" * n
        if oid:
            self.own[a:a + n] = array.array("i", [oid]) * n

    def cell(self, buf, x, z, oid=0):
        c = int(math.floor((x - self.x0) / CELL))
        r = int(math.floor((z - self.z0) / CELL))
        if 0 <= c < self.w and 0 <= r < self.h:
            i = r * self.w + c
            buf[i] = 1
            if oid:
                self.own[i] = oid

    def poly(self, buf, pts, oid=0):
        """Scanline fill at cell centres (even-odd), active edges by row."""
        if len(pts) < 3:
            return
        edges = []
        n = len(pts)
        for i in range(n):
            a = pts[i]
            b = pts[(i + 1) % n]
            if a[1] == b[1]:
                continue
            if a[1] > b[1]:
                a, b = b, a
            edges.append((a[1], b[1], a[0], (b[0] - a[0]) / (b[1] - a[1])))
        if not edges:
            return
        edges.sort()
        zmin = edges[0][0]
        zmax = max(e[1] for e in edges)
        r0 = max(0, int(math.ceil(zmin - self.z0 - 0.5)))
        r1 = min(self.h - 1, int(math.floor(zmax - self.z0 - 0.5)))
        active = []
        k = 0
        for r in range(r0, r1 + 1):
            zc = self.z0 + r + 0.5
            while k < len(edges) and edges[k][0] <= zc:
                active.append(edges[k])
                k += 1
            active = [e for e in active if e[1] > zc]
            xs = sorted(e[2] + (zc - e[0]) * e[3] for e in active if e[0] <= zc)
            for i in range(0, len(xs) - 1, 2):
                c0 = int(math.ceil(xs[i] - self.x0 - 0.5))
                c1 = int(math.floor(xs[i + 1] - self.x0 - 0.5))
                self.span(buf, r, c0, c1, oid)

    def solid_ring(self, ring, oid):
        """A building's outline: filled at cell centres (a gap between two outlines keeps its width
        on average), and a thin one (under THIN m across: a colonnade, a wall mapped as a building)
        also along its edges, so it stays a closed wall and not a dotted line."""
        self.poly(self.blk, ring, oid)
        per = sum(math.hypot(ring[i][0] - ring[i - 1][0], ring[i][1] - ring[i - 1][1]) for i in range(len(ring)))
        if per > 0 and 2.0 * area_of(ring) / per < THIN:
            self.line(self.blk, ring, oid, closed=True)

    def line(self, buf, pts, oid=0, closed=False):
        """Every cell a polyline passes through (sampled every STEP m)."""
        seq = list(pts) + ([pts[0]] if closed and len(pts) > 2 else [])
        if len(seq) == 1:
            self.cell(buf, seq[0][0], seq[0][1], oid)
        for i in range(len(seq) - 1):
            ax, az = seq[i]
            bx, bz = seq[i + 1]
            n = max(1, int(math.hypot(bx - ax, bz - az) / STEP) + 1)
            for k in range(n + 1):
                t = k / n
                self.cell(buf, ax + (bx - ax) * t, az + (bz - az) * t, oid)

    def box(self, buf, cx, cz, dx, dz, half_len, half_w, oid=0):
        """An oriented rectangle, `d` its long axis (normalised here)."""
        l = math.hypot(dx, dz) or 1.0
        dx, dz = dx / l, dz / l
        nx, nz = -dz, dx
        ring = [(cx + dx * half_len * s + nx * half_w * t, cz + dz * half_len * s + nz * half_w * t)
                for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        self.poly(buf, ring, oid)
        self.line(buf, ring, oid, closed=True)

    def band(self, buf, pts, lo, hi):
        """A strip from offset lo to hi along the polyline's left normal (-dz, dx), with joints."""
        for i in range(len(pts) - 1):
            ax, az = pts[i]
            bx, bz = pts[i + 1]
            l = math.hypot(bx - ax, bz - az)
            if l < 1e-6:
                continue
            nx, nz = -(bz - az) / l, (bx - ax) / l
            self.poly(buf, [(ax + nx * lo, az + nz * lo), (bx + nx * lo, bz + nz * lo),
                            (bx + nx * hi, bz + nz * hi), (ax + nx * hi, az + nz * hi)])
        # the joints: an octagon round each inner vertex, centred on the band's middle
        mid = (lo + hi) * 0.5
        rad = (hi - lo) * 0.5
        for i in range(1, len(pts) - 1):
            ax, az = pts[i - 1]
            bx, bz = pts[i]
            l = math.hypot(bx - ax, bz - az) or 1.0
            cx, cz = bx - (bz - az) / l * mid, bz + (bx - ax) / l * mid
            self.poly(buf, [(cx + rad * math.cos(a * math.pi / 4), cz + rad * math.sin(a * math.pi / 4)) for a in range(8)])

    # --- bit rows ------------------------------------------------------------------------------
    def rows_int(self, buf, invert=False):
        out = []
        w = self.w
        for r in range(self.h):
            v = int(buf[r * w:(r + 1) * w].translate(T01), 2)
            out.append((~v & self.mask) if invert else v)
        return out

    def row_bytes(self, v):
        return format(v, "0%db" % self.w).encode().translate(TBIN)


def dilate(rows, mask, rad):
    """Dilation by the octagon of radius `rad` (2: offsets with dx² + dz² <= 5; 1: the 3x3 square)."""
    def hd(v, k):
        x = v
        for s in range(1, k + 1):
            x |= (v << s) | (v >> s)
        return x & mask
    n = len(rows)
    h2 = [hd(v, rad) for v in rows]
    h1 = [hd(v, rad - 1) for v in rows] if rad >= 2 else h2
    out = []
    for i in range(n):
        x = h2[i]
        for d in range(1, rad):
            if i - d >= 0:
                x |= h2[i - d]
            if i + d < n:
                x |= h2[i + d]
        if rad >= 2:
            if i - rad >= 0:
                x |= h1[i - rad]
            if i + rad < n:
                x |= h1[i + rad]
        out.append(x)
    return out


class Runs:
    """The runs of set cells of 0/1 byte rows and their 4-connected components (union-find)."""

    def __init__(self, rows):
        self.s = array.array("i")
        self.e = array.array("i")
        self.first = array.array("i")
        for row in rows:
            self.first.append(len(self.s))
            for m in RUN.finditer(row):
                self.s.append(m.start())
                self.e.append(m.end())
        self.first.append(len(self.s))
        n = len(self.s)
        parent = list(range(n))
        s, e, first = self.s, self.e, self.first

        def find(i):
            while parent[i] != i:
                parent[i] = parent[parent[i]]
                i = parent[i]
            return i
        for r in range(1, len(rows)):
            i, i1 = first[r - 1], first[r]
            j, j1 = first[r], first[r + 1]
            while i < i1 and j < j1:
                if s[i] < e[j] and s[j] < e[i]:
                    a, b = find(i), find(j)
                    if a != b:
                        parent[max(a, b)] = min(a, b)
                if e[i] < e[j]:
                    i += 1
                else:
                    j += 1
        self.label = array.array("i", (find(i) for i in range(n)))

    def run_at(self, r, c):
        """The run of row r holding column c, or -1."""
        a, b = self.first[r], self.first[r + 1]
        k = bisect.bisect_right(self.s, c, a, b) - 1
        if k >= a and self.e[k] > c:
            return k
        return -1

    def rows_of(self):
        """(run index, row) for every run."""
        for r in range(len(self.first) - 1):
            for k in range(self.first[r], self.first[r + 1]):
                yield k, r


# --- the map's solids ----------------------------------------------------------------------------

def load_overrides(path):
    try:
        j = json.loads(pathlib.Path(path).read_text())
    except (OSError, ValueError):
        return {}, {}
    return j.get("items", {}) or {}, j.get("hard_lines", {}) or {}


def hard_line(l, islands, items, hard_ids, hard=False):
    """Whether barrier line `l` files collider faces in the game (city_barriers.gd build_barriers,
    _is_soft, classic look): a platform line never; a REMOVE verdict never; a fence or hedge the
    bake classed S breaks (soft) unless it is a stair's balustrade or kept hard by id; a wall with
    a mapped height under BARRIER_SOLID_MIN or inside a traffic island (island_edge, 0.2 m) is drawn,
    not solid."""
    k = str(l.get("k", ""))
    if k == "platform":
        return False
    bid = barrier_id(k, l["p"])
    o = items.get(bid)
    if isinstance(o, list) and o and str(o[0]) == "REMOVE":
        return False
    if k == "wall":
        if "h" in l and float(l["h"]) < BARRIER_SOLID_MIN:
            return False
        pts = pts_of(l["p"])
        for box, ring in islands:
            if all(box[0] <= x <= box[2] and box[1] <= z <= box[3] for x, z in pts) and all(inside(p, ring) for p in pts):
                return False
        return True
    if not hard and k in ("fence", "hedge") and str(l.get("sc", "")) == "S" and not str(l.get("st", "")).startswith("balustrade"):
        if bid in hard_ids or (isinstance(o, list) and o and str(o[0]) == "HARD"):
            return True
        if str(l.get("ty", "")) == "rail_tram":
            return True  # HARD_RAILS: drawn as a tram railing, never soft
        return False
    return True


def platform_roads(data):
    out = []
    for r in data.get("roads", []):
        reach = float(r.get("w", 6.0)) * 0.5 + PLATFORM_ROAD_CLEAR
        p = pts_of(r["p"])
        for i in range(len(p) - 1):
            out.append((p[i], p[i + 1], reach))
    return out


def rasterise(data, overrides=(None, None), lod2=None, hard=False):
    """The grid of `data` (centrum.json). `hard`: the world of a `--nosave` or `--no-soft` run
    (main.gd `_soft_on`): the S fences and hedges and the parked cars are solid too."""
    t0 = time.time()
    b = data["bounds"]
    g = Grid(b[0], b[1], b[2], b[3])
    counts = collections.Counter()
    items, hard_ids = overrides if overrides[0] is not None else load_overrides(ROAD_OBJECTS)
    oid = lambda kind, i: (kind << 24) | (i & 0xFFFFFF)

    # Buildings first: every later solid's owner wins on a shared cell. With the LoD2 models
    # (lod2.json beside the map, from tools/setup_map.sh's map pack) the game draws those and only
    # the OSM buildings LoD2 keeps (`keep_osm`); without them, every OSM building stands in.
    sites = [Site(*s) for s in SITES]
    keep = None
    if lod2 is not None:
        keep = set(int(k) for k in lod2.get("keep_osm", []))
        for i, f in enumerate(lod2.get("footprints", [])):
            ring = pts_of(f)
            if len(ring) < 3:
                continue
            xs = [q[0] for q in ring]
            zs = [q[1] for q in ring]
            if any(s.has(((min(xs) + max(xs)) * 0.5, (min(zs) + max(zs)) * 0.5)) for s in sites):
                counts["lod2_in_sites"] += 1
                continue  # a landmark site's model stands here (landmarks.gd replaces)
            g.solid_ring(ring, oid(K_M, i))
            counts["lod2"] += 1
    for i, bl in enumerate(data.get("buildings", [])):
        if keep is not None and i not in keep:
            continue
        if len(bl.get("p", [])) < 6 or "br" in bl or "cutd" in bl:
            continue
        if float(bl.get("h", 0.0)) <= float(bl.get("mh", 0.0)) or float(bl.get("mh", 0.0)) >= BUILDING_MH_SOLID:
            continue
        use = str(bl.get("u", ""))
        if use in ("part", "none") or use in SMALL_OPEN:
            continue
        ring = pts_of(bl["p"])
        if any(s.has(centroid(ring)) for s in sites):
            continue  # keeps_building: the site builds its own
        g.solid_ring(ring, oid(K_B, i))
        counts["buildings"] += 1
    for s in sites:
        for kind, i, ring in s.solids(data):
            g.poly(g.blk, ring, oid(K_SITE, i))
            g.line(g.blk, ring, oid(K_SITE, i), closed=True)
            counts["site_solids"] += 1
    # lod2_open: the walls cleared out of a lane's corridor (map_builder.gd _open_wall).
    for o in data.get("lod2_open", []):
        cx, cz, half = float(o[0]), float(o[1]), float(o[2])
        c0 = int(math.floor(cx - half - g.x0))
        c1 = int(math.floor(cx + half - g.x0))
        for r in range(max(0, int(math.floor(cz - half - g.z0))), min(g.h, int(math.floor(cz + half - g.z0)) + 1)):
            for c in range(max(0, c0), min(g.w, c1 + 1)):
                i = r * g.w + c
                if g.own[i] >> 24 in (K_B, K_M):
                    g.blk[i] = 0
                    g.own[i] = 0
        counts["lod2_open"] += 1

    for i, a in enumerate(data.get("areas", [])):
        if a.get("k") == "water":
            g.poly(g.blk, pts_of(a["p"]), oid(K_WATER, i))
            counts["water"] += 1
    for i, s in enumerate(data.get("surfaces", [])):
        if s.get("k") in ("fountain",):
            g.poly(g.blk, pts_of(s["p"]), oid(K_FOUNTAIN, i))
            counts["fountains"] += 1
    for i, c in enumerate(data.get("citywalls", [])):
        p = pts_of(c["p"])
        g.poly(g.blk, p, oid(K_C, i))
        g.line(g.blk, p, oid(K_C, i), closed=True)
        counts["citywalls"] += 1

    islands = []
    for isl in data.get("islands", []):
        ring = pts_of(isl["p"])
        if len(ring) >= 3:
            xs = [q[0] for q in ring]
            zs = [q[1] for q in ring]
            islands.append(((min(xs), min(zs), max(xs), max(zs)), ring))
    for i, l in enumerate(data.get("lines", [])):
        if hard_line(l, islands, items, hard_ids, hard):
            g.line(g.blk, pts_of(l["p"]), oid(K_L, i))
            counts["lines_hard"] += 1
        else:
            counts["lines_passable"] += 1
    for i, w in enumerate(data.get("walls", [])):
        g.line(g.blk, pts_of(w["p"]), oid(K_W, i))
        counts["walls"] += 1
    for i, gr in enumerate(data.get("guards", [])):
        if "dk" in gr:
            continue  # on a deck: not on the ground under it
        g.line(g.blk, pts_of(gr["p"]), oid(K_G, i))
        counts["guards_ground"] += 1

    roads = None
    for i, pf in enumerate(data.get("platforms", [])):
        h = float(pf.get("h", 0.0))
        if h < SOLID_PLATFORM and "tram" not in pf:
            continue
        ring = pts_of(pf["p"])
        if len(ring) < 3:
            continue
        if roads is None:
            roads = platform_roads(data)
        xs = [q[0] for q in ring]
        zs = [q[1] for q in ring]
        box = (min(xs) - 30, min(zs) - 30, max(xs) + 30, max(zs) + 30)
        near = [r for r in roads if not (max(r[0][0], r[1][0]) < box[0] or min(r[0][0], r[1][0]) > box[2]
                                         or max(r[0][1], r[1][1]) < box[1] or min(r[0][1], r[1][1]) > box[3])]
        for k in range(len(ring)):
            p0, p1 = ring[k], ring[(k + 1) % len(ring)]
            if math.hypot(p1[0] - p0[0], p1[1] - p0[1]) < 0.05:
                continue
            if any(seg_seg_dist(p0, p1, r[0], r[1]) < r[2] for r in near):
                counts["platform_sides_open"] += 1
                continue  # by a road: left open (map_builder.gd _by_road)
            g.line(g.blk, [p0, p1], oid(K_P, i))
            counts["platform_sides"] += 1

    decks = data.get("decks", {})
    for i, pr in enumerate(decks.get("piers", []) if isinstance(decks, dict) else []):
        c, d, s = pr["c"], pr["d"], pr["s"]
        g.box(g.blk, float(c[0]), float(c[1]), float(d[0]), float(d[1]), float(s[0]) * 0.5, float(s[1]) * 0.5, oid(K_R, i))
        counts["piers"] += 1
    for i, gd in enumerate(data.get("garage_doors", [])):
        c, d, w = gd["c"], gd["d"], float(gd.get("w", 3.6))
        nx, nz = -float(d[1]), float(d[0])
        g.line(g.blk, [(c[0] - nx * w * 0.5, c[1] - nz * w * 0.5), (c[0] + nx * w * 0.5, c[1] + nz * w * 0.5)], oid(K_D, i))
        counts["garage_doors"] += 1
    sh = data.get("shelters", [])
    for i in range(0, len(sh) - 2, 3):
        x, z, yaw = float(sh[i]), float(sh[i + 1]), float(sh[i + 2])
        # Basis(UP, yaw) * Vector3(±r, 0, ±0.5): x axis (cos yaw, -sin yaw) in (x, z)
        g.box(g.blk, x, z, math.cos(yaw), -math.sin(yaw), SHELTER_LEN * 0.5, SHELTER_DEPTH * 0.5, oid(K_S, i // 3))
        counts["shelters"] += 1
    if hard:
        pk = data.get("parked", [])
        for i in range(0, len(pk) - 3, 4):
            x, z, yaw = float(pk[i]), float(pk[i + 1]), float(pk[i + 2])
            # map_builder.gd PARKED_FOOT: 1.8 x 4.2 m, its length along the basis' z: (sin yaw, cos yaw)
            g.box(g.blk, x, z, math.sin(yaw), math.cos(yaw), 2.1, 0.9, oid(K_V, i // 4))
            counts["parked_hard"] += 1

    for x0, z0, x1, z1 in data.get("outside", []):
        g.poly(g.blk, [(x0, z0), (x1, z0), (x1, z1), (x0, z1)], oid(K_EDGE, 0))
    for r in range(g.h):
        g.span(g.blk, r, 0, 0, oid(K_EDGE, 0))
        g.span(g.blk, r, g.w - 1, g.w - 1, oid(K_EDGE, 0))
    g.span(g.blk, 0, 0, g.w - 1, oid(K_EDGE, 0))
    g.span(g.blk, g.h - 1, 0, g.w - 1, oid(K_EDGE, 0))

    # The road: every ground edge's lanes.
    for e in data.get("graph", {}).get("edges", []):
        if int(e.get("dk", -1)) >= 0 or int(e.get("tn", -1)) >= 0:
            counts["edges_skipped"] += 1
            continue
        n = int(e.get("n", 1))
        lw = float(e.get("lw", 3.0))
        o = float(e.get("o", 0.0))
        lo = min(o, o + lw * (n - 1)) - lw * 0.5
        hi = max(o, o + lw * (n - 1)) + lw * 0.5
        g.band(g.road, pts_of(e["p"]), lo, hi)
        counts["edges"] += 1
    counts["raster_s"] = round(time.time() - t0, 1)
    return g, counts


# --- the analysis --------------------------------------------------------------------------------

def owner_name(v):
    k = v >> 24
    kind = KINDS.get(k, "?")
    if k >= K_WATER:
        return kind
    return "%s%d" % (kind, v & 0xFFFFFF)


def analyse(g, counts, probe=()):
    t0 = time.time()
    blocked = g.rows_int(g.blk)
    free = [~v & g.mask for v in blocked]
    road = g.rows_int(g.road)
    near = dilate(blocked, g.mask, ERODE)
    clear = [~v & g.mask for v in near]
    clear_rows = [g.row_bytes(v) for v in clear]
    t1 = time.time()
    cr = Runs(clear_rows)
    road_bytes = [g.row_bytes(v & f) for v, f in zip(road, free)]
    reached = set()
    for k, r in cr.rows_of():
        if road_bytes[r].find(b"\x01", cr.s[k], cr.e[k]) >= 0:
            reached.add(cr.label[k])
    reach_rows = []
    for r in range(g.h):
        row = bytearray(g.w)
        for k in range(cr.first[r], cr.first[r + 1]):
            if cr.label[k] in reached:
                row[cr.s[k]:cr.e[k]] = b"\x01" * (cr.e[k] - cr.s[k])
        reach_rows.append(int(row.translate(T01), 2))
    open_rows = [d & f for d, f in zip(dilate(reach_rows, g.mask, ERODE), free)]
    rest = [f & ~o & g.mask for f, o in zip(free, open_rows)]
    t2 = time.time()
    pr = Runs([g.row_bytes(v) for v in rest])
    area = collections.Counter()
    sx = collections.Counter()
    sz = collections.Counter()
    for k, r in pr.rows_of():
        n = pr.e[k] - pr.s[k]
        lab = pr.label[k]
        area[lab] += n
        sx[lab] += n * (pr.s[k] + pr.e[k]) * 0.5
        sz[lab] += n * (r + 0.5)
    cand = {lab for lab, a in area.items() if AREA_MIN <= a * CELL * CELL <= AREA_MAX}
    # --near: every region whose middle is within r of a probed spot, whatever its size.
    near = set()
    for px, pz, pr_r in probe:
        for lab, a in area.items():
            if math.hypot(g.x0 + sx[lab] / a * CELL - px, g.z0 + sz[lab] / a * CELL - pz) <= pr_r:
                near.add(lab)
    look = cand | near
    contacts = collections.defaultdict(list)
    for r in range(g.h):
        o = open_rows[r]
        touch = (o << 1) | (o >> 1)
        if r > 0:
            touch |= open_rows[r - 1]
        if r + 1 < g.h:
            touch |= open_rows[r + 1]
        c = rest[r] & touch & g.mask
        if not c:
            continue
        for m in RUN.finditer(g.row_bytes(c)):
            for col in range(m.start(), m.end()):
                k = pr.run_at(r, col)
                if k >= 0 and pr.label[k] in look:
                    contacts[pr.label[k]].append((r, col))
    pockets = []
    stats = collections.Counter()
    probed = []
    for lab in near:
        a = area[lab]
        mouths = clusters(contacts.get(lab, []))
        probed.append({"label": lab, "area": a * CELL * CELL, "x": round(g.x0 + sx[lab] / a * CELL, 1),
                       "z": round(g.z0 + sz[lab] / a * CELL, 1), "mouth": round(sum(m[2] for m in mouths) * CELL, 1),
                       "mouths": [[round(g.x0 + (m[1] + 0.5) * CELL, 1), round(g.z0 + (m[0] + 0.5) * CELL, 1), round(m[2] * CELL, 1)]
                                  for m in mouths[:6]]})
    # Tuning 1 (the first top 20 had 2 m slits between two buildings' outlines and between a
    # building and a wall, entered by 1 m gaps): a pocket holds a car somewhere, CAR_FIT cells whose
    # 3 x 3 neighbourhood is free (a spot at least ~3 m wide).
    fit_rows = [~v & g.mask for v in dilate(blocked, g.mask, 1)]
    fit = collections.Counter()
    for k, r in pr.rows_of():
        lab = pr.label[k]
        if lab in cand:
            s, e = pr.s[k], pr.e[k]
            fit[lab] += ((fit_rows[r] >> (g.w - e)) & ((1 << (e - s)) - 1)).bit_count()
    for lab in cand:
        mouths = clusters(contacts.get(lab, []))
        width = sum(m[2] for m in mouths)
        widest = max((m[2] for m in mouths), default=0.0)
        if not mouths:
            stats["closed"] += 1
            continue
        if fit[lab] < CAR_FIT:
            stats["no_room_for_a_car"] += 1
            continue
        if widest < MOUTH_MIN:
            stats["mouth_under_car"] += 1
            continue
        if widest >= MOUTH_MAX:
            stats["mouth_wide"] += 1
            continue
        if width >= MOUTH_TOTAL_MAX:
            stats["many_openings"] += 1
            continue
        a = area[lab]
        pockets.append({"label": lab, "area": a * CELL * CELL, "mouth": round(width * CELL, 1),
                        "widest": round(widest * CELL, 1), "openings": len(mouths),
                        "x": g.x0 + sx[lab] / a * CELL, "z": g.z0 + sz[lab] / a * CELL,
                        "mouths": [{"x": round(g.x0 + (m[1] + 0.5) * CELL, 1), "z": round(g.z0 + (m[0] + 0.5) * CELL, 1),
                                    "w": round(m[2] * CELL, 1)} for m in mouths]})
    stats["regions"] = len(area)
    stats["in_area_range"] = len(cand)
    stats["pockets"] = len(pockets)
    walls_of(g, pr, pockets + probed)
    counts["analyse_s"] = round(time.time() - t0, 1)
    counts["label_clear_s"] = round(t2 - t1, 1)
    return pockets, stats, (open_rows, rest, pr, probed)


def clusters(cells):
    """8-connected clusters of contact cells: [(row, col) centre, width in cells] each, the width the
    cluster's extent (its bounding box's diagonal + 1)."""
    left = set(cells)
    out = []
    while left:
        seed = left.pop()
        stack = [seed]
        got = [seed]
        while stack:
            r, c = stack.pop()
            for dr in (-1, 0, 1):
                for dc in (-1, 0, 1):
                    q = (r + dr, c + dc)
                    if q in left:
                        left.remove(q)
                        stack.append(q)
                        got.append(q)
        rs = [q[0] for q in got]
        cs = [q[1] for q in got]
        w = math.hypot(max(rs) - min(rs), max(cs) - min(cs)) + 1.0
        out.append(((min(rs) + max(rs)) * 0.5, (min(cs) + max(cs)) * 0.5, w))
    out.sort(key=lambda m: -m[2])
    return out


def walls_of(g, pr, pockets):
    """Each pocket's walls: the owners of the blocked cells beside its cells, by how many."""
    want = collections.defaultdict(list)
    for p in pockets:
        want[p["label"]].append(p)
    tally = {lab: collections.Counter() for lab in want}
    w = g.w
    own = g.own
    for k, r in pr.rows_of():
        lab = pr.label[k]
        if lab not in want:
            continue
        s, e = pr.s[k], pr.e[k]
        t = tally[lab]
        for i in (r * w + s - 1, r * w + e):
            if 0 <= i < len(own) and own[i]:
                t[own[i]] += 1
        for rr in (r - 1, r + 1):
            if 0 <= rr < g.h:
                for v in own[rr * w + s:rr * w + e]:
                    if v:
                        t[v] += 1
    for lab, ps in want.items():
        for p in ps:
            p["walls"] = [owner_name(v) for v, _ in tally[lab].most_common(8)]


# --- story lines and streets ---------------------------------------------------------------------

def story_lines(data, root=ROOT):
    """The car's story goals and the straight lines between them: [(name, a, b)]."""
    notes = []
    sp = data.get("spawn", {})
    spawn = (float(sp.get("x", 0.0)), float(sp.get("z", 0.0)))

    def grab(rel, pattern, fallback, what):
        try:
            m = re.search(pattern, (root / rel).read_text())
        except OSError:
            m = None
        if not m:
            notes.append("%s: not found in %s, using %s" % (what, rel, fallback))
            return fallback
        return (float(m.group(1)), float(m.group(2)))
    palm = grab("game/scripts/tajny_klient.gd", r"const PALM := Vector2\(([-\d.]+),\s*([-\d.]+)\)", (-213.9, 238.5), "PALM")
    kemal = project(*grab("game/scripts/storefronts.gd", r'"kemal_kebab":\s*\[([\d.]+),\s*([\d.]+)\]', (52.22708, 20.99990), "kemal_kebab"))
    meet0 = project(*grab("game/scripts/street_meet.gd", r'const START := \{[^}]*"ll":\s*\[([\d.]+),\s*([\d.]+)\]', (52.2287, 21.0137), "meet START"))
    defilad = project(*grab("game/scripts/street_meet.gd", r'"id": "defilad"[^}]*"ll":\s*\[([\d.]+),\s*([\d.]+)\]', (52.232447, 21.009215), "meet defilad"))
    lines = [("spawn->Kemal", spawn, kemal), ("Kemal->Palm", kemal, palm), ("meet->Defilad", meet0, defilad)]
    return lines, notes


def story_dist(p, lines):
    best = (math.inf, "")
    for name, a, b in lines:
        d = seg_dist(p, a, b)
        if d < best[0]:
            best = (d, name)
    return best


class Streets:
    """The nearest named road's name, by a 64 m bucket grid of road segments."""

    def __init__(self, data):
        self.cells = collections.defaultdict(list)
        for r in data.get("roads", []):
            name = str(r.get("name", ""))
            if not name:
                continue
            p = pts_of(r["p"])
            for i in range(len(p) - 1):
                a, b = p[i], p[i + 1]
                for cx in range(int(math.floor(min(a[0], b[0]) / 64)), int(math.floor(max(a[0], b[0]) / 64)) + 1):
                    for cz in range(int(math.floor(min(a[1], b[1]) / 64)), int(math.floor(max(a[1], b[1]) / 64)) + 1):
                        self.cells[(cx, cz)].append((a, b, name))

    def nearest(self, p):
        cx, cz = int(math.floor(p[0] / 64)), int(math.floor(p[1] / 64))
        best = (math.inf, "")
        for ring in range(0, 6):
            for dx in range(-ring, ring + 1):
                for dz in range(-ring, ring + 1):
                    if max(abs(dx), abs(dz)) != ring:
                        continue
                    for a, b, name in self.cells.get((cx + dx, cz + dz), []):
                        d = seg_dist(p, a, b)
                        if d < best[0]:
                            best = (d, name)
            if best[0] < ring * 64:
                break
        return best


# --- output --------------------------------------------------------------------------------------

def png(path, rgb_rows, w, h):
    raw = b"".join(b"\x00" + bytes(row) for row in rgb_rows)

    def chunk(tag, body):
        c = struct.pack(">I", len(body)) + tag + body
        return c + struct.pack(">I", zlib.crc32(tag + body) & 0xFFFFFFFF)
    data = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
    data += chunk(b"IDAT", zlib.compress(raw, 6)) + chunk(b"IEND", b"")
    pathlib.Path(path).write_bytes(data)


def crop_png(g, extra, pockets, x, z, half, path, scale=4):
    rows, w, h = crop_rgb(g, extra, pockets, x, z, half, scale)
    png(path, rows, w, h)


def sheet_png(g, extra, pockets, path, half=35.0, scale=3, per_row=5):
    """The first pockets' crops in rank order, left to right, `per_row` a row, 4 px gaps."""
    tiles = [crop_rgb(g, extra, pockets, p["x"], p["z"], half, scale) for p in pockets]
    if not tiles:
        return
    tw = max(t[1] for t in tiles)
    th = max(t[2] for t in tiles)
    gap = 4
    cols = min(per_row, len(tiles))
    nrow = (len(tiles) + cols - 1) // cols
    W = cols * tw + (cols - 1) * gap
    out = []
    for r in range(nrow):
        band = tiles[r * cols:(r + 1) * cols]
        for y in range(th):
            line = []
            for k, (rows, w, h) in enumerate(band):
                px = list(rows[y]) if y < h else [40, 40, 40] * w
                line.extend(px + [40, 40, 40] * (tw - w))
                if k < cols - 1:
                    line.extend([20, 20, 20] * gap)
            line.extend([20, 20, 20] * (W - len(line) // 3))
            out.append(line)
        if r < nrow - 1:
            for _ in range(gap):
                out.append([20, 20, 20] * W)
    png(path, out, W, len(out))


def crop_rgb(g, extra, pockets, x, z, half, scale=4):
    open_rows, rest, pr, _ = extra
    pocket_labels = {p["label"] for p in pockets}
    mouth_cells = set()
    for p in pockets:
        for m in p["mouths"]:
            mouth_cells.add((int(math.floor(m["z"] - g.z0)), int(math.floor(m["x"] - g.x0))))
    c0 = max(0, int(x - half - g.x0))
    c1 = min(g.w, int(x + half - g.x0))
    r0 = max(0, int(z - half - g.z0))
    r1 = min(g.h, int(z + half - g.z0))
    colours = {"B": (70, 70, 78), "L": (10, 10, 10), "W": (120, 40, 40), "G": (90, 60, 20), "P": (130, 90, 160),
               "C": (150, 80, 50), "R": (90, 90, 40), "D": (200, 120, 0), "S": (40, 110, 110), "water": (40, 90, 200),
               "fountain": (90, 150, 230), "edge": (255, 0, 255), "M": (85, 85, 95), "site": (110, 70, 120)}
    out = []
    for r in range(r0, r1):
        ob = g.row_bytes(open_rows[r])
        rb = g.row_bytes(rest[r])
        row = []
        for c in range(c0, c1):
            i = r * g.w + c
            if g.blk[i]:
                col = colours.get(KINDS.get(g.own[i] >> 24, "?"), (0, 0, 0))
            elif rb[c]:
                k = pr.run_at(r, c)
                col = (60, 190, 80) if k >= 0 and pr.label[k] in pocket_labels else (240, 225, 150)
            elif g.road[i]:
                col = (165, 165, 165)
            elif ob[c]:
                col = (250, 250, 250)
            else:
                col = (255, 0, 0)
            if (r, c) in mouth_cells:
                col = (230, 30, 30)
            row.extend(col * scale)
        for _ in range(scale):
            out.append(row)
    return out, (c1 - c0) * scale, (r1 - r0) * scale


def run(map_path, out_dir, top, pngs, probe=(), hard=False, sheet=0):
    t0 = time.time()
    data = json.loads(pathlib.Path(map_path).read_text())
    lod2_path = pathlib.Path(map_path).parent / "lod2.json"
    lod2 = json.loads(lod2_path.read_text()) if lod2_path.exists() else None
    if lod2 is None:
        print("pocket_finder WARN: no %s (tools/setup_map.sh fetches it): the OSM buildings stand in for LoD2" % lod2_path)
    g, counts = rasterise(data, lod2=lod2, hard=hard)
    pockets, stats, extra = analyse(g, counts, probe)
    lines, notes = story_lines(data)
    streets = Streets(data)
    for p in pockets:
        d, line = story_dist((p["x"], p["z"]), lines)
        p["story_d"] = round(d, 1)
        p["story_line"] = line
        sd, name = streets.nearest((p["x"], p["z"]))
        p["street"] = name
        p["street_d"] = round(sd, 1)
        p["id"] = "pk_%d_%d" % (round(p["x"]), round(p["z"]))
        p["x"] = round(p["x"], 1)
        p["z"] = round(p["z"], 1)
    pockets.sort(key=lambda p: (p["story_d"], p["mouth"]))
    for i, p in enumerate(pockets):
        p["rank"] = i + 1
    out_dir = pathlib.Path(out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    rows = [{k: v for k, v in p.items() if k != "label"} for p in pockets]
    meta = {"map": str(map_path), "cell_m": CELL, "area_m2": [AREA_MIN, AREA_MAX], "mouth_m": [MOUTH_MIN, MOUTH_MAX],
            "erode_cells": ERODE, "grid": [g.w, g.h], "counts": dict(counts), "stats": dict(stats),
            "story": [{"name": n, "a": [round(a[0], 1), round(a[1], 1)], "b": [round(b[0], 1), round(b[1], 1)]} for n, a, b in lines],
            "notes": notes}
    (out_dir / "pocket_finder.json").write_text(json.dumps({"meta": meta, "pockets": rows}, indent=1, ensure_ascii=False))
    with open(out_dir / "pocket_finder.csv", "w", newline="", encoding="utf-8") as f:
        wr = csv.writer(f)
        wr.writerow(["rank", "id", "x", "z", "area_m2", "mouth_m", "widest_m", "openings", "mouth_at", "street",
                     "story_d", "story_line", "walls"])
        for p in rows:
            m = p["mouths"][0]
            wr.writerow([p["rank"], p["id"], p["x"], p["z"], int(p["area"]), p["mouth"], p["widest"], p["openings"],
                         "%g,%g" % (m["x"], m["z"]), p["street"], p["story_d"], p["story_line"], " ".join(p["walls"])])
    if sheet:
        path = out_dir / "pocket_finder_top.png"
        sheet_png(g, extra, pockets[:sheet], path)
        print("pocket_finder: wrote %s (the first %d pockets, rank order, 70 m tiles)" % (path, min(sheet, len(pockets))))
    for spec in pngs:
        x, z, half = (float(v) for v in spec.split(","))
        path = out_dir / ("pocket_finder_%d_%d.png" % (round(x), round(z)))
        crop_png(g, extra, pockets, x, z, half, path)
        print("pocket_finder: wrote %s" % path.relative_to(ROOT) if path.is_relative_to(ROOT) else path)
    print("pocket_finder counts: " + ", ".join("%s %s" % kv for kv in sorted(counts.items())))
    print("pocket_finder regions: " + ", ".join("%s %s" % kv for kv in sorted(stats.items())))
    for n in notes:
        print("pocket_finder WARN: " + n)
    print("%4s  %-16s %11s %5s %-11s %-13s %-26s %6s  %s" % ("rank", "id", "x,z", "m2", "mouth m", "--at", "street",
                                                          "story", "walls"))
    for p in rows[:top]:
        m = p["mouths"][0]
        print("%4d  %-16s %11s %5d %-11s %-13s %-26s %6.0f  %s" % (
            p["rank"], p["id"], "%.0f,%.0f" % (p["x"], p["z"]), p["area"],
            "%.1f" % p["mouth"] if p["openings"] == 1 else "%.1f (%dx)" % (p["mouth"], p["openings"]),
            "%.0f,%.0f" % (m["x"], m["z"]), p["street"][:26], p["story_d"], " ".join(p["walls"][:6])))
    for q in sorted(extra[3], key=lambda q: -q["area"]):
        sd, name = streets.nearest((q["x"], q["z"]))
        widest = max((m[2] for m in q["mouths"]), default=0.0)
        verdict = ("pocket" if q["label"] in {p["label"] for p in pockets} else
                   "closed" if not q["mouths"] else "size" if not AREA_MIN <= q["area"] <= AREA_MAX else
                   "mouth under a car" if widest < MOUTH_MIN else "a wide opening" if widest >= MOUTH_MAX else "?")
        print("near: %.0f,%.0f %d m2 mouth %.1f m (%s) %s: %s; walls %s" % (
            q["x"], q["z"], q["area"], q["mouth"], " ".join("%g,%g:%g" % tuple(m) for m in q["mouths"]), name, verdict,
            " ".join(q["walls"][:8])))
    print("pocket_finder: %d pockets in %.0f s%s, build/pocket_finder.json and .csv" % (
        len(rows), time.time() - t0, " (hard: soft fences, hedges and parked cars solid)" if hard else ""))
    return rows


def selftest():
    """A 200 x 120 m map: a road along z = 10, a building row along z = 30..40 with two yards
    behind it, one through a 3 m gate (a pocket), one through a 7 m gate (open ground)."""
    def rect(x0, z0, x1, z1):
        return [x0, z0, x1, z0, x1, z1, x0, z1]
    data = {"bounds": [0, 0, 200, 120], "spawn": {"x": 5, "z": 10},
            "graph": {"edges": [{"p": [0, 10, 200, 10], "n": 2, "lw": 3.0, "o": -1.5}]},
            "buildings": [
                {"h": 10, "mh": 0, "p": rect(0, 30, 48.5, 40)},
                {"h": 10, "mh": 0, "p": rect(51.5, 30, 100, 40)},   # a 3 m gate at x 48.5..51.5
                {"h": 10, "mh": 0, "p": rect(100, 30, 146.5, 40)},
                {"h": 10, "mh": 0, "p": rect(153.5, 30, 200, 40)},  # a 7 m gate at x 146.5..153.5
                {"h": 10, "mh": 0, "p": rect(99, 40, 101, 120)},    # the wall between the yards
                {"h": 10, "mh": 0, "p": rect(0, 60, 200, 120)}],     # the yards' back: 20 m deep
            "lines": [], "roads": [{"p": [0, 10, 200, 10], "w": 6, "name": "Testowa"}]}
    g, counts = rasterise(data, overrides=({}, {}))
    pockets, stats, _ = analyse(g, counts)
    found = [p for p in pockets if 40 < p["x"] < 99]
    wide = [p for p in pockets if 101 < p["x"] < 200]
    problems = []
    if len(found) != 1 or not (2.0 <= found[0]["mouth"] <= 4.0):
        problems.append("the yard behind the 3 m gate: %s" % found)
    if wide:
        problems.append("the yard behind the 7 m gate is a pocket: %s" % wide)
    if problems:
        print("pocket_finder selftest: FAIL\n  " + "\n  ".join(problems))
        return 1
    print("pocket_finder selftest: OK")
    return 0


def main(argv):
    map_path = MAP
    out = OUT
    top = 40
    pngs = []
    probe = []
    hard = False
    sheet = 0
    for a in argv:
        if a.startswith("--sheet="):
            sheet = int(a.split("=", 1)[1])
        elif a.startswith("--near="):
            probe.append(tuple(float(v) for v in a.split("=", 1)[1].split(",")))
        elif a == "--hard":
            hard = True
        elif a.startswith("--map="):
            map_path = pathlib.Path(a.split("=", 1)[1])
        elif a.startswith("--out="):
            out = pathlib.Path(a.split("=", 1)[1])
        elif a.startswith("--top="):
            top = int(a.split("=", 1)[1])
        elif a.startswith("--png="):
            pngs.append(a.split("=", 1)[1])
        elif a == "--selftest":
            return selftest()
        else:
            print(__doc__)
            return 2
    if not pathlib.Path(map_path).exists():
        print("pocket_finder: %s is missing: run tools/setup_map.sh once" % map_path)
        return 1
    run(map_path, out, top, pngs, probe, hard, sheet)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
