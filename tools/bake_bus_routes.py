#!/usr/bin/env python3
"""Bakes the sightseeing bus's routes (docs/design/bus-tours.md): game/data/bus_routes.json.

    python3 -I tools/bake_bus_routes.py            # write the file
    python3 -I tools/bake_bus_routes.py --check    # exit 1 when the file is not what the map gives
    python3 -I tools/bake_bus_routes.py --list     # each route's streets and metres

A tour drives its own streets, not the shortest way: Krakowskie Przedmieście and Nowy Świat are not in
the lane graph at all (no cars there, only buses and taxis in the real city), and the rest is worth
seeing in one order only. A route is a list of stretches (`via` in game/data/bus_tours.json):

  {"lanes": [[x, z, "street"], ...]}   by the lane graph, through the junction of that street nearest
                                       to each point, in the lanes a bus would take
  {"roads": "street", "from": [x, z], "to": [x, z]}   along the drawn roads of that name (both
                                       directions share the carriageway: the line keeps to the right)
  {"points": [[x, z], ...]}            as given

The stretches are joined, the corners rounded, and the line is written as points about STEP m apart.
Each stop of the tour is written with the metre of the route where it stands (`back`: that many metres
before its point, clear of the queue at the lights), and with the outline of the house at its `look`.
A sight with `m` and no `at` is small talk at that metre. A sight with `find` is a house the player looks for: the
question comes `before` metres ahead of it, and `by` is the metre where the search is over.
"""
import heapq
import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAP = ROOT / "game/map/centrum.json"
TOURS = ROOT / "game/data/bus_tours.json"
OUT = ROOT / "game/data/bus_routes.json"
STEP = 4.0          # m between the written points
KEEP_RIGHT = 1.8    # m right of the centre line of a two-way street
ROUND = 7.0         # m of moving average each side: a corner a bus can take
TURN_LEFT = -35.0   # degrees: a sharper left turn next is taken from the left lane
NEAR = 30.0         # m: junctions this much further than the nearest one count too
STOP_OFF = 14.0     # a stop's circle may stand this far off the line (m)
AHEAD = 28.0        # m before a sight with no outline is abeam: where the guide starts on it
VIEW = 60.0         # m: a house this near the bus is on the screen in the tour's view (bus_tour.gd VIEW)
FAR = 150.0         # m before a house is abeam: the guide starts no earlier, however big it is
PHOTO = 40.0        # m of road beside a sight where the passengers take pictures
SPACE = 110.0       # m between a photo and the start or a circle: the bus stands there anyway
SPEED = 11.0        # m/s on a tour, for the silences --list shows
FIND_PAST = 32.0    # m past a house to find where it can still be tapped
OUTLINE_STEP = 4.0  # m: a house's outline without its smallest notches


def pairs(flat):
    return list(zip(flat[0::2], flat[1::2]))


def shift(line, off):
    """The line moved `off` m to the right of the way it runs (x east, z south)."""
    out = []
    for i, (x, z) in enumerate(line):
        a = line[max(i - 1, 0)]
        b = line[min(i + 1, len(line) - 1)]
        dx, dz = b[0] - a[0], b[1] - a[1]
        d = math.hypot(dx, dz) or 1.0
        out.append((x - dz / d * off, z + dx / d * off))
    return out


def length(line):
    return sum(math.dist(p, q) for p, q in zip(line, line[1:]))


def resample(line, step):
    out = [line[0]]
    left = step
    for a, b in zip(line, line[1:]):
        d = math.dist(a, b)
        at = 0.0
        while d - at >= left:
            at += left
            t = at / d
            out.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
            left = step
        left -= d - at
    if math.dist(out[-1], line[-1]) > step * 0.3:
        out.append(line[-1])
    return out


def smooth(line, reach):
    """A moving average over `reach` m each side; the ends stay."""
    p = resample(line, 1.0)
    n = int(reach)
    out = []
    for i in range(len(p)):
        k = min(n, i, len(p) - 1 - i)
        w = p[i - k:i + k + 1]
        out.append((sum(q[0] for q in w) / len(w), sum(q[1] for q in w) / len(w)))
    return out


