#!/usr/bin/env python3
"""Survey of the ground-floor front spots along one street (the fronts study, living-city phase 2).

    python3 -I tools/front_slots.py --zones=ZONES.json [--street=Marszałkowska]
        [--from=X,Z --to=X,Z] [--out=DIR]

    --zones=PATH  site outlines from `godot --headless --path game --script
                  res://tools/export_sites.gd -- --zones=PATH`
    --street      the road name whose walls are surveyed (default Marszałkowska)
    --from/--to   the stretch's ends (map x, z; default Rondo Dmowskiego to Plac Zbawiciela)
    --out         where slots.json and slots.md go (default build/fronts/, gitignored)

    python3 -I tools/front_slots.py --study-slots=game/data/front_study.json --out=DIR
    godot --headless --path game --script res://tools/front_walls.gd -- --slots=DIR/slots.json
    python3 -I tools/front_slots.py --drawn=DIR/walls.json --study=game/data/front_study.json

    --study-slots writes the study's fronts as spots for front_walls.gd, which shoots level rays at
                  the built city and finds where the DRAWN ground floor stands (the map outline is
                  1-3 m off it at MDM and Nowowiejska); --drawn writes that back into each front as
                  "drawn": {kind, walk, upper} (m proud of the outline at 1.7 m and 5.2 m up),
                  glass_top and sill (how high the host's ground-floor glass goes) and bays
                  (window groups along the wall, m from the spot's middle along the probe's t).

    python3 -I tools/front_slots.py --check=game/data/front_study.json [--variant=v1] [--walls=WALLS]

    --check       the integration checks on placed fronts (each row: a, b, n, fit; front_kit.gd's
                  sizes): Q1 the front lies on a building wall (both ends within 0.6 m of one
                  outline, its normal out of that building), Q2 no landmark behind it, Q3 what
                  stands out (awning 1.3 m, blade 0.9 m, display 0.8 m, terrace) leaves the 2 m
                  walking strip before the carriageway, Q4 nothing out front sits on a bike path,
                  a tree, lamp, bench, bike rack, stop or crossing, Q5 no two fronts overlap,
                  Q6 (v2, fronts placed on the drawn wall) the front has a drawn wall and, with
                  --walls (a fresh front_walls.gd run), it still stands within 0.15 m of it.

F, 2026-12-11: before any generic front is placed, understand how fronts sit in the buildings in
different situations (a corner, a plain wall, an arcade, room for a terrace). Every building wall on
the stretch that faces the street is cut into a spot with: its host (a modelled site, a street-front
house, a photo front or the plain map building), whether it is a corner, how deep the pavement is in
front of it, how much of that is free of trees, lamps, benches and the like, how far the nearest bike
path is, and the shops the map has there. The situation (corner / arcade / terrace / plain / no room)
follows from those. Standard library only; reads the same keep-clear model as the POI bake.
"""
import json
import math
import os
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import bake_street_pois as P  # noqa: E402

MAP = ROOT / "game" / "map" / "centrum.json"
STEP = 0.5          # m, the march out of a wall
REACH = 30.0        # m, how far a wall may stand from the street's carriageway
MIN_WALL = 3.0      # m, shorter outline edges are piers and kinks
SPOT = 9.0          # m, a long wall is cut into spots about this wide
WALK = 2.0          # m, the walking strip a front must leave free (kerb side)
TERRACE = 3.0       # m, the depth café seating needs in front of the wall
ARCADE_SITES = ("mdm",)
COMMERCE = ("shop", "food", "money", "fuel", "locker", "convenience")


def pairs(a):
    return [(a[i], a[i + 1]) for i in range(0, len(a) - 1, 2)]


def seg_dist(px, pz, a, b):
    return P.seg_dist(px, pz, a, b)


OUT_OF = {"awning": 1.3, "blade": 0.9, "display": 0.8}


DRAWN_TOL = 0.15


