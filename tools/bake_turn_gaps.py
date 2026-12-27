"""Where a police car may cross the middle of a road to turn round (police/turn_round.gd).

    python3 -I tools/bake_turn_gaps.py            write game/data/turn_gaps.json
    python3 -I tools/bake_turn_gaps.py --check    exit 1 when the file does not fit the committed map

A road with a strip between its two carriageways (grass, trees, tram tracks, a fence) has no lane
across it, so a chaser whose quarry crossed over drove on the wrong way for good. For every such
road in game/map/centrum.json this drives the turn from every lane, each STEP m, and keeps the
places where the car's body (HALF m either side of its middle) touches nothing the city stands
there: no tree, lamp, signal, column, shelter, bench, bin or rack, no fence, wall, hedge, guard
rail, platform or island, no building, water or steps, and no third road. At most one place each
SPACING m. The game still looks for cars, trams and the player before it turns.

Run it after any change of centrum.json (it takes some seconds); the file names the lane graph's
edges by their index, with the point each turn starts at, which `--check` and the game hold
against the graph.
"""
import json
import math
import os
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
OUT = os.path.join(ROOT, "game", "data", "turn_gaps.json")

STEP = 4.0       # a try every so many metres along the street
SPACING = 16.0   # ... and at most one place in so many
END = 6.0        # kept from the street's stop line and start
WIDE = (4.5, 30.0)  # metres between the two inmost lanes' lines: beside each other to a wide avenue
STRIP = 1.5      # less than this between the carriageways is one road: a turn anywhere (the game's rule)
HALF = 1.2       # half the car's width and a hand
TRUNK = 0.35     # a tree's or a post's own radius
CELL = 16.0
REACH_SHARE = 0.6  # the curve's handles (traffic.gd `_turn_curve`)
REACH_LEAST = 3.0
POSTS = {"trees3d": 6, "lamps": 2, "signals": 3, "columns": 3, "shelters": 3, "benches": 3, "bins": 3, "bikes": 3}
LINES = ("lines", "citywalls", "guards", "walls", "steps")
OUTLINES = ("platforms", "islands", "buildings", "landmarks")


def pairs(flat):
    return list(zip(flat[0::2], flat[1::2]))


class Street:
    def __init__(self, e):
        self.e = e
        self.p = pairs(e["p"])
        self.c = [0.0]
        for a, b in zip(self.p, self.p[1:]):
            self.c.append(self.c[-1] + math.dist(a, b))
        self.flat = e.get("tn", -1) < 0 and e.get("dk", -1) < 0 and not e.get("br", 0) and not e.get("cf", 0)

    def at(self, s, off):
        k = 0
        while k < len(self.p) - 2 and self.c[k + 1] < s:
            k += 1
        a, b = self.p[k], self.p[k + 1]
        ln = max(self.c[k + 1] - self.c[k], 1e-9)
        d = ((b[0] - a[0]) / ln, (b[1] - a[1]) / ln)
        t = s - self.c[k]
        return (a[0] + d[0] * t - d[1] * off, a[1] + d[1] * t + d[0] * off), d

    def lane(self, k):
        return self.e["o"] + self.e["lw"] * k

    def near(self, q):
        best = (1e9, 0.0)
        for k, (a, b) in enumerate(zip(self.p, self.p[1:])):
            ln = self.c[k + 1] - self.c[k]
            if ln < 1e-6:
                continue
            t = max(0.0, min(ln, ((q[0] - a[0]) * (b[0] - a[0]) + (q[1] - a[1]) * (b[1] - a[1])) / ln))
            m = (a[0] + (b[0] - a[0]) * t / ln, a[1] + (b[1] - a[1]) * t / ln)
            best = min(best, (math.dist(q, m), self.c[k] + t))
        return best


