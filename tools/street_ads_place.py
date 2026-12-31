#!/usr/bin/env python3
"""Where the lit ad cases stand: writes the "cases" of game/data/street_ads.json (street_ads.gd draws them).

    python3 -I tools/street_ads_place.py

A case stands by the kerb of a main street with its two faces up and down the road, at most one every
SPACING m, clear of carriageways, tram tracks, houses, junctions, crossings' kerb drops, cycle paths,
lamps, benches, columns and shelters (their own end panel carries the posters). Not on the Royal Route or
in the Old Town, where Warsaw has none. The "sheets" in the same file are chosen by hand and are kept.
The same map gives the same rows.
"""
import json
import math
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
DATA = os.path.join(ROOT, "game", "data", "street_ads.json")
STREETS = {"primary": 0, "secondary": 1, "tertiary": 2}
NO_ADS = {"Krakowskie Przedmieście", "Senatorska", "Miodowa", "Podwale", "Kozia", "Brzozowa", "Aleje Ujazdowskie"}
REACH_X, REACH_Z = 2600.0, 2300.0  # the driven centre
SPACING, FROM_SHELTER, FROM_JUNCTION = 70.0, 30.0, 16.0
BACK = 1.4  # from the kerb to the case's middle
CAP = 220
CELL = 32.0


