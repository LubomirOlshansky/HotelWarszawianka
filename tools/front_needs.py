#!/usr/bin/env python3
"""Where street fronts are missing: every generic building wall a driver sees, ranked.

    python3 -I tools/front_needs.py [--zones=PATH] [--out=DIR] [--top=N]

    --zones=PATH  site outlines written by `godot --headless --path game --script
                  res://tools/export_sites.gd -- --zones=PATH` (without it Godot is run for them;
                  GODOT names the binary, default `godot`)
    --out=DIR     where to write needs.json and needs.md (default build/fronts/, gitignored)
    --top=N       how many rows needs.md lists (default 100)

F, 2026-12-05: "plan the next 100 buildings and fronts ... an agent way to integrate fronts where we
need them" (plan: docs/design/street-fronts.md). Step 1 of the street-fronts pipeline: find the walls.

A wall counts when it is 5 m long or more, its building is 6 m tall or more, and a line out of
its middle reaches a driving road within REACH m before it hits another building. Its score is
length x height (capped at H_CAP) x the road's weight (ROAD_WEIGHT), less beyond 18 m. A wall
whose outside (1.5 m out) is inside another building 5 m tall or more is a party wall and scores
nothing, the rule tools/photo_fronts_party.py keeps for the photo fronts.

A building is done when its centre (or most of its corners) lies inside an outline some landmark site claims (models,
skins, photo fronts, kit blocks, quiet sites): outlines, never boxes, since a riverside site's
box covers two square kilometres. Buildings inside docs/fronts/claims.json (other lanes' areas)
are left out. Touching buildings on the same street, housing and one-offs apart, form a row;
housing rows are what the pipeline dresses, one-off rows go to the modelling queue.

Writes needs.json ({rows: [...], sets: [...]}) and needs.md. Standard library only.
"""
import json
import math
import os
import subprocess
import sys
import tempfile
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAP = ROOT / "game" / "map" / "centrum.json"
ZONES = ROOT / "game" / "data" / "house_types.json"
CLAIMS = ROOT / "docs" / "fronts" / "claims.json"

ROAD_WEIGHT = {"trunk": 3.5, "primary": 3.0, "secondary": 2.5, "tertiary": 1.6, "primary_link": 1.5,
        "secondary_link": 1.2, "tertiary_link": 0.8, "residential": 0.6, "living_street": 0.4,
        "unclassified": 0.6, "pedestrian": 0.7}
REACH = 45        # m, the furthest road a wall can face
H_CAP = 30.0      # m, a taller wall is seen no more from the street
MIN_WALL = 5.0    # m
MIN_H = 6.0       # m
PARTY = 1.5       # m out of a wall: another building there makes it a party wall
CELL = 20.0
ONE_OFF = {"office", "government", "school", "hospital", "commercial", "university", "retail", "public",
        "civic", "hotel", "church", "college", "train_station", "ruins", "industrial", "palace"}
SKIP_KIND = {"steps", "roof", "garage", "garages"}
SET_MAX = 40      # houses in one street set


def cells(x0: float, z0: float, x1: float, z1: float):
    for cx in range(int(math.floor(x0 / CELL)), int(math.floor(x1 / CELL)) + 1):
        for cz in range(int(math.floor(z0 / CELL)), int(math.floor(z1 / CELL)) + 1):
            yield cx, cz


def cell(x: float, z: float):
    return int(math.floor(x / CELL)), int(math.floor(z / CELL))


def ring(flat: list) -> list:
    return [(flat[i], flat[i + 1]) for i in range(0, len(flat) - 1, 2)]


def inside(pt, poly) -> bool:
    x, z = pt
    c = False
    n = len(poly)
    for i in range(n):
        x1, z1 = poly[i]
        x2, z2 = poly[(i + 1) % n]
        if (z1 > z) != (z2 > z) and x < (x2 - x1) * (z - z1) / (z2 - z1) + x1:
            c = not c
    return c


