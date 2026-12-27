#!/usr/bin/env python3
"""Take the street fronts off party walls in game/data/photo_fronts.json.

    python3 -I tools/photo_fronts_party.py            rewrite photo_fronts.json without them
    python3 -I tools/photo_fronts_party.py --check    exit 1 when one is left (verify step `photofronts`)

F, 2026-11-22 (a phone screenshot on Krakowskie Przedmieście by Holy Cross: "what is this wall
sticking up?"): a flat 0.3 m slab 27 m tall with windows stood over the roofs of Krakowskie
Przedmieście 14 and 16/18. Both houses had a "street front" (fronts.gd `_pf_front`: a wall box
with windows, sills and a cornice, drawn 0.12-0.28 m out of its outline edge) on the wall they
share, 31.4 m tall where the houses are 15-21 m. A front on a party wall is never a street front:
when the neighbour is as tall it hides inside it, when it is lower its windows show on what is
really a blank wall, and when the front is taller than both houses it is the free slab F saw.
The fronts were read from photos and Mapillary per outline edge (2026-11-06 to -08) without
looking at what stands on the edge's other side: 434 of the 1245 fronts in 289 houses faced
straight into another building.

A front is on a party wall when the point PROBE m out from the middle of its edge (the side the
front faces, fronts.gd `_b`) lies inside another building's outline (game/map/centrum.json
`buildings`) that is MIN_NEIGHBOUR_H m tall or more. A lower neighbour (a one-storey shop, a
garage, a kiosk built against a house) leaves the front: the house's street front shows over it.
A building mapped twice (the same outline, a building part) is on both sides of the edge, never
only outside, so its fronts stay. The house keeps its LoD2 mass in its plaster there (the site's
skin), as every edge without a front does. Standard library only; reads only committed files.

--check also fails a front that faces a yard (F, 2026-12-11, "what is this wall in the middle of the
houses?" behind Wilcza 31): row b9071 put a 27.8 m street front on the yard side of a 9 m yard
building, so a lone slab stood in the court. Walking out of the front in YARD_STEP m steps up to
YARD_REACH m, it must reach a road (centrum.json `roads`, within its half width + 1 m) before it
meets another building at least YARD_SHARE of the front's height; one that does faces a yard wall,
not a street. The rows already like that when this came in are in YARD_REVIEW, to be looked at one
by one (a row that no longer fails has to leave the list, so it only shrinks).
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FRONTS = ROOT / "game" / "data" / "photo_fronts.json"
MAP = ROOT / "game" / "map" / "centrum.json"
PROBE = 1.0            # m out of the front's edge
MIN_NEIGHBOUR_H = 8.0  # m, a neighbour this tall makes the edge a party wall
CELL = 32.0            # m, the outline index's cells
YARD_STEP = 2.0        # m
YARD_REACH = 14.0      # m, a wall this close in front of a street front makes it a yard front
YARD_SHARE = 0.6       # of the front's height: a lower building in front (a shop, a kiosk) is fine
YARD_REVIEW = {"b4594", "b413", "b3452", "b3453", "b6866", "b5425", "b5426", "b1853", "b799", "b4477",
               "b760", "b850", "b1402", "b12073", "b372", "b374", "lod4811"}   # 2026-12-11


def point_in_poly(x, z, p):
    inside = False
    n = len(p) // 2
    j = n - 1
    for i in range(n):
        xi, zi, xj, zj = p[2 * i], p[2 * i + 1], p[2 * j], p[2 * j + 1]
        if (zi > z) != (zj > z) and x < (xj - xi) * (z - zi) / (zj - zi) + xi:
            inside = not inside
        j = i
    return inside


def index_buildings(buildings):
    cells = {}
    for k, b in enumerate(buildings):
        p = b["p"]
        if len(p) < 6 or float(b.get("h", 0.0)) < MIN_NEIGHBOUR_H:
            continue
        xs, zs = p[0::2], p[1::2]
        for gx in range(int(min(xs) // CELL), int(max(xs) // CELL) + 1):
            for gz in range(int(min(zs) // CELL), int(max(zs) // CELL) + 1):
                cells.setdefault((gx, gz), []).append(k)
    return cells


def party_wall(front, buildings, cells):
    """The index of the building the front faces into, or None."""
    (ax, az), (bx, bz) = front["a"], front["b"]
    dx, dz = bx - ax, bz - az
    length = (dx * dx + dz * dz) ** 0.5
    if length < 0.01:
        return None
    # fronts.gd: _a = (b - a) normalised, _b = (-_a.y, _a.x) is out of the front.
    ox, oz = -dz / length, dx / length
    x, z = (ax + bx) * 0.5 + ox * PROBE, (az + bz) * 0.5 + oz * PROBE
    for k in cells.get((int(x // CELL), int(z // CELL)), ()):
        if point_in_poly(x, z, buildings[k]["p"]):
            return k
    return None


def index_roads(roads):
    cells = {}
    for r in roads:
        p = r["p"]
        half = float(r.get("w", 6.0)) * 0.5 + 1.0
        for i in range(0, len(p) - 2, 2):
            seg = (p[i], p[i + 1], p[i + 2], p[i + 3], half)
            for gx in range(int(min(p[i], p[i + 2]) // CELL), int(max(p[i], p[i + 2]) // CELL) + 1):
                for gz in range(int(min(p[i + 1], p[i + 3]) // CELL), int(max(p[i + 1], p[i + 3]) // CELL) + 1):
                    cells.setdefault((gx, gz), []).append(seg)
    return cells


def on_road(x, z, road_cells):
    for ax, az, bx, bz, half in road_cells.get((int(x // CELL), int(z // CELL)), ()):
        dx, dz = bx - ax, bz - az
        ll = dx * dx + dz * dz
        t = 0.0 if ll == 0.0 else max(0.0, min(1.0, ((x - ax) * dx + (z - az) * dz) / ll))
        if ((x - ax - t * dx) ** 2 + (z - az - t * dz) ** 2) ** 0.5 <= half:
            return True
    return False


def yard_wall(front, outline, buildings, cells, road_cells):
    """[building index, metres out] of the wall the front faces before any road, or None."""
    (ax, az), (bx, bz) = front["a"], front["b"]
    dx, dz = bx - ax, bz - az
    length = (dx * dx + dz * dz) ** 0.5
    if length < 0.01:
        return None
    ox, oz = -dz / length, dx / length
    mx, mz = (ax + bx) * 0.5, (az + bz) * 0.5
    t = YARD_STEP
    while t <= YARD_REACH + 0.01:
        x, z = mx + ox * t, mz + oz * t
        if on_road(x, z, road_cells):
            return None
        if t > 3.0 and not point_in_poly(x, z, outline):
            for k in cells.get((int(x // CELL), int(z // CELL)), ()):
                b = buildings[k]
                if b["p"] != outline and float(b["h"]) >= YARD_SHARE * float(front["h"]) and point_in_poly(x, z, b["p"]):
                    return [k, t]
        t += YARD_STEP
    return None


def yard_fronts(houses, data, cells):
    """[(row id, name, front, [building, metres])] of fronts facing a yard wall, and the reviewed rows seen."""
    road_cells = index_roads(data.get("roads", []))
    out, seen = [], set()
    for d in houses:
        for f in d["fronts"]:
            hit = yard_wall(f, d["outline"], data["buildings"], cells, road_cells)
            if hit is None:
                continue
            if d["id"] in YARD_REVIEW:
                seen.add(d["id"])
            else:
                out.append((d["id"], d["name"], f, hit))
    return out, seen


def main(argv):
    check = "--check" in argv
    text = FRONTS.read_text(encoding="utf-8")
    houses = json.loads(text)
    data = json.loads(MAP.read_text(encoding="utf-8"))
    buildings = data["buildings"]
    cells = index_buildings(buildings)
    found = []
    for d in houses:
        keep = []
        for f in d["fronts"]:
            k = party_wall(f, buildings, cells)
            if k is None:
                keep.append(f)
            else:
                found.append((d["id"], d["name"], f, k))
        d["fronts"] = keep
    total = sum(len(d["fronts"]) for d in houses) + len(found)
    houses_hit = len({h for h, _, _, _ in found})
    if check:
        for h, name, f, k in found[:20]:
            print(f"  {h} {name}: front {f['a']} -> {f['b']} ({f['h']} m) faces into building {k}")
        yards, seen = yard_fronts(houses, data, cells)
        for h, name, f, (k, t) in yards:
            print(f"  {h} {name}: front {f['a']} -> {f['b']} ({f['h']} m) faces building {k}'s wall {t:.0f} m out, no road between")
        gone = sorted(YARD_REVIEW - seen)
        if gone:
            print("  YARD_REVIEW rows that no longer face a yard (take them off the list): " + ", ".join(gone))
        bad = []
        if found:
            bad.append(f"{len(found)} fronts on party walls in {houses_hit} houses")
        if yards:
            bad.append(f"{len(yards)} fronts facing a yard wall")
        if gone:
            bad.append(f"{len(gone)} stale YARD_REVIEW rows")
        state = "OK" if not bad else "; ".join(bad)
        print(f"photo_fronts_party: {state} ({total} fronts in {len(houses)} houses, {len(seen)} yard fronts under review)")
        return 0 if not bad else 1
    out = json.dumps(houses, separators=(",", ":"), ensure_ascii=False)
    if out != text:
        FRONTS.write_text(out, encoding="utf-8")
    print(f"photo_fronts_party: took {len(found)} fronts off party walls in {houses_hit} houses "
          f"({total - len(found)} of {total} fronts left)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
