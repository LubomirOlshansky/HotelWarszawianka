#!/usr/bin/env python3
"""One street set of the street-fronts pipeline: its data file and its street photos.

    python3 -I tools/front_set.py init --set=NAME --rows=5,32 [--needs=build/fronts/needs.json]
    python3 -I tools/front_set.py photos --set=NAME [--max=60] [--dry-run]
    python3 -I tools/front_set.py brief --set=NAME
    python3 -I tools/front_set.py read --set=NAME --looks=FILE
    python3 -I tools/front_set.py budget --set=NAME --log=FILE [--again]

init    writes game/data/street_fronts/NAME.json: one house a line, each with the mapped parts it
        covers (outline `p`, height `h`, foot `mh`, copied from game/map/centrum.json so both city
        paths find them) and a starting `look` from its house-type zone, `"read": false`. The rows
        are front_needs.py ranks (run tools/front_needs.py first). A file that exists is refused.
photos  one Google Street View image per 25 m of each street wall (the walls front_needs.py found
        facing a road), from a point 14 m out in front of it, aimed at the wall; saved by
        tools/streetview_fetch.py under refs/fronts-NAME/ (gitignored, never committed). --max caps
        the images (Street View allows about 300 a day across the project).
brief   prints, per house, its walls (outward direction, length, road) and the photos that show
        them: the reader agent's worksheet for filling each `look` (docs/design/street-fronts.md).
read    merges the reader's answer, a JSON object {house id: {look keys...}}, into each house's
        look and marks the house `"read": true`. A key the answer leaves out keeps its start value;
        a "note" (what the photos showed) is kept beside the look.
budget  sets each house's "budget" (triangles) from a check_fronts.gd log of the set: the count
        measured plus 20 %, rounded up to 50. A house that has a budget keeps it unless --again
        (the budget is set from the plan before the build is judged, never raised to pass).

The look's keys are `_mf_site`'s (game/scripts/landmarks/common.gd): wall, frame, accent, roof
("#rrggbb"), rail (GLASS, SOLID, SCREEN), bars (NONE, MULLION, CROSS, TEE, THIRDS, GRID), floor,
ground, unit, unit_w, bands, fronts [[dx, dz], "full" | "windows" | "stacks"], and optionally
skin_over, skin_under, panel, cuts, rest, win [half width, height, sill], balc [bays of unit],
balc_from, balc_to, balc_d, roof_shape ("flat" | "mansard"), roof_rise, roof_in. Standard library only.
"""
import json
import math
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAP = ROOT / "game" / "map" / "centrum.json"
TYPES = ROOT / "game" / "data" / "house_types.json"
OUT = ROOT / "game" / "data" / "street_fronts"
LAT0, LON0 = 52.2340, 21.0240
M_LAT = 110574.0
M_LON = 111320.0 * math.cos(math.radians(LAT0))
SHOT_EVERY = 25.0   # m of wall a photo
STAND_OFF = 14.0    # m out from the wall, where the photo is asked for
POSTWAR = {"muranow", "mirow", "za_zelazna_brama", "stawki", "sciana_wschodnia", "mdm"}


def latlon(x: float, z: float) -> tuple:
    return LAT0 - z / M_LAT, LON0 + x / M_LON


def set_path(name: str) -> Path:
    if not name or not name.replace("_", "").isalnum() or name.lower() != name:
        sys.exit("front_set: --set must be lower-case letters, digits and _")
    return OUT / (name + ".json")


def write_set(path: Path, doc: dict) -> None:
    lines = [json.dumps(h, ensure_ascii=False) for h in doc["houses"]]
    head = {k: v for k, v in doc.items() if k != "houses"}
    body = json.dumps(head, ensure_ascii=False, indent=1)[:-2]
    path.write_text(body + ',\n "houses": [\n' + ",\n".join(lines) + "\n ]\n}\n")