def study_slots(path, out_dir):
    """The study's fronts as front_walls.gd spots (one per row, in file order)."""
    spots = []
    for i, f in enumerate(json.load(open(path))["fronts"]):
        a, b = f["a"], f["b"]
        spots.append({"b": i, "at": [round((a[0] + b[0]) / 2, 2), round((a[1] + b[1]) / 2, 2)], "n": f["n"],
                      "len": round(math.dist(a, b), 2), "depth": 6.0, "host": f["spot"], "situation": f["spot"]})
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "slots.json").write_text(json.dumps({"street": "study", "spots": spots}, indent=1))
    print("front_slots: %d study fronts -> %s" % (len(spots), out_dir / "slots.json"))


def merge_bays(bays, gap=0.3):
    """Window groups: glass runs split only by a mullion (< gap m) are one bay; piers stay between."""
    out = []
    for a, b in sorted(bays):
        if out and a - out[-1][1] < gap:
            out[-1][1] = b
        else:
            out.append([a, b])
    return out


def merge_drawn(walls_path, path):
    """Writes each front's drawn wall (front_walls.gd's walls.json, rows in file order) into the study."""
    rows = json.load(open(walls_path))["spots"]
    text = open(path).read()
    data = json.loads(text)
    if len(rows) != len(data["fronts"]):
        sys.exit("front_slots: %s has %d rows, the study %d fronts" % (walls_path, len(rows), len(data["fronts"])))
    for f, r in zip(data["fronts"], rows):
        f["drawn"] = {"kind": r["kind"], "walk": r["walk"], "upper": r["upper"],
                      "glass_top": r.get("glass_top"), "sill": r.get("sill"), "bays": merge_bays(r.get("bays") or [])}
    Path(path).write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n")
    print("front_slots: drawn walls written into %s (%s)" % (path, ", ".join(
        "%s %s %+.2f" % (f["spot"], f["drawn"]["kind"], f["drawn"]["walk"] or 0.0) for f in data["fronts"])))


