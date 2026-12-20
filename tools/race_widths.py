#!/usr/bin/env python3
"""Bake signed race widths from the committed map using only the standard library.

    python3 -I tools/race_widths.py [--if-needed]

Writes game/map/race_widths.bin atomically. RWD1 (little endian) holds the SHA-256
of centrum.json and of this baker, then the edge, connector and run counts and interval-set byte size.
Edges store first run and deck/tunnel IDs; connectors store (edge, exit, first
run, lane). Runs store an inclusive end station in mm and a byte offset into
the shared interval sets. A set stores a count (high bit = lane fallback)
and sorted pairs of inward-rounded signed centimetres. All stations along a
run share its conservative cross-section.
"""
import argparse
import bisect
import hashlib
import json
import math
import os
import struct
import tempfile
from collections import defaultdict
from pathlib import Path

MAP = Path(__file__).resolve().parents[1] / "game" / "map"
SOURCE = MAP / "centrum.json"
OUTPUT = MAP / "race_widths.bin"
MAGIC = b"RWD1"
COUNTS = struct.Struct("<IIII")
EDGE = struct.Struct("<Ihh")
CONNECTOR = struct.Struct("<IIIH")
RUN = struct.Struct("<II")
INTERVAL = struct.Struct("<hh")
ROAD_CLASSES = {
    "primary", "secondary", "tertiary", "residential", "living_street",
    "unclassified", "service", "primary_link", "secondary_link", "tertiary_link", "yes",
}
CELL = 24
EPS = 1e-7
# Allow for graph float32 arithmetic and the millimetre encoding of stations.
PAD = 0.015


def points(flat):
    return list(zip(flat[::2], flat[1::2]))


def sub(a, b):
    return a[0] - b[0], a[1] - b[1]


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1]


def unit(a):
    n = math.hypot(*a)
    return (a[0] / n, a[1] / n) if n else (0.0, 0.0)


def right(a):
    return -a[1], a[0]


def offset(p, n, distance):
    return p[0] + n[0] * distance, p[1] + n[1] * distance


def normal(back, ahead):
    r0, r1 = right(back), right(ahead)
    m = unit((r0[0] + r1[0], r0[1] + r1[1]))
    if m == (0, 0):
        m = r1
    scale = max(dot(m, r1), 0.5)
    return m[0] / scale, m[1] / scale


def level(row):
    return row.get("dk", -1), row.get("tn", -1)


class Line:
    def __init__(self, vertices):
        self.p = [p for i, p in enumerate(vertices) if i == 0 or p != vertices[i - 1]]
        self.s = [0.0]
        self.d = []
        for a, b in zip(self.p, self.p[1:]):
            v = sub(b, a)
            self.d.append(unit(v))
            self.s.append(self.s[-1] + math.hypot(*v))
        self.n = [normal(self.d[max(i - 1, 0)], self.d[min(i, len(self.d) - 1)])
                  for i in range(len(self.p))] if self.d else [(0.0, 0.0)]

    def pose(self, s, off):
        i = min(len(self.d) - 1, bisect.bisect_right(self.s, s) - 1)
        t = min(max((s - self.s[i]) / (self.s[i + 1] - self.s[i]), 0), 1)
        a = offset(self.p[i], self.n[i], off)
        b = offset(self.p[i + 1], self.n[i + 1], off)
        return offset(a, sub(b, a), t), self.d[i]


def cells(box):
    x0, y0, x1, y1 = (math.floor(v / CELL) for v in box)
    for x in range(x0, x1 + 1):
        for y in range(y0, y1 + 1):
            yield x, y


def bounds(poly):
    x, y = zip(*poly)
    return min(x), min(y), max(x), max(y)


class Geometry:
    def __init__(self):
        self.grid = defaultdict(list)
        self.shapes = []

    def polygon(self, poly, identity, kind, direction=None):
        if len(poly) < 3:
            return
        box = bounds(poly)
        for cell in cells(box):
            self.grid[identity, cell].append(len(self.shapes))
        self.shapes.append((poly, box, kind, direction))

    def band(self, row, lo, hi):
        # Rails and street parking are stored as lines in source direction.
        line = Line(points(row["p"]))
        for i, (a, b) in enumerate(zip(line.p, line.p[1:])):
            self.polygon([offset(a, line.n[i], lo), offset(b, line.n[i + 1], lo),
                          offset(b, line.n[i + 1], hi), offset(a, line.n[i], hi)], level(row), "block")

    def near(self, box, identity):
        x0, y0, x1, y1 = box
        for i in sorted({i for k in cells(box) for i in self.grid.get((identity, k), ())}):
            poly, (a, b, c, d), kind, direction = self.shapes[i]
            if a <= x1 and c >= x0 and b <= y1 and d >= y0:
                yield poly, kind, direction


