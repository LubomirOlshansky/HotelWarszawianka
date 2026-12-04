#!/usr/bin/env python3
"""The footbridge from Centrum LIM to Oxford Tower over Nowogrodzka, its gallery and car parks (F, 2026-12-03).

    python3 -I tools/lim_bridge.py [MAP_DIR]          lays it out on game/map/centrum.json (idempotent)
    python3 -I tools/lim_bridge.py --dry [MAP_DIR]    prints what it would do, changes nothing
    python3 -I tools/lim_bridge.py --check [MAP_DIR]  exit 1 unless the map has it (verify.sh step `limbridge`;
                                                       without terrain.json the height checks skip and say so)

F (2026-12-03): "rework the area between Oxford Tower and the Presidential [Centrum LIM's hotel], there
is the bridge and the parking, now it's messed up". The real place (Google Street View, Nowogrodzka,
2024-08; OpenStreetMap ways 747906795, 226317106, 316959543): a flat covered walkway on pairs of round
concrete columns, about 8.5 m wide, leaves LIM's upper gallery (the podium's outer floors start 4.6 m
up) and crosses Nowogrodzka, the car park aisles and the lots south of it at the gallery's level, then
runs on as a raised gallery of the same level along Oxford Tower's east side (OSM level 2 for both).
A stone flight goes up to it from the car park by the tower's north-west corner. Under it: LIM's
surface car park between the podium and Nowogrodzka, and Oxford Tower's two lots north of the tower.

What the map had: OpenStreetMap draws the walkway as a 2 m footway tagged bridge, its 3D outline as
man_made=bridge areas (heights 5-6 and 3-4 m) the bake does not read, and the gallery's footway as an
ordinary layer-1 way. The deck solver (bake_roads.solve_decks) pinned the footbridge's ends to the
ground where it meets that ordinary way and LIM's wall, so it was a 2.8 m wide hump: up from the
car park at LIM's wall at stair grade to 5 m over Nowogrodzka and back down to the ground by the
tower, no gallery, no columns; the stairs to it were painted strips on the ground; the lots were the
bare default ground with a few cars on it (the bake makes cars for a lot, never its asphalt).

What this does, on the finished map data (bake_osm.py runs `apply` after kladka; the same code runs on a
baked map, and tools/check_post_passes.py runs it again to see it is a fixed point):

- the footbridge's deck piece: a straight level deck at WALK (absolute metres), HALF each side.
- the gallery: a new path deck piece of the same group along the OSM outline's middle line, the same
  level, GALLERY_HALF each side (`lb` 1 on both pieces, so a re-run finds them).
- columns: pairs of round-ish concrete columns every COLUMN_STEP m under both, none in a carriageway
  or a car park aisle (`decks.piers`, `lb` 1).
- the stairs: OSM's two short flights and the bit between them as one flight up to the gallery's
  edge, its step count from the climb (map_builder.gd lifts a flight's top onto the deck it lands on).
- the gallery's footway and the bit by the stairs ride on the deck (`dk`).
- the three car parks get their asphalt (`surfaces` kind parking, `lb` 1).

Deterministic, standard library only. After it: tools/bake_sectors.py and bake_city.gd (the prebuilt
city), then tools/bake_ao.py and tools/bake_lights.py are not needed (no building or lamp changes).
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, ".."))
sys.path.insert(0, HERE)

KEY = "lim_bridge"
VERSION = 1
# The footbridge's ends (OSM way 747906795 projected): under LIM's south gallery, and where it meets
# the raised gallery by Oxford Tower.
NORTH = (-1357.6, 750.2)
SOUTH = (-1338.7, 805.5)
FIND = 3.0               # a piece's end this near NORTH and SOUTH is the footbridge
# The walk's level, absolute metres: 5.7 m over the car park at LIM's wall (the podium's gallery band
# is 4.6-7.6 m up), 5.5 m over Nowogrodzka, 5 m over the gallery's north end (OSM: level 2 for both,
# the bridge's box 5-6 m, the gallery's 3-4 m over a ground that rises 0.7 m to the south).
WALK = 20.1
HALF = 4.2               # the covered walkway's half width (OSM area 226317106: about 8.5 m)
# The gallery's middle line (OSM area 316959543: 9-14 m wide along Oxford Tower's east side), from the
# footbridge's south end to the retaining wall at its south end.
GALLERY = [SOUTH, (-1330.6, 829.0), (-1321.0, 857.0), (-1305.5, 904.0)]
GALLERY_HALF = 4.5
COLUMN_STEP = 10.5       # columns every this many metres along the deck (Street View: about 10-12 m)
COLUMN = 0.75            # a column's side (the photos: round columns about 0.7-0.8 m across)
COLUMN_IN = 1.1          # the pair stands this far in from the deck's edges
COLUMN_CLEAR = 0.8       # and this far off a road's or car park aisle's drawn edge
SLAB = 1.3               # map_builder.gd draws a deck's slab this deep: the columns stop under it
# OSM's two flights up to the gallery (ways 1497439961 and 1497439951, joined by 1497439952) as one.
STAIR_OLD = [((-1355.7, 813.2), (-1351.4, 811.7)), ((-1349.2, 810.9), (-1344.1, 809.2))]
STAIR_FOOT = (-1356.6, 813.5)
STAIR_DIR = (0.946, -0.324)  # up the flight (east-north-east, as OSM draws it)
STAIR_RISER = 0.16
# Ground footways that are really on the gallery or the footbridge's landing (OSM 226317103,
# 1497439953): their first point, to find them.
ON_DECK = [(-1338.7, 805.5), (-1344.1, 809.2), (-1338.1, 807.1)]
# The car parks (OSM ways 973355138 LIM's, 1122957367 and 28252460 Oxford Tower's).
LOTS = [
    [(-1402.0, 763.0), (-1405.0, 764.0), (-1408.0, 765.0), (-1411.0, 767.0), (-1416.0, 778.0), (-1412.0, 779.0),
     (-1409.0, 781.0), (-1407.0, 778.0), (-1403.0, 779.0), (-1328.0, 752.0), (-1326.0, 752.0), (-1323.0, 755.0),
     (-1320.0, 756.0), (-1318.0, 756.0), (-1316.0, 755.0), (-1311.0, 753.0), (-1313.0, 746.0), (-1315.0, 740.0),
     (-1318.0, 741.0), (-1320.0, 735.0)],
    [(-1348.0, 800.0), (-1352.0, 787.0), (-1411.0, 807.0), (-1406.0, 820.0)],
    [(-1405.0, 822.0), (-1400.0, 836.0), (-1355.0, 820.0), (-1358.0, 812.0), (-1346.0, 807.0), (-1347.0, 802.0)],
]
BOX = (-1430.0, 725.0, -1285.0, 915.0)   # the site (x0, z0, x1, z1)


def _pairs(flat):
    return [(flat[i], flat[i + 1]) for i in range(0, len(flat) - 1, 2)]


def _flat(pts, nd=2):
    out = []
    for p in pts:
        out.extend(round(v, nd) for v in p)
    return out


def _near(a, b, r):
    return math.hypot(a[0] - b[0], a[1] - b[1]) < r


def _cum(pts):
    c = [0.0]
    for a, b in zip(pts, pts[1:]):
        c.append(c[-1] + math.hypot(b[0] - a[0], b[1] - a[1]))
    return c


def _resample(pts, step):
    """The polyline with a point at least every `step` m (the deck draws per segment)."""
    out = [pts[0]]
    for a, b in zip(pts, pts[1:]):
        ln = math.hypot(b[0] - a[0], b[1] - a[1])
        n = max(1, int(math.ceil(ln / step)))
        for k in range(1, n + 1):
            out.append((a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n))
    return out


def _at(pts, cum, s):
    for k in range(len(pts) - 1):
        if s <= cum[k + 1] or k == len(pts) - 2:
            ln = max(cum[k + 1] - cum[k], 1e-6)
            u = min(max((s - cum[k]) / ln, 0.0), 1.0)
            a, b = pts[k], pts[k + 1]
            return (a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u), ((b[0] - a[0]) / ln, (b[1] - a[1]) / ln)
    raise ValueError("empty line")


def _seg_dist(p, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    ln = dx * dx + dz * dz
    u = 0.0 if ln == 0 else min(max(((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / ln, 0.0), 1.0)
    return math.hypot(p[0] - a[0] - dx * u, p[1] - a[1] - dz * u)


def _line_dist(p, pts):
    return min(_seg_dist(p, a, b) for a, b in zip(pts, pts[1:]))


def _in_box(p):
    return BOX[0] <= p[0] <= BOX[2] and BOX[1] <= p[1] <= BOX[3]


def _terrain(map_dir):
    path = os.path.join(map_dir, "terrain.json")
    if not os.path.exists(path):
        return None
    from bake_roads import Terrain
    return Terrain(path).h


def _footbridge(out):
    """The index of the footbridge's deck piece (-1: none)."""
    for i, pc in enumerate(out.get("decks", {}).get("pieces", [])):
        if pc.get("k") != "path":
            continue
        if pc.get("lb") == 1:
            return i
        q = _pairs(pc["p"])
        if (_near(q[0], NORTH, FIND) and _near(q[-1], SOUTH, FIND)) or (_near(q[0], SOUTH, FIND) and _near(q[-1], NORTH, FIND)):
            return i
    return -1