def check(path, variant, walls_path=None):
    """The integration checks (see the usage): prints one line per front and returns the failures."""
    data = json.load(open(MAP))
    lod2 = json.load(open(MAP.parent / "lod2.json")) if (MAP.parent / "lod2.json").exists() else None
    solids = P.Solids(data, lod2)
    marks = [pairs(l["p"]) for l in data.get("landmarks", []) if len(l.get("p", [])) >= 6]
    every = json.load(open(path))["fronts"]
    fresh = json.load(open(walls_path))["spots"] if walls_path else None
    fronts = [(i, f) for i, f in enumerate(every) if variant in f.get("v", [variant])]
    snap = variant in ("v2", "v3", "cards")
    bad = 0
    spans = []
    for i, f in fronts:
        a, b, n = tuple(f["a"]), tuple(f["b"]), tuple(f["n"])
        fit = f.get("fit", {})
        probs = []
        # Q6: on the drawn wall (v2 places each front at its drawn wall, not the outline).
        drawn = f.get("drawn") or {}
        if snap:
            if drawn.get("walk") is None or drawn.get("kind") == "none":
                probs.append("Q6 no drawn wall measured (run front_walls.gd, then --drawn)")
            elif fresh is not None:
                now = fresh[i]["walk"]
                if now is None or abs(float(now) - float(drawn["walk"])) > DRAWN_TOL:
                    probs.append("Q6 the drawn wall moved: %s m now, %+.2f m stored" % (now, drawn["walk"]))
        mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        # Q1: on one building's wall (the arcade and dressed rows sit inside or on their host).
        inset = float(fit.get("inset", 2.9 if fit.get("arcade") else 0.0))
        # where the front's back actually stands for Q3/Q4 (v2: the drawn wall; inset is inward)
        back = -float(drawn.get("walk") or 0.0) if snap else inset
        on_wall = False
        for bl in data["buildings"]:
            ring = pairs(bl["p"])
            if len(ring) < 3 or abs(ring[0][0] - mid[0]) > 120 or abs(ring[0][1] - mid[1]) > 120:
                continue
            ends = [(e[0] + n[0] * inset, e[1] + n[1] * inset) for e in (a, b)]
            near = all(min(seg_dist(e[0], e[1], ring[i], ring[(i + 1) % len(ring)]) for i in range(len(ring))) < 0.6 for e in ends)
            inside = P.point_in_poly(mid[0] - n[0] * (1.5 + inset), mid[1] - n[1] * (1.5 + inset), ring)
            if near and inside:
                on_wall = True
                break
        if not on_wall:
            probs.append("Q1 not on a building wall")
        # Q2: no landmark behind (storefronts.wall_ok's probes).
        for d in (2.0, 5.0, 8.0):
            if any(P.point_in_poly(mid[0] - n[0] * d, mid[1] - n[1] * d, m) for m in marks):
                probs.append("Q2 a landmark behind")
                break
        # Q3/Q4: the depth out front.
        out = 0.2
        if not fit.get("flush"):
            if fit.get("room", 0.0) >= OUT_OF["awning"] and not fit.get("arcade") and not fit.get("piers"):
                out = max(out, OUT_OF["awning"])
            if fit.get("room", 0.0) >= 1.0:
                out = max(out, OUT_OF["display"])
            if fit.get("terrace", 0.0) >= 2.4:
                out = max(out, min(fit["terrace"], 4.2))
        if fit.get("garden_awning"):
            out = max(out, float(fit["garden_awning"][1]) + 0.1)
        if fit.get("piers") or fit.get("corner"):
            out = max(out, OUT_OF["blade"])
        w = math.hypot(b[0] - a[0], b[1] - a[1])
        ux, uz = (b[0] - a[0]) / w, (b[1] - a[1]) / w
        hits = Counter()
        for k in range(11):
            t = k / 10
            for dv in (0.3, out * 0.5, out):
                x = a[0] + (b[0] - a[0]) * t + n[0] * (dv - back)
                z = a[1] + (b[1] - a[1]) * t + n[1] * (dv - back)
                if solids.cycle.near(x, z, 0.0):
                    hits["bike path"] += 1
                hit = solids.segs.near(x, z, 0.0, skip=("building", "kerb ramp", "kerb", "carriageway"))
                if hit and dv > 0.5:
                    hits[hit[0]] += 1
            # the walking strip: WALK m past the deepest element must not reach the carriageway.
            x = a[0] + (b[0] - a[0]) * t + n[0] * (out + WALK - back)
            z = a[1] + (b[1] - a[1]) * t + n[1] * (out + WALK - back)
            if solids.polys.inside(x, z) == "carriageway" or solids.segs.near(x, z, 0.0, skip=("building",)) == ("carriageway", 0) or \
                    (solids.segs.near(x, z, 0.0, skip=("building",)) or ("",))[0] == "carriageway":
                hits["walking strip"] += 1
        if hits["walking strip"]:
            probs.append("Q3 walking strip cut (%d of 11)" % hits.pop("walking strip"))
        else:
            hits.pop("walking strip", None)
        if hits:
            probs.append("Q4 out front on " + ", ".join("%s" % k for k in hits))
        # Q5: overlap with another front on the same wall line.
        for (a2, b2) in spans:
            for p in (a, b, mid):
                if seg_dist(p[0], p[1], a2, b2) < 0.3 and not (p == a2 or p == b2):
                    probs.append("Q5 overlaps another front")
                    break
        spans.append((a, b))
        bad += 1 if probs else 0
        print("%-8s %-18s %-10s %5.1f m out %.1f m: %s" % ("FAIL" if probs else "ok", f["spot"], f["style"], w, out, "; ".join(probs) or "clean"))
    print("front_slots check (%s): %d fronts, %d with problems" % (variant, len(fronts), bad))
    return bad