def lane_band(edge):
    return edge["o"] - edge["lw"] * 0.5, edge["o"] + edge["lw"] * (edge["n"] - 0.5)


def build_geometry(data, edges, lines):
    geo = Geometry()
    for row in data["carriage"]:
        geo.polygon(points(row["p"]), level(row), "road" if row["k"] in ROAD_CLASSES else "block")
    for row in data["medians"]:
        strip = points(row["s"])
        for i in range(0, len(strip) - 3, 2):
            geo.polygon([strip[i], strip[i + 1], strip[i + 3], strip[i + 2]], level(row), "block")
    for row in data["islands"] + data["platforms"] + data["surfaces"] + data["ped_zones"]:
        geo.polygon(points(row["p"]), level(row), "block")
    for row in data["kerbs"]:
        # Match map_builder.gd _kerb: flat strips on the right, overlapping at joints.
        line = points(row["p"])
        for a, b in zip(line, line[1:]):
            if a == b:
                continue
            d = unit(sub(b, a))
            a, b = offset(a, d, -0.05), offset(b, d, 0.05)
            geo.polygon([a, b, offset(b, right(d), 0.30), offset(a, right(d), 0.30)],
                        level(row), "block")
    for row in data["guards"]:
        geo.band(row, -0.15, 0.15)
    for row in data["street_parking"]:
        width = row["w"] * (0.5 if row["k"] == "half_on_kerb" else 1.0)
        lo, hi = (0.0, width) if row["side"] == "left" else (-width, 0.0)
        geo.band(row, lo, hi)
    for edge, line in zip(edges, lines):
        if edge.get("cf"):
            continue
        lo, hi = lane_band(edge)
        for i, (a, b) in enumerate(zip(line.p, line.p[1:])):
            geo.polygon([offset(a, line.n[i], lo), offset(b, line.n[i + 1], lo),
                         offset(b, line.n[i + 1], hi), offset(a, line.n[i], hi)],
                        level(edge), "opposing", line.d[i])
    return geo


def union(ranges):
    out = []
    for lo, hi in sorted(ranges):
        if hi - lo <= EPS:
            continue
        if out and lo <= out[-1][1]:
            out[-1] = out[-1][0], max(out[-1][1], hi)
        else:
            out.append((lo, hi))
    return out


def subtract(ranges, cuts):
    for a, b in cuts:
        out = []
        for lo, hi in ranges:
            if hi <= a or lo >= b:
                out.append((lo, hi))
                continue
            if lo < a:
                out.append((lo, a))
            if b < hi:
                out.append((b, hi))
        ranges = out
    return ranges


def ordinate(a, b, x):
    return a[1] + (b[1] - a[1]) * (x - a[0]) / (b[0] - a[0])


def slab(poly, x0, x1):
    """At the slab midpoint, find the polygon's interior. Also project onto y
    every boundary piece inside the slab, including boundaries between stations.
    Outside that projection the midpoint's inside/outside state holds for all x.
    """
    mid = (x0 + x1) * 0.5
    crossings, boundary = [], []
    for a, b in zip(poly, poly[1:] + poly[:1]):
        if a[0] > b[0]:
            a, b = b, a
        if b[0] < x0 or a[0] > x1:
            continue
        if b[0] == a[0]:
            y0, y1 = a[1], b[1]
        else:
            y0, y1 = ordinate(a, b, max(a[0], x0)), ordinate(a, b, min(b[0], x1))
        boundary.append((min(y0, y1) - PAD, max(y0, y1) + PAD))
        if a[0] <= mid < b[0]:
            crossings.append(ordinate(a, b, mid))
    crossings.sort()
    return list(zip(crossings[::2], crossings[1::2])), union(boundary)


