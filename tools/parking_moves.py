#!/usr/bin/env python3
"""Where a car may come out of a driveway: writes game/data/parking_moves.json from the map.

  python3 -I tools/parking_moves.py            make the list (about 20 s) and print what was refused
  python3 -I tools/parking_moves.py --check    every stored place still fits today's map (exit 1 if not)
  python3 -I tools/parking_moves.py --plot DIR [--at X,Z ...]   flat SVG plots of places

The game (game/scripts/parking_moves.gd) never searches for a path: this does, once. A driveway is a
service road of centrum.json that ends at a street. The tool joins the service pieces behind the
mouth, lays the path of the car's REAR AXLE (straights and arcs: down the drive, a turn with the
traffic, onto the lane nearest to the kerb) and sweeps the car's body along it against posts, trees,
walls, houses, fences and parked cars. A place that touches anything is left out.

A row of the list ("moves"):
  e, l     the graph edge and lane it joins, s the metre along the edge where the path ends
  a        the first metre along the edge the body touches (the followers' room is counted to here)
  stop     metres along the path where the car waits, its nose at the edge of the lane
  n        the path's length
  v        the path: x, z, r per vertex (r: the radius of the arc that rounds it, 0 at the ends)
`tools/parking_blocked.json` holds the places refused for what only the built city shows (a landmark's
own wall, a step in the ground): game/tools/parking_survey.gd writes it.
"""
import argparse
import collections
import json
import math
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "game/data/parking_moves.json"
BLOCKED = ROOT / "tools/parking_blocked.json"

# The car the paths are tested with: the longest and widest of models.gd's ordinary cars
# (parking_moves.gd TAIL is the same REAR).
HALF_W = 0.95
FRONT = 3.65  # rear axle to nose
REAR = 1.0  # rear axle to tail
RADII = (6.0, 5.4, 4.8, 7.0, 8.0)  # the turn into the lane (rear axle), in the order tried
DRIVE_R = 4.6  # the tightest bend inside the drive
BACK = 7.0  # metres of drive the car needs behind its waiting place, at least
BACK_MAX = 26.0
JUNCTION = 10.0  # from a junction's mouth
AFTER = 4.0  # metres of street left where it is ordinary traffic again
STEP = 0.4
OVER = 0.5  # how far a corner may swing over the far edge of its lane


def norm(a):
    return math.atan2(math.sin(a), math.cos(a))


def pairs(p):
    return [(p[i], p[i + 1]) for i in range(0, len(p) - 1, 2)]