def main(argv):
    opts = dict(a.split("=", 1) for a in argv if a.startswith("--") and "=" in a)
    if "--check" in opts:
        sys.exit(1 if check(opts["--check"], opts.get("--variant", "v1"), opts.get("--walls")) else 0)
    if "--study-slots" in opts:
        return study_slots(opts["--study-slots"], Path(opts.get("--out", str(ROOT / "build" / "fronts" / "study"))))
    if "--drawn" in opts:
        return merge_drawn(opts["--drawn"], opts.get("--study", str(ROOT / "game" / "data" / "front_study.json")))
    street = opts.get("--street", "Marszałkowska")
    p0 = tuple(float(v) for v in opts.get("--from", "-851.6,494.6").split(","))
    p1 = tuple(float(v) for v in opts.get("--to", "-414.0,1565.0").split(","))
    out_dir = Path(opts.get("--out", str(ROOT / "build" / "fronts")))
    zones = json.load(open(opts["--zones"])) if "--zones" in opts else {}
    data = json.load(open(MAP))
    lod2 = None
    if (MAP.parent / "lod2.json").exists():
        lod2 = json.load(open(MAP.parent / "lod2.json"))
    solids = P.Solids(data, lod2)
    # The stretch: the street's centre lines whose points project between the two ends.
    ax, az = p1[0] - p0[0], p1[1] - p0[1]
    ln = math.hypot(ax, az)
    ux, uz = ax / ln, az / ln

    def along(x, z):
        return (x - p0[0]) * ux + (z - p0[1]) * uz

    centre = []
    for r in data["roads"]:
        if r.get("name") != street:
            continue
        pts = pairs(r["p"])
        for a, b in zip(pts, pts[1:]):
            if -40 <= along(*a) <= ln + 40 or -40 <= along(*b) <= ln + 40:
                centre.append((a, b, r["w"]))
    named = defaultdict(list)   # the other roads, for corners
    for r in data["roads"]:
        if r.get("name") and r.get("name") != street:
            pts = pairs(r["p"])
            for a, b in zip(pts, pts[1:]):
                named[r["name"]].append((a, b))

    def street_dist(x, z):
        return min((seg_dist(x, z, a, b) - w * 0.5 for a, b, w in centre), default=math.inf)

    zone_rings = []   # (key, bbox, ring): a site's value is its outline rings, flat x, z lists
    for key, rings in zones.items():
        for ring in (rings if rings and isinstance(rings[0], list) else [rings]):
            pts = pairs(ring)
            if len(pts) >= 3:
                xs = [q[0] for q in pts]
                zs = [q[1] for q in pts]
                zone_rings.append((key, (min(xs), min(zs), max(xs), max(zs)), pts))

    def zone_of(x, z):
        for key, (x0, z0, x1, z1), pts in zone_rings:
            if x0 <= x <= x1 and z0 <= z <= z1 and P.point_in_poly(x, z, pts):
                return key
        return ""

    photo = [(f.get("name", ""), pairs(f["outline"])) for f in json.load(open(ROOT / "game" / "data" / "photo_fronts.json"))]
    sf_ids = set()
    for f in (ROOT / "game" / "data" / "street_fronts").glob("*.json"):
        for h in json.load(open(f)).get("houses", []):
            sf_ids.add(int(str(h["id"]).rsplit("_", 1)[1]))
    shops = [p for p in data["pois"] if p["k"] in COMMERCE]
    spots = []
    for bi, b in enumerate(data["buildings"]):
        ring = pairs(b["p"])
        if len(ring) < 3:
            continue
        cx = sum(q[0] for q in ring) / len(ring)
        cz = sum(q[1] for q in ring) / len(ring)
        if not (-30 <= along(cx, cz) <= ln + 30) or street_dist(cx, cz) > REACH + 40:
            continue
        area2 = sum(ring[i][0] * ring[(i + 1) % len(ring)][1] - ring[(i + 1) % len(ring)][0] * ring[i][1] for i in range(len(ring)))
        sgn = 1.0 if area2 > 0 else -1.0    # CCW: the outward normal is to the right of a->b
        for i in range(len(ring)):
            a, bb = ring[i], ring[(i + 1) % len(ring)]
            ex, ez = bb[0] - a[0], bb[1] - a[1]
            el = math.hypot(ex, ez)
            if el < MIN_WALL:
                continue
            nx, nz = ez / el * sgn, -ex / el * sgn
            n_cut = max(1, round(el / SPOT))
            for k in range(n_cut):
                t0, t1 = k / n_cut, (k + 1) / n_cut
                mx = a[0] + ex * (t0 + t1) * 0.5
                mz = a[1] + ez * (t0 + t1) * 0.5
                # March out: the first thing in the way, the bike path, the carriageway.
                free = None
                depth = None
                cycle = None
                blocker = ""
                s = 0.4
                while s <= REACH:
                    x, z = mx + nx * s, mz + nz * s
                    if solids.polys.inside(x, z, skip=()) == "building" and s > 1.0:
                        break
                    if street_dist(x, z) <= 0.0 or solids.polys.inside(x, z) == "carriageway":
                        depth = s
                        break
                    if cycle is None and solids.cycle.near(x, z, 0.0):
                        cycle = s
                    if free is None:
                        hit = solids.segs.near(x, z, 0.0, skip=("building", "kerb ramp"))
                        if hit:
                            free = s
                            blocker = hit[0]
                    s += STEP
                if depth is None:
                    continue
                if free is None:
                    free = depth
                corner_road = ""
                for end in (a, bb):
                    for name, segs in named.items():
                        if any(seg_dist(end[0], end[1], p, q) < 14.0 for p, q in segs):
                            corner_road = name
                            break
                    if corner_road:
                        break
                inx, inz = mx - nx * 1.5, mz - nz * 1.5
                site = zone_of(inx, inz)
                host = ("site:" + site) if site else ""
                if not host:
                    for nm, pts in photo:
                        if P.point_in_poly(inx, inz, pts):
                            host = "photo:" + nm
                            break
                if not host:
                    host = "street_front" if bi in sf_ids else "plain"
                near = []
                p_a = (a[0] + ex * t0, a[1] + ez * t0)
                p_b = (a[0] + ex * t1, a[1] + ez * t1)
                for p in shops:
                    if seg_dist(p["x"], p["z"], p_a, p_b) < 8.0:
                        near.append(p["k"] + ("/" + p["t"] if p.get("t") else "") + ("@" + p["c"] if p.get("c") else ""))
                walk_left = min(free, depth) - WALK
                if site in ARCADE_SITES:
                    situation = "arcade"
                elif min(free, depth) < 1.2 + WALK:
                    situation = "no room"
                elif corner_road and (k == 0 or k == n_cut - 1):
                    situation = "corner"
                elif free - WALK >= TERRACE and depth >= 6.0:
                    situation = "terrace"
                else:
                    situation = "plain"
                spots.append({
                    "b": bi, "h": b.get("h", 0.0), "at": [round(mx, 1), round(mz, 1)], "n": [round(nx, 3), round(nz, 3)],
                    "len": round(el / n_cut, 1), "s": round(along(mx, mz)), "side": "E" if (nx * uz - nz * ux) < 0 else "W",
                    "host": host, "corner": corner_road, "depth": round(depth, 1), "free": round(free, 1),
                    "blocker": blocker, "cycle": None if cycle is None else round(cycle, 1),
                    "room": round(walk_left, 1), "shops": near, "situation": situation})
    spots.sort(key=lambda r: (r["side"], r["s"]))
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "slots.json").write_text(json.dumps({"street": street, "from": p0, "to": p1, "spots": spots}, ensure_ascii=False, indent=1))
    sit = Counter(r["situation"] for r in spots)
    hosts = Counter(r["host"].split(":")[0] for r in spots)
    lines = ["# Front spots on %s (%.0f m)" % (street, ln), "",
             "%d spots: %s. Hosts: %s." % (len(spots), ", ".join("%s %d" % kv for kv in sit.most_common()),
                                           ", ".join("%s %d" % kv for kv in hosts.most_common())), "",
             "| side | m | host | situation | wall m | pavement m | free m | blocker | bike path m | corner with | shops |",
             "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |"]
    for r in spots:
        lines.append("| %s | %d | %s | %s | %.1f | %.1f | %.1f | %s | %s | %s | %s |" % (
            r["side"], r["s"], r["host"], r["situation"], r["len"], r["depth"], r["free"], r["blocker"] or "",
            "" if r["cycle"] is None else r["cycle"], r["corner"], ", ".join(r["shops"])))
    (out_dir / "slots.md").write_text("\n".join(lines) + "\n")
    print("front_slots: %d spots on %s (%s) -> %s" % (len(spots), street, ", ".join("%s %d" % kv for kv in sit.most_common()), out_dir))


if __name__ == "__main__":
    main(sys.argv[1:])
