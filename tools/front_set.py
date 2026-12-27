#!/usr/bin/env python3
"""One street set of the street-fronts pipeline: its data file and its street photos.

    python3 -I tools/front_set.py init --set=NAME --rows=5,32 [--needs=build/fronts/needs.json]
    python3 -I tools/front_set.py init --set=NAME --houses=ID,ID,...
    python3 -I tools/front_set.py photos --set=NAME [--max=60] [--dry-run]
    python3 -I tools/front_set.py brief --set=NAME
    python3 -I tools/front_set.py read --set=NAME --looks=FILE
    python3 -I tools/front_set.py budget --set=NAME --log=FILE [--again]
    python3 -I tools/front_set.py roofs --set=NAME
    python3 -I tools/front_set.py old [--set=NAME] [--write]

init    writes game/data/street_fronts/NAME.json: one house a line, each with the mapped parts it
        covers (outline `p`, height `h`, foot `mh`, copied from game/map/centrum.json so both city
        paths find them) and a starting `look` from its house-type zone, `"read": false`. The rows
        are front_needs.py ranks (run tools/front_needs.py first). --houses instead takes exact
        zero-based centrum.json building indexes, including claimed houses and yard parts.
        A file that exists is refused.
photos  one Google Street View image per 25 m of each street wall (the walls front_needs.py found
        facing a road), from a point 14 m out in front of it, aimed at the wall; saved by
        tools/streetview_fetch.py under refs/fronts-NAME/ (gitignored, never committed). --max caps
        the images (Street View allows about 300 a day across the project).
brief   prints, per house, its walls (outward direction, length, road) and the photos that show
        them: the reader agent's worksheet for filling each `look` (docs/design/street-fronts.md).
read    merges the reader's answer, a JSON object {house id: {look keys...}}, into each house's
        look and marks the house `"read": true`. A key the answer leaves out keeps its start value;
        a "note" (what the photos showed) is kept beside the look.
roofs   reads each part's measured roof from the LoD2 model (game/map/lod2.bin, as
        tools/massing_parts.py --heights does): `eave` (where the walls stop, over the open walls)
        and `ridge` (the top), both above the part's ground, and `open`, the outline edges that face
        a street or a court (no other building within 0.8 m): the roof slopes up from those and
        stands straight on the party walls. A part whose ridge is 1.5 m or more over its eave gets a
        pitched roof (`_mf_site`); a flat LoD2 roof keeps the flat top. Run after init, before read.
old     lists the LoD2 houses that would still be drawn inside a set's houses: the map drops a LoD2 house
        when its box centre is replaced, and in a bent or ringed outline that point lies in the court
        or at a neighbour's. --write puts the missing centres into the house's `probes`. Needs the
        split map (tools/bake_sectors.py). Without --set every set is read. Exit 1 if any is left.
budget  sets each house's "budget" (triangles) from a check_fronts.gd log of the set: the count
        measured plus 20 %, rounded up to 50. A house that has a budget keeps it unless --again
        (the budget is set from the plan before the build is judged, never raised to pass).

The look's keys are `_mf_site`'s (game/scripts/landmarks/common.gd): wall, frame, accent, roof
("#rrggbb"), rail (GLASS, SOLID, SCREEN), bars (NONE, MULLION, CROSS, TEE, THIRDS, GRID), floor,
ground, unit, unit_w, bands, fronts [[dx, dz], "full" | "windows" | "stacks"], and optionally
skin_over, skin_under, panel, cuts, rest, win [half width, height, sill], balc [bays of unit],
balc_from, balc_to, balc_d, roof_shape ("flat" | "mansard"), roof_rise, roof_in, gate [half width,
height to the springing] (an arched gateway in the middle of the street face), plant (false: no plant room),
skylight [x, z, half size] (a glass pyramid on the flat roof). A front may also be "blank" (a party wall).
The reader also accepts the roof and facade profile keys documented at `_mf_site`.
A house may carry `probes` [[x, z]]: the middle of a LoD2 building it shares with nobody else's outline
(two mapped houses, one LoD2 model), so that LoD2 building goes. Standard library only.
"""
import array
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
STAMP = __import__("datetime").date.today().isoformat()
PROBE_HALF = 0.65 * math.sqrt(0.5)  # fronts.gd uses four points at the corners of an axis-aligned square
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
    if ("houses" in args) == ("rows" in args):
        sys.exit("front_set: specify exactly one of --rows or --houses")
    data = json.loads(MAP.read_text())
    ht = json.loads(TYPES.read_text())
    zones = {z["id"]: z for z in ht["zones"]}
    if "houses" in args:
        rows = selected_rows(args["houses"], data, ht["zones"])
    else:
        needs = json.loads(Path(args.get("needs") or ROOT / "build" / "fronts" / "needs.json").read_text())
        ranks = {int(r) for r in args["rows"].split(",") if r}
        rows = [row for row in needs["rows"] if row["rank"] in ranks]
    houses = []
    for row in rows:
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
        sys.exit("front_set: no housing rows selected")
    OUT.mkdir(parents=True, exist_ok=True)
    write_set(path, {"set": path.stem, "about": "Street fronts read from photos (docs/design/street-fronts.md).",
            "houses": houses})
    print("front_set: %s, %d houses" % (path.relative_to(ROOT), len(houses)))
    return 0