class Bins:
    """Points or things by 10 m cell."""

    def __init__(self, c=10.0):
        self.c, self.d = c, collections.defaultdict(list)

    def add(self, x, z, v):
        self.d[int(x // self.c), int(z // self.c)].append(v)

    def near(self, x, z):
        i, j = int(x // self.c), int(z // self.c)
        for a in (i - 1, i, i + 1):
            for b in (j - 1, j, j + 1):
                yield from self.d.get((a, b), ())


class Map:
    def __init__(self, d):
        self.d = d
        self.edges = d["graph"]["edges"]
        self.posts, self.walls, self.cars, self.stops = Bins(), Bins(), Bins(), Bins()
        for key, stride, r in (("lamps", 2, 0.15), ("trees3d", 6, 0.3), ("columns", 3, 0.7), ("shelters", 3, 1.3),
                               ("signals", 3, 0.15), ("benches", 3, 0.6), ("bins", 3, 0.3), ("bikes", 3, 0.9),
                               ("furniture", 7, 0.15)):
            v = d.get(key, [])
            for i in range(0, len(v) - stride + 1, stride):
                self.posts.add(v[i], v[i + 1], (v[i], v[i + 1], r, key))
        for x, z, yaw, _ in zip(*[iter(d["parked"])] * 4):
            self.cars.add(x, z, (x, z, -math.sin(yaw), -math.cos(yaw)))
        for key in ("lines", "walls", "citywalls", "guards"):
            for w in d[key]:
                self._wall(pairs(w["p"]), key)
        for b in d["buildings"]:
            p = pairs(b["p"])
            if b.get("mh", 0) < 3.0:  # a passage under a house is open
                self._wall(p + p[:1], "building")
        for m in d["markings"]:
            if m["k"] in ("stop", "stripe", "stopzz", "stopkerb"):
                for x, z in dense(pairs(m["p"]), 1.0):
                    self.stops.add(x, z, (x, z, m["k"]))
        self.zones = [pairs(z["p"]) for z in d["ped_zones"]]
        self.grid = Bins(20.0)
        self.len = []
        for i, e in enumerate(self.edges):
            q, s = pairs(e["p"]), 0.0
            for a, b in zip(q, q[1:]):
                l = math.dist(a, b)
                if l < 0.01:
                    continue
                for k in range(int(l // 10) + 1):
                    t = min(1.0, k * 10 / l)
                    self.grid.add(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, (i, a, b, l, s))
                s += l
            self.len.append(s)
        self.by_ends = collections.defaultdict(list)
        for i, e in enumerate(self.edges):
            self.by_ends[e["a"], e["b"]].append(i)

    def _wall(self, p, key):
        for x, z in dense(p, 0.5):
            self.walls.add(x, z, (x, z, 0.1, key))

    def reverse(self, i):
        e = self.edges[i]
        back = self.by_ends.get((e["b"], e["a"]), [])
        return back[0] if back else -1

    def street(self, x, z, reach):
        """The nearest open street edge: (distance, edge, s, side: + right of it, ux, uz)."""
        best = None
        for i, a, b, l, s in self.grid.near(x, z):
            e = self.edges[i]
            ux, uz = (b[0] - a[0]) / l, (b[1] - a[1]) / l
            t = max(0.0, min(l, (x - a[0]) * ux + (z - a[1]) * uz))
            dist = math.hypot(x - a[0] - ux * t, z - a[1] - uz * t)
            if dist <= reach and (best is None or dist < best[0] - 1e-6):
                best = (dist, i, s + t, -(x - a[0]) * uz + (z - a[1]) * ux, ux, uz)
        return best

    def lane_line(self, i, lane):
        """The lane's centre as [(x, z, s)], mitred as lane_graph.gd does it."""
        e = self.edges[i]
        q = [p for k, p in enumerate(pairs(e["p"])) if k == 0 or math.dist(p, pairs(e["p"])[k - 1]) > 0.001]
        off = e["o"] + lane * e["lw"]
        out, s = [], 0.0
        dirs = [((b[0] - a[0]) / math.dist(a, b), (b[1] - a[1]) / math.dist(a, b)) for a, b in zip(q, q[1:])]
        for k, p in enumerate(q):
            if k:
                s += math.dist(q[k - 1], p)
            u, v = dirs[max(0, k - 1)], dirs[min(k, len(dirs) - 1)]
            nx, nz = -(u[1] + v[1]), u[0] + v[0]
            l = math.hypot(nx, nz) or 1.0
            nx, nz = nx / l, nz / l
            c = max(0.5, nx * -v[1] + nz * v[0])
            out.append((p[0] + nx * off / c, p[1] + nz * off / c, s))
        return out

    def hit(self, x, z, h, grow=0.0, cars=True):
        """What the car (rear axle at x, z, heading h: x = cos, z = sin) touches, or ''."""
        c, s = math.cos(h), math.sin(h)
        mx, mz = x + c * (FRONT - REAR) / 2, z + s * (FRONT - REAR) / 2
        hl, hw = (FRONT + REAR) / 2 + grow, HALF_W + grow
        for bins in (self.posts, self.walls):
            for ox, oz, r, key in bins.near(mx, mz):
                a, b = (ox - mx) * c + (oz - mz) * s, -(ox - mx) * s + (oz - mz) * c
                if abs(a) < hl + r and abs(b) < hw + r:
                    return key
        if cars:
            for ox, oz, fx, fz in self.cars.near(mx, mz):
                if boxes(mx, mz, c, s, hl, hw, ox, oz, fx, fz, 2.15, 0.92):
                    return "parked car"
        return ""


def boxes(ax, az, ac, asn, al, aw, bx, bz, bc, bs, bl, bw):
    dx, dz = bx - ax, bz - az
    cc, cs = abs(ac * bc + asn * bs), abs(ac * bs - asn * bc)
    return (abs(dx * ac + dz * asn) < al + bl * cc + bw * cs and abs(-dx * asn + dz * ac) < aw + bl * cs + bw * cc
            and abs(dx * bc + dz * bs) < bl + al * cc + aw * cs and abs(-dx * bs + dz * bc) < bw + al * cs + aw * cc)


def dense(p, step):
    for a, b in zip(p, p[1:]):
        l = math.dist(a, b)
        n = max(1, int(math.ceil(l / step)))
        for k in range(n):
            yield a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n
    if p:
        yield p[-1]


def inside(x, z, ring):
    odd = False
    for (ax, az), (bx, bz) in zip(ring, ring[1:] + ring[:1]):
        if (az > z) != (bz > z) and x < (bx - ax) * (z - az) / (bz - az) + ax:
            odd = not odd
    return odd


def simplify(p, tol):
    if len(p) < 3:
        return p
    (ax, az), (bx, bz) = p[0], p[-1]
    l = math.dist(p[0], p[-1]) or 1e-9
    k, far = 0, 0.0
    for i in range(1, len(p) - 1):
        off = abs((p[i][0] - ax) * (bz - az) - (p[i][1] - az) * (bx - ax)) / l
        if off > far:
            k, far = i, off
    if far <= tol:
        return [p[0], p[-1]]
    return simplify(p[:k + 1], tol)[:-1] + simplify(p[k:], tol)


def rounded(v):
    """The path of vertices [(x, z, r)]: [(x, z, heading, metres)] every STEP and at each joint."""
    pieces, at = [], v[0][:2]
    for k in range(1, len(v)):
        b = v[k][:2]
        if k < len(v) - 1:
            h0 = math.atan2(b[1] - v[k - 1][1], b[0] - v[k - 1][0])
            h1 = math.atan2(v[k + 1][1] - b[1], v[k + 1][0] - b[0])
            turn = norm(h1 - h0)
            t = v[k][2] * math.tan(abs(turn) / 2)
            end = (b[0] - math.cos(h0) * t, b[1] - math.sin(h0) * t)
            pieces.append((at, h0, math.dist(at, end), 0.0))
            pieces.append((end, h0, v[k][2] * abs(turn), math.copysign(1 / v[k][2], turn) if v[k][2] else 0.0))
            at = (b[0] + math.cos(h1) * t, b[1] + math.sin(h1) * t)
        else:
            pieces.append((at, math.atan2(b[1] - v[k - 1][1], b[0] - v[k - 1][0]), math.dist(at, b), 0.0))
    out, m = [], 0.0
    for (x, z), h, l, curve in pieces:
        n = max(1, int(math.ceil(l / STEP)))
        for i in range(n):
            u = l * i / n
            if curve:
                r = 1 / curve
                out.append((x + r * (math.sin(h + u * curve) - math.sin(h)), z - r * (math.cos(h + u * curve) - math.cos(h)), h + u * curve, m + u))
            else:
                out.append((x + math.cos(h) * u, z + math.sin(h) * u, h, m + u))
        m += l
    x, z = v[-1][:2]
    out.append((x, z, pieces[-1][1], m))
    return out


def fit_radii(p, last_r):
    """Radii for the vertices of polyline p, the last corner's fixed; None when a bend is too tight."""
    v = [(p[0][0], p[0][1], 0.0)]
    used = 0.0
    for k in range(1, len(p) - 1):
        h0 = math.atan2(p[k][1] - p[k - 1][1], p[k][0] - p[k - 1][0])
        h1 = math.atan2(p[k + 1][1] - p[k][1], p[k + 1][0] - p[k][0])
        tan = math.tan(abs(norm(h1 - h0)) / 2)
        before, after = math.dist(p[k - 1], p[k]) - used, math.dist(p[k], p[k + 1])
        if k == len(p) - 2:
            r = last_r
            if r * tan > before + 0.01 or r * tan > after:
                return None
        else:
            # Leave the turn into the street its room, share the rest.
            room = min(before, after * 0.5 if k < len(p) - 3 else max(0.0, after - last_r * 1.9))
            r = min(14.0, room / max(tan, 1e-6))
            if r < DRIVE_R and abs(norm(h1 - h0)) > 0.06:
                return None
        used = r * tan
        v.append((p[k][0], p[k][1], round(r, 2)))
    v.append((p[-1][0], p[-1][1], 0.0))
    return v


def drives(m):
    """Every service road's end at a street, with the drive behind it: [(x, z), ...] from the mouth."""
    roads = [r for r in m.d["roads"] if r["k"] == "service" and not r.get("bridge") and r.get("dk") is None and "hide" not in r]
    joints = collections.defaultdict(list)
    lines = [pairs(r["p"]) for r in roads]
    for i, p in enumerate(lines):
        for k, q in enumerate(p):
            joints[q].append((i, k))
    for i, p in enumerate(lines):
        for way in (1, -1):
            q = p if way > 0 else p[::-1]
            if len(q) < 2 or m.street(*q[0], 5.0) is None:
                continue
            if roads[i]["oneway"] and way > 0:
                yield None  # an entrance only: it leads away from the street
                continue
            path, seen, r = list(q), {i}, i
            while sum(math.dist(a, b) for a, b in zip(path, path[1:])) < 60.0:
                (ax, az), end = path[-2], path[-1]
                h = math.atan2(end[1] - az, end[0] - ax)
                best = None
                for j, k in joints[end]:
                    if j in seen:
                        continue
                    for w in (1, -1):
                        if not 0 <= k + w < len(lines[j]) or (roads[j]["oneway"] and w > 0):
                            continue
                        b = lines[j][k + w]
                        t = abs(norm(math.atan2(b[1] - end[1], b[0] - end[0]) - h))
                        if t < 1.0 and (best is None or t < best[0]):
                            best = (t, j, lines[j][k + 1:] if w > 0 else lines[j][:k][::-1])
                if best is None:
                    break
                seen.add(best[1])
                path += best[2]
            yield path


def cut(p, a, b):
    """Polyline p from metre a to metre b."""
    out, m = [], 0.0
    for u, v in zip(p, p[1:]):
        l = math.dist(u, v)
        if l < 1e-6:
            continue
        for x in (a, b):
            if m <= x < m + l and (x == a or out):
                out.append((u[0] + (v[0] - u[0]) * (x - m) / l, u[1] + (v[1] - u[1]) * (x - m) / l))
        if a < m + l < b:
            out.append(v)
        m += l
    if b >= m - 1e-6:
        out.append(p[-1])
    return [q for k, q in enumerate(out) if k == 0 or math.dist(q, out[k - 1]) > 0.05]


def place(m, drive, why):
    """The move out of `drive`, or None with the reason counted in `why`."""
    near = m.street(*drive[0], 5.0)
    i = near[1]
    e = m.edges[i]

    def no(reason):
        why[reason] += 1

    if e["k"] == "service" or "cf" in e:
        return no("not a street of the town's traffic")
    if any(k in e for k in ("dk", "tn")) or e["br"]:
        return no("bridge or tunnel")
    total = sum(math.dist(a, b) for a, b in zip(drive, drive[1:]))
    far = cut(drive, 0.0, min(12.0, total))[-1]
    side = -(far[0] - drive[0][0]) * near[5] + (far[1] - drive[0][1]) * near[4]
    if side < 0:
        back = m.reverse(i)
        if back >= 0:
            i, side = back, -side
        # (a one-way street's left side: it turns left, onto lane 0)
    e = m.edges[i]
    lane = e["n"] - 1 if side > 0 else 0
    if e.get("bm", 0) >> lane & 1:
        return no("bus lane")
    line = m.lane_line(i, lane)
    # Where the drive crosses the lane's centre.
    dense_drive = [p for p in dense(drive, 0.25)]
    best = None
    for k, (x, z) in enumerate(dense_drive[:60]):
        for (ax, az, sa), (bx, bz, sb) in zip(line, line[1:]):
            l = math.dist((ax, az), (bx, bz)) or 1e-6
            t = max(0.0, min(1.0, ((x - ax) * (bx - ax) + (z - az) * (bz - az)) / l / l))
            dist = math.hypot(x - ax - (bx - ax) * t, z - az - (bz - az) * t)
            if best is None or dist < best[0] - 0.01:
                best = (dist, k, sa + (sb - sa) * t, math.atan2(bz - az, bx - ax))
    if best is None or best[0] > 3.0:
        return no("does not reach the lane")
    _, k, s, road_h = best
    if s - e["s0"] < JUNCTION or e["s1"] - s < JUNCTION + 3.0:
        return no("near a junction")
    cross = dense_drive[k]
    if best[0] > 0.3:  # the drive ends short of the lane: carry it on straight
        cross = lane_point(line, s)[:2]
    mouth = k * 0.25
    if total - mouth < BACK + 6.0:
        return no("drive too short")
    if any(inside(*far, z) or inside(*cross, z) for z in m.zones):
        return no("pedestrian zone")
    for x, z, key in m.stops.near(*cross):
        a = (x - cross[0]) * math.cos(road_h) + (z - cross[1]) * math.sin(road_h)
        b = -(x - cross[0]) * math.sin(road_h) + (z - cross[1]) * math.cos(road_h)
        if -5.0 < a < 9.0 and abs(b) < 3.0:
            return no("crossing or stop")
    reason = "too tight"
    for back in (BACK_MAX, 20.0, 14.0, 10.0, BACK):
        if total - mouth < back + 6.0:
            continue
        yard = simplify(cut(drive, mouth + 0.5, mouth + 6.0 + back)[::-1], 0.35)
        for r in RADII:
            turn = abs(norm(road_h - math.atan2(cross[1] - yard[-1][1], cross[0] - yard[-1][0])))
            p = [q for q in yard if math.dist(q, cross) > r * math.tan(min(turn, 2.4) / 2) + 0.5 or q is yard[0]]
            h = math.atan2(cross[1] - p[-1][1], cross[0] - p[-1][0])
            turn = abs(norm(road_h - h))
            if not 0.7 < turn < 2.1:
                reason = "slanted"
                continue
            t = r * math.tan(turn / 2)
            if e["s1"] - s - t - 0.6 < AFTER:
                reason = "near a junction"
                continue
            end = lane_point(line, s + t + 0.6)
            v = fit_radii(p + [cross, end[:2]], r)
            if v is None:
                continue
            path = rounded(v)
            got = sweep(m, path, line, e, lane, s + t + 0.6)
            if isinstance(got, str):
                reason = got
                continue
            stop, first = got
            if stop < 5.0:
                reason = "drive too short"
                continue
            return {"e": i, "l": lane, "s": round(s + t + 0.6, 2), "a": first, "stop": stop, "n": round(path[-1][3], 2),
                    "v": [round(c, 2) for q in v for c in q]}
    return no(reason)


def lane_point(line, s):
    for (ax, az, sa), (bx, bz, sb) in zip(line, line[1:]):
        if s <= sb or bx == line[-1][0] and bz == line[-1][1]:
            t = (s - sa) / max(sb - sa, 1e-6)
            return ax + (bx - ax) * t, az + (bz - az) * t, math.atan2(bz - az, bx - ax)
    return line[-1]


def lateral(line, x, z):
    """(metres to the right of the lane's centre, metre along the edge)."""
    best = None
    for (ax, az, sa), (bx, bz, sb) in zip(line, line[1:]):
        l = math.dist((ax, az), (bx, bz)) or 1e-6
        ux, uz = (bx - ax) / l, (bz - az) / l
        t = max(0.0, min(l, (x - ax) * ux + (z - az) * uz))
        dist = math.hypot(x - ax - ux * t, z - az - uz * t)
        if best is None or dist < best[0]:
            best = (dist, -(x - ax) * uz + (z - az) * ux, sa + (sb - sa) * t / l)
    return best[1], best[2]


def sweep(m, path, line, e, lane, s, slack=0.0):
    """(where the car waits, the first metre of the street it touches), or why it can't."""
    out = 1.0 if lane == e["n"] - 1 and lateral(line, *path[0][:2])[0] > 0 else -1.0  # the drive's side
    edge = e["lw"] * 0.5
    stop, first, last = None, 1e9, None
    for k, (x, z, h, at) in enumerate(path):
        touched = m.hit(x, z, h, 0.08 - slack)
        if touched:
            return "touches a " + touched
        c, sn = math.cos(h), math.sin(h)
        corners = [(x + c * a - sn * b, z + sn * a + c * b) for a in (FRONT, -REAR) for b in (HALF_W, -HALF_W)]
        lats = [lateral(line, *q) for q in corners]
        inner = min(l * out for l, _ in lats)
        if inner < -edge - OVER - slack:
            return "swings over the next lane"
        if inner < edge + 0.25:
            if stop is None:
                stop = last if last is not None else 0.0
            first = min(first, min(q for l, q in lats if l * out < edge + 0.25))
        last = at
    if stop is None:
        return "does not reach the lane"
    gap = math.dist(path[-1][:2], lane_point(line, lateral(line, *path[-1][:2])[1])[:2])
    if gap > 0.15 + slack:
        return "ends beside the lane"
    end = lane_point(line, s + 3.0)[2]
    if abs(norm(end - path[-1][2])) > 0.12 + slack:
        return "the street bends"
    return round(stop, 2), round(first, 2)


def make(m):
    why, out, seen = collections.Counter(), [], set()
    blocked = {tuple(b[:2]) for b in json.loads(BLOCKED.read_text())["blocked"]} if BLOCKED.exists() else set()
    for drive in drives(m):
        if drive is None:
            why["entrance only"] += 1
            continue
        row = place(m, drive, why)
        if row is None:
            continue
        if key_of(row) in blocked:
            why["blocked in the built city"] += 1
        elif (row["e"], round(row["s"] / 8)) in seen:
            why["same place twice"] += 1
        else:
            seen.add((row["e"], round(row["s"] / 8)))
            out.append(row)
    out.sort(key=lambda r: (r["e"], r["s"]))
    return out, why


def key_of(row):
    """A place's name that outlives a new edge order: the lane point it ends at, in metres."""
    return round(row["v"][-3]), round(row["v"][-2])


def load_map():
    return Map(json.loads((ROOT / "game/map/centrum.json").read_text()))


def check(m):
    data = json.loads(OUT.read_text())
    bad = []
    for r in data["moves"]:
        v = list(zip(*[iter(r["v"])] * 3))
        at = "(%.0f, %.0f)" % (v[-1][0], v[-1][1])
        if r["e"] >= len(m.edges) or r["l"] >= m.edges[r["e"]]["n"]:
            bad.append(at + " its street is gone")
            continue
        e = m.edges[r["e"]]
        x, z, _ = lane_point(m.lane_line(r["e"], r["l"]), r["s"])
        if math.hypot(x - v[-1][0], z - v[-1][1]) > 0.3:
            bad.append(at + " does not end on its lane")
            continue
        got = sweep(m, rounded(v), m.lane_line(r["e"], r["l"]), e, r["l"], r["s"], 0.05)
        if isinstance(got, str):
            bad.append(at + " " + got)
        elif r["s"] - e["s0"] < JUNCTION or e["s1"] - r["s"] < AFTER - 0.1:
            bad.append(at + " stands at a junction")
    for b in bad[:20]:
        print("parking_moves:", b)
    if bad:
        print("parking_moves: %d of %d places do not fit the map: run python3 -I tools/parking_moves.py" % (len(bad), len(data["moves"])))
        return 1
    print("parking_moves: OK (%d places)" % len(data["moves"]))
    return 0


def coverage(m, rows):
    """Median number of places met on a 3 km drive, over 400 random ones, and the share that meet none."""
    import random
    rnd = random.Random(1)
    at, out = collections.Counter(r["e"] for r in rows), collections.defaultdict(list)
    for i, e in enumerate(m.edges):
        out[e["a"]].append(i)
    share, met = {"primary": 3, "secondary": 3, "tertiary": 2}, []
    for _ in range(400):
        i, d, n = rnd.randrange(len(m.edges)), 0.0, 0
        while d < 3000:
            d += m.len[i]
            n += at[i]
            ways = [j for j in out[m.edges[i]["b"]] if m.edges[j]["b"] != m.edges[i]["a"]]
            if not ways:
                break
            i = rnd.choices(ways, [share.get(m.edges[j]["k"], 1) * m.edges[j]["n"] for j in ways])[0]
        if d >= 3000:
            met.append(n / d * 3000)
    met.sort()
    return met[len(met) // 2], sum(x == 0 for x in met) / len(met)


def plot(m, row, path):
    """One place from above, 50 m across: the street, the drive, what stands there and the car's sweep."""
    v = list(zip(*[iter(row["v"])] * 3))
    cx, cz = v[-2][0], v[-2][1]
    R, px = 25.0, 16.0
    X = lambda x: (x - cx + R) * px
    Z = lambda z: (z - cz + R) * px
    o = ['<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" font-family="sans-serif">' % (2 * R * px, 2 * R * px),
         '<rect width="100%" height="100%" fill="#e9e5da"/>']
    poly = lambda p, st: o.append('<polyline points="%s" %s/>' % (" ".join("%.1f,%.1f" % (X(x), Z(z)) for x, z in p), st))
    close = lambda p: any(abs(x - cx) < 2 * R and abs(z - cz) < 2 * R for x, z in dense(p, 10.0))
    for r in m.d["roads"]:
        p = pairs(r["p"])
        if close(p):
            poly(p, 'fill="none" stroke="%s" stroke-width="%.0f" stroke-linejoin="round"' % ("#b9b5ad" if r["k"] == "service" else "#8d8f94", r["w"] * px))
    for i, a, b, l, s in {id(t): t for dx in (-R, 0, R) for dz in (-R, 0, R) for t in m.grid.near(cx + dx, cz + dz)}.values():
        for k in range(m.edges[i]["n"]):
            poly([q[:2] for q in m.lane_line(i, k)], 'fill="none" stroke="#fff" stroke-width="1" stroke-dasharray="6 6"')
    for b in m.d["buildings"]:
        p = pairs(b["p"])
        if close(p):
            poly(p + p[:1], 'fill="#c9907a" stroke="#7a4a3a"')
    for key in ("lines", "walls", "guards"):
        for w in m.d[key]:
            if close(pairs(w["p"])):
                poly(pairs(w["p"]), 'fill="none" stroke="#5a3d8a" stroke-width="3"')
    for dx in (-R, -R / 2, 0, R / 2, R):
        for dz in (-R, -R / 2, 0, R / 2, R):
            for x, z, r, key in m.posts.near(cx + dx, cz + dz):
                o.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/>' % (X(x), Z(z), max(3, r * px), "#4c8a4a" if key == "trees3d" else "#333"))
            for x, z, fx, fz in m.cars.near(cx + dx, cz + dz):
                poly([(x + fx * a - fz * b, z + fz * a + fx * b) for a, b in ((2.1, .9), (2.1, -.9), (-2.1, -.9), (-2.1, .9))], 'fill="#6b7f99"')
    whole = rounded(v)
    for x, z, h, at in whole[::4]:
        c, s = math.cos(h), math.sin(h)
        poly([(x + c * a - s * b, z + s * a + c * b) for a, b in ((FRONT, HALF_W), (FRONT, -HALF_W), (-REAR, -HALF_W), (-REAR, HALF_W), (FRONT, HALF_W))],
             'fill="#f2b632" fill-opacity="0.18" stroke="#c98a00" stroke-width="1"')
    x, z, h, _ = min(whole, key=lambda q: abs(q[3] - row["stop"]))
    c, s = math.cos(h), math.sin(h)
    poly([(x + c * a - s * b, z + s * a + c * b) for a, b in ((FRONT, HALF_W), (FRONT, -HALF_W), (-REAR, -HALF_W), (-REAR, HALF_W), (FRONT, HALF_W))], 'fill="#e4572e" fill-opacity="0.8" stroke="#7d1f05"')
    poly([q[:2] for q in whole], 'fill="none" stroke="#7d1f05" stroke-width="2"')
    name = m.edges[row["e"]]["name"] or "no name"
    o.append('<text x="12" y="30" font-size="24" fill="#111" stroke="#fff" stroke-width="5" paint-order="stroke">%s (%.0f, %.0f)</text></svg>' % (name, cx, cz))
    path.write_text("\n".join(o))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--plot", type=pathlib.Path)
    ap.add_argument("--at", action="append", default=[])
    a = ap.parse_args()
    m = load_map()
    if a.check:
        return check(m)
    if a.plot:
        a.plot.mkdir(parents=True, exist_ok=True)
        rows = json.loads(OUT.read_text())["moves"]
        for n, at in enumerate(a.at):
            x, z = map(float, at.split(","))
            row = min(rows, key=lambda r: math.hypot(r["v"][-3] - x, r["v"][-2] - z))
            plot(m, row, a.plot / ("%02d.svg" % (n + 1)))
        return 0
    rows, why = make(m)
    OUT.write_text('{"about": "Made by tools/parking_moves.py from the map; the fields are explained there.", "moves": [\n'
                   + ",\n".join(json.dumps(r, separators=(",", ":")) for r in rows) + "\n]}\n")
    print("parking_moves: %d places on %d streets; on a 3 km drive the median meets %.1f, %.0f %% of drives meet none"
          % (len(rows), len({m.edges[r["e"]]["name"] for r in rows}), *(lambda c: (c[0], 100 * c[1]))(coverage(m, rows))))
    for k, n in why.most_common():
        print("  refused, %s: %d" % (k, n))
    return 0


if __name__ == "__main__":
    sys.exit(main())