def sections(geo, line, identity, band, step, extra=()):
    """Yield end station and legal intervals for each longitudinal slab."""
    lo, hi = band
    if not line.d:
        yield 0.0, False, []
        return
    for i, d in enumerate(line.d):
        a, b, n0, n1 = line.p[i], line.p[i + 1], line.n[i], line.n[i + 1]
        s0, s1 = line.s[i:i + 2]
        r = right(d)
        x_miter = dot(d, n0), dot(d, n1)
        y_miter = dot(r, n0), dot(r, n1)
        limits = [m * off for m in x_miter for off in band]
        inset, outset = min(limits), max(limits)
        y_band = [m * off for m in y_miter for off in band]
        ymin, ymax = min(y_band) - PAD, max(y_band) + PAD
        envelope = [offset(offset(a, d, x), r, y)
                    for x in (inset - PAD, s1 - s0 + outset + PAD) for y in (ymin, ymax)]
        candidates = []
        stations = {s0, s1, *(s for s in extra if s0 < s < s1),
                    *(k * step for k in range(math.floor(s0 / step) + 1, math.ceil(s1 / step)))}
        for poly, kind, direction in geo.near(bounds(envelope), identity):
            if kind == "opposing" and dot(d, direction) > -0.5:
                continue
            local = [(dot(d, sub(p, a)), dot(r, sub(p, a))) for p in poly]
            px0, py0, px1, py1 = bounds(local)
            if py1 < ymin or py0 > ymax:
                continue
            candidates.append((local, px0, px1, kind))
            stations.update(s0 + x for x, y in local if 0 < x < s1 - s0 and ymin <= y <= ymax)
        stops = sorted(stations)
        for start, end in zip(stops, stops[1:]):
            x0, x1 = start - s0 + inset - PAD, end - s0 + outset + PAD
            road, obstacle = [], []
            for poly, px0, px1, kind in candidates:
                if px1 < x0 or px0 > x1:
                    continue
                inside, border = slab(poly, x0, x1)
                if kind == "road":
                    road.extend(subtract(inside, border))
                else:
                    obstacle.extend(inside + border)
            # A lane band is the limit even in unlabelled areas. A missing surface
            # may only restore a single lane at query time, with known cuts kept.
            fallback = not any(l < ymax and r > ymin for l, r in road)
            valid = subtract([(ymin, ymax)] if fallback else union(road), union(obstacle))
            low_n, high_n = min(y_miter), max(y_miter)
            if low_n <= EPS:
                yield end, fallback, []
                continue
            # Translate physical right-hand metres back through LaneGraph's mitre.
            ranges = [(max(lo, left / (low_n if left >= 0 else high_n)),
                       min(hi, right / (high_n if right >= 0 else low_n))) for left, right in valid]
            yield end, fallback, [(l, r) for l, r in ranges if r > l]


def allowed(code, turn):
    return (not code or ("T" in code and abs(turn) < 0.6)
            or ("R" in code and turn > 0.2) or ("L" in code and turn < -0.2))


def arc(p0, d0, p3, d3, uturn):
    reach = max(math.dist(p0, p3) * 0.42, 4.0 if uturn else 1.0)
    p1, p2 = offset(p0, d0, reach), offset(p3, d3, -reach)
    n = max(2, math.ceil((math.dist(p0, p1) + math.dist(p1, p2) + math.dist(p2, p3)) / 0.5))
    out = []
    for k in range(n + 1):
        t = k / n
        u = 1 - t
        weights = u**3, 3 * u*u*t, 3 * u*t*t, t**3
        out.append(tuple(sum(v * w for v, w in zip(coords, weights)) for coords in zip(p0, p1, p2, p3)))
    return Line(out)


def connectors(edges, lines):
    outgoing = defaultdict(list)
    by_ends = {(edge["a"], edge["b"]): e for e, edge in enumerate(edges)}
    for f, edge in enumerate(edges):
        if not edge.get("cf"):
            outgoing[edge["a"]].append(f)
    for e, (edge, line) in enumerate(zip(edges, lines)):
        if edge.get("cf") or not line.d:
            continue
        codes = edge.get("tl", [])
        stride = 1 + edge["n"]
        links = edge.get("lk", [])
        landings = {links[i]: links[i + 1:i + stride] for i in range(0, len(links), stride)}
        reverse = by_ends.get((edge["b"], edge["a"]), -1)
        end = max(edge["s1"], edge["s0"] + 0.1)
        for f in outgoing[edge["b"]]:
            nxt, next_line = edges[f], lines[f]
            if not next_line.d:
                continue
            _, d0 = line.pose(end, 0)
            _, d3 = next_line.pose(nxt["s0"], 0)
            turn = math.atan2(dot(right(d0), d3), dot(d0, d3))
            for lane in range(edge["n"]):
                if lane < len(codes) and not allowed(codes[lane], turn):
                    continue
                old = nxt["n"] - 1 if turn > 0.6 else 0 if turn < -0.6 else lane + int((nxt["n"] - edge["n"]) / 2)
                j = landings[f][lane] if f in landings else old
                j = min(max(j, 0), nxt["n"] - 1)
                p0, _ = line.pose(end, edge["o"] + edge["lw"] * lane)
                p3, _ = next_line.pose(nxt["s0"], nxt["o"] + nxt["lw"] * j)
                yield e, f, lane, arc(p0, d0, p3, d3, f == reverse)