def area(poly) -> float:
    return 0.5 * sum(poly[i][0] * poly[(i + 1) % len(poly)][1] - poly[(i + 1) % len(poly)][0] * poly[i][1]
            for i in range(len(poly)))


def seg_dist(p, a, b) -> float:
    dx, dz = b[0] - a[0], b[1] - a[1]
    ll = dx * dx + dz * dz
    t = 0.0 if ll == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / ll))
    return math.hypot(p[0] - a[0] - t * dx, p[1] - a[1] - t * dz)


class PolyIndex:
    """Polygons on a grid, for point-in-polygon lookups."""

    def __init__(self):
        self.grid = defaultdict(list)
        self.items = []

    def add(self, poly, tag) -> None:
        i = len(self.items)
        self.items.append((poly, tag))
        xs = [q[0] for q in poly]
        zs = [q[1] for q in poly]
        for c in cells(min(xs), min(zs), max(xs), max(zs)):
            self.grid[c].append(i)

    def hit(self, pt, skip=None):
        for i in self.grid.get(cell(*pt), ()):
            poly, tag = self.items[i]
            if tag != skip and inside(pt, poly):
                return tag
        return None


def covered(index: "PolyIndex", q: list, cx: float, cz: float):
    """The site whose outline holds this building: its centre, or most of its corners pulled 0.5 m in
    (a concave footprint's vertex centre can fall outside the outline that draws it)."""
    tag = index.hit((cx, cz))
    if tag is not None:
        return tag
    votes = Counter()
    for x, z in q:
        d = math.hypot(cx - x, cz - z) or 1.0
        t = index.hit((x + (cx - x) * 0.5 / d, z + (cz - z) * 0.5 / d))
        if t is not None:
            votes[t] += 1
    if votes:
        tag, n = votes.most_common(1)[0]
        if n * 2 >= len(q):
            return tag
    return None


def site_zones(path: str | None) -> dict:
    if path:
        return json.loads(Path(path).read_text())
    godot = os.environ.get("GODOT", "godot")
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / "zones.json"
        subprocess.run([godot, "--headless", "--path", str(ROOT / "game"), "--script", "res://tools/export_sites.gd",
                "--", "--list=" + str(Path(tmp) / "sites.json"), "--zones=" + str(out)], check=True,
                stdout=subprocess.DEVNULL)
        return json.loads(out.read_text())


def road_lookup(data: dict):
    """Index the driving roads for the outward wall rays."""
    roads = defaultdict(list)
    for r in data["roads"]:
        w = ROAD_WEIGHT.get(r["k"])
        if not w:
            continue
        p = r["p"]
        for i in range(0, len(p) - 2, 2):
            a, b = (p[i], p[i + 1]), (p[i + 2], p[i + 3])
            seg = (a, b, r.get("w", 6.0) / 2.0, w, r.get("name", "") or r["k"])
            for c in cells(min(a[0], b[0]), min(a[1], b[1]), max(a[0], b[0]), max(a[1], b[1])):
                roads[c].append(seg)

    def road_at(pt):
        best = None
        for s in roads.get(cell(*pt), ()):
            if seg_dist(pt, s[0], s[1]) - s[2] <= 1.0 and (best is None or s[3] > best[3]):
                best = s
        return best

    return road_at