def _roads_near(out):
    """(polyline, half width) of every drawn road in the site: the columns keep off them."""
    res = []
    for r in out.get("roads", []):
        q = _pairs(r["p"])
        if any(_in_box(p) for p in q):
            res.append((q, float(r.get("w", 3.0)) * 0.5))
    return res


def _piece(line, g, half):
    return {"p": _flat(line), "h": [WALK] * len(line), "l": half, "r": half, "g": g, "k": "path",
            "o": [3] * len(line), "lb": 1}


def _columns(line, half, roads, terrain, prev):
    cum = _cum(line)
    cols = []
    s = 2.0
    while s < cum[-1] - 1.0:
        c, d = _at(line, cum, s)
        right = (-d[1], d[0])
        for side in (-1.0, 1.0):
            off = half - COLUMN_IN
            p = (c[0] + right[0] * off * side, c[1] + right[1] * off * side)
            if any(_line_dist(p, q) < w + COLUMN_CLEAR + COLUMN * 0.5 for q, w in roads):
                continue
            key = (round(p[0], 2), round(p[1], 2))
            if terrain:
                foot = terrain(*p) - 0.5
            elif key in prev:
                foot = prev[key]  # no terrain.json: keep the foot an earlier run measured
            else:
                foot = None  # no terrain and nothing measured: apply() skips, never guesses
            cols.append({"c": [round(p[0], 2), round(p[1], 2)], "d": [round(d[0], 4), round(d[1], 4)],
                         "s": [COLUMN, COLUMN], "y": [None if foot is None else round(foot, 2), round(WALK - SLAB, 2)],
                         "k": "pier", "lb": 1})
        s += COLUMN_STEP
    return cols


