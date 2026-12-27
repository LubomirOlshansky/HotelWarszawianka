#!/usr/bin/env python3
"""Plac Zamkowy's paving as it is: four fields instead of one beige floor (the reel frame of the square).

    python3 -I tools/plac_zamkowy_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/plac_zamkowy_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence (Google 3D Tiles through the reel's own camera, local refs only; docs/areas/plac_zamkowy.md):
the square before the houses is grey-brown setts, crossed by two lines of red brick that mark the old
walls and gate; round the column and down to Nowy Zjazd lie pale grey granite slabs; the forecourt of
St Anne's is reddish setts; Krakowskie Przedmieście's wide pavement by the arcade is tan slabs. The game drew all of it in the city's plain beige.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool for
a baked map), every item tagged TAG so a second run first takes out its own:
- FIELDS: the four fields and the two lines, as surfaces with a `tone`;
- the mapped walks take the tone of the field they cross (the first of FIELDS that holds a third of
  their points), so no beige lane lies across it.
Standard library only, deterministic. Then run bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "plac_zamkowy_ground"
VERSION = 1
TAG = "zamkowy"

SETTS = "#b3a698"
SLABS = "#c6c6c1"
RED_SETTS = "#b48a80"
TAN = "#cdbfa9"
BRICK = "#a5574a"
UPPER = [(-737.0, -1497.4), (-741.0, -1510.6), (-722.9, -1535.0), (-717.4, -1543.2), (-701.6, -1559.9), (-695.0, -1566.0),
         (-689.6, -1560.4), (-684.2, -1556.4), (-676.4, -1525.0), (-676.6, -1480.0), (-678.2, -1470.6), (-686.4, -1473.6),
         (-706.0, -1481.6), (-730.4, -1491.4)]
MIDDLE = [(-730.4, -1491.4), (-706.0, -1481.6), (-686.4, -1473.6), (-678.2, -1470.6), (-684.0, -1450.0), (-683.4, -1425.6),
          (-681.5, -1397.6), (-721.5, -1395.6), (-723.0, -1413.6), (-724.3, -1435.0), (-733.0, -1449.0), (-746.0, -1456.0),
          (-748.6, -1470.0)]
FORECOURT = [(-721.5, -1395.4), (-681.6, -1397.4), (-680.8, -1390.6), (-695.4, -1384.0), (-690.2, -1361.4), (-688.2, -1354.1),
             (-690.1, -1353.6), (-684.9, -1332.6), (-700.6, -1328.6), (-706.6, -1335.6), (-714.6, -1341.0), (-722.2, -1347.0),
             (-720.6, -1350.0), (-723.6, -1380.5)]
PAVEMENT = [(-699.6, -1320.6), (-683.4, -1325.0), (-680.2, -1313.0), (-672.0, -1284.0), (-665.0, -1259.0), (-661.6, -1246.6),
            (-677.6, -1242.0), (-684.6, -1259.0), (-690.0, -1280.0), (-699.4, -1317.0)]
FIELDS = [("setts", SETTS, UPPER), ("granite", SLABS, MIDDLE), ("setts", RED_SETTS, FORECOURT), ("granite", TAN, PAVEMENT)]
# The old walls' two lines: from, to, width.
LINES = [((-731.6, -1493.4), (-678.6, -1472.0), 0.9), ((-729.0, -1508.4), (-677.2, -1477.4), 0.9)]


def flat(pts):
    return [round(c, 2) for p in pts for c in p]


def strip(a, b, w):
    d = math.dist(a, b)
    n = (-(b[1] - a[1]) / d * w / 2, (b[0] - a[0]) / d * w / 2)
    return flat([(a[0] - n[0], a[1] - n[1]), (b[0] - n[0], b[1] - n[1]), (b[0] + n[0], b[1] + n[1]), (a[0] + n[0], a[1] + n[1])])


def inside(x, z, ring):
    hit = False
    j = len(ring) - 1
    for i, (ax, az) in enumerate(ring):
        bx, bz = ring[j]
        if (az > z) != (bz > z) and x < (bx - ax) * (z - az) / (bz - az) + ax:
            hit = not hit
        j = i
    return hit


def _present(out):
    """The place is in this map: the column's square, a mapped paving strip that starts at its west wall."""
    return any(s.get("k") == "paving" and math.dist(s["p"][:2], (-732.7, -1486.8)) < 1.5 for s in out.get("surfaces", []))


def _walks(out):
    """[path, the tone of the field it crosses]."""
    for p in out.get("paths", []):
        if p.get("k") != "foot":
            continue
        q = list(zip(p["p"][::2], p["p"][1::2]))
        for _kind, tone, ring in FIELDS:
            if sum(inside(x, z, ring) for x, z in q) * 3 >= len(q):
                yield p, tone
                break


def apply(out):
    """Puts this pass's ground in (its old items out first); returns a one-line summary."""
    if not _present(out):
        return f"{STAMP}: the place is not in this map, nothing done"
    old = out.get("surfaces", [])
    at = next((i for i, x in enumerate(old) if x.get(TAG)), None)
    kept = [x for x in old if not x.get(TAG)]
    at = len(kept) if at is None else at
    new = [{"k": k, "p": flat(ring), "tone": tone, TAG: 1} for k, tone, ring in FIELDS]
    new += [{"k": "setts", "p": strip(*line), "tone": BRICK, TAG: 1} for line in LINES]
    out["surfaces"] = kept[:at] + new + kept[at:]
    walks = 0
    for p, tone in _walks(out):
        p["tone"] = tone
        walks += 1
    out[STAMP] = VERSION
    return f"{STAMP}: {len(FIELDS)} fields, {len(LINES)} brick lines, {walks} walks"


def check(out):
    """An error text, or None when the pass is in the map."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return f"{STAMP} is not in this map (stamp {out.get(STAMP)}, want {VERSION}): run tools/plac_zamkowy_ground.py"
    mine = [s for s in out["surfaces"] if s.get(TAG)]
    if len(mine) != len(FIELDS) + len(LINES):
        return f"{len(mine)} surfaces of the square, want {len(FIELDS) + len(LINES)}"
    if any(p.get("tone") != tone for p, tone in _walks(out)):
        return "a walk across the square has lost its field's tone"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    if "--check" in argv:
        err = check(data)
        print(f"{STAMP}: " + (err or "OK"))
        return 1 if err else 0
    print(apply(data))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(data, f, separators=(",", ":"), ensure_ascii=False)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