class Graph:
    def __init__(self, data):
        self.nodes = pairs(data["graph"]["nodes"])
        self.edges = data["graph"]["edges"]
        self.lines = [pairs(e["p"]) for e in self.edges]
        self.len = [length(p) for p in self.lines]
        self.out = {}
        for i, e in enumerate(self.edges):
            self.out.setdefault(e["a"], []).append(i)

    def near(self, x, z, street):
        """The junctions of `street` round (x, z): [(metres off, node)], the nearest first."""
        found = {}
        for e in self.edges:
            if street in e.get("name", ""):
                for n in (e["a"], e["b"]):
                    found[n] = math.dist(self.nodes[n], (x, z))
        if not found:
            raise SystemExit(f"bus routes: no street {street!r} in the lane graph")
        best = sorted((d, n) for n, d in found.items())
        return [c for c in best if c[0] <= best[0][0] + NEAR]

    def paths(self, a):
        """The cheapest way from node `a` to every other: (metres, the edge that arrives)."""
        cost, by, heap = {a: 0.0}, {}, [(0.0, a)]
        while heap:
            c, u = heapq.heappop(heap)
            if c > cost[u]:
                continue
            for i in self.out.get(u, []):
                v, w = self.edges[i]["b"], c + self.len[i]
                if w < cost.get(v, math.inf):
                    cost[v], by[v] = w, i
                    heapq.heappush(heap, (w, v))
        return cost, by

    def way(self, points):
        """Through one junction near each point, whichever ones make the shortest way: a wide street has
        a junction for each direction, and the wrong one sends the bus round the block."""
        reach = {n: (d, []) for d, n in self.near(*points[0])}
        for p in points[1:]:
            then = {}
            for a, (c, edges) in reach.items():
                cost, by = self.paths(a)
                for d, b in self.near(*p):
                    total = c + d + cost.get(b, math.inf)
                    if total < then.get(b, (math.inf,))[0]:
                        leg, u = [], b
                        while u != a:
                            leg.append(by[u])
                            u = self.edges[by[u]]["a"]
                        then[b] = (total, edges + leg[::-1])
            if not then:
                raise SystemExit(f"bus routes: no way on to {p}")
            reach = then
        return min(reach.values())[1]

    def turn(self, i, j):
        """Degrees from edge i's end to edge j's start, right positive."""
        a, b = self.lines[i][-2:]
        c, d = self.lines[j][:2]
        u, v = (b[0] - a[0], b[1] - a[1]), (d[0] - c[0], d[1] - c[1])
        return math.degrees(math.atan2(u[0] * v[1] - u[1] * v[0], u[0] * v[0] + u[1] * v[1]))

    def line(self, edges):
        out = []
        for k, i in enumerate(edges):
            e = self.edges[i]
            n = max(1, int(e["n"]))
            lane = n - 1 if n <= 2 else n - 2
            if k + 1 < len(edges) and self.turn(i, edges[k + 1]) < TURN_LEFT:
                lane = 0
            p = resample(self.lines[i], 2.0)
            s0, s1 = float(e["s0"]), float(e["s1"])
            inner = [q for m, q in enumerate(p) if s0 <= m * 2.0 <= s1] or p
            out += shift(inner, float(e["o"]) + lane * float(e["lw"])) if len(inner) > 1 else []
        return out


def road_line(data, street, a, b):
    """The drawn roads named `street`, chained from the end nearest `a` to the one nearest `b`."""
    pool = [pairs(r["p"]) for r in data["roads"] if r.get("name") == street and not r.get("oneway")]
    if not pool:
        raise SystemExit(f"bus routes: no two-way road {street!r}")
    ends = {}
    key = lambda q: (round(q[0]), round(q[1]))
    for i, p in enumerate(pool):
        ends.setdefault(key(p[0]), []).append((i, False))
        ends.setdefault(key(p[-1]), []).append((i, True))
    start = min(ends, key=lambda q: math.dist(q, a))
    goal = min(ends, key=lambda q: math.dist(q, b))
    heap, seen = [(0.0, start, [])], set()
    while heap:
        c, at, way = heapq.heappop(heap)
        if at == goal:
            out = []
            for i, back in way:
                out += pool[i][::-1] if back else pool[i]
            return shift([q for k, q in enumerate(out) if k == 0 or q != out[k - 1]], KEEP_RIGHT)
        if at in seen:
            continue
        seen.add(at)
        for i, back in ends.get(at, []):
            to = key(pool[i][0] if back else pool[i][-1])
            heapq.heappush(heap, (c + length(pool[i]), to, way + [(i, back)]))
    raise SystemExit(f"bus routes: {street!r} does not run from {a} to {b}")