def start_look(zone: str, walls: list, types: dict, zones: dict) -> dict:
    mix = zones.get(zone, {}).get("mix", {"1": 1})
    t = max(mix, key=lambda k: mix[k])
    wall = types.get(t, {}).get("walls", ["#d9d4c6"])[0]
    fronts = []
    for w in walls:
        fronts.append([[round(w["out"][0], 3), round(w["out"][1], 3)], "full"])
    return {"wall": wall, "frame": "#efede6", "accent": "#8f949a", "roof": "#8b8d8c", "rail": "SOLID",
            "bars": "NONE", "floor": 2.9 if zone in POSTWAR else 3.4, "ground": 0.0, "unit": [1, 1, 1],
            "unit_w": 9.6, "bands": False, "fronts": fronts}


def outward(p: list, a: list, b: list) -> list:
    """The outward normal of the wall a->b of outline p (flat x, z list)."""
    q = [(p[i], p[i + 1]) for i in range(0, len(p) - 1, 2)]
    s = 0.5 * sum(q[i][0] * q[(i + 1) % len(q)][1] - q[(i + 1) % len(q)][0] * q[i][1] for i in range(len(q)))
    ax, az = b[0] - a[0], b[1] - a[1]
    ln = math.hypot(ax, az) or 1.0
    tx, tz = ax / ln, az / ln
    sgn = 1.0 if s > 0 else -1.0
    return [tz * sgn, -tx * sgn]


def cmd_init(args: dict) -> int:
    path = set_path(args.get("set", ""))
    if path.exists():
        sys.exit("front_set: %s exists; edit it, or remove it on purpose first" % path.relative_to(ROOT))
    needs = json.loads(Path(args.get("needs") or ROOT / "build" / "fronts" / "needs.json").read_text())
    ranks = {int(r) for r in args.get("rows", "").split(",") if r}
    data = json.loads(MAP.read_text())
    ht = json.loads(TYPES.read_text())
    zones = {z["id"]: z for z in ht["zones"]}
    houses = []
    for row in needs["rows"]:
        if row["rank"] not in ranks:
            continue
        if row["how"] != "fronts":
            print("front_set: row %d is a one-off building (modelling queue), skipped" % row["rank"])
            continue
        for h in row["houses"]:
            b = data["buildings"][h["i"]]
            walls = []
            for w in h["walls"]:
                walls.append(dict(w, out=outward(b["p"], w["a"], w["b"])))
            houses.append({"id": "%s_%d" % (path.stem, h["i"]), "rank": row["rank"], "street": row["street"],
                    "read": False, "walls": walls,
                    "parts": [{"p": b["p"], "h": b["h"], "mh": b.get("mh", 0.0)}],
                    "look": start_look(row["zone"], walls, ht["types"], zones)})
    if not houses:
        sys.exit("front_set: no housing rows among %s" % sorted(ranks))
    OUT.mkdir(parents=True, exist_ok=True)
    write_set(path, {"set": path.stem, "about": "Street fronts read from photos (docs/design/street-fronts.md).",
            "houses": houses})
    print("front_set: %s, %d houses" % (path.relative_to(ROOT), len(houses)))
    return 0


def cmd_photos(args: dict) -> int:
    path = set_path(args.get("set", ""))
    doc = json.loads(path.read_text())
    cap = int(args.get("max") or 60)
    shots = []
    for h in doc["houses"]:
        for w in h["walls"]:
            n = max(1, math.ceil(w["len"] / SHOT_EVERY))
            for k in range(n):
                t = (k + 0.5) / n
                px = w["a"][0] + (w["b"][0] - w["a"][0]) * t
                pz = w["a"][1] + (w["b"][1] - w["a"][1]) * t
                cam = (px + w["out"][0] * STAND_OFF, pz + w["out"][1] * STAND_OFF)
                shots.append((h["id"], cam, latlon(px, pz)))
    if len(shots) > cap:
        print("front_set: %d photos wanted, capped at %d (raise --max on purpose)" % (len(shots), cap))
        shots = shots[:cap]
    slug = "fronts-" + path.stem
    sources = ROOT / "refs" / slug / "streetview" / "SOURCES.md"
    index = ROOT / "refs" / slug / "shots.json"
    taken = json.loads(index.read_text()) if index.exists() else {}
    for hid, cam, aim in shots:
        before = sources.read_text().splitlines() if sources.exists() else []
        cmd = [sys.executable, "-I", str(ROOT / "tools" / "streetview_fetch.py"), "%.1f" % cam[0], "%.1f" % cam[1],
                "--slug=" + slug, "--heading-to=%.6f,%.6f" % aim, "--pitch=12", "--fov=80", "--radius=30"]
        if "dry-run" in args:
            cmd.append("--dry-run")
        print("front_set: %s" % hid)
        subprocess.run(cmd, check=False)
        after = sources.read_text().splitlines() if sources.exists() else []
        for line in after[len(before):]:
            taken.setdefault(hid, []).append(line.split(":", 1)[0].lstrip("- "))
    if "dry-run" not in args:
        index.write_text(json.dumps(taken, indent=1))
    return 0


