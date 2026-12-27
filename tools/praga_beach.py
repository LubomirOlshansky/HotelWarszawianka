#!/usr/bin/env python3
"""The Praga bank at Most Świętokrzyski: a river beach and closed riverside woods, as they are.

    python3 -I tools/praga_beach.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/praga_beach.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence (2026-12-22, the still reel's frame 9818): Google 3D Tiles from the game's own camera and
Mapillary photos from the deck (local refs only) show brown sand along the water on both sides of the
bridge and under it, and a closed canopy of willows and poplars with bushes behind it. OpenStreetMap maps
neither: the bank had no area at all, so the bare ground's asphalt grey ran to the water, and the 2023
scan's trees left the wood half open.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool
for a baked map), every item tagged TAG so a second run first takes out its own:
- BEACH: one `sand` area along the water, up to the mapped meadows and the woods;
- FLOOR: `park` areas under the bare strips behind it and by the bridge's Praga end;
- TREES: mid-high trees in the gaps between the scan's crowns inside WOODS, and bushes at their
  feet, on a fixed jittered grid, clear of roads, paths, the bridge and each other; appended to
  trees3d with a trees3d_crown scale and kept in TREES_KEY so a re-run takes them out first.
Standard library only, deterministic. Then run bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "praga_beach"
VERSION = 1
TAG = "pb"
TREES_KEY = "praga_beach_trees"   # [x, z] of every tree and bush this pass planted

# Along the water (the river is drawn over the sand, so the edge there runs under it), then back a few
# metres inside the mapped meadows: sand lies over green (map_builder.gd _build_areas).
BEACH = [(620.0, -1028.0), (628.0, -1028.0), (640.0, -1014.0), (650.0, -1004.0), (663.0, -1012.0), (676.0, -1008.0),
         (692.0, -997.5), (706.0, -994.0), (713.0, -987.0), (709.0, -979.0), (718.0, -965.0), (732.0, -953.0),
         (742.0, -950.0), (763.0, -952.0), (775.0, -961.0), (791.0, -961.0), (810.0, -934.0), (809.0, -914.0),
         (798.0, -906.0), (789.0, -894.0), (786.0, -885.0), (791.0, -866.0), (775.0, -871.0), (771.0, -868.0),
         (774.0, -859.0), (770.0, -853.0), (756.0, -855.0), (732.0, -864.0), (694.0, -906.0), (676.0, -926.0),
         (662.0, -950.0), (650.0, -976.0), (636.0, -996.0), (622.0, -1014.0)]
# The bare strips by the woods, as `park` in its own colour: over the mapped parks they overlap it looks
# the same, and the mapped meadows (`grass`) lie over it.
FLOOR = [[(690.0, -993.0), (694.0, -1004.0), (700.0, -1006.0), (701.0, -1021.0), (712.0, -1027.0), (724.0, -1022.0),
          (734.0, -1004.0), (738.0, -985.0), (724.0, -977.0), (708.0, -983.0), (704.0, -990.0)],
         [(860.0, -967.0), (904.0, -1000.0), (914.0, -968.0), (908.0, -953.0), (965.0, -908.0), (965.0, -896.0),
          (918.0, -920.0), (896.0, -942.0), (886.0, -955.0), (876.0, -963.0)],
         [(851.0, -1034.0), (865.0, -1045.0), (881.0, -1026.0), (868.0, -1011.0)]]
# The closed woods of the 3D view, inside the reel's frame.
WOODS = [[(640.0, -1100.0), (800.0, -1100.0), (846.0, -1040.0), (852.0, -1010.0), (800.0, -968.0), (770.0, -962.0),
          (742.0, -990.0), (722.0, -1022.0), (690.0, -1062.0)],
         [(812.0, -928.0), (846.0, -958.0), (884.0, -962.0), (916.0, -922.0), (960.0, -892.0), (960.0, -790.0),
          (905.0, -832.0), (862.0, -850.0), (838.0, -884.0)]]
GRID = 7.5
WAY_CLEAR = 4.5      # m from a road's or path's middle line to a trunk
BRIDGE_CLEAR = 22.0  # m from the bridge's middle line (its deck is up to 34 m wide at the pylon)
BRIDGE = ((600.0, -800.0), (960.0, -1056.0))


def flat(pts):
    return [c for p in pts for c in p]


def _inside(q, x, z):
    hit = False
    n = len(q)
    for i in range(n):
        (ax, az), (bx, bz) = q[i], q[(i + 1) % n]
        if (az > z) != (bz > z) and x < ax + (z - az) * (bx - ax) / (bz - az):
            hit = not hit
    return hit


def _to_segment(p, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    d2 = dx * dx + dz * dz
    t = 0.0 if d2 == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / d2))
    return math.dist(p, (a[0] + t * dx, a[1] + t * dz))


def _rand(i, j, k):
    v = math.sin(i * 127.1 + j * 311.7 + k * 74.7) * 43758.5453
    return v - math.floor(v)


def _present(out):
    """The place is in this map: a road runs along the bridge's middle line at the pylon."""
    for r in out.get("roads", []):
        q = r.get("p", [])
        for i in range(0, len(q) - 3, 2):
            if _to_segment((755.0, -910.9), (q[i], q[i + 1]), (q[i + 2], q[i + 3])) < 14.0:
                return True
    return False


def _strip(items):
    at = next((i for i, x in enumerate(items) if x.get(TAG)), len(items))
    kept = [x for x in items if not x.get(TAG)]
    return kept, min(at, len(kept))