def along(line, at):
    best, run = (math.inf, 0.0), 0.0
    for a, b in zip(line, line[1:]):
        d = math.dist(a, b)
        t = 0.0 if d == 0 else max(0.0, min(1.0, ((at[0] - a[0]) * (b[0] - a[0]) + (at[1] - a[1]) * (b[1] - a[1])) / d / d))
        q = (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
        best = min(best, (math.dist(q, at), run + d * t))
        run += d
    return best


def cut(line, start, end):
    """The line from its point nearest `start` to where it first comes about nearest `end` (either may
    be None): past the end it may turn round and come by again on the other side of the street."""
    a = 0 if start is None else min(range(len(line)), key=lambda i: math.dist(line[i], start))
    line = line[a:]
    if end is None:
        return line
    near = min(math.dist(q, end) for q in line) + STOP_OFF
    b = next(i for i in range(len(line)) if math.dist(line[i], end) <= near)
    while b + 1 < len(line) and math.dist(line[b + 1], end) < math.dist(line[b], end):
        b += 1
    return line[:b + 1]


def inside(ring, x, z):
    odd = False
    for (ax, az), (bx, bz) in zip(ring, ring[1:] + ring[:1]):
        if (az > z) != (bz > z) and x < (bx - ax) * (z - az) / (bz - az) + ax:
            odd = not odd
    return odd


def area(ring):
    return abs(sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(ring, ring[1:] + ring[:1]))) / 2


def simple(ring, tol):
    """Douglas-Peucker on an open line."""
    if len(ring) < 3:
        return ring
    (ax, az), (bx, bz) = ring[0], ring[-1]
    d = math.hypot(bx - ax, bz - az)
    far, at = -1.0, 0
    for i in range(1, len(ring) - 1):
        x, z = ring[i]
        off = abs((bx - ax) * (z - az) - (bz - az) * (x - ax)) / d if d > 1e-6 else math.dist(ring[i], ring[0])
        if off > far:
            far, at = off, i
    if far <= tol:
        return [ring[0], ring[-1]]
    return simple(ring[:at + 1], tol)[:-1] + simple(ring[at:], tol)


def outline(data, at):
    """The footprint of the house at `at`: the largest named or drawn one that holds the point."""
    rings = [pairs(b["p"]) for src in ("landmarks", "buildings") for b in data[src] if len(b["p"]) >= 8]
    held = [r for r in rings if inside(r, *at)]
    if not held:
        held = [min(rings, key=lambda r: math.dist((sum(q[0] for q in r) / len(r), sum(q[1] for q in r) / len(r)), at))]
    ring = max(held, key=area)
    half = len(ring) // 2
    return simple(ring[:half + 1], OUTLINE_STEP)[:-1] + simple(ring[half:] + ring[:1], OUTLINE_STEP)[:-1]


def told(line, s, sight, ring):
    """The metre where the guide starts on a sight that is abeam at `s`: as `tell` (a metre) or `before` says, else when the
    house comes on the screen."""
    if "tell" in sight:
        return float(sight["tell"])
    if "before" in sight:
        return s - float(sight["before"])
    if ring:
        for i in range(max(0, int((s - FAR) / STEP)), int(s / STEP)):
            if min(math.dist(line[i], q) for q in ring) <= VIEW:
                return i * STEP
    return s - AHEAD


def blocked(data, line):
    """The first point of the line on a kerbed island or a tram platform, or None."""
    x0, x1 = min(q[0] for q in line), max(q[0] for q in line)
    z0, z1 = min(q[1] for q in line), max(q[1] for q in line)
    for key in ("islands", "platforms"):
        for part in data[key]:
            ring = pairs(part["p"])
            if max(q[0] for q in ring) < x0 or min(q[0] for q in ring) > x1 \
                    or max(q[1] for q in ring) < z0 or min(q[1] for q in ring) > z1:
                continue
            for q in line:
                if inside(ring, *q):
                    return key, q
    return None


def side(line, s, at):
    """1 when `at` is right of the line at metre s, -1 when left."""
    i = min(int(s / STEP), len(line) - 2)
    a, b = line[i], line[i + 1]
    return 1 if (b[0] - a[0]) * (at[1] - a[1]) - (b[1] - a[1]) * (at[0] - a[0]) > 0 else -1


