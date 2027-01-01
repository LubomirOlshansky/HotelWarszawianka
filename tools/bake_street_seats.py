"""Parked cars, benches and bollards for pavements that stand empty: where a driven street has houses, a wide
enough pavement and nothing on it, puts rows of cars along the kerb of side streets, a bench here and there and
short rows of bollards between the driveways.

    python3 -I tools/bake_street_seats.py [--check]

    --check   only tests the three files against the map (exit 1 when a row stands somewhere it must not)

Reads game/map/centrum.json and game/data/street_details.json; writes game/data/street_cars.json, street_benches.json
and street_bollards.json: {"rows": [x, z, yaw, ...]}, the bollards as {"items": [[x, z, yaw], ...]} (a sitter faces local -Z, as in the map's own
`benches`). The map's benches are OpenStreetMap's and stand mostly in parks; these fill streets, 2026-12-31.
The cars stand wholly on the pavement, so no lane gets narrower: real side streets are lined with them, the map had
them on a seventh of their length. They keep 5 m off every other street and leave CAR_WALK to walk past.
None on the streets where tamka.gd puts posts along the kerbs, none over a mapped footway.
Nothing within 1.5 m of a mapped lamp, signal or tree, off crossings, kerb drops, driveways and stops.
"""
import json
import math
import os
import re
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game/map/centrum.json")
LIGHTS = os.path.join(ROOT, "game/map/lights.bin")
TAMKA = os.path.join(ROOT, "game/scripts/tamka.gd")
DETAILS = os.path.join(ROOT, "game/data/street_details.json")
OUT = {"cars": os.path.join(ROOT, "game/data/street_cars.json"),
       "benches": os.path.join(ROOT, "game/data/street_benches.json"),
       "bollards": os.path.join(ROOT, "game/data/street_bollards.json")}
MAIN = {"primary", "secondary", "tertiary"}
SIDE = {"residential", "living_street", "unclassified"}
MIDDLE = (-900.0, 250.0)   # the first route and the streets round it
SIDE_REACH = 1500.0        # side streets only this near the middle
CELL = 24.0
KERB_MAX = 14.0            # a kerb further from the centre line belongs to something else
STEP = 1.6                 # between bollards
BOLLARD_IN = 0.45          # behind the kerb
BENCH_IN = 1.1
BENCH_WALK = 4.4           # a bench leaves over 2.5 m to walk past
BOLLARD_WALK = 2.6
BENCH_APART = 45.0
RUN_APART = 70.0           # between two rows of bollards, on average
CAR_IN = 1.15              # a parked car's middle behind the kerb (it is 1.8 m wide)
CAR_WALK = 3.5             # a pavement this wide holds a car and leaves 1.4 m
CAR_APART = 5.4
CAR_FULL = 0.78            # share of the free places taken
CAR_BAY = 2.0              # m more kept from bays that stand across the street, for the way out
CAR_ZEBRA = 4.0            # m kept from the edge of a zebra
CAR_CORNER = 5.0           # m kept from the edge of every other street
LANE_CAR = 1.2             # m kept from the middle of a lane: half a car (1.0) and a hand's width
LANE_BUS = 1.4             # the same where buses drive (half a bus is 1.3)
LANE_TURN = 8             # m at each end of a street, where a car that turns swings wide
LANE_SWING = 0.4           # m more kept there (check_lane_drive's rival hit one at Dobra)
# Names in here are written empty. Cars and benches were, from PR #2331 (four runs a side had blamed them for slow
# frames) to map batch 5: eight runs each on the Nothing Phone (Low, Behind, 2027-01-01) showed no cost, p50 17.24 ms
# without, 17.26 with the cars, 17.24 with the benches.
SHELVED = set()
CLEAR = {"trees3d": (6, 1.5), "lamps": (2, 1.5), "signals": (3, 1.5), "benches": (3, 2.5), "bins": (3, 1.2),
         "bikes": (3, 2.5), "columns": (3, 2.0), "shelters": (3, 6.0), "parked": (4, 2.4), "tram_halts": (2, 10.0)}


def street_lamps():
    """The lamps tools/bake_lights.py adds between the map's own ([x, z, yaw] after the light map in lights.bin)."""
    with open(LIGHTS, "rb") as f:
        w, h = struct.unpack("<II", f.read(8))
        f.seek(20 + w * h * 2)
        n = struct.unpack("<I", f.read(4))[0]
        return struct.unpack("<%df" % (n * 3), f.read(n * 12))


def noise(x, z, k):
    v = math.sin(x * 12.9898 + z * 78.233 + k * 37.719) * 43758.5453
    return v - math.floor(v)