def _ways(out):
    segments = []
    for r in list(out.get("roads", [])) + list(out.get("paths", [])):
        q = r.get("p", [])
        for i in range(0, len(q) - 3, 2):
            a, b = (q[i], q[i + 1]), (q[i + 2], q[i + 3])
            if max(a[0], b[0]) > 620 and min(a[0], b[0]) < 980 and max(a[1], b[1]) > -1120 and min(a[1], b[1]) < -770:
                segments.append((a, b))
    return segments


def _water(out):
    rings = []
    for a in out.get("areas", []):
        q = a.get("p", [])
        if a.get("k") == "water" and max(q[::2]) > 620 and min(q[::2]) < 980 and max(q[1::2]) > -1120 and min(q[1::2]) < -770:
            rings.append(list(zip(q[::2], q[1::2])))
    return rings


def _plant(out, scan):
    """The new rows (x, z, height, crown radius, crown share, kind) between the scan's own trees."""
    ways, water = _ways(out), _water(out)
    crowns = [(scan[i], scan[i + 1], scan[i + 3]) for i in range(0, len(scan), 6)
              if 620 < scan[i] < 980 and -1120 < scan[i + 1] < -770]
    rows = []
    for i in range(int(340 / GRID) + 1):
        for j in range(int(330 / GRID) + 1):
            x = round(630.0 + (i + 0.15 + 0.7 * _rand(i, j, 1)) * GRID, 2)
            z = round(-1105.0 + (j + 0.15 + 0.7 * _rand(i, j, 2)) * GRID, 2)
            if not any(_inside(w, x, z) for w in WOODS) or _to_segment((x, z), *BRIDGE) < BRIDGE_CLEAR:
                continue
            if any(_to_segment((x, z), a, b) < WAY_CLEAR for a, b in ways) or any(_inside(w, x, z) for w in water):
                continue
            free = min((math.dist((x, z), (c[0], c[1])) - c[2] * 0.6 for c in crowns), default=99.0)
            if free > 3.2:
                r = round(min(4.6, 2.4 + 0.45 * free) * (0.85 + 0.3 * _rand(i, j, 3)), 2)
                h = round(r * 2.3 + 2.0 + 2.5 * _rand(i, j, 4), 2)
            elif free > 1.0 and _rand(i, j, 5) < 0.75:
                r = round(1.3 + 0.9 * _rand(i, j, 3), 2)
                h = round(2.2 + 1.6 * _rand(i, j, 4), 2)
            else:
                continue
            crowns.append((x, z, r))
            rows.append([x, z, h, r, 0.75, 0])
    return rows


def apply(out):
    """Puts this pass's bank in (its old items out first); returns a one-line summary. A map
    without the place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not _present(out):
        return "praga_beach: the place is not in this map, nothing done"
    sand, at = _strip(out.setdefault("sand", []))
    out["sand"] = sand[:at] + [{"p": flat(BEACH), TAG: 1}] + sand[at:]
    areas, at = _strip(out.setdefault("areas", []))
    out["areas"] = areas[:at] + [{"k": "park", "p": flat(q), TAG: 1} for q in FLOOR] + areas[at:]

    t, crowns = out.get("trees3d", []), out.get("trees3d_crown", [])
    if len(crowns) * 6 != len(t):
        raise ValueError("praga_beach: trees3d and trees3d_crown are out of step")
    mine = {(round(x, 2), round(z, 2)) for x, z in out.get(TREES_KEY, [])}
    own = [i for i in range(len(crowns)) if (round(t[i * 6], 2), round(t[i * 6 + 1], 2)) in mine]
    taken = set(own)
    keep = [i for i in range(len(crowns)) if i not in taken]
    scan = [c for i in keep for c in t[i * 6:i * 6 + 6]]
    # A re-run puts the trees back where they were. The first time they go in before deska_ground's
    # thujas, which that pass keeps last, so both stay fixed points (tools/check_post_passes.py).
    last = {(round(x, 2), round(z, 2)) for x, z in out.get("deska_trees", [])}
    at = own[0] if own else len(keep)
    while not own and at and (round(scan[at * 6 - 6], 2), round(scan[at * 6 - 5], 2)) in last:
        at -= 1
    rows = _plant(out, scan)
    kept_crowns = [crowns[i] for i in keep]
    out["trees3d"] = scan[:at * 6] + [c for r in rows for c in r] + scan[at * 6:]
    out["trees3d_crown"] = kept_crowns[:at] + [100] * len(rows) + kept_crowns[at:]
    out[TREES_KEY] = [r[:2] for r in rows]
    out[STAMP] = VERSION
    bushes = sum(1 for r in rows if r[2] < 4.0)
    return f"praga_beach: a beach, {len(FLOOR)} wood floors, {len(rows) - bushes} trees and {bushes} bushes"


def check(out):
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for a in out.get("sand", []) if a.get(TAG)) != 1:
        return "the beach is missing or doubled"
    if sum(1 for a in out.get("areas", []) if a.get(TAG)) != len(FLOOR):
        return "a wood floor is missing or doubled"
    t = out.get("trees3d", [])
    have = {(round(t[i], 2), round(t[i + 1], 2)) for i in range(0, len(t) - 5, 6)}
    planted = out.get(TREES_KEY, [])
    if not planted or any((round(x, 2), round(z, 2)) not in have for x, z in planted):
        return "a planted tree is missing"
    ways = _ways(out)
    for p in planted:
        if _to_segment(p, *BRIDGE) < BRIDGE_CLEAR:
            return f"the tree at {p} stands under the bridge"
        if any(_to_segment(p, a, b) < WAY_CLEAR - 0.01 for a, b in ways):
            return f"the tree at {p} stands on a road or a path"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        problem = check(out)
        print("praga_beach: " + (problem or "OK"))
        return 1 if problem else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