def street_walls(i, q, height, tall, road_at):
    """Return the road-facing walls, street scores and total score of one footprint."""
    sgn = 1.0 if area(q) > 0 else -1.0
    score = 0.0
    streets = Counter()
    walls = []
    for k in range(len(q)):
        p0, p1 = q[k], q[(k + 1) % len(q)]
        ln = math.hypot(p1[0] - p0[0], p1[1] - p0[1])
        if ln < MIN_WALL:
            continue
        tx, tz = (p1[0] - p0[0]) / ln, (p1[1] - p0[1]) / ln
        nx, nz = tz * sgn, -tx * sgn
        m = ((p0[0] + p1[0]) / 2.0, (p0[1] + p1[1]) / 2.0)
        if tall.hit((m[0] + nx * PARTY, m[1] + nz * PARTY), i) is not None:
            continue
        hit = None
        for t in range(2, REACH + 1, 2):
            pt = (m[0] + nx * t, m[1] + nz * t)
            if t > 3 and tall.hit(pt, i) is not None:
                break
            s = road_at(pt)
            if s:
                hit = (t, s)
                break
        if not hit:
            continue
        t, s = hit
        v = ln * min(height, H_CAP) * s[3] * (1.0 if t <= 18 else max(0.35, 1.0 - (t - 18) / 40.0))
        score += v
        streets[s[4]] += v
        walls.append({"a": [round(p0[0], 1), round(p0[1], 1)], "b": [round(p1[0], 1), round(p1[1], 1)],
                "len": round(ln, 1), "road": s[4], "dist": t, "v": round(v)})
    return walls, streets, score