def selected_rows(value: str, data: dict, zones: list) -> list:
    """Read street walls for explicit map parts, independent of site and lane claims."""
    sys.path.insert(0, str(ROOT / "tools"))
    from front_needs import PolyIndex, ring, road_lookup, street_walls

    buildings = data["buildings"]
    try:
        indexes = list(dict.fromkeys(int(i) for i in value.split(",")))
    except ValueError:
        sys.exit("front_set: --houses must be a comma-separated list of building indexes")
    for i in indexes:
        if not 0 <= i < len(buildings) or len(buildings[i]["p"]) < 6:
            sys.exit("front_set: invalid building index %d" % i)

    tall = PolyIndex()
    for i, b in enumerate(buildings):
        if len(b["p"]) >= 6 and b["h"] >= 5.0:
            tall.add(ring(b["p"]), i)
    zone_index = PolyIndex()
    for zone in zones:
        p = zone["p"]
        zone_index.add(ring(json.loads(p) if isinstance(p, str) else p), zone["id"])
    road_at = road_lookup(data)
    rows = []
    for i in indexes:
        b = buildings[i]
        q = ring(b["p"])
        walls, streets, _ = street_walls(i, q, b["h"], tall, road_at)
        centre = (sum(x for x, _ in q) / len(q), sum(z for _, z in q) / len(q))
        street = streets.most_common(1)[0][0] if streets else ""
        rows.append({"rank": 0, "how": "fronts", "street": street, "zone": zone_index.hit(centre),
                     "houses": [{"i": i, "walls": walls}]})
    return rows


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
             "balc_d", "roof_shape", "roof_rise", "roof_in", "gate", "plant", "skylight",
             "course", "vents", "huts", "roof_under", "facades", "attic", "rooflights", "rooftop",
             "chimneys", "outline_step", "corner_rail", "setbacks", "eaves", "flues", "base", "cornice", "curtain_wall"}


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


def lod2_cells(x0: float, z0: float, x1: float, z1: float) -> tuple:
    """{(i, j): top y}, {(i, j): lowest y} of the LoD2 mesh on a 1 m grid (massing_parts.roof_grid)."""
    sys.path.insert(0, str(ROOT / "tools"))
    import massing_parts   # noqa: E402 (tools/ is not a package)
    return massing_parts.roof_grid(x0, z0, x1, z1)


TERRAIN = None   # read once, by terrain_at


def terrain_at(x: float, z: float) -> float:
    """The ground's height at a point (game/map/terrain.json, as reel_frame.py reads it)."""
    global TERRAIN
    if TERRAIN is None:
        sys.path.insert(0, str(ROOT / "tools"))
        import reel_frame   # noqa: E402 (tools/ is not a package)
        TERRAIN = reel_frame.Terrain(json.loads((ROOT / "game" / "map" / "terrain.json").read_text()))
    return TERRAIN.at(x, z)


def inside(pts: list, x: float, z: float) -> bool:
    hit = False
    for i in range(len(pts)):
        ax, az = pts[i]
        bx, bz = pts[(i + 1) % len(pts)]
        if (az > z) != (bz > z) and x < ax + (bx - ax) * (z - az) / (bz - az):
            hit = not hit
    return hit


def seg_dist(px: float, pz: float, a: tuple, b: tuple) -> float:
    ax, az = b[0] - a[0], b[1] - a[1]
    ln2 = ax * ax + az * az or 1e-9
    t = max(0.0, min(1.0, ((px - a[0]) * ax + (pz - a[1]) * az) / ln2))
    return math.hypot(px - a[0] - ax * t, pz - a[1] - az * t)