def _stair(terrain, prev_n=0):
    """The one flight up to the gallery: from STAIR_FOOT along STAIR_DIR to GALLERY_HALF - 0.6 m in
    from the gallery's middle line (on the deck), its step count from the climb."""
    gl = _resample(GALLERY, 2.0)
    s = 0.0
    top = STAIR_FOOT
    while s < 30.0:
        p = (STAIR_FOOT[0] + STAIR_DIR[0] * s, STAIR_FOOT[1] + STAIR_DIR[1] * s)
        if _line_dist(p, gl) <= GALLERY_HALF - 0.6:
            top = p
            break
        s += 0.1
    if terrain:
        n = max(3, int(round((WALK - terrain(*STAIR_FOOT)) / STAIR_RISER)))
    else:
        n = prev_n  # no terrain.json: keep the earlier count (0: nothing measured, apply() skips)
    return {"p": [round(STAIR_FOOT[0], 2), round(STAIR_FOOT[1], 2), round(top[0], 2), round(top[1], 2)],
            "n": n, "up": 1, "hr": 3, "sf": "stone", "w": 2.6, "br": 1, "lb": 1}


def _is_old_stair(st):
    q = _pairs(st["p"])
    return len(q) == 2 and any((_near(q[0], a, 0.6) and _near(q[1], b, 0.6)) or (_near(q[0], b, 0.6) and _near(q[1], a, 0.6))
                              for a, b in STAIR_OLD)


