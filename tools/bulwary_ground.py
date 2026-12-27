#!/usr/bin/env python3
"""The ground of the left bank's Vistula boulevards from Most Śląsko-Dąbrowski to Most Świętokrzyski and
from the railway bridge to Most Poniatowskiego: striped slab plazas, field-stone strips, grey asphalt paths.

    python3 -I tools/bulwary_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/bulwary_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

F, 2026-12-26: "not only the houses but the yards and everything between them, the roads". OpenStreetMap maps
the walls, stairs and paths of the boulevards well and nothing of the ground between them, so bare grey ran from
the street to the water. Evidence: street panoramas of June 2024, June and August 2026 (local refs only).

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool for a baked
map), every added item tagged TAG so a second run first takes out its own:
- `areas`: the slabs, field stones and setts by the kiosks and the science centre, the pale yard by Most
  Poniatowskiego. They go in before the mapped areas, so a mapped lawn or bed stays on top;
- `surfaces`: field stones by Podzamcze and the plazas' dark and pale bands, square to the river, over the slabs;
- `paths`: the cycle path is plain grey asphalt (`tone`) and as wide as the real one (`w`); walks that
  only cross a plaza's slabs are kept for the people and not drawn (`hide`).
The levels, walls, stairs and rows are map_builder.gd SUNKEN and the sites `bulwar_stone_*`. The stretch between
(the Syrenka) is tools/bulwar_syrenka_ground.py's, the splash place tools/heli_reel_ground.py's.
Standard library only, idempotent. Then bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "bulwary_ground"
VERSION = 1
TAG = "bw"

PALE = "#c6c3bb"      # the boulevard's slabs (as the Syrenka's plaza)
DARK = "#8f9193"      # the bands' darker slabs
STONES = "#a6968a"    # rounded field stones, pinkish beige
SETTS = "#97918a"     # small granite setts by the science centre
ASPHALT = "#66676a"   # the cycle path, as the lane of tools/heli_reel_ground.py
YARD = "#bdb7aa"      # rolled gravel and concrete by Most Poniatowskiego

# Frames along the bank: origin and bearing of u (upstream); v runs inland from the origin. Metres.
FRAMES = {"A": ((-300.0, -1575.0), 136.0), "B": ((0.0, -1265.0), 130.0), "C": ((265.0, -1041.0), 134.5), "E": ((797.0, -455.0), 146.0)}

# [frame, tone, ring (u, v)]: the wide base, under every mapped area.
BASES = [
    # The bar pavilion's terrace, the kiosks' row and the white pavilion's foot.
    ("B", STONES, [(199.8, 17.5), (282.0, 18.4), (357.0, 20.6), (352.0, 28.4), (277.0, 31.8), (256.0, 32.8), (199.8, 31.2)]),
    ("B", PALE, [(199.8, 12.4), (282.0, 13.2), (283.5, 15.7), (354.5, 15.9), (356.5, 16.0), (354.0, 22.6), (282.0, 20.6), (199.8, 20.4)]),
    # By the science centre and along the long steps: setts between the promenade and the lane. The promenade, the low
    # walk and the quay are the sites' own slabs (`bulwar_kopernik`, `schodki_wisla`): a base here would hang down
    # their walls.
    ("C", SETTS, [(81.7, 15.0), (107.0, 13.0), (158.3, 13.0), (158.3, 7.2), (243.0, 8.4), (300.0, 9.0), (346.0, 10.4), (331.5, 23.4), (164.0, 23.0),
                  (114.0, 22.4), (74.4, 22.6), (76.0, 15.4)]),
    # The yard by Most Poniatowskiego, between the lane and the green slope.
    ("E", YARD, [(188.0, 25.0), (209.0, 22.0), (240.5, 21.0), (258.0, 26.0), (290.0, 24.0), (322.0, 22.4), (322.0, 27.4), (281.0, 25.4),
                 (262.0, 34.6), (244.0, 34.2), (196.0, 32.4)]),
]
# [frame, ring (u, v)]: field stones round the cycle path and behind the bars by Podzamcze, between the plazas. They
# lie over the promenade's slabs, which the sites `bulwar_stone_*` draw to the quay wall's edge: slabs drawn here as
# well would hang down the wall in teeth, because the ground under them is a 10 m grid.
STONE_STRIPS = [
    ("A", [(-30.0, 3.0), (66.0, 15.0), (66.0, 22.0), (12.0, 13.5), (-30.0, 7.0)]),
    ("A", [(96.5, 24.0), (104.0, 23.2), (240.0, 27.4), (240.0, 32.6), (196.0, 30.6), (112.0, 28.0), (105.0, 26.2), (96.5, 26.0)]),
    ("A", [(152.4, 16.0), (158.6, 16.2), (158.6, 24.6), (152.4, 24.4)]),
    ("A", [(184.6, 16.4), (193.0, 16.8), (193.0, 25.6), (184.6, 25.2)]),
    ("A", [(292.0, 27.6), (386.0, 24.6), (386.0, 27.8), (300.0, 32.2), (292.0, 32.4)]),
]
# [frame, first u, last u, river side (v at first, v at last), inland side, bands]: a plaza's bands run square to
# the river; [start, end, tone] in metres from the first u. The rhythm is read off the street photos by eye.
PLAZAS = [
    ("A", 66.0, 96.0, (5.5, 9.0), (24.0, 25.5), [(2.5, 5.0), (8.0, 9.2), (11.5, 16.0), (18.0, 19.0), (22.0, 24.8), (27.0, 28.2)]),
    ("A", 240.0, 292.0, (12.8, 11.0), (32.6, 34.2), [(3.0, 6.4), (9.0, 10.2), (13.0, 14.4), (17.0, 22.5), (25.0, 26.2), (29.0, 32.4), (35.0, 36.0),
                                                      (39.0, 43.6), (46.0, 47.2)]),
    ("A", 386.0, 428.0, (9.0, 6.0), (26.0, 17.0), [(2.0, 4.6), (7.0, 8.0), (10.5, 14.5), (17.0, 18.2), (21.0, 24.4), (27.0, 28.0), (31.0, 35.0), (37.5, 38.6)]),
]
# Ways by a point each end passes, [frame, a, b, reach]: grey asphalt, and the width as built (0: keep the map's).
GREY_PATHS = [("A", (155.2, 27.3), (360.9, 27.5), 3.6), ("B", (6.6, 23.8), (69.6, 25.9), 3.2), ("A", (-34.9, 17.0), (-86.4, 8.2), 3.6),
              ("E", (280.6, 26.8), (207.5, 29.7), 0.0), ("E", (280.6, 26.8), (303.5, 28.9), 0.0)]
# Walks that only cross slabs: kept, not drawn. [frame, a point it passes, another].
HIDDEN = [("A", (15.1, 7.9), (240.6, 15.2)), ("A", (266.4, 30.2), (269.9, 8.3)), ("A", (256.6, 15.1), (255.0, 36.8)), ("A", (84.9, 22.5), (83.9, 6.2)),
          ("A", (76.6, 11.3), (68.4, 6.2)), ("A", (-18.8, 2.9), (15.1, 7.9)), ("A", (68.4, 6.2), (-6.6, -1.5)), ("A", (257.4, 9.2), (267.0, 7.9)),
          ("B", (-16.5, 20.1), (-14.3, 11.2)), ("C", (82.4, 3.1), (12.1, 6.0))]
# Corners of a mapped plaza pulled back from a wall's edge, where the site's own slab lies on top of it: at the edge
# the plaza hung down the wall. [frame, mapped corner, corner as laid].
PULLED = [("C", (12.9, 7.0), (11.4, 11.2)), ("C", (81.1, 4.2), (79.4, 8.6))]
NEAR = 1.2


def axes(name):
    o, bearing = FRAMES[name]
    b = math.radians(bearing)
    a = (math.sin(b), -math.cos(b))
    return o, a, (-a[1], a[0])


def world(name, u, v):
    o, a, n = axes(name)
    return (round(o[0] + a[0] * u + n[0] * v, 2), round(o[1] + a[1] * u + n[1] * v, 2))


def flat(name, ring):
    return [c for q in ring for c in world(name, *q)]


def _pairs(p):
    return [(p[i], p[i + 1]) for i in range(0, len(p) - 1, 2)]


def _way(items, name, a, b):
    """The one way that passes both points."""
    ends = (world(name, *a), world(name, *b))
    return [r for r in items if all(any(math.dist(q, e) < NEAR for q in _pairs(r["p"])) for e in ends)]


def bases():
    return [{"k": "plaza", "p": flat(name, ring), "tone": tone, TAG: 1} for name, tone, ring in BASES]


def bands():
    """The field stones, then every plaza as pale and dark pieces side by side, none over another."""
    out = [{"k": "granite", "p": flat(name, ring), "tone": STONES, TAG: 1} for name, ring in STONE_STRIPS]
    for name, u0, u1, river, land, dark in PLAZAS:
        def quad(s, e, tone):
            t0, t1 = (s / (u1 - u0), e / (u1 - u0))
            ring = [(u0 + s, river[0] + (river[1] - river[0]) * t0), (u0 + e, river[0] + (river[1] - river[0]) * t1),
                    (u0 + e, land[0] + (land[1] - land[0]) * t1), (u0 + s, land[0] + (land[1] - land[0]) * t0)]
            return {"k": "granite", "p": flat(name, ring), "tone": tone, TAG: 1}
        at = 0.0
        for s, e in dark:
            out += [quad(at, s, PALE), quad(s, e, DARK)]
            at = e
        out.append(quad(at, u1 - u0, PALE))
    return out


def _corners(out):
    """[(area, index of its corner, corner as laid)]; a corner already pulled back is found as well."""
    found = []
    for name, old, new in PULLED:
        ends = (world(name, *old), world(name, *new))
        rows = [(r, i) for r in out["areas"] if r.get("k") == "plaza" and not r.get(TAG)
                for i, q in enumerate(_pairs(r["p"])) if any(math.dist(q, e) < 0.3 for e in ends)]
        found.append((rows, ends[1]))
    return found


def _present(out):
    return bool(_way(out.get("paths", []), *GREY_PATHS[0][:3]))


def _greys(out):
    """[(way, width)] of the asphalt paths; a missing one is an error."""
    found = []
    for name, a, b, w in GREY_PATHS:
        rows = [r for r in _way(out.get("paths", []), name, a, b) if r.get("k") == "cycle"]
        found.append((name, a, rows, w))
    return found


def _hidden(out):
    return [(name, a, [r for r in _way(out.get("paths", []), name, a, b) if r.get("k") == "foot"]) for name, a, b in HIDDEN]


def apply(out):
    """Lays the ground; returns a one-line summary. A map without the place is left as it is."""
    if not _present(out):
        return "bulwary_ground: the place is not in this map, nothing done"
    for name, a, rows, *_ in _greys(out) + _hidden(out):
        if len(rows) != 1:
            raise ValueError(f"bulwary_ground: {len(rows)} ways at {name} {a}, one expected")
    out["areas"] = bases() + [r for r in out["areas"] if not r.get(TAG)]
    # Before Saska Kępa's rows: saska_ground lays its own again at the end of the list, so rows behind them would move.
    rest = [r for r in out.get("surfaces", []) if not r.get(TAG)]
    at = next((i for i, r in enumerate(rest) if r.get("saska")), len(rest))
    out["surfaces"] = rest[:at] + bands() + rest[at:]
    for _, _, rows, w in _greys(out):
        rows[0]["tone"] = ASPHALT
        if w:
            rows[0]["w"] = w
    for _, _, rows in _hidden(out):
        rows[0]["hide"] = 1
    for rows, new in _corners(out):
        if len(rows) != 1:
            raise ValueError(f"bulwary_ground: {len(rows)} plaza corners at {new}, one expected")
        area, i = rows[0]
        area["p"][2 * i:2 * i + 2] = new
    out[STAMP] = VERSION
    return f"bulwary_ground: {len(BASES)} slab and stone grounds, {len(bands())} stone strips and plaza bands, {len(GREY_PATHS)} grey cycle paths, {len(HIDDEN)} walks not drawn"


def check(out):
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if [r for r in out["areas"] if r.get(TAG)] != bases():
        return "the slabs or field stones are not this pass's"
    if [r for r in out["surfaces"] if r.get(TAG)] != bands():
        return "the plazas' bands are not this pass's"
    if any(len(rows) != 1 or rows[0].get("tone") != ASPHALT or (w and rows[0]["w"] != w) for _, _, rows, w in _greys(out)):
        return "a cycle path lost its grey asphalt"
    if any(len(rows) != 1 or rows[0].get("hide") != 1 for _, _, rows in _hidden(out)):
        return "a walk is drawn over a plaza's slabs"
    if any(len(rows) != 1 or math.dist(_pairs(rows[0][0]["p"])[rows[0][1]], new) > 0.02 for rows, new in _corners(out)):
        return "the science centre's plaza hangs over its wall"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        problem = check(out)
        print("bulwary_ground: " + (problem or "OK"))
        return 1 if problem else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