class Grid:
    """Segments (and points, as segments of no length) by cell, each with its own reach."""

    def __init__(self):
        self.cells = {}

    def add(self, a, b, reach):
        for i in range(int((min(a[0], b[0]) - reach) // CELL), int((max(a[0], b[0]) + reach) // CELL) + 1):
            for j in range(int((min(a[1], b[1]) - reach) // CELL), int((max(a[1], b[1]) + reach) // CELL) + 1):
                self.cells.setdefault((i, j), []).append((a, b, reach))

    def near(self, p):
        for a, b, reach in self.cells.get((int(p[0] // CELL), int(p[1] // CELL)), ()):
            dx, dz = b[0] - a[0], b[1] - a[1]
            n = dx * dx + dz * dz
            t = 0.0 if n == 0.0 else max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / n))
            if math.hypot(p[0] - a[0] - dx * t, p[1] - a[1] - dz * t) < reach:
                return True
        return False


def points(flat):
    return list(zip(flat[0::2], flat[1::2]))


def inside(p, poly):
    hit = False
    for (ax, az), (bx, bz) in zip(poly, poly[1:] + poly[:1]):
        if (az > p[1]) != (bz > p[1]) and p[0] < ax + (p[1] - az) / (bz - az) * (bx - ax):
            hit = not hit
    return hit


def blockers(d):
    grid = Grid()
    ends = {}
    for r in d["roads"]:
        pts = points(r["p"])
        for a, b in zip(pts, pts[1:]):
            grid.add(a, b, r["w"] * 0.5 + 0.9)
        if r["k"] in ("primary", "secondary", "tertiary", "residential", "unclassified"):
            for k, p in enumerate(pts):
                ends[p] = ends.get(p, 0) + (1 if k in (0, len(pts) - 1) else 2)
    for p, degree in ends.items():
        if degree > 2:
            grid.add(p, p, FROM_JUNCTION)
    for t in d["trams"]:
        pts = points(t["p"])
        for a, b in zip(pts, pts[1:]):
            grid.add(a, b, 2.6)
    for r in d["paths"]:
        if r["k"].startswith("cycle"):
            pts = points(r["p"])
            for a, b in zip(pts, pts[1:]):
                grid.add(a, b, r["w"] * 0.5 + 0.7)
    for r in d["markings"]:
        if r["k"].startswith(("cycle", "stripe")):
            pts = points(r["p"])
            for a, b in zip(pts, pts[1:]):
                grid.add(a, b, 2.5 if not r["k"].startswith("cycle") else 1.6)
    for key in ("walls", "steps", "platforms"):
        for r in d[key]:
            pts = points(r["p"])
            for a, b in zip(pts, pts[1:]):
                grid.add(a, b, 2.0)
    for b in d["buildings"]:
        pts = points(b["p"])
        for a, c in zip(pts, pts[1:] + pts[:1]):
            grid.add(a, c, 1.3)
    for key, reach in (("lamps", 1.8), ("signals", 2.0), ("columns", 2.5), ("benches", 2.0), ("furniture", 2.0),
                       ("bins", 1.5), ("bikes", 2.0), ("shelters", FROM_SHELTER)):
        flat = d.get(key, [])
        for i in range(0, len(flat) - 2, 3):
            grid.add((flat[i], flat[i + 1]), (flat[i], flat[i + 1]), reach)
    for k in d["kerb_drops"]:
        grid.add((k["x"], k["z"]), (k["x"], k["z"]), 4.0)
    for key in ("tunnels", "decks"):
        for piece in d[key]["pieces"]:
            pts = points(piece["p"])
            for a, b in zip(pts, pts[1:]):
                grid.add(a, b, 9.0)
    return grid


def candidates(d):
    """(rank, x, z, yaw) every 9 m along the main streets' right-hand kerbs (both kerbs of a two-way one)."""
    for r in d["roads"]:
        if r["k"] not in STREETS or r.get("bridge") or r.get("name", "") in NO_ADS:
            continue
        pts = points(r["p"])
        for way in (pts,) if r.get("oneway") else (pts, pts[::-1]):
            carried = 4.0
            for a, b in zip(way, way[1:]):
                n = math.dist(a, b)
                if n < 0.01:
                    continue
                dx, dz = (b[0] - a[0]) / n, (b[1] - a[1]) / n
                while carried < n:
                    off = r["w"] * 0.5 + BACK
                    x, z = a[0] + dx * carried - dz * off, a[1] + dz * carried + dx * off
                    if abs(x) < REACH_X and abs(z) < REACH_Z:
                        yield STREETS[r["k"]], round(x, 2), round(z, 2), round(math.atan2(dx, dz), 3)
                    carried += 9.0
                carried -= n


def place(d):
    grid = blockers(d)
    buildings = [(points(b["p"])) for b in d["buildings"]]
    boxes = {}
    for poly in buildings:
        xs, zs = [p[0] for p in poly], [p[1] for p in poly]
        for i in range(int(min(xs) // 64), int(max(xs) // 64) + 1):
            for j in range(int(min(zs) // 64), int(max(zs) // 64) + 1):
                boxes.setdefault((i, j), []).append(poly)
    near_cases = Grid()
    out = []
    for _, x, z, yaw in sorted(candidates(d)):
        p = (x, z)
        if len(out) >= CAP:
            break
        if grid.near(p) or near_cases.near(p):
            continue
        if any(inside(p, poly) for poly in boxes.get((int(x // 64), int(z // 64)), ())):
            continue
        near_cases.add(p, p, SPACING)
        out.append([x, z, yaw, len(out) % 6])
    return sorted(out)


def write(data):
    lines = ['{', '"_about": "street_ads.gd: sheets on end walls (by hand: a to b as read, foot y0 m over the ground), '
             'cases [x, z, yaw, ad] (tools/street_ads_place.py).",', '"sheets": [']
    lines.append(",\n".join(json.dumps(s, ensure_ascii=False) for s in data["sheets"]))
    lines += ['],', '"cases": [']
    lines.append(",\n".join(json.dumps(c) for c in data["cases"]))
    lines += [']', '}']
    with open(DATA, "w", encoding="utf-8") as f:
        f.write("\n".join(line for line in lines if line) + "\n")


def main():
    with open(MAP, encoding="utf-8") as f:
        d = json.load(f)
    data = {"sheets": []}
    if os.path.exists(DATA):
        with open(DATA, encoding="utf-8") as f:
            data = json.load(f)
    data["cases"] = place(d)
    write(data)
    print("street_ads_place: %d cases, %d sheets" % (len(data["cases"]), len(data["sheets"])))


if __name__ == "__main__":
    main()