def main(argv: list) -> int:
    args = dict(a[2:].split("=", 1) if "=" in a else (a[2:], "") for a in argv if a.startswith("--"))
    if "help" in args:
        print(__doc__)
        return 0
    data = json.loads(MAP.read_text())
    zones = site_zones(args.get("zones"))
    claims = json.loads(CLAIMS.read_text()) if CLAIMS.exists() else {"areas": []}
    house_zones = json.loads(ZONES.read_text())["zones"]

    road_at = road_lookup(data)

    blds = data["buildings"]
    polys = [ring(b["p"]) for b in blds]
    tall = PolyIndex()
    for i, (b, q) in enumerate(zip(blds, polys)):
        if len(q) >= 3 and b["h"] >= 5.0:
            tall.add(q, i)
    done = PolyIndex()
    for key, outlines in zones.items():
        for flat in outlines:
            if len(flat) >= 6:
                done.add(ring(flat), key)
    claimed = PolyIndex()
    for a in claims.get("areas", []):
        claimed.add(ring(a["p"]), a["owner"])
    zone_idx = PolyIndex()
    for z in house_zones:
        p = json.loads(z["p"]) if isinstance(z["p"], str) else z["p"]
        zone_idx.add(ring(p), z["id"])

    houses = []
    for i, (b, q) in enumerate(zip(blds, polys)):
        if len(q) < 3 or b["h"] < MIN_H or b["kind"] in SKIP_KIND:
            continue
        a = area(q)
        if abs(a) < 60.0:
            continue
        walls, streets, score = street_walls(i, q, b["h"], tall, road_at)
        cx = sum(p[0] for p in q) / len(q)
        cz = sum(p[1] for p in q) / len(q)
        if score <= 0.0:
            continue
        houses.append({"i": i, "name": b["name"], "kind": b["kind"], "h": b["h"], "x": round(cx), "z": round(cz),
                "score": round(score), "street": streets.most_common(1)[0][0], "walls": walls,
                "done": covered(done, q, cx, cz), "claim": claimed.hit((cx, cz)), "zone": zone_idx.hit((cx, cz)) or ""})

    todo = [h for h in houses if not h["done"] and not h["claim"]]
    # Rows: touching houses on the same street, housing and one-offs apart.
    par = list(range(len(todo)))

    def root(a: int) -> int:
        while par[a] != a:
            par[a] = par[par[a]]
            a = par[a]
        return a

    boxes = []
    grid = defaultdict(list)
    for k, h in enumerate(todo):
        q = polys[h["i"]]
        bx = (min(p[0] for p in q), min(p[1] for p in q), max(p[0] for p in q), max(p[1] for p in q))
        boxes.append(bx)
        for c in cells(*bx):
            grid[c].append(k)
    for k, bx in enumerate(boxes):
        for c in cells(*bx):
            for j in grid[c]:
                if j <= k:
                    continue
                o = boxes[j]
                if (bx[0] - 2 <= o[2] and o[0] - 2 <= bx[2] and bx[1] - 2 <= o[3] and o[1] - 2 <= bx[3]
                        and todo[k]["street"] == todo[j]["street"]
                        and (todo[k]["kind"] in ONE_OFF) == (todo[j]["kind"] in ONE_OFF)):
                    par[root(k)] = root(j)
    groups = defaultdict(list)
    for k, h in enumerate(todo):
        groups[root(k)].append(h)
    pois = [p for p in data["pois"] if p.get("name")]

    def near_name(x: float, z: float) -> str:
        best, bd = "", 25.0
        for p in pois:
            d = math.hypot(p["x"] - x, p["z"] - z)
            if d < bd:
                best, bd = p["name"], d
        return best

    rows = []
    for g in groups.values():
        sc = sum(h["score"] for h in g)
        x = sum(h["x"] * h["score"] for h in g) / sc
        z = sum(h["z"] * h["score"] for h in g) / sc
        names = [h["name"] for h in g if h["name"]]
        rows.append({"score": sc, "how": "model" if g[0]["kind"] in ONE_OFF else "fronts", "street": g[0]["street"],
                "name": names[0] if names else near_name(x, z), "x": round(x), "z": round(z),
                "zone": Counter(h["zone"] for h in g).most_common(1)[0][0], "hmax": max(h["h"] for h in g),
                "houses": [{"i": h["i"], "kind": h["kind"], "h": h["h"], "walls": h["walls"]} for h in g]})
    rows.sort(key=lambda r: -r["score"])
    # Street sets: a street's housing rows in rank order, at most SET_MAX houses a set.
    sets = []
    by_street = defaultdict(list)
    for n, r in enumerate(rows):
        r["rank"] = n + 1
        if r["how"] == "fronts":
            by_street[r["street"]].append(r)
    for street, rs in by_street.items():
        cur = []
        for r in rs:
            if cur and sum(len(c["houses"]) for c in cur) + len(r["houses"]) > SET_MAX:
                sets.append(cur)
                cur = []
            cur.append(r)
        if cur:
            sets.append(cur)
    sets = [{"street": s[0]["street"], "score": sum(r["score"] for r in s), "rows": [r["rank"] for r in s],
            "houses": sum(len(r["houses"]) for r in s)} for s in sets]
    sets.sort(key=lambda s: -s["score"])

    seen = sum(h["score"] for h in houses)
    generic = sum(h["score"] for h in todo)
    out = Path(args.get("out") or ROOT / "build" / "fronts")
    out.mkdir(parents=True, exist_ok=True)
    (out / "needs.json").write_text(json.dumps({"rows": rows, "sets": sets}, ensure_ascii=False))
    top = int(args.get("top") or 100)
    md = ["# Street fronts still missing", "",
            f"{len(houses)} buildings face a driving road; {len(todo)} have no site and no other lane's claim "
            f"({round(100 * generic / max(seen, 1))} % of what a driver sees).", "",
            "| Rank | How | Row | Street | Zone | Houses | Top (m) | x, z |", "| --- | --- | --- | --- | --- | --- | --- | --- |"]
    for r in rows[:top]:
        md.append(f"| {r['rank']} | {r['how']} | {r['name']} | {r['street']} | {r['zone']} | {len(r['houses'])} | "
                f"{round(r['hmax'])} | {r['x']}, {r['z']} |")
    md += ["", "## Street sets (housing)", "", "| Street | Houses | Rows |", "| --- | --- | --- |"]
    for s in sets[:40]:
        md.append(f"| {s['street']} | {s['houses']} | {', '.join(str(n) for n in s['rows'][:12])} |")
    (out / "needs.md").write_text("\n".join(md) + "\n")
    print(f"front_needs: {len(houses)} seen, {len(todo)} generic ({round(100 * generic / max(seen, 1))} %), "
            f"{len(rows)} rows, {len(sets)} street sets -> {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
