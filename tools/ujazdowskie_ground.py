#!/usr/bin/env python3
"""The pavement of Aleje Ujazdowskie before Pod Gigantami (No. 24) as Street View shows it in June
2026 (F, 2026-12-23: fix everything the night reel's shot of the giants shows).

    python3 -I tools/ujazdowskie_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/ujazdowskie_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

What this does, on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool
for a baked map), every added item tagged `uj` so a second run first takes out its own:
- the cycle path along the east pavement is grey asphalt with white bikes, not the red the game
  gives a cycle path (matched by its first point): `tone` ASPHALT, and two bikes by the gate;
- the grass strips by the kerb are dry, trodden grass: `tone` GRASS on the four areas in STRIPS;
- the gate's drive over the pavement is laid in stone setts, widening to the kerb: DRIVE.
Standard library only, deterministic. Then run bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "ujazdowskie_ground"
VERSION = 1
TAG = "uj"
ASPHALT = "#73767b"  # the same grey asphalt as the path at Powiśle station
GRASS = "#66704a"
SETTS = "#8d8982"
MATCH = 0.5
PATH = (-49.3, 680.7)
STRIPS = [(-44.2, 733.9), (-37.1, 781.6), (-29.2, 832.3), (-28.9, 837.8)]
# From the giants' plinths out to the kerb, along the front of No. 24 and away from it.
DRIVE = [(-32.3, 776.3), (-36.9, 776.7), (-40.7, 773.0), (-39.9, 784.8), (-36.0, 781.2), (-31.6, 780.9)]
BIKES = [((-34.9, 783.6), (0.153, 0.988)), ((-36.6, 772.6), (-0.153, -0.988))]


def _first(item):
    return item["p"][0], item["p"][1]


def _path(out):
    return [p for p in out.get("paths", []) if p.get("k") == "cycle" and math.dist(_first(p), PATH) < MATCH]


def _strips(out):
    return [a for a in out.get("areas", []) if a.get("k") == "grass"
            and any(math.dist(_first(a), s) < MATCH for s in STRIPS)]


def apply(out):
    """Puts the pavement right in the map dict `out`; returns a line saying what it did. A map
    without the place (a test fixture, a scratch bake of another corner) is left as it is."""
    paths = _path(out)
    if not paths:
        return "the place is not in this map, nothing done"
    strips = _strips(out)
    if len(paths) != 1 or len(strips) != len(STRIPS):
        raise ValueError(f"ujazdowskie_ground: {len(paths)} cycle paths and {len(strips)} of {len(STRIPS)} strips found")
    paths[0]["tone"] = ASPHALT
    for a in strips:
        a["tone"] = GRASS
    surfaces = out.setdefault("surfaces", [])
    symbols = out.setdefault("symbols", [])
    # Back where it was (the end on a first run): a later pass's surfaces may stand after it by now.
    at = next((i for i, s in enumerate(surfaces) if s.get(TAG)), len(surfaces))
    surfaces[:] = [s for s in surfaces if not s.get(TAG)]
    surfaces.insert(at, {"k": "setts", "p": [v for pt in DRIVE for v in pt], "tone": SETTS, TAG: 1})
    symbols[:] = [m for m in symbols if not m.get(TAG)]
    # Before powisle_ground's bikes, which that pass puts back at the end of the list on every run.
    at = next((i for i, m in enumerate(symbols) if m.get("pw")), len(symbols))
    symbols[at:at] = [{"k": "bike", "x": x, "z": z, "d": [dx, dz], "on": "uj-path", TAG: 1} for (x, z), (dx, dz) in BIKES]
    out[STAMP] = VERSION
    return f"1 cycle path toned grey, {len(BIKES)} bikes, {len(strips)} grass strips, 1 drive of setts"


def check(out):
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if [p.get("tone") for p in _path(out)] != [ASPHALT]:
        return "the cycle path lost its grey tone"
    if [a.get("tone") for a in _strips(out)] != [GRASS] * len(STRIPS):
        return "a grass strip lost its tone"
    if sum(1 for s in out.get("surfaces", []) if s.get(TAG)) != 1:
        return "the gate's drive is missing or doubled"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("ujazdowskie_ground: " + (err or "OK"))
        return 1 if err else 0
    print("ujazdowskie_ground: " + apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