def apply(out, map_dir, dry=False):
    decks = out.get("decks", {})
    i = _footbridge(out)
    if i < 0:
        return "no footbridge between LIM and Oxford Tower on this map"
    pieces = decks["pieces"]
    g = int(pieces[i].get("g", -1))
    terrain = _terrain(map_dir)
    bridge = _resample([NORTH, SOUTH], 3.0)
    gallery = _resample(GALLERY, 3.0)
    new_bridge = _piece(bridge, g, HALF)
    new_gallery = _piece(gallery, g, GALLERY_HALF)
    new_gallery["lb"] = 2
    roads = _roads_near(out)
    # Without terrain.json (CI's quick group has no map pack) the heights an earlier run measured
    # are kept, so the pass stays a fixed point everywhere (check_post_passes).
    prev = {(round(p["c"][0], 2), round(p["c"][1], 2)): p["y"][0] for p in decks.get("piers", []) if p.get("lb")}
    prev_n = next((int(st["n"]) for st in out.get("steps", []) if st.get("lb")), 0)
    cols = _columns(bridge, HALF, roads, terrain, prev) + _columns(gallery, GALLERY_HALF, roads, terrain, prev)
    stair = _stair(terrain, prev_n)
    lots = [{"k": "parking", "p": _flat(l, 1), "lb": 1} for l in LOTS]
    if not terrain and (stair["n"] == 0 or any(c["y"][0] is None for c in cols)):
        # A first run with no terrain.json has no measured heights to keep: skip loudly rather
        # than write made-up column feet and a made-up stair count (audit, 2026-12-03).
        return "SKIPPED: no terrain.json and no heights measured by an earlier run (run tools/setup_map.sh, then bake again)"
    if dry:
        return "would set group %d: the footbridge level at %.1f m, the gallery (%.0f m), %d columns, stairs of %d steps, %d car parks" % (
            g, WALK, _cum(gallery)[-1], len(cols), stair["n"], len(lots))
    # Idempotent: drop what an earlier run put down, then put it down again.
    pieces[:] = [pc for k, pc in enumerate(pieces) if k != i and not pc.get("lb")]
    pieces.extend([new_bridge, new_gallery])
    corridor = bridge + gallery
    decks["piers"] = [p for p in decks.get("piers", []) if not p.get("lb")
                      and _line_dist(tuple(p["c"]), corridor) > GALLERY_HALF + 1.0] + cols
    steps = out.get("steps", [])
    steps[:] = [st for st in steps if not st.get("lb") and not _is_old_stair(st)]
    steps.append(stair)
    moved = 0
    for p in out.get("paths", []):
        q = _pairs(p["p"])
        if any(_near(q[0], a, 0.6) for a in ON_DECK) and _line_dist(q[-1], corridor) < GALLERY_HALF:
            p["dk"] = g
            moved += 1
    surf = out.setdefault("surfaces", [])
    # Back in their old place, not at the end: another pass that adds its own surfaces after this one
    # (tools/varso_lot.py) keeps its place too, so both stay fixed points (tools/check_post_passes.py).
    at = next((i for i, s in enumerate(surf) if s.get("lb")), None)
    surf[:] = [s for s in surf if not s.get("lb")]
    at = len(surf) if at is None else min(at, len(surf))
    surf[at:at] = lots
    out[KEY] = {"v": VERSION, "g": g, "walk": WALK, "half": HALF, "gallery_half": GALLERY_HALF,
                "line": _flat(bridge), "gallery": _flat(gallery), "columns": len(cols), "steps": stair["n"]}
    return "group %d: the footbridge level at %.1f m (%.1f m wide), the gallery %.0f m, %d columns, stairs of %d steps, %d footways on the deck, %d car parks" % (
        g, WALK, HALF * 2, _cum(gallery)[-1], len(cols), stair["n"], moved, len(lots))