class Widths:
    def __init__(self):
        self.runs = bytearray()
        self.sets = bytearray()
        self.index = {}
        self.samples = self.intervals = self.covered_mm = 0

    def add(self, rows, count_covered=False):
        first = self.run_count
        prev_end = 0
        prev_set = None
        for s, fallback, ranges in rows:
            end = math.floor(s * 1000)
            # The geometric pad covers station quantization and sub-mm events.
            if end <= prev_end and prev_set is not None:
                continue
            quantized = tuple((a, b) for l, r in ranges
                              if (b := math.floor(r * 100)) > (a := math.ceil(l * 100)))
            self.samples += 1
            self.intervals += len(quantized)
            if count_covered and not fallback and quantized:
                self.covered_mm += end - prev_end
            key = fallback, quantized
            if key not in self.index:
                if len(quantized) >= 0x80:
                    raise ValueError("too many intervals in one width section")
                self.index[key] = len(self.sets)
                self.sets.append(len(quantized) | (0x80 if fallback else 0))
                for a, b in quantized:
                    self.sets.extend(INTERVAL.pack(a, b))
            where = self.index[key]
            if where == prev_set:
                RUN.pack_into(self.runs, len(self.runs) - RUN.size, end, where)
            else:
                self.runs.extend(RUN.pack(end, where))
            prev_end, prev_set = end, where
        return first

    @property
    def run_count(self):
        return len(self.runs) // RUN.size


def bake(data):
    edges = data["graph"]["edges"]
    lines = [Line(points(e["p"])) for e in edges]
    geo = build_geometry(data, edges, lines)
    widths = Widths()
    edge_records, connector_records = bytearray(), bytearray()
    for edge, line in zip(edges, lines):
        if edge.get("cf"):
            rows = [(line.s[-1], False, [])]
        else:
            rows = sections(geo, line, level(edge), lane_band(edge), 2.0, (edge["s0"], edge["s1"]))
        edge_records.extend(EDGE.pack(widths.add(rows, count_covered=True), *level(edge)))
    for e, f, lane, line in connectors(edges, lines):
        half = min(edges[e]["lw"], edges[f]["lw"]) * 0.5
        # Mixed deck/ground/tunnel movements have no single safe surface identity.
        rows = (sections(geo, line, level(edges[e]), (-half, half), 0.5)
                if level(edges[e]) == level(edges[f]) else [(line.s[-1], False, [])])
        connector_records.extend(CONNECTOR.pack(e, f, widths.add(rows), lane))
    return edge_records, connector_records, widths


def source_stamp(source):
    return MAGIC + hashlib.sha256(source).digest() + hashlib.sha256(Path(__file__).read_bytes()).digest()


def sidecar_state(stamp=None):
    """Check provenance and exact file length without loading the derived records."""
    if not OUTPUT.is_file():
        return "MISSING", "missing: run python3 -I tools/race_widths.py"
    if stamp is None:
        stamp = source_stamp(SOURCE.read_bytes())
    with OUTPUT.open("rb") as handle:
        header = handle.read(len(stamp) + COUNTS.size)
        size = os.fstat(handle.fileno()).st_size
    if len(header) == len(stamp) + COUNTS.size and header.startswith(stamp):
        edges, links, runs, sets = COUNTS.unpack_from(header, len(stamp))
        if len(header) + EDGE.size * edges + CONNECTOR.size * links + RUN.size * runs + sets == size:
            return "OK", f"made from today's centrum.json and baker ({size:,} bytes)"
    return "STALE", "stale or incomplete: run python3 -I tools/race_widths.py"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--if-needed", action="store_true", help="reuse a sidecar with today's map and baker")
    args = parser.parse_args()
    source = SOURCE.read_bytes()
    stamp = source_stamp(source)
    if args.if_needed and sidecar_state(stamp)[0] == "OK":
        print("race_widths: up to date")
        return
    edges, links, widths = bake(json.loads(source))
    n, m = len(edges) // EDGE.size, len(links) // CONNECTOR.size
    with tempfile.NamedTemporaryFile(dir=MAP, prefix=".race_widths-", delete=False) as handle:
        path = Path(handle.name)
        try:
            handle.write(stamp)
            handle.write(COUNTS.pack(n, m, widths.run_count, len(widths.sets)))
            for part in (edges, links, widths.runs, widths.sets):
                handle.write(part)
            handle.close()
            path.chmod(0o644)
            os.replace(path, OUTPUT)
        finally:
            path.unlink(missing_ok=True)
    print(f"race_widths: {n} edges, {m} connectors, {widths.samples} slabs, "
          f"{widths.intervals} intervals, {widths.run_count} packed runs, "
          f"{widths.covered_mm / 1e6:.2f} km of mapped directed edges, {OUTPUT.stat().st_size:,} bytes")


if __name__ == "__main__":
    main()