def bake(data, tours, talk=False):
    graph = Graph(data)
    out = {}
    for tour in tours["tours"]:
        line = []
        for part in tour["via"]:
            if "lanes" in part:
                edges = graph.way(part["lanes"])
                if talk:
                    names = []
                    for i in edges:
                        name = graph.edges[i].get("name", "?")
                        if not names or names[-1][0] != name:
                            names.append([name, 0.0])
                        names[-1][1] += graph.len[i]
                    print("  ", " > ".join(f"{n} {m:.0f}" for n, m in names))
                line += graph.line(edges)
            elif "roads" in part:
                line += road_line(data, part["roads"], part["from"], part["to"])
            else:
                line += [tuple(p) for p in part["points"]]
        line = resample(cut(smooth(line, ROUND), tour.get("start"), tour.get("end")), STEP)
        kerb = blocked(data, line)
        if kerb:
            raise SystemExit(f"bus routes: {tour['id']}: the line runs over {kerb[0]} at {kerb[1]}")
        stops = []
        for stop in tour["stops"]:
            off, s = along(line, stop["at"])
            if off > STOP_OFF:
                raise SystemExit(f"bus routes: {tour['id']}: stop {stop['id']} is {off:.0f} m off the line")
            stops.append(round(s - stop.get("back", 0), 1))
        if stops != sorted(stops):
            raise SystemExit(f"bus routes: {tour['id']}: the stops are not in the order of the line: {stops}")
        # What glows while she talks at a circle: the building at its `look`.
        glows = [[] if not stop.get("outline", True) else [round(v, 1) for q in outline(data, stop["look"][:2]) for v in q]
                for stop in tour["stops"]]
        sights = []
        for sight in tour["sights"]:
            if "m" in sight:  # talk with no place of its own
                sights.append({"m": float(sight["m"]), "side": 0})
                continue
            s = along(line, sight.get("from", sight["at"]))[1]
            ring = outline(data, sight["at"]) if sight.get("outline", True) else []
            row = {"m": round(max(0.0, told(line, s, sight, ring)), 1), "side": side(line, s, sight["at"])}
            if ring:
                row["ring"] = [round(v, 1) for q in ring for v in q]
            if sight.get("find"):
                row["by"] = round(s + FIND_PAST, 1)
            if sight.get("photo"):
                row["photo"] = [round(s - PHOTO / 2, 1), round(s + PHOTO / 2, 1)]
                tight = [m for m in [0.0] + stops if abs(m - s) < SPACE]
                if tight:
                    raise SystemExit(f"bus routes: {tour['id']}: the photo of {sight['id']} at {s:.0f} m is by the stop at {tight[0]:.0f} m")
            sights.append(row)
        out[tour["id"]] = {"m": round(length(line)), "stops": stops, "glows": glows, "sights": sights,
                "p": [round(v, 1) for q in line for v in q]}
        if talk:
            print(tour["id"], out[tour["id"]]["m"], "m, stops at", stops)
            quiet = 0.0
            for sight, row in sorted(zip(tour["sights"], sights), key=lambda q: q[1]["m"]):
                quiet = max([quiet] + [m for m in stops if m < row["m"]])
                say = 1.4 + 0.065 * len(sight["line"][0])
                print(f"   {row['m']:6.0f} {'R' if row['side'] > 0 else 'L'} {sight['id']:12s} silence {(row['m'] - quiet) / SPEED:3.0f} s"
                      f"  {'photo ' + str(row['photo'][0]) if 'photo' in row else '':12s} {sight['line'][0][:44]}")
                quiet = row["m"] + say * SPEED
    return out


def main():
    data = json.loads(MAP.read_text())
    out = bake(data, json.loads(TOURS.read_text()), "--list" in sys.argv)
    text = json.dumps(out, separators=(",", ":")) + "\n"
    if "--check" in sys.argv:
        if not OUT.exists() or OUT.read_text() != text:
            print("bus routes: game/data/bus_routes.json is stale: python3 -I tools/bake_bus_routes.py")
            sys.exit(1)
        print("bus routes: OK")
        return
    OUT.write_text(text)
    print("bus routes: wrote", ", ".join(f"{k} {v['m']} m" for k, v in out.items()))


if __name__ == "__main__":
    main()