def to_segment(q, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    l2 = dx * dx + dz * dz
    t = 0.0 if l2 < 1e-9 else max(0.0, min(1.0, ((q[0] - a[0]) * dx + (q[1] - a[1]) * dz) / l2))
    return math.hypot(q[0] - a[0] - dx * t, q[1] - a[1] - dz * t)


def cells(a, b, wide=0.0):
    x0, x1 = sorted((a[0], b[0]))
    z0, z1 = sorted((a[1], b[1]))
    for x in range(int((x0 - wide) // CELL), int((x1 + wide) // CELL) + 1):
        for z in range(int((z0 - wide) // CELL), int((z1 + wide) // CELL) + 1):
            yield x, z


def obstacles(city):
    grid = {}

    def add(a, b, r):
        for c in cells(a, b, HALF + r):
            grid.setdefault(c, []).append((a, b, r))
    for key, step in POSTS.items():
        flat = city.get(key, [])
        for i in range(0, len(flat) - 1, step):
            q = (flat[i], flat[i + 1])
            add(q, q, TRUNK)
    rings = [(o, True) for key in OUTLINES for o in city.get(key, [])]
    rings += [(o, True) for o in city.get("areas", []) if o.get("k") == "water"]
    rings += [(o, False) for key in LINES for o in city.get(key, [])]
    for o, closed in rings:
        p = pairs(o.get("p", []))
        for a, b in zip(p, p[1:] + (p[:1] if closed else [])):
            add(a, b, 0.0)
    return grid


def curve(p0, d0, p3, d3):
    wide = abs((p3[0] - p0[0]) * d0[1] - (p3[1] - p0[1]) * d0[0])
    r = max(wide * REACH_SHARE, REACH_LEAST)
    c = (p0, (p0[0] + d0[0] * r, p0[1] + d0[1] * r), (p3[0] - d3[0] * r, p3[1] - d3[1] * r), p3)
    out = []
    n = max(8, int(wide * 1.5))
    for i in range(n + 1):
        t = i / n
        u = 1 - t
        w = (u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t)
        out.append((sum(w[j] * c[j][0] for j in range(4)), sum(w[j] * c[j][1] for j in range(4))))
    return out


def gaps(city):
    streets = [Street(e) for e in city["graph"]["edges"]]
    solid = obstacles(city)
    roads = {}
    by_name = {}
    for i, st in enumerate(streets):
        for a, b in zip(st.p, st.p[1:]):
            for c in cells(a, b, 1.0):
                roads.setdefault(c, set()).add(i)
        if st.e["name"] and st.flat:
            by_name.setdefault(st.e["name"], []).append(i)
    rows = []
    for i, st in enumerate(streets):
        if not st.e["name"] or not st.flat:
            continue
        s = st.e["s0"] + END
        while s < st.e["s1"] - END:
            q, d = st.at(s, st.lane(0))
            best = None
            near = set()
            for c in cells(q, q, WIDE[1]):
                near |= roads.get(c, set())
            for f in near:
                o = streets[f]
                if f == i or o.e["name"] != st.e["name"] or not o.flat:
                    continue
                _, t = o.near(q)
                if not o.e["s0"] + 2.0 < t < o.e["s1"] - END:
                    continue
                q3, d3 = o.at(t, o.lane(0))
                away = math.dist(q, q3)
                left = (q3[0] - q[0]) * d[1] - (q3[1] - q[1]) * d[0]
                if d[0] * d3[0] + d[1] * d3[1] > -0.85 or left < away * 0.9 or not WIDE[0] <= away <= WIDE[1]:
                    continue
                if away - (st.e["lw"] + o.e["lw"]) * 0.5 < STRIP:
                    continue
                if best is None or away < best[0]:
                    best = (away, f, t, q3, d3)
            if best and all(clear(curve(st.at(s, st.lane(k))[0], d, best[3], best[4]), solid, roads, streets, (i, best[1]))
                            for k in range(st.e["n"])):
                rows.append([i, round(s, 1), best[1], round(best[2], 1), round(q[0], 1), round(q[1], 1)])
                s += SPACING
            else:
                s += STEP
    return rows


def clear(way, solid, roads, streets, own):
    for q in way:
        c = (int(q[0] // CELL), int(q[1] // CELL))
        for a, b, r in solid.get(c, ()):
            if to_segment(q, a, b) < HALF + r:
                return False
        for f in roads.get(c, ()):
            if f not in own and streets[f].near(q)[0] < 1.5 and streets[f].e["name"] != streets[own[0]].e["name"]:
                return False
    return True


def main():
    with open(MAP, encoding="utf-8") as fh:
        rows = gaps(json.load(fh))
    text = json.dumps({"_about": "Where a police car may cross the strip between two carriageways to turn round: "
                                 "[lane graph edge, m along it, edge it comes out on, m along that, x, z of the start]. "
                                 "Written by tools/bake_turn_gaps.py from game/map/centrum.json; run it again after a map change.",
                       "gaps": rows}, separators=(",", ":")).replace("],[", "],\n[") + "\n"
    if "--check" in sys.argv[1:]:
        old = open(OUT, encoding="utf-8").read() if os.path.exists(OUT) else ""
        if old != text:
            print("bake_turn_gaps: game/data/turn_gaps.json does not fit the map: run python3 -I tools/bake_turn_gaps.py")
            return 1
        print("bake_turn_gaps: OK (%d places)" % len(rows))
        return 0
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write(text)
    print("bake_turn_gaps: %d places on %d streets" % (len(rows), len({r[0] for r in rows})))
    return 0


if __name__ == "__main__":
    sys.exit(main())
