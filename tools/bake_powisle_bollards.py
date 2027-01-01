#!/usr/bin/env python3
"""The black bollards along the kerbs of Tamka and Powisle's side streets (F's street photos,
2026-11-09), as game/data/powisle_bollards.json: [x, z]. map_builder.gd draws them with the other
falling bollards (road_posts.gd), so the car knocks them over.

Both kerbs of every named carriageway MIN_W wide or more, STEP apart, not across another road's
mouth, a zebra, the other carriageway or under Tamka's footbridge. Karowa's lower end stays in
tamka.gd: its posts are pulled out for the rally. Run it again after a road there changes:
  python3 -I tools/bake_powisle_bollards.py [--check]
"""
import collections
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
OUT_FILE = os.path.join(ROOT, "game", "data", "powisle_bollards.json")
OUT = 0.45  # past the carriageway's edge
STEP = 2.1
STREETS = {"Tamka", "Lipowa", "Radna", "Cicha", "Topiel", "Leszczyńska", "Browarna", "Dobra", "Zajęcza",
           "Dynasy", "Oboźna", "Wiślana", "Solec", "Kruczkowskiego", "Smulikowskiego", "Gęsta", "Karowa"}
AREA = (-300.0, -1150.0, 850.0, -150.0)
RALLY = (-420.0, -1150.0, -160.0, -870.0)  # tamka.gd RALLY_POSTS
MIN_W = 6.0
JUNCTION_CLEAR = 2.5
ZEBRA_CLEAR = 3.0
BRIDGE = (-24.0, -306.5)  # the middle of tamka.gd's footbridge
CELL = 16.0


def inside(box, x, z):
    return box[0] <= x < box[2] and box[1] <= z < box[3]


def short(name):
    parts = name.split(" ")
    return parts[-1] if len(parts) > 1 and not name.startswith("Wybrzeże") else name


def distance(x, z, seg):
    ax, az, bx, bz = seg
    dx, dz = bx - ax, bz - az
    size = dx * dx + dz * dz
    u = 0.0 if size == 0 else max(0.0, min(1.0, ((x - ax) * dx + (z - az) * dz) / size))
    return math.hypot(x - ax - u * dx, z - az - u * dz)


def segments(p):
    return [tuple(p[i:i + 4]) for i in range(0, len(p) - 3, 2)]


def spots(data):
    own, strips = [], collections.defaultdict(list)

    def strip(seg, reach):
        x0, x1 = min(seg[0], seg[2]) - reach, max(seg[0], seg[2]) + reach
        z0, z1 = min(seg[1], seg[3]) - reach, max(seg[1], seg[3]) + reach
        for i in range(math.floor(x0 / CELL), math.floor(x1 / CELL) + 1):
            for j in range(math.floor(z0 / CELL), math.floor(z1 / CELL) + 1):
                strips[i, j].append((seg, reach))

    for road in data["roads"]:
        p = road["p"]
        if road.get("bridge") or not any(inside(AREA, p[i], p[i + 1]) for i in range(0, len(p) - 1, 2)):
            continue
        w = float(road.get("w", 6.0))
        mine = short(road.get("name", "")) in STREETS
        for seg in segments(p):
            strip(seg, w / 2 + (OUT - 0.1 if mine else JUNCTION_CLEAR))
            if mine and w >= MIN_W:
                own.append((seg, w))
    for path in data["paths"]:
        if path.get("k") == "zebra" and inside(AREA, path["p"][0], path["p"][1]):
            for seg in segments(path["p"]):
                strip(seg, ZEBRA_CLEAR)
    out = []
    for (ax, az, bx, bz), w in own:
        size = math.hypot(bx - ax, bz - az)
        if size < 1.0:
            continue
        dx, dz = (bx - ax) / size, (bz - az) / size
        for k in range(int(size // STEP)):
            for sign in (-1.0, 1.0):
                along, off = STEP * (k + 0.5), sign * (w / 2 + OUT)
                x, z = ax + dx * along + dz * off, az + dz * along - dx * off
                if inside(RALLY, x, z) or math.hypot(x - BRIDGE[0], z - BRIDGE[1]) < 1.5:
                    continue
                near = strips.get((math.floor(x / CELL), math.floor(z / CELL)), ())
                if not any(distance(x, z, seg) < reach for seg, reach in near):
                    out.append([round(x, 2), round(z, 2)])
    return out


def main():
    with open(MAP, encoding="utf-8") as fh:
        rows = [json.dumps(at) for at in spots(json.load(fh))]
    lines = ",\n\t\t".join(", ".join(rows[i:i + 10]) for i in range(0, len(rows), 10))
    text = ('{\n\t"_about": "Bollards of Powisle\'s kerbs, [x, z]: tools/bake_powisle_bollards.py.",\n'
            '\t"items": [\n\t\t%s\n\t]\n}\n' % lines)
    if "--check" in sys.argv:
        with open(OUT_FILE, encoding="utf-8") as fh:
            if fh.read() != text:
                sys.exit("powisle_bollards: stale, run tools/bake_powisle_bollards.py")
        print("powisle_bollards: OK")
        return
    with open(OUT_FILE, "w", encoding="utf-8") as fh:
        fh.write(text)
    print("powisle_bollards: %d" % len(rows))


if __name__ == "__main__":
    main()
