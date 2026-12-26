#!/usr/bin/env python3
"""The ground round Stadion Narodowy and the west towers of Most Poniatowskiego, as the real place
has it (F, 2026-12-26: the squares plan, place 6; docs/landmarks/specs/stadium.md, poniatowski.md).

    python3 -I tools/narodowy_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/narodowy_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence (GUGiK orthophoto, Google 3D Tiles and Street View 2026; local refs only): the yard west of
the stadium is a go-kart track, dark asphalt with red and white kerbs, not a grey field; the slip
road's loops by the west towers are lawns full of trees; and the banks under the stadium's
promenade are plain mown grass, not the emerald OpenStreetMap paints their building parts; the
promenade itself is grey asphalt.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool for
a baked map), every item tagged TAG so a second run first takes out its own:
- the kart track: the plot's asphalt and both kerbs of a lap of our own design in the real plot;
- LAWNS and TREES in the loops and by the east towers, before the last passes' own trees (TREES_KEY);
- the green building parts of the stadium in the lawns' own tone, the promenade in RING_TONE.
- the podium's edge as a low wall, not nets.
bake_ao.py's `open_terraces` belongs to it: without a fresh ao.bin the promenade stays in the dark
(`--check` samples it).
Standard library only, deterministic. Then run bake_ao.py, bake_lots.py, bake_sectors.py, bake_city.gd.
"""
import json
import math
import os
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "narodowy_ground"
VERSION = 1
TAG = "narodowy"
TREES_KEY = "narodowy_trees"

STADIUM = (1480.5, -605.1)
RING_R = 156.0   # a circle on the promenade, outside the skin

# --- the kart track ---------------------------------------------------------------------------------
PLOT = [1276.7, -764.5, 1314.1, -731.2, 1281.6, -687.1, 1271.8, -673.1, 1238.0, -699.2, 1245.0, -708.0,
        1237.9, -715.5]
ASPHALT = "#4d5156"
PLOT_AT = (1276.7, -764.5)
PLOT_U = (-0.621, 0.784)   # down the plot's long side
PLOT_V = (0.784, 0.621)
# The lap's centre line in the plot's own metres, closed.
LAP = [(7, 7), (34, 7), (55, 9), (55, 20), (40, 19), (37, 27), (54, 32), (54, 40), (30, 40), (23, 31),
       (27, 18), (17, 16), (15, 28), (17, 39), (7, 38)]
TRACK_W = 6.0
KERB_W = 0.8
KERB_DASH = 2.4            # a red block, then a white one as long
KERB_WHITE, KERB_RED = "#eceae4", "#c8322e"

# --- the lawns in the slip road's loops ---------------------------------------------------------------
LAWN_TONE = "#83ae52"
LAWNS = [
    [866.6, -172.0, 874.0, -180.0, 887.6, -181.8, 910.0, -176.4, 917.6, -171.0, 919.4, -160.6, 917.8, -152.0,
     914.0, -150.4, 907.0, -153.8, 895.6, -157.6, 887.0, -161.0, 877.2, -164.8],
    [862.6, -165.6, 873.2, -159.4, 872.4, -147.0, 859.4, -141.6, 851.8, -139.4, 847.4, -132.4, 845.4, -134.6,
     845.2, -140.6, 847.4, -147.6],
    [1410.0, -348.8, 1431.0, -353.8, 1433.4, -343.8, 1429.2, -333.2, 1417.2, -329.4, 1412.6, -326.2, 1402.6, -323.4,
     1398.0, -336.4, 1403.0, -345.4],
    [1441.6, -287.2, 1445.6, -290.2, 1442.0, -277.4, 1434.6, -276.8, 1434.6, -282.6],
]
# [x, z, height, crown radius, crown base, kind (1 = conifer)]
TREES = [
    [877.0, -174.0, 11.5, 3.9, 3.0, 0], [884.5, -177.0, 12.8, 4.3, 3.4, 0], [893.0, -174.5, 13.5, 4.6, 3.6, 0],
    [902.0, -172.0, 12.2, 4.2, 3.2, 0], [909.5, -168.5, 13.8, 4.7, 3.7, 0], [887.5, -168.0, 10.8, 3.7, 2.8, 0],
    [898.0, -164.5, 11.6, 4.0, 3.0, 0], [908.0, -159.5, 12.4, 4.2, 3.3, 0], [913.5, -163.5, 10.2, 3.5, 2.6, 0],
    [863.5, -159.0, 12.0, 4.1, 3.2, 0], [856.0, -150.0, 11.0, 3.8, 2.9, 0], [866.0, -150.5, 12.6, 4.3, 3.4, 0],
    [849.5, -142.0, 9.6, 3.3, 2.5, 0],
    [1408.5, -341.5, 11.8, 4.0, 3.1, 0], [1418.5, -345.5, 12.6, 4.3, 3.4, 0], [1426.0, -340.0, 11.2, 3.8, 2.9, 0],
    [1412.0, -333.5, 10.4, 3.5, 2.7, 0],
]