class Grid:
    """Points and segments by cell, each with the distance it wants kept."""

    def __init__(self):
        self.cells = {}

    def add(self, a, b, keep, tag):
        reach = keep + 2.5  # the most a question adds to it
        x0, x1 = sorted((a[0], b[0]))
        z0, z1 = sorted((a[1], b[1]))
        for i in range(int((x0 - reach) // CELL), int((x1 + reach) // CELL) + 1):
            for j in range(int((z0 - reach) // CELL), int((z1 + reach) // CELL) + 1):
                self.cells.setdefault((i, j), []).append((a, b, keep, tag))

    def line(self, p, keep, tag, closed=False):
        pts = list(zip(p[0::2], p[1::2]))
        if closed and pts:
            pts.append(pts[0])
        for a, b in zip(pts, pts[1:]):
            self.add(a, b, keep, tag)

    def hit(self, x, z, more=0.0, skip=None):
        for a, b, keep, tag in self.cells.get((int(x // CELL), int(z // CELL)), ()):
            if tag != skip and gap(x, z, a, b) < keep + more:
                return tag
        return None

    def near(self, x, z, kind, more=0.0):
        """The tag of the first thing of this kind that is too near, or None."""
        for a, b, keep, tag in self.cells.get((int(x // CELL), int(z // CELL)), ()):
            if tag.startswith(kind) and gap(x, z, a, b) < keep + more:
                return tag
        return None

    def ray(self, x, z, dx, dz, reach):
        """The nearest segment the ray crosses, in metres, or None."""
        best = None
        for q in {(int((x + dx * t) // CELL), int((z + dz * t) // CELL)) for t in (0.0, reach * 0.5, reach)}:
            for a, b, _keep, _tag in self.cells.get(q, ()):
                ex, ez = b[0] - a[0], b[1] - a[1]
                det = dx * ez - dz * ex
                if abs(det) < 1e-6:
                    continue
                t = ((a[0] - x) * ez - (a[1] - z) * ex) / det
                s = ((a[0] - x) * dz - (a[1] - z) * dx) / det
                if 0.0 <= t <= reach and 0.0 <= s <= 1.0 and (best is None or t < best):
                    best = t
        return best


def gap(x, z, a, b):
    ex, ez = b[0] - a[0], b[1] - a[1]
    n = ex * ex + ez * ez
    t = max(0.0, min(1.0, ((x - a[0]) * ex + (z - a[1]) * ez) / n)) if n > 0.0 else 0.0
    return math.hypot(x - a[0] - t * ex, z - a[1] - t * ez)


def keep_out(m):
    """Everything a new thing must stay clear of."""
    g = Grid()
    for key, (n, keep) in CLEAR.items():
        v = m[key]
        for i in range(0, len(v) - n + 1, n):
            g.add((v[i], v[i + 1]), (v[i], v[i + 1]), keep, key)
    v = street_lamps()
    for i in range(0, len(v), 3):
        g.add((v[i], v[i + 1]), (v[i], v[i + 1]), 1.5, "lamps")
    for d in m["kerb_drops"]:
        g.add((d["x"], d["z"]), (d["x"], d["z"]), 3.0, "kerb_drop")
    for v in m["garages"]:
        g.add((v[0], v[1]), (v[0], v[1]), 6.0, "garage")
    for r in m["roads"]:
        g.line(r["p"], r["w"] / 2.0 + (1.6 if r["k"] == "service" else 0.3), "road")
    for p in m["paths"]:
        if p["k"] in ("zebra", "cyclecross"):
            g.line(p["p"], p["w"] / 2.0 + 1.6, "crossing")
        elif p["k"] == "cycle":
            g.line(p["p"], p["w"] / 2.0 + 0.6, "cycle")
    for t in m["trams"]:
        g.line(t["p"], 2.2, "tram")
    for s in m["markings"]:
        if s["k"] in ("stop", "stopzz", "stopkerb"):
            g.line(s["p"], 3.0, "stop")
        elif s["k"] in ("cycle", "cyclefill"):
            g.line(s["p"], 0.8, "cycle")
    for ln in m["lines"]:
        g.line(ln["p"], 1.0, "fence")
    for key in ("platforms", "islands", "medians", "guards"):
        for q in m[key]:
            if "p" in q:
                g.line(q["p"], 1.0, key)
    for q in m["steps"]:
        g.line(q["p"], 2.0, "steps")
    with open(DETAILS, encoding="utf-8") as f:
        for it in json.load(f)["items"]:
            g.add((it[1], it[2]), (it[1], it[2]), 3.0, "detail")
    return g


def along(line, s, off):
    """The point s metres along a polyline, `off` metres to its right."""
    for i, (a, b) in enumerate(zip(line, line[1:])):
        n = math.dist(a, b)
        if (s <= n or i == len(line) - 2) and n > 0.01:
            dx, dz = (b[0] - a[0]) / n, (b[1] - a[1]) / n
            return a[0] + dx * s - dz * off, a[1] + dz * s + dx * off
        s -= n
    return line[-1]


def car_keep_out(m):
    """What a parked car keeps clear of besides: the other streets' corners and the line people walk on."""
    g = Grid()
    for r in m["roads"]:
        if r["k"] != "service":
            g.line(r["p"], r["w"] / 2.0 + CAR_CORNER, "road " + str(r.get("name")))
    for p in m["paths"]:
        if p["k"] == "foot":
            g.line(p["p"], max(1.2, p["w"] / 2.0 + 0.5), "walk")
        elif p["k"] == "zebra":
            g.line(p["p"], p["w"] / 2.0 + CAR_ZEBRA, "zebra")
    # The map's own parked cars as boxes: a row that stands across the street also keeps the way out of its bays.
    v = m["parked"]
    for i in range(0, len(v) - 3, 4):
        fx, fz = math.sin(v[i + 2]), math.cos(v[i + 2])
        g.add((v[i] - fx * 1.6, v[i + 1] - fz * 1.6), (v[i] + fx * 1.6, v[i + 1] + fz * 1.6), 1.5, "parked %.3f" % v[i + 2])
    # The lanes as wide as what drives in them (check_drive.gd's car and bus boxes): a 3 m street with both ways
    # has its lanes right at the kerb, and a car box there touched the parked ones (99 places, 2026-12-31).
    for e in m["graph"]["edges"]:
        line = list(zip(e["p"][0::2], e["p"][1::2]))
        long = e["k"] in MAIN   # buses: the body as a straight 12 m over axles 6 m apart cuts the bends
        for k in range(e["n"]):
            off = e["o"] + e["lw"] * k
            q = [at for s in range(0, int(e["s1"]) + 4, 2) for at in [along(line, min(s, e["s1"]), off)]]
            for i, (a, b) in enumerate(zip(q, q[3 if long else 1:])):
                n = math.dist(a, b)
                if n > 0.01:
                    x, z = ((b[0] - a[0]) / n * 3.0, (b[1] - a[1]) / n * 3.0) if long else (0.0, 0.0)
                    turn = i < LANE_TURN // 2 or i > len(q) - LANE_TURN // 2
                    g.add((a[0] - x, a[1] - z), (b[0] + x, b[1] + z), (LANE_BUS if long else LANE_CAR) + (LANE_SWING if turn else 0.0), "lane")
    return g


def posted():
    """Streets with a post every 2 m along both kerbs (tamka.gd places them itself): no car stands on those pavements."""
    with open(TAMKA, encoding="utf-8") as f:
        text = f.read()
    names = re.findall('"([^"]+)"', re.search(r"const BOLLARD_STREETS := \[(.*?)\]", text, re.S).group(1))
    area = [float(v) for v in re.search(r"const BOLLARD_AREA := Rect2\(([^)]*)\)", text).group(1).split(",")]
    least = float(re.search(r"const BOLLARD_MIN_W := ([\d.]+)", text).group(1))
    return lambda r, x, z: r["w"] >= least and r["name"].split()[-1] in names \
        and 0.0 <= x - area[0] <= area[2] and 0.0 <= z - area[1] <= area[3]


def car_fits(keep, also, x, z, yaw, street, more=0.3):
    """Whether a car's box (its middle, nose and tail) is clear; `street` is the one it stands on."""
    fx, fz = math.sin(yaw), math.cos(yaw)
    if not all(keep.hit(x + fx * t, z + fz * t, more) is None and also.hit(x + fx * t, z + fz * t, 0.0, street) is None
               for t in (-1.7, 0.0, 1.7)):
        return False
    # Its four corners too: off the line people walk on, and off a row that stands across the street.
    for a in (-2.2, 2.2):
        for b in (-0.9, 0.9):
            px, pz = x + fx * a + fz * b, z + fz * a - fx * b
            if also.near(px, pz, "lane") or also.near(px, pz, "walk", -0.3) or also.near(px, pz, "zebra") or also.near(px, pz, "parked"):
                return False
            row = also.near(px, pz, "parked", CAR_BAY)
            if row and abs(math.sin(float(row[7:]) - yaw)) > 0.4:
                return False
    return True


def edges(m):
    """The kerbs, and what a pavement ends at: a house, a lawn, a garden."""
    kerbs, ends, walls = Grid(), Grid(), Grid()
    for k in m["kerbs"]:
        kerbs.line(k["p"], 0.0, "kerb")
    for b in m["buildings"]:
        if b["mh"] < 2.5:
            ends.line(b["p"], 0.0, "wall", True)
            walls.line(b["p"], 0.0, "wall", True)
    for a in m["areas"]:
        if a["k"] in ("grass", "park", "water", "pitch"):
            ends.line(a["p"], 0.0, "lawn", True)
    for s in m["surfaces"]:
        if s["k"] in ("garden", "flowerbed", "playground", "construction", "fountain", "parking"):
            ends.line(s["p"], 0.0, "lawn", True)
    return kerbs, ends, walls


def inside(poly, x, z):
    """Whether (x, z) lies in the flat polygon."""
    odd = False
    n = len(poly) // 2
    for i in range(n):
        ax, az = poly[2 * i], poly[2 * i + 1]
        bx, bz = poly[2 * i - 2], poly[2 * i - 1]
        if (az > z) != (bz > z) and x < (bx - ax) * (z - az) / (bz - az) + ax:
            odd = not odd
    return odd


def lawns(m):
    out = {}
    for a in m["areas"]:
        if a["k"] in ("grass", "park", "water", "pitch"):
            p = a["p"]
            for i in range(int(min(p[0::2]) // CELL), int(max(p[0::2]) // CELL) + 1):
                for j in range(int(min(p[1::2]) // CELL), int(max(p[1::2]) // CELL) + 1):
                    out.setdefault((i, j), []).append(p)
    return out


def bake(m):
    out = {"cars": [], "benches": [], "bollards": []}
    keep = keep_out(m)
    also = car_keep_out(m)
    posts = posted()
    kerbs, ends, walls = edges(m)
    green = lawns(m)
    placed, seats = Grid(), Grid()
    for r in m["roads"]:
        if r.get("bridge") or not (r["k"] in SIDE or r["k"] == "tertiary") or not r.get("name"):
            continue
        p = list(zip(r["p"][0::2], r["p"][1::2]))
        for side in (-1.0, 1.0):
            for a, b in zip(p, p[1:]):
                n = math.hypot(b[0] - a[0], b[1] - a[1])
                if n < 1.0:
                    continue
                tx, tz = (b[0] - a[0]) / n, (b[1] - a[1]) / n
                ox, oz = -tz * side, tx * side
                for i in range(int(n)):
                    x, z = a[0] + tx * i, a[1] + tz * i
                    kerb = kerbs.ray(x + ox, z + oz, ox, oz, KERB_MAX)
                    if kerb is None:
                        continue
                    kx, kz = x + ox * (kerb + 1.0), z + oz * (kerb + 1.0)
                    walk = ends.ray(kx + ox * 0.15, kz + oz * 0.15, ox, oz, 16.0)
                    if walk is None or walk < CAR_WALK or walls.ray(kx, kz, ox, oz, 16.0) is None:
                        continue
                    cx, cz = kx + ox * CAR_IN, kz + oz * CAR_IN
                    if placed.hit(cx, cz) is not None or posts(r, cx, cz) or any(
                            inside(q, cx, cz) for q in green.get((int(cx // CELL), int(cz // CELL)), ())):
                        continue
                    # Mostly the way the traffic on this side goes, a few the other way.
                    yaw = math.atan2(tx, tz) + (math.pi if (side < 0.0) != (noise(cx, cz, 5.0) < 0.15) else 0.0)
                    if not car_fits(keep, also, cx, cz, yaw, "road " + r["name"]):
                        continue
                    placed.add((cx, cz), (cx, cz), CAR_APART, "car")  # an empty place counts as one too
                    if noise(cx, cz, 4.0) < CAR_FULL:
                        out["cars"] += [round(cx, 2), round(cz, 2), round(math.atan2(math.sin(yaw), math.cos(yaw)), 3)]
    placed = Grid()
    for i in range(0, len(out["cars"]), 3):
        x, z, yaw = out["cars"][i:i + 3]
        fx, fz = math.sin(yaw) * 2.1, math.cos(yaw) * 2.1
        placed.add((x - fx, z - fz), (x + fx, z + fz), 1.5, "car")
    for r in m["roads"]:
        if r.get("bridge") or not (r["k"] in MAIN or r["k"] in SIDE) or not r.get("name"):
            continue
        p = list(zip(r["p"][0::2], r["p"][1::2]))
        if r["k"] in SIDE and math.hypot(p[0][0] - MIDDLE[0], p[0][1] - MIDDLE[1]) > SIDE_REACH:
            continue
        for side in (-1.0, 1.0):
            row = []          # the bollards of the run being laid
            rest = RUN_APART * noise(p[0][0], p[0][1], side)  # metres left before the next run may start
            for a, b in zip(p, p[1:]):
                n = math.hypot(b[0] - a[0], b[1] - a[1])
                if n < STEP:
                    continue
                tx, tz = (b[0] - a[0]) / n, (b[1] - a[1]) / n
                ox, oz = -tz * side, tx * side
                for i in range(int(n / STEP)):
                    x, z = a[0] + tx * STEP * i, a[1] + tz * STEP * i
                    kerb = kerbs.ray(x + ox, z + oz, ox, oz, KERB_MAX)
                    rest -= STEP
                    walk = None
                    if kerb is not None:
                        kx, kz = x + ox * (kerb + 1.0), z + oz * (kerb + 1.0)
                        walk = ends.ray(kx + ox * 0.15, kz + oz * 0.15, ox, oz, 16.0)
                    ok = walk is not None and walk > BOLLARD_WALK and walls.ray(kx, kz, ox, oz, 16.0) is not None
                    bx, bz = (kx + ox * BOLLARD_IN, kz + oz * BOLLARD_IN) if ok else (0.0, 0.0)
                    ok = ok and keep.hit(bx, bz) is None and placed.hit(bx, bz) is None \
                        and not any(inside(q, bx, bz) for q in green.get((int(bx // CELL), int(bz // CELL)), ()))
                    if ok and rest <= 0.0 and not posts(r, bx, bz):
                        row.append((bx, bz, math.atan2(ox, oz)))
                    if row and (not ok or len(row) >= 4 + int(noise(x, z, 1.0) * 4.0)):
                        if len(row) >= 4:
                            for q in row:
                                out["bollards"] += [round(q[0], 2), round(q[1], 2), round(q[2], 3)]
                                placed.add(q[:2], q[:2], 1.2, "bollard")
                            rest = RUN_APART * (0.5 + noise(x, z, 2.0))
                        row = []
                    if ok and walk > BENCH_WALK:
                        sx, sz = kx + ox * BENCH_IN, kz + oz * BENCH_IN
                        if keep.hit(sx, sz, 0.7) is None and placed.hit(sx, sz, 0.8) is None and not row \
                                and seats.hit(sx, sz) is None and noise(x, z, 3.0) < 0.5:
                            # The sitter looks at the houses, the back to the traffic.
                            out["benches"] += [round(sx, 2), round(sz, 2), round(math.atan2(-ox, -oz), 3)]
                            placed.add((sx, sz), (sx, sz), 1.6, "bench")
                            seats.add((sx, sz), (sx, sz), BENCH_APART, "bench")
    return out


def rows_of(saved):
    """A written file's places as one flat list, whichever of the two forms it has."""
    return saved["rows"] if "rows" in saved else [v for item in saved["items"] for v in item]


def faults(m, name, rows):
    """Rows that stand on something they must keep clear of."""
    keep = keep_out(m)
    return ["%s %.1f,%.1f: %s" % (name, rows[i], rows[i + 1], tag) for i in range(0, len(rows), 3)
            for tag in [keep.hit(rows[i], rows[i + 1], -0.02)] if tag]


def main():
    with open(MAP, encoding="utf-8") as f:
        m = json.load(f)
    if "--check" in sys.argv:
        bad = []
        for name, path in OUT.items():
            with open(path, encoding="utf-8") as f:
                saved = json.load(f)
            bad += faults(m, name, rows_of(saved))
        print("\n".join(bad[:20]))
        print("bake_street_seats: %s" % ("%d rows in the way" % len(bad) if bad else "OK"))
        sys.exit(1 if bad else 0)
    out = bake(m)
    for name, rows in out.items():
        with open(OUT[name], "w", encoding="utf-8") as f:
            about = {"_about": "tools/bake_street_seats.py: x, z, yaw"}
            if name == "bollards":  # the posts' own form: one list for each
                about["items"] = [rows[i:i + 3] for i in range(0, len(rows), 3)]
            else:
                about["rows"] = [] if name in SHELVED else rows
            json.dump(about, f, separators=(",", ":"))
            f.write("\n")
        print("%s: %d%s" % (name, len(rows) // 3, ", shelved: none written" if name in SHELVED else ""))


if __name__ == "__main__":
    main()