def cmd_brief(args: dict) -> int:
    path = set_path(args.get("set", ""))
    doc = json.loads(path.read_text())
    index = ROOT / "refs" / ("fronts-" + path.stem) / "shots.json"
    taken = json.loads(index.read_text()) if index.exists() else {}
    for h in doc["houses"]:
        print("%s  rank %s  %s  h %.1f m  read %s" % (h["id"], h["rank"], h["street"], h["parts"][0]["h"], h["read"]))
        for photo in taken.get(h["id"], []):
            print("   photo refs/fronts-%s/streetview/%s" % (path.stem, photo))
        for w in h["walls"]:
            print("   wall %.1f m facing (%.2f, %.2f) to %s, %d m away" % (w["len"], w["out"][0], w["out"][1], w["road"], w["dist"]))
    return 0


LOOK_KEYS = {"wall", "frame", "accent", "roof", "rail", "bars", "floor", "ground", "unit", "unit_w", "bands",
             "fronts", "skin_over", "skin_under", "panel", "cuts", "rest", "win", "balc", "balc_from", "balc_to",
             "balc_d", "roof_shape", "roof_rise", "roof_in"}


def cmd_read(args: dict) -> int:
    path = set_path(args.get("set", ""))
    doc = json.loads(path.read_text())
    answer = json.loads(Path(args["looks"]).read_text())
    known = {h["id"] for h in doc["houses"]}
    bad = sorted(set(answer) - known)
    if bad:
        print("front_set: not houses of %s: %s" % (path.stem, ", ".join(bad)))
        return 1
    for h in doc["houses"]:
        got = dict(answer.get(h["id"], {}))
        if not got:
            continue
        note = got.pop("note", None)
        odd = sorted(set(got) - LOOK_KEYS)
        if odd:
            print("front_set: %s: not look keys: %s" % (h["id"], ", ".join(odd)))
            return 1
        h["look"].update(got)
        if note:
            h["note"] = note
        h["read"] = True
    write_set(path, doc)
    print("front_set: %d of %d houses read" % (sum(1 for h in doc["houses"] if h["read"]), len(doc["houses"])))
    return 0


def cmd_budget(args: dict) -> int:
    path = set_path(args.get("set", ""))
    doc = json.loads(path.read_text())
    tris = {}
    for line in Path(args["log"]).read_text().splitlines():
        parts = line.split()
        if len(parts) > 3 and parts[0] == "fronts:" and parts[1].startswith("sf_") and parts[3] == "tris":
            tris[parts[1][3:]] = int(parts[2])
    changed = 0
    for h in doc["houses"]:
        if h["id"] not in tris or (h.get("budget") and "again" not in args):
            continue
        h["budget"] = int(math.ceil(tris[h["id"]] * 1.2 / 50.0) * 50)
        changed += 1
    write_set(path, doc)
    print("front_set: %d budgets set" % changed)
    return 0


def main(argv: list) -> int:
    cmds = {"init": cmd_init, "photos": cmd_photos, "brief": cmd_brief, "read": cmd_read, "budget": cmd_budget}
    if not argv or argv[0] not in cmds:
        print(__doc__)
        return 2
    args = dict(a[2:].split("=", 1) if "=" in a else (a[2:], "") for a in argv[1:] if a.startswith("--"))
    return cmds[argv[0]](args)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