def open_edges(pts: list, own: int, data: dict) -> list:
    """The outline edges with no other building within 0.8 m outside their middle: [[x0, z0, x1, z1]]."""
    xs = [q[0] for q in pts]
    zs = [q[1] for q in pts]
    near = []
    for k, b in enumerate(data["buildings"]):
        if k == own:
            continue
        p = b["p"]
        bx, bz = p[0::2], p[1::2]
        if max(bx) < min(xs) - 3 or min(bx) > max(xs) + 3 or max(bz) < min(zs) - 3 or min(bz) > max(zs) + 3:
            continue
        near.append(list(zip(bx, bz)))
    out = []
    area2 = sum(pts[i][0] * pts[(i + 1) % len(pts)][1] - pts[(i + 1) % len(pts)][0] * pts[i][1] for i in range(len(pts)))
    sgn = 1.0 if area2 > 0 else -1.0
    for i in range(len(pts)):
        a, b = pts[i], pts[(i + 1) % len(pts)]
        ln = math.hypot(b[0] - a[0], b[1] - a[1])
        if ln < 0.5:
            continue
        nx, nz = (b[1] - a[1]) / ln * sgn, -(b[0] - a[0]) / ln * sgn   # outward
        mx, mz = (a[0] + b[0]) / 2 + nx * 0.8, (a[1] + b[1]) / 2 + nz * 0.8
        party = any(inside(q, mx, mz) for q in near)
        if not party:
            out.append([round(a[0], 2), round(a[1], 2), round(b[0], 2), round(b[1], 2)])
    return out


def cmd_roofs(args: dict) -> int:
    path = set_path(args.get("set", ""))
    doc = json.loads(path.read_text())
    data = json.loads(MAP.read_text())
    index = {}
    for k, b in enumerate(data["buildings"]):
        index.setdefault(tuple(b["p"][:4]), k)
    pitched = 0
    for h in doc["houses"]:
        any_pitch = False
        for part in h["parts"]:
            p = part["p"]
            pts = list(zip(p[0::2], p[1::2]))
            xs = [q[0] for q in pts]
            zs = [q[1] for q in pts]
            top, low = lod2_cells(min(xs) - 1, min(zs) - 1, max(xs) + 1, max(zs) + 1)
            cells = [(i, j) for i in range(int(min(xs)), int(max(xs)) + 1) for j in range(int(min(zs)), int(max(zs)) + 1)
                     if (i, j) in top and inside(pts, i + 0.5, j + 0.5)]
            own = index.get(tuple(p[:4]), -1)
            part["open"] = open_edges(pts, own, data)
            if len(cells) < 10:
                continue   # no LoD2 here: the map's height stands, flat
            ground = min((low[c] for c in cells if c in low), default=min(top[c] for c in cells))
            # A LoD2 house between two others can have no wall down to the street: its lowest point is then
            # its eave, and the roof read as 4 m tall (Nowy Świat 143 and 218, 2026-12-26). The terrain settles it.
            soil = terrain_at(sum(xs) / len(xs), sum(zs) / len(zs))
            if ground - soil > 3.0:
                ground = soil
            heights = sorted(top[c] - ground for c in cells)
            ridge = heights[int(0.97 * (len(heights) - 1))]
            edge_cells = [top[c] - ground for c in cells
                          if any(seg_dist(c[0] + 0.5, c[1] + 0.5, (e[0], e[1]), (e[2], e[3])) < 1.5 for e in part["open"])]
            edge_cells.sort()
            eave = edge_cells[int(0.2 * (len(edge_cells) - 1))] if edge_cells else heights[int(0.2 * (len(heights) - 1))]
            if ridge < 3.0:
                continue   # LoD2 holds only bare ground here (a house newer than 2018, or lost): the map's height
            part["eave"] = round(eave, 1)
            part["ridge"] = round(ridge, 1)
            if 1.5 <= ridge - eave <= 6.0:
                any_pitch = True
        if any_pitch:
            h["look"]["roof_shape"] = "pitched"
            pitched += 1
        # The shape rule's 3D check for a street-front house (no spec of its own): LoD2's levels per
        # part, read here from the same grid as massing_parts.py --heights. A rise over 6 m is a block
        # with a tower on it, not one roof: check_fronts.gd fails it until the look has cuts/rest.
        levels = ["%.1f/%.1f" % (q["eave"], q["ridge"]) for q in h["parts"] if "eave" in q]
        split = any(q["ridge"] - q["eave"] > 6.0 for q in h["parts"] if "eave" in q)
        h["shape"] = "LoD2 %s (front_set.py roofs, eave/ridge m): %s" % (
            STAMP, ", ".join(levels) or "no LoD2, map height") + ("; SPLIT: block + tower, needs cuts" if split else "; parts match")
    write_set(path, doc)
    print("front_set: %d of %d houses have a pitched LoD2 roof" % (pitched, len(doc["houses"])))
    return 0