# The podium's edge: OpenStreetMap has it as sixteen 6.2 m fences, which the bake read as ball-stop nets.
# Street View 2026 shows a low pale kerb wall.
EDGE_REACH = 200.0
EDGE_H = 0.9

# The promenade round the bowl is grey asphalt; its stairs and the gates' forecourts stay pale stone.
RING_TONE = "#97989b"

# The stadium's green building parts, as OpenStreetMap colours them.
OSM_GREEN = "#009933"


def _here(out):
    return any(b.get("kind") == "stadium" and math.dist(b["p"][:2], STADIUM) < 320.0 for b in out.get("buildings", []))


def _strip(items):
    return [x for x in items if x.get(TAG) != 1]


def lap_line(step=0.6):
    """The lap as a closed smooth line (Catmull-Rom through LAP), a point about every `step` metres."""
    pts, n = [], len(LAP)
    for i in range(n):
        a, b, c, d = (LAP[(i + k - 1) % n] for k in range(4))
        parts = max(2, int(math.dist(b, c) / step))
        for j in range(parts):
            t = j / parts
            pts.append(tuple(0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t
                                    + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    return pts


def _world(p):
    return (round(PLOT_AT[0] + PLOT_U[0] * p[0] + PLOT_V[0] * p[1], 2),
            round(PLOT_AT[1] + PLOT_U[1] * p[0] + PLOT_V[1] * p[1], 2))


def kerbs():
    """The kerbs' blocks, red and white in turn: [tone, flat ring]. Both edges of the track."""
    line, out = lap_line(), []
    n = len(line)
    normal = []
    for i in range(n):
        a, b = line[i - 1], line[(i + 1) % n]
        size = math.dist(a, b)
        normal.append(((b[1] - a[1]) / size, (a[0] - b[0]) / size))
    for side in (-1.0, 1.0):
        rims = [[(line[i][0] + normal[i][0] * side * r, line[i][1] + normal[i][1] * side * r) for i in range(n)]
                for r in (TRACK_W * 0.5, TRACK_W * 0.5 + KERB_W)]
        start, run, red = 0, 0.0, True
        for i in range(1, n + 1):
            run += math.dist(rims[1][i - 1], rims[1][i % n])
            if run < KERB_DASH and i < n:
                continue
            near = [rims[0][k % n] for k in range(start, i + 1)]
            far = [rims[1][k % n] for k in range(start, i + 1)]
            # A bend's middle points keep the block's curve; the ends are enough on a straight.
            keep = [near[0], near[-1], far[-1], far[0]]
            out.append([KERB_RED if red else KERB_WHITE, [v for p in keep for v in _world(p)]])
            start, run, red = i, 0.0, not red
    return out


def _track():
    items = [{"k": "parking", "p": list(PLOT), "tone": ASPHALT, TAG: 1}]
    return items + [{"k": "granite", "p": ring, "tone": tone, TAG: 1} for tone, ring in kerbs()]


def _green_parts(out):
    for b in out.get("buildings", []):
        if b.get("rc") == OSM_GREEN and math.dist(b["p"][:2], STADIUM) < 260.0:
            yield b


def _ring(out):
    """The promenade: the plaza all round the bowl."""
    for a in out["areas"]:
        p = a["p"]
        if a["k"] == "plaza" and max(p[0::2]) - min(p[0::2]) > 280.0 and min(p[0::2]) < STADIUM[0] < max(p[0::2]) \
                and min(p[1::2]) < STADIUM[1] < max(p[1::2]):
            yield a


def _edge(out):
    for line in out.get("lines", []):
        if line.get("k") == "fence" and line.get("h") == 6.2 and math.dist(line["p"][:2], STADIUM) < EDGE_REACH \
                and line.get("ty") in ("ball_net", "low_wall"):
            yield line


def ao_check(path):
    """The promenade lies in the open: the buildings' shade (ao.bin's first channel) on a circle round
    the bowl. Before 2026-12-26 the podium's own outline shaded all of it (71 of 255)."""
    with open(path, "rb") as f:
        w, h, x0, z0, px = struct.unpack("<IIfff", f.read(20))
        data = f.read()
    got = []
    for k in range(72):
        i = int((STADIUM[0] + math.cos(k * math.pi / 36) * RING_R - x0) / px)
        j = int((STADIUM[1] + math.sin(k * math.pi / 36) * RING_R - z0) / px)
        if 0 <= i < w and 0 <= j < h:
            got.append(data[(j * w + i) * 2])
    got.sort()
    if got and got[len(got) // 2] < 200:
        return f"the promenade is shaded like the inside of a house ({got[len(got) // 2]} of 255): run tools/bake_ao.py"
    return None


def apply(out):
    """Puts this pass's ground in (its old items out first); returns a one-line summary. A map
    without the place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not _here(out):
        return "narodowy_ground: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return "narodowy_ground: already in place"
    from legia_ground import _remove_points
    track = _track()
    out["surfaces"] = _strip(out["surfaces"]) + track
    out["areas"] = _strip(out["areas"]) + [{"k": "grass", "p": list(p), "tone": LAWN_TONE, TAG: 1} for p in LAWNS]
    t, crowns = out.get("trees3d", []), out.get("trees3d_crown", [])
    if len(crowns) * 6 != len(t):
        raise ValueError("narodowy_ground: trees3d and trees3d_crown are out of step")
    t, gone = _remove_points(t, 6, out.get(TREES_KEY, []))
    for i in reversed(gone):
        del crowns[i]
    # powstancow_square and deska_ground take their trees out and put them back last on every run: this
    # pass's go before those, or the next run moves everyone's row numbers.
    last = {(round(x, 2), round(z, 2)) for key in ("powstancow_trees", "deska_trees") for x, z in out.get(key, [])}
    at = next((i // 6 for i in range(0, len(t), 6) if (round(t[i], 2), round(t[i + 1], 2)) in last), len(crowns))
    out["trees3d"] = t[:at * 6] + [v for row in TREES for v in row] + t[at * 6:]
    out["trees3d_crown"] = crowns[:at] + [100] * len(TREES) + crowns[at:]
    out[TREES_KEY] = [[r[0], r[1]] for r in TREES]
    greens = 0
    for b in _green_parts(out):
        b["rc"] = LAWN_TONE
        greens += 1
    for a in _ring(out):
        a["tone"] = RING_TONE
    edges = 0
    for line in _edge(out):
        line["ty"], line["tc"], line["hs"] = "low_wall", "context", EDGE_H
        edges += 1
    out[STAMP] = VERSION
    return (f"narodowy_ground: the kart track ({len(track) - 1} kerb blocks), {len(LAWNS)} lawns, "
            f"{len(TREES)} trees, {greens} bank parts in the lawns' tone, {edges} edge walls")


def check(out):
    if not _here(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for s in out["surfaces"] if s.get(TAG) == 1) != len(_track()):
        return "the kart track is missing, doubled or half there"
    if sum(1 for a in out["areas"] if a.get(TAG) == 1) != len(LAWNS):
        return "a lawn by the bridge's west towers is missing or doubled"
    t = out.get("trees3d", [])
    if len(out.get("trees3d_crown", [])) * 6 != len(t):
        return "trees3d and trees3d_crown are out of step"
    trees = {(round(t[i], 2), round(t[i + 1], 2)) for i in range(0, len(t) - 5, 6)}
    if any((r[0], r[1]) not in trees for r in TREES):
        return "a tree is missing"
    if any(True for _b in _green_parts(out)):
        return "a bank of the stadium is emerald again"
    if any(a.get("tone") != RING_TONE for a in _ring(out)):
        return "the promenade lost its asphalt"
    if any(line["ty"] != "low_wall" for line in _edge(out)):
        return "a net stands on the podium's edge again"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        shade = os.path.join(os.path.dirname(path), "ao.bin")
        err = check(out) or (ao_check(shade) if _here(out) and os.path.isfile(shade) else None)
        print("narodowy_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    sys.exit(main(sys.argv[1:]))