def check(out, map_dir=None):
    st = out.get(KEY, {})
    if st.get("v") != VERSION:
        return False, "not applied (python3 -I tools/lim_bridge.py)"
    g = int(st["g"])
    mine = [pc for pc in out.get("decks", {}).get("pieces", []) if pc.get("lb")]
    if sorted(pc["lb"] for pc in mine) != [1, 2]:
        return False, "the footbridge and the gallery: %d pieces, not 2" % len(mine)
    # The regression (F, 2026-12-03): the footbridge was pinned to the ground at both ends, a hump.
    for pc in mine:
        if int(pc["g"]) != g or any(abs(h - WALK) > 0.05 for h in pc["h"]):
            return False, "a piece of the footbridge is not level at %.1f m (pinned to the ground again?)" % WALK
        if min(pc["l"], pc["r"]) < HALF - 0.05:
            return False, "a piece of the footbridge is %.1f m wide, not %.1f" % (pc["l"] + pc["r"], HALF * 2)
    stray = [pc for pc in out["decks"]["pieces"] if pc.get("k") == "path" and not pc.get("lb")
             and any(_near(p, e, FIND) for p in (_pairs(pc["p"])[0], _pairs(pc["p"])[-1]) for e in (NORTH, SOUTH))]
    if stray:
        return False, "%d bake footbridge pieces at the LIM bridge's ends again" % len(stray)
    terrain = _terrain(map_dir) if map_dir else None
    if terrain:
        low = min(WALK - terrain(*p) for pc in mine for p in _pairs(pc["p"]))
        if low < 3.5:
            return False, "the deck stands only %.1f m over the ground" % low
        for r in out.get("roads", []):
            if r.get("bridge") or r.get("k") == "service":
                continue
            for p in _pairs(r["p"]):
                if _line_dist(p, _pairs(mine[0]["p"])) < 1.0 and WALK - SLAB - terrain(*p) < 4.0:
                    return False, "%s has %.1f m under the footbridge" % (r.get("name") or "a road", WALK - SLAB - terrain(*p))
    cols = [p for p in out["decks"].get("piers", []) if p.get("lb")]
    if len(cols) < 8:
        return False, "%d columns under the footbridge and the gallery" % len(cols)
    lines = [(q, float(r.get("w", 3.0)) * 0.5) for r in out.get("roads", []) for q in [_pairs(r["p"])] if any(_in_box(p) for p in q)]
    bad = [c for c in cols if any(_line_dist(tuple(c["c"]), q) < w for q, w in lines)]
    if bad:
        return False, "%d columns stand in a carriageway or an aisle" % len(bad)
    stairs = [s for s in out.get("steps", []) if s.get("lb")]
    if len(stairs) != 1 or any(_is_old_stair(s) for s in out.get("steps", [])):
        return False, "the stairs up to the gallery are not the one flight"
    lots = [s for s in out.get("surfaces", []) if s.get("lb")]
    if len(lots) != len(LOTS) or any(s.get("k") != "parking" for s in lots):
        return False, "%d car parks surfaced, not %d" % (len(lots), len(LOTS))
    # The regression (CI, 2026-12-03): without terrain.json a re-run moved the columns' feet and the
    # stair count, so check_post_passes drifted in the quick group. A run with no terrain is a no-op.
    import copy, tempfile
    again = copy.deepcopy(out)
    with tempfile.TemporaryDirectory() as empty:
        apply(again, empty)
    if again != out:
        return False, "a re-run without terrain.json changes the map (heights not kept)"
    return True, "the LIM - Oxford Tower footbridge and gallery level at %.1f m, %d columns, stairs of %d steps, %d car parks%s" % (
        WALK, len(cols), stairs[0]["n"], len(lots),
        "" if terrain else " (the heights over the ground and Nowogrodzka skipped: no terrain.json, the map pack)")


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    map_dir = os.path.abspath(args[0] if args else os.path.join(ROOT, "game", "map"))
    path = os.path.join(map_dir, "centrum.json")
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        ok, msg = check(out, map_dir)
        print("%s: %s" % (KEY, msg))
        return 0 if ok else 1
    msg = apply(out, map_dir, dry="--dry" in argv)
    print("%s: %s" % (KEY, msg))
    if "--dry" not in argv and not msg.startswith(("no footbridge", "SKIPPED")):
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