def lod2_houses() -> list:
    """Every LoD2 house of the split map: box centre and each triangle's midpoint and plan area."""
    ranges = set()
    for path in sorted((ROOT / "game" / "map" / "sectors").glob("*_*.json")):
        runs = json.loads(path.read_text()).get("lod2_runs", [])
        ranges.update(zip(runs[0::2], runs[1::2]))
    out = []
    with open(ROOT / "game" / "map" / "lod2.bin", "rb") as file:
        for first, end in sorted(ranges):
            file.seek(4 + first * 12)
            v = array.array("f", file.read((end - first) * 12))
            xs, zs = v[0::3], v[2::3]
            triangles = []
            for k in range(0, len(xs), 3):
                ax, az = xs[k + 1] - xs[k], zs[k + 1] - zs[k]
                bx, bz = xs[k + 2] - xs[k], zs[k + 2] - zs[k]
                area = abs(ax * bz - az * bx) * 0.5
                triangles.append((sum(xs[k:k + 3]) / 3, sum(zs[k:k + 3]) / 3, area if area > 0.002 else 0.0))
            total_area = sum(area for _, _, area in triangles)
            if total_area > 0:
                centre = ((min(xs) + max(xs)) / 2, (min(zs) + max(zs)) / 2)
                out.append((centre, triangles, total_area))
    return out


def named_points(h: dict) -> list:
    """The points outside its outlines where a set house still takes the old one: its probes, and the circles
    fronts.gd puts by itself on each part's vertex mean and box centre."""
    points = [tuple(at) for at in h.get("probes", [])]
    for part in h["parts"]:
        xs, zs = part["p"][0::2], part["p"][1::2]
        points.append((sum(xs) / len(xs), sum(zs) / len(zs)))
        points.append(((min(xs) + max(xs)) / 2, (min(zs) + max(zs)) / 2))
    return points


def cmd_old(args: dict) -> int:
    paths = [set_path(args["set"])] if args.get("set") else sorted(OUT.glob("*.json"))
    old = lod2_houses()
    left = 0
    for path in paths:
        doc = json.loads(path.read_text())
        houses = [(h, [list(zip(q["p"][0::2], q["p"][1::2])) for q in h["parts"]], named_points(h)) for h in doc["houses"]]
        for centre, triangles, total_area in old:
            near = [row for row in houses if math.dist(row[1][0][0], centre) < 110]
            if any(inside(ring, *centre) for _, rings, _ in near for ring in rings) or any(
                    max(abs(centre[0] - at[0]), abs(centre[1] - at[1])) < PROBE_HALF
                    for _, _, points in near for at in points):
                continue
            for h, rings, _ in near:
                # The share is the whole house's: a court splits it into parts that each hold a little
                # (Nowogrodzka 8106 stood under its old yellow copy, 2026-12-26). It is counted in roof
                # area only: the wall triangles lie on the outline and fall on either side of it. Below 0.6 it
                # is a neighbour's garage or wing that shares the run.
                share = sum(area for x, z, area in triangles if any(inside(ring, x, z) for ring in rings)) / total_area
                if share < 0.6:
                    continue
                left += 1
                at = [round(centre[0], 1), round(centre[1], 1)]
                print("front_set: %s: an old LoD2 house (centre %s, %d %% inside) is not named" % (h["id"], at, share * 100))
                if "write" in args:
                    h.setdefault("probes", []).append(at)
                break
        if "write" in args:
            write_set(path, doc)
    print("front_set: %d old houses %s" % (left, "written as probes" if "write" in args else "left"))
    return 1 if left and "write" not in args else 0


def main(argv: list) -> int:
    cmds = {"roofs": cmd_roofs, "init": cmd_init, "photos": cmd_photos, "brief": cmd_brief, "read": cmd_read, "budget": cmd_budget,
            "old": cmd_old}
    if not argv or argv[0] not in cmds:
        print(__doc__)
        return 2
    args = dict(a[2:].split("=", 1) if "=" in a else (a[2:], "") for a in argv[1:] if a.startswith("--"))
    return cmds[argv[0]](args)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
