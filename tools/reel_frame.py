"""What is in a reel's frame: every house with its model status, the yards, streets, trams and life.

Usage:
    python3 -I tools/reel_frame.py SHOT.png [--out=DIR] [--sites=sites.json --zones=zones.json]
    python3 -I tools/reel_frame.py --flags="--cam=55.30,4.75,28.13 --yaw=61.25 --pitch=-14.75 --size=154.23"
    python3 -I tools/reel_frame.py --flags="..." --game=STILL.png --real=refs/NAME/3dtiles/NAME_frame.png --out=refs/NAME/pairs
    python3 -I tools/reel_frame.py --triple=OUT.jpg --before=OLD.png --after=NEW.png --real=refs/NAME/3dtiles/NAME_frame.png [--title="..."] [--note="..."]
    python3 -I tools/reel_frame.py --numbered=OUT.jpg --shot=SHOT.png --frame=NEW.png --key=KEY.txt [--title="..."]
    python3 -I tools/reel_frame.py --match=DIR --key=KEY.txt --frame=NEW.png --real=refs/NAME/3dtiles/NAME_frame.png
    python3 -I tools/reel_frame.py --marked=DIR/match.md
    python3 -I tools/reel_frame.py --selftest

The first step of a still-shot reel (skill `still-reel`). SHOT is a Promo Mode screenshot (its stamp
gives the camera, tools/promo_shot.py); --flags takes the same camera as game flags instead. It works
from the committed map and the site list alone: no render, about 10 s plus a minute for the site list
(game/tools/export_sites.gd through GODOT; --sites and --zones reuse lists it wrote).

It draws the houses as boxes (outline x height) into a small depth picture from the game's
orthographic camera, so each house gets the share of the frame it really fills and one hidden behind
another drops out. It writes to DIR (default build/reel/):

    frame.md     the draft ledger: houses by share with status, open ground, streets, trams, places
    frame.json   the same as data
    labels.png   the screenshot's frame (or the boxes) with the ledger's numbers on it (needs Pillow)

--real is the same view of the real place (`node tools/tiles3d/render.mjs --slug=NAME --frame="FLAGS"`,
Google 3D Tiles: keep the pair sheets under refs/, never in a PR, a post or the shared folder). The two
pictures are cut into the same 3 x 5 cells, real left and game right, one sheet a row:

    pair_1.jpg .. pair_5.jpg   the rows from the top; cells A, B, C from the left
    compare.md                 one line a cell with the houses in it, a verdict to fill in for each

Cells, not houses, because what a frame misses is what the map does not list: yard houses, a tower
behind a roof, trees. --game takes the picture to judge (a scout still) when it is not SHOT.

--triple makes the one picture F is shown of a place: before, after and the real view from the same
camera, side by side. --note says what is out of date in the real view (3D Tiles can be years old).
It holds Google imagery with its credit line: F's private project only, never the repo or a public place.

--marked=match.md fails while a row has no mark, or a 0 is left: the end of pass 2.

--numbered makes the other picture F is shown of a place: F's own screenshot and the same frame, both with the
same number on every building we named, and the names. KEY.txt has one line a building, "U V name", U and V
the label's place as shares of the frame (frame.json's `px`), numbered from the top of the file. End a line
with " @ U V" when the building sits elsewhere on the screenshot, or " @ -" when it wasn't there yet.

--match is the second look, after the building (skill `place-match`): every named thing of KEY.txt is cut out of the
new frame and of the real view at the same spot, magnified and side by side, six to a sheet (match_1.jpg ..), and
match.md gets a row for each with marks to fill in: shape, front, roof, colour, what stands by it. A match.md that is
there already is kept: later rounds add their marks to it. DIR holds Google imagery, so refs/ or outside the repository.

Status is a proposal, checked by eye on the scout still:
    READY   a model of its own with a 3D Tiles spec and a night check
    CHECK   built, but from photos only, without a night check, or as LoD2 with a skin or photo fronts
    MODEL   a street-block kit house, or a plain house nobody has touched
Old Town houses show as MODEL though the game paints them by its own street list, and new blocks
inside one site (Towarowa 22) are not listed.
Trees, decks and real roof shapes are not in the depth picture: a house behind trees still counts,
and heights are the map's. Ground reads the map's areas; "unnamed" ground is ground the map does not
explain, which is where frames look unfinished.
"""
import json
import math
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))

ROWS = 384            # the depth picture's height; its width follows the frame's ratio
GROUND_STEP = 3       # ground is classified on every third pixel
FAR = 1500.0          # m behind the focus the picture still looks for houses
MIN_SHARE = 0.002     # houses under 0.2 % of the frame are counted, not listed
MIN_GROUND = 0.006    # patches of ground under 0.6 % are not listed
CELLS = (3, 5)        # columns and rows of the real/game comparison
RANK = {"model": 0, "tower": 1, "skin": 2, "front": 3, "block": 4, "quiet": 5}
BUS_ROADS = {"primary", "secondary", "tertiary"}


def area_of(p):
    n = len(p) // 2
    return abs(sum(p[2 * i] * p[(2 * i + 3) % (2 * n)] - p[(2 * i + 2) % (2 * n)] * p[2 * i + 1]
                   for i in range(n))) / 2.0


def centre(p):
    n = len(p) // 2
    return sum(p[0::2]) / n, sum(p[1::2]) / n


def inside(x, z, p):
    hit, n = False, len(p)
    jx, jz = p[n - 2], p[n - 1]
    for i in range(0, n, 2):
        ix, iz = p[i], p[i + 1]
        if (iz > z) != (jz > z) and x < (jx - ix) * (z - iz) / (jz - iz) + ix:
            hit = not hit
        jx, jz = ix, iz
    return hit


def seg_dist(x, z, ax, az, bx, bz):
    dx, dz = bx - ax, bz - az
    q = dx * dx + dz * dz
    t = 0.0 if q == 0 else max(0.0, min(1.0, ((x - ax) * dx + (z - az) * dz) / q))
    return math.hypot(x - ax - t * dx, z - az - t * dz)


class Camera:
    """The game's orthographic free view (follow_camera.gd free_view): SIZE is the view's height."""

    def __init__(self, x, y, z, yaw, pitch, size, ratio):
        self.f = (x, y, z)
        a, p = math.radians(yaw), math.radians(pitch)
        self.right = (math.cos(a), 0.0, -math.sin(a))
        self.up = (math.sin(a) * math.sin(p), math.cos(p), math.cos(a) * math.sin(p))
        self.back = (math.sin(a) * math.cos(p), -math.sin(p), math.cos(a) * math.cos(p))
        self.size, self.ratio, self.near = size, ratio, size * 1.6
        self.h = ROWS
        self.w = max(1, round(ROWS * ratio))
        self.k = ROWS / size  # pixels a metre

    def project(self, x, y, z):
        """Pixel column, pixel row and depth towards the camera (m, larger is closer)."""
        d = (x - self.f[0], y - self.f[1], z - self.f[2])
        u, v, t = (sum(a * b for a, b in zip(d, ax)) for ax in (self.right, self.up, self.back))
        return self.w / 2 + u * self.k, self.h / 2 - v * self.k, t

    def at_height(self, c, r, y):
        """The world x, z and depth of pixel (c, r) on the level plane Y."""
        u, v = (c - self.w / 2) / self.k, (self.h / 2 - r) / self.k
        t = (y - self.f[1] - self.up[1] * v) / self.back[1]
        return (self.f[0] + self.right[0] * u + self.up[0] * v + self.back[0] * t,
                self.f[2] + self.right[2] * u + self.up[2] * v + self.back[2] * t, t)


class Terrain:
    def __init__(self, t=None):
        self.t = t

    def at(self, x, z):
        t = self.t
        if t is None:
            return 0.0
        fx = min(max((x - t["x0"]) / t["step"], 0.0), t["nx"] - 1.001)
        fz = min(max((z - t["z0"]) / t["step"], 0.0), t["nz"] - 1.001)
        i, j = int(fx), int(fz)
        a, b, h, n = fx - i, fz - j, t["h"], t["nx"]
        return ((h[j * n + i] * (1 - a) + h[j * n + i + 1] * a) * (1 - b)
                + (h[(j + 1) * n + i] * (1 - a) + h[(j + 1) * n + i + 1] * a) * b)


class Depth:
    """The small picture: per pixel the closest thing's depth and its number."""

    def __init__(self, cam, ground):
        self.cam, self.ground = cam, ground
        self.t = [-1e9] * (cam.w * cam.h)
        self.id = [-1] * (cam.w * cam.h)

    def put(self, c, r, t, n):
        i = r * self.cam.w + c
        if self.t[i] < t < self.cam.near:
            self.t[i], self.id[i] = t, n

    def box(self, outline, y0, y1, n):
        """One house: its walls column by column, then its flat roof row by row."""
        cam, pts = self.cam, []
        for i in range(0, len(outline), 2):
            pts.append((outline[i], outline[i + 1]))
        for (ax, az), (bx, bz) in zip(pts, pts[1:] + pts[:1]):
            ca, ra, ta = cam.project(ax, y0, az)
            cb, rb, tb = cam.project(bx, y0, bz)
            if abs(cb - ca) < 1e-6:
                continue
            rise = (y1 - y0) * cam.up[1] * cam.k
            lift = (y1 - y0) * cam.back[1]
            for c in range(max(0, math.ceil(min(ca, cb) - 0.5)), min(cam.w - 1, math.floor(max(ca, cb) - 0.5)) + 1):
                s = (c + 0.5 - ca) / (cb - ca)
                foot, t = ra + (rb - ra) * s, ta + (tb - ta) * s
                for r in range(max(0, math.ceil(foot - rise - 0.5)), min(cam.h - 1, math.floor(foot - 0.5)) + 1):
                    self.put(c, r, t + lift * (foot - r - 0.5) / max(rise, 1e-6), n)
        top = [cam.project(x, y1, z) for x, z in pts]
        for r in range(max(0, math.ceil(min(p[1] for p in top) - 0.5)),
                       min(cam.h - 1, math.floor(max(p[1] for p in top) - 0.5)) + 1):
            y, xs = r + 0.5, []
            for (c0, r0, _), (c1, r1, _) in zip(top, top[1:] + top[:1]):
                if (r0 > y) != (r1 > y):
                    xs.append(c0 + (c1 - c0) * (y - r0) / (r1 - r0))
            xs.sort()
            for a, b in zip(xs[0::2], xs[1::2]):
                for c in range(max(0, math.ceil(a - 0.5)), min(cam.w - 1, math.floor(b - 0.5)) + 1):
                    self.put(c, r, cam.at_height(c + 0.5, y, y1)[2], n)

    def ground_at(self, c, r):
        """Where pixel (c, r) meets the terrain: a few steps from the focus height settle it."""
        y = self.cam.f[1]
        for _ in range(8):
            x, z, t = self.cam.at_height(c + 0.5, r + 0.5, y)
            y += 0.7 * (self.ground.at(x, z) - y)
        return x, z, t

    def sees(self, x, y, z, slack=4.0):
        """Whether the point is in the frame with no house in front of it."""
        c, r, t = self.cam.project(x, y, z)
        c, r = math.floor(c), math.floor(r)
        if not (0 <= c < self.cam.w and 0 <= r < self.cam.h) or t >= self.cam.near:
            return False
        return self.t[r * self.cam.w + c] <= t + slack


class Boxes:
    """Which of many shapes may hold a point: a 40 m grid of their boxes."""

    def __init__(self, items, reach=0.0):
        self.cells = {}
        for n, p in enumerate(items):
            xs, zs = p[0::2], p[1::2]
            for i in range(int((min(xs) - reach) // 40), int((max(xs) + reach) // 40) + 1):
                for j in range(int((min(zs) - reach) // 40), int((max(zs) + reach) // 40) + 1):
                    self.cells.setdefault((i, j), []).append(n)

    def near(self, x, z):
        return self.cells.get((int(x // 40), int(z // 40)), ())


def cam_from_flags(text, ratio):
    got = dict(re.findall(r"--(cam|yaw|pitch|size)=(\S+)", text))
    pos = [float(v) for v in got.get("cam", "").split(",") if v]
    if len(pos) != 3 or not {"yaw", "pitch", "size"} <= set(got):
        sys.exit("reel_frame: --flags needs --cam=X,Y,Z --yaw= --pitch= --size=")
    if float(got["pitch"]) > -3.0:
        sys.exit("reel_frame: the camera must look down (--pitch under -3)")
    return Camera(*pos, float(got["yaw"]), float(got["pitch"]), float(got["size"]), ratio)


def site_files(sites, zones):
    """The live site list and outlines, from the game itself unless both files are given."""
    if sites and zones:
        return sites, zones
    out = os.path.join(ROOT, "build", "models")
    os.makedirs(out, exist_ok=True)
    sites, zones = os.path.join(out, "sites.json"), os.path.join(out, "zones.json")
    res = subprocess.run([os.environ.get("GODOT", "godot"), "--headless", "--path", os.path.join(ROOT, "game"),
                          "--script", "res://tools/export_sites.gd", "--", "--list=" + sites, "--zones=" + zones],
                         capture_output=True, text=True)
    if res.returncode != 0:
        sys.exit("reel_frame: export_sites.gd failed (GODOT set?): " + (res.stdout + res.stderr)[-400:])
    return sites, zones


def status_of(kind, row):
    """The proposed status and why, from the site's kind and its tracker row."""
    if kind is None:
        return "MODEL", "plain house, never touched"
    if kind == "block":
        return "MODEL", "street-block kit house"
    if kind in ("skin", "front"):
        return "CHECK", "real shape with a drawn skin" if kind == "skin" else "real shape with photo fronts"
    if kind == "quiet":
        return "CHECK", "quiet site"
    if row is None or not row["spec"]:
        return "CHECK", "own model, no spec"
    if row["spec_kind"] == "photo_only":
        return "READY", "own model, photos only on purpose"
    if row["spec_kind"] != "tiles":
        return "CHECK", "own model from photos, shape never checked on 3D Tiles"
    if row["next"].startswith("night"):
        return "CHECK", "own model, no night check"
    return "READY", "own model, 3D Tiles and night checked"


def houses(data, zones, kinds):
    """The map's houses as (outline, height, name, site key)."""
    keys = sorted(zones, key=lambda k: RANK.get(kinds.get(k), 6))
    rings = [(k, p) for k in keys for p in zones[k] if len(p) >= 6]
    grid, out, used = Boxes([p for _, p in rings]), [], set()
    for b in data["buildings"]:
        if len(b["p"]) < 6 or b["kind"] == "steps":
            continue
        x, z = centre(b["p"])
        key = next((rings[n][0] for n in grid.near(x, z) if inside(x, z, rings[n][1])), None)
        used.add(key)
        out.append((b["p"], max(b["h"], 2.5), b["name"], key))
    # A site with no house of the map under it (a pavilion, a monument) still stands in the frame.
    for k, p in rings:
        if k not in used and kinds.get(k) != "quiet" and area_of(p) < 20000:
            out.append((p, 8.0, "", k))
    return out


def ground_classes(data, lots):
    """A lookup from a point to what the map says the ground is there."""
    rank = {"car park": 0, "pitch": 1, "plaza": 2, "water": 3, "park": 5, "grass": 4}
    polys = [("car park", l["p"]) for l in lots["lots"]] + [(a["k"], a["p"]) for a in data["areas"]]
    polys = sorted((q for q in polys if len(q[1]) >= 6), key=lambda q: rank.get(q[0], 6))
    grid = Boxes([p for _, p in polys])
    lines = [("street", r["w"] / 2 + 0.5, r["p"]) for r in data["roads"]]
    lines += [("path", p.get("w", 2.0) / 2 + 0.5, p["p"]) for p in data["paths"]]
    lines += [("rails", 2.5, r["p"]) for r in data["rails"]]
    segs = [(n, k, w, p[i:i + 4]) for n, (k, w, p) in enumerate(lines) for i in range(0, len(p) - 2, 2)]
    near = Boxes([s[3] for s in segs], 12.0)

    def at(x, z):
        for n in near.near(x, z):
            _, k, w, s = segs[n]
            if seg_dist(x, z, *s) <= w:
                return k
        return next((polys[n][0] for n in grid.near(x, z) if inside(x, z, polys[n][1])), "unnamed")
    return at


def patches(depth, classify):
    """The ground's shares, and its connected patches worth a decision (not streets or paths)."""
    cam, st = depth.cam, GROUND_STEP
    cells, spot = {}, {}
    for r in range(0, cam.h, st):
        for c in range(0, cam.w, st):
            if depth.id[r * cam.w + c] < 0:
                x, z, t = depth.ground_at(c, r)
                if t > -FAR:
                    cells[(c // st, r // st)], spot[(c // st, r // st)] = classify(x, z), (x, z)
    total = (cam.w / st) * (cam.h / st)
    share = {}
    for k in cells.values():
        share[k] = share.get(k, 0) + 1
    out, seen = [], set()
    for cell, kind in cells.items():
        if cell in seen or kind in ("street", "path", "rails"):
            continue
        todo, got = [cell], []
        seen.add(cell)
        while todo:
            q = todo.pop()
            got.append(q)
            for d in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                o = (q[0] + d[0], q[1] + d[1])
                if o not in seen and cells.get(o) == kind:
                    seen.add(o)
                    todo.append(o)
        if len(got) / total >= MIN_GROUND:
            mc, mr = (sum(q[i] for q in got) / len(got) for i in (0, 1))
            mid = min(got, key=lambda q: (q[0] - mc) ** 2 + (q[1] - mr) ** 2)
            out.append({"kind": kind, "share": len(got) / total, "x": round(spot[mid][0], 1), "z": round(spot[mid][1], 1),
                        "px": [mid[0] * st / cam.w, mid[1] * st / cam.h]})
    return {k: v / total for k, v in share.items()}, sorted(out, key=lambda p: -p["share"])


def visible_line(depth, p):
    """Metres of a line seen in the frame, and which way it runs across the picture."""
    seen, ends = 0.0, []
    for i in range(0, len(p) - 2, 2):
        ax, az, bx, bz = p[i:i + 4]
        length = math.hypot(bx - ax, bz - az)
        n = max(1, int(length / 4))
        for k in range(n):
            s = (k + 0.5) / n
            x, z = ax + (bx - ax) * s, az + (bz - az) * s
            y = depth.ground.at(x, z)
            if depth.sees(x, y + 1.0, z):
                seen += length / n
                ends.append(depth.cam.project(x, y, z)[:2])
    if not ends:
        return 0.0, ""
    lo, hi = min(ends), max(ends)
    dc, dr = hi[0] - lo[0], hi[1] - lo[1]
    if abs(dr) > 2.0 * abs(dc):
        way = "up and down the frame"
    elif abs(dr) < 0.35 * abs(dc):
        way = "straight across"
    else:
        way = "diagonal, left end " + ("higher" if dr > 0 else "lower")
    return seen, way


def nearest_address(addresses, grid, outline):
    x, z = centre(outline)
    best, bd = "", 30.0
    for n in {m for i in (-1, 0, 1) for j in (-1, 0, 1) for m in grid.near(x + 40 * i, z + 40 * j)}:
        a = addresses[n]
        d = 0.0 if inside(a["x"], a["z"], outline) else math.hypot(a["x"] - x, a["z"] - z)
        if d < bd:
            best, bd = a["name"], d
    return best


def look(cam, data, lots, terrain, zones, sites, rows):
    """Everything the frame holds, as one dict."""
    ground, kinds = Terrain(terrain), {s["key"]: s["kind"] for s in sites}
    depth, all_houses = Depth(cam, ground), houses(data, zones, kinds)
    for n, (p, h, _, _) in enumerate(all_houses):
        x, z = centre(p)
        c, r, t = cam.project(x, ground.at(x, z), z)
        reach = (max(max(p[0::2]) - min(p[0::2]), max(p[1::2]) - min(p[1::2])) + h) * cam.k
        if -FAR < t and -reach < c < cam.w + reach and -reach < r < cam.h + reach:
            base = min(ground.at(p[i], p[i + 1]) for i in range(0, len(p), 2))
            depth.box(p, base, max(base + 2.0, ground.at(x, z) + h), n)
    addresses = [q for q in data["pois"] if q["k"] == "address"]
    agrid = Boxes([[a["x"], a["z"]] for a in addresses])
    count, where = {}, {}
    for i, n in enumerate(depth.id):
        if n >= 0:
            key = all_houses[n][3] or "house:%d" % n
            count[key] = count.get(key, 0) + 1
            s = where.setdefault(key, [0, 0, n])
            s[0] += i % cam.w
            s[1] += i // cam.w
    total, out, small = cam.w * cam.h, [], {"n": 0, "share": 0.0}
    for key, px in sorted(count.items(), key=lambda q: -q[1]):
        if px / total < MIN_SHARE:
            small["n"] += 1
            small["share"] += px / total
            continue
        sc, sr, n = where[key]
        p, h, name, site = all_houses[n]
        row = rows.get(site)
        status, why = status_of(kinds.get(site), row)
        x, z = centre(p)
        generic = site is None or kinds.get(site) == "block"
        out.append({"site": site or "", "name": (name if generic else row["name"] if row else site) or "",
                    "address": nearest_address(addresses, agrid, p), "x": round(x, 1), "z": round(z, 1),
                    "height": round(h, 1), "share": px / total, "status": status, "why": why,
                    "spec": row["spec"] if row else "", "px": [sc / px / cam.w, sr / px / cam.h]})
    shares, spots = patches(depth, ground_classes(data, lots))
    streets = {}
    for r in data["roads"]:
        seen, way = visible_line(depth, r["p"])
        if seen > 8:
            s = streets.setdefault(r["name"] or "(no name)", {"m": 0.0, "kinds": set(), "way": way, "best": 0.0})
            s["m"] += seen
            s["kinds"].add(r["k"])
            if seen > s["best"]:
                s["best"], s["way"] = seen, way
    lines = {}
    for k in ("trams", "rails"):
        got = [visible_line(depth, r["p"]) for r in data[k]]
        got = [g for g in got if g[0] > 8]
        if got:
            lines[k] = {"m": round(sum(g[0] for g in got)), "way": max(got)[1]}

    def seen_at(xs, step):
        return sum(depth.sees(xs[i], ground.at(xs[i], xs[i + 1]) + 1.0, xs[i + 1]) for i in range(0, len(xs), step))
    places = {}
    for q in data["pois"]:
        if q["k"] != "address" and depth.sees(*[q.get("door", [q["x"], q["z"]])[0],
                                                ground.at(q["x"], q["z"]) + 1.5, q.get("door", [q["x"], q["z"]])[1]]):
            k = q.get("t") or q["k"]
            places[k] = places.get(k, 0) + 1
    return {"houses": out, "small": small, "ground": shares, "patches": spots,
            "streets": [{"name": k, "m": round(v["m"]), "kinds": sorted(v["kinds"]), "way": v["way"],
                         "bus": bool(v["kinds"] & BUS_ROADS)} for k, v in sorted(streets.items(), key=lambda q: -q[1]["m"])],
            "lines": lines, "parked": seen_at(data["parked"], 4), "stops": seen_at(data["shelters"], 3),
            "places": places, "sky": sum(1 for r in range(0, cam.h, 6) for c in range(0, cam.w, 6)
                                         if depth.id[r * cam.w + c] < 0 and depth.ground_at(c, r)[2] <= -FAR)
            / max(1, len(range(0, cam.h, 6)) * len(range(0, cam.w, 6)))}, depth


def markdown(f, flags):
    pct = lambda v: "%.1f %%" % (100 * v)
    out = ["# Frame", "", "Camera: `%s`" % flags, "",
           "Draft from the map; check every row on the scout still.", "", "## Houses", "",
           "| # | House | x, z | Share | Status | Why | Site |", "| --- | --- | --- | --- | --- | --- | --- |"]
    for n, h in enumerate(f["houses"], 1):
        name = " · ".join(dict.fromkeys(q for q in (h["name"], h["address"]) if q)) or "no address on the map"
        out.append("| %d | %s | %.0f, %.0f | %s | %s | %s | %s |" % (
            n, name, h["x"], h["z"], pct(h["share"]), h["status"], h["why"], "`%s`" % h["site"] if h["site"] else "-"))
    out += ["", "%d more houses fill %s together." % (f["small"]["n"], pct(f["small"]["share"])), "", "## Open ground", ""]
    for i, p in enumerate(f["patches"]):
        out.append("- **%s** %s, %s of the frame, round %.0f, %.0f" % (letter(i), p["kind"], pct(p["share"]), p["x"], p["z"]))
    out += ["", "Shares: " + ", ".join("%s %s" % (k, pct(v)) for k, v in sorted(f["ground"].items(), key=lambda q: -q[1])),
            "", "## What can move", ""]
    for k, word in (("trams", "Tram track"), ("rails", "Railway")):
        if k in f["lines"]:
            out.append("- %s: %d m in sight, %s" % (word, f["lines"][k]["m"], f["lines"][k]["way"]))
    for s in f["streets"][:12]:
        out.append("- %s: %d m in sight, %s%s" % (s["name"], s["m"], s["way"], ", wide enough for a bus" if s["bus"] else ""))
    out.append("- Parked cars %d, stop shelters %d" % (f["parked"], f["stops"]))
    if f["places"]:
        out.append("- Doors in sight: " + ", ".join("%s %d" % q for q in sorted(f["places"].items(), key=lambda q: -q[1])))
    return "\n".join(out) + "\n"


def letter(i):
    return chr(65 + i % 26) + (str(i // 26) if i >= 26 else "")


def cell(u, v):
    """The comparison cell of a point given as shares of the frame, like B3."""
    return "ABC"[min(CELLS[0] - 1, max(0, int(u * CELLS[0])))] + str(min(CELLS[1] - 1, max(0, int(v * CELLS[1]))) + 1)


def compare_sheet(f, flags):
    """The cells to judge, with the listed houses and grounds whose middle lies in each."""
    held = {}
    for n, h in enumerate(f["houses"], 1):
        held.setdefault(cell(*h["px"]), []).append("%d %s" % (n, h["name"] or h["address"] or "no name"))
    for i, p in enumerate(f["patches"]):
        held.setdefault(cell(*p["px"]), []).append("%s %s" % (letter(i), p["kind"]))
    out = ["# Real against game", "", "Camera: `%s`" % flags, "",
           "Every cell gets a verdict: RIGHT, or what differs (missing, wrong shape, colour, trees, ground) and whose job it is.", "",
           "| Cell | On the map's list | Verdict | Job |", "| --- | --- | --- | --- |"]
    for r in range(CELLS[1]):
        for c in "ABC":
            out.append("| %s%d | %s | OPEN | |" % (c, r + 1, "; ".join(held.get(c + str(r + 1), [])) or "-"))
    return "\n".join(out) + "\n"


def fitted(path, ratio, width=1440):
    """A picture's middle at the frame's ratio."""
    from PIL import Image
    im = Image.open(path).convert("RGB")
    iw, ih = im.size
    w, h = (iw, round(iw / ratio)) if iw / ratio <= ih else (round(ih * ratio), ih)
    x, y = (iw - w) // 2, (ih - h) // 2
    return im.crop((x, y, x + w, y + h)).resize((width, round(width / ratio)))


def pairs(out, game, real, ratio):
    """One sheet a row of cells: for each cell the real place on the left, the game on the right."""
    from PIL import Image, ImageDraw, ImageFont
    a, b = fitted(real, ratio), fitted(game, ratio)
    cw, ch = a.size[0] // CELLS[0], a.size[1] // CELLS[1]
    font = ImageFont.load_default(size=30)
    for r in range(CELLS[1]):
        im = Image.new("RGB", (CELLS[0] * (2 * cw + 16), ch), "white")
        d = ImageDraw.Draw(im)
        for c in range(CELLS[0]):
            box, x = (c * cw, r * ch, (c + 1) * cw, (r + 1) * ch), c * (2 * cw + 16)
            im.paste(a.crop(box), (x, 0))
            im.paste(b.crop(box), (x + cw + 4, 0))
            d.rectangle((x, 0, x + 60, 42), fill="black")
            d.text((x + 30, 21), "ABC"[c] + str(r + 1), fill="white", font=font, anchor="mm")
        im.save(os.path.join(out, "pair_%d.jpg" % (r + 1)), quality=90)


def may_hold_google(path):
    """Google imagery may be written outside the repository or under its gitignored refs/, nowhere else."""
    full = os.path.realpath(path) + os.sep
    root = os.path.realpath(ROOT)
    return not full.startswith(root + os.sep) or full.startswith(os.path.join(root, "refs") + os.sep)


def triple(path, before, after, real, title="", note="", ratio=0.5625):
    """What F is shown: before, after and the real place from the same camera, side by side."""
    from PIL import Image, ImageDraw, ImageFont
    w, gap, top, foot = 1080, 24, 130, 80
    h = round(w / ratio)
    im = Image.new("RGB", (3 * w + 2 * gap, top + h + foot), (16, 20, 26))
    d = ImageDraw.Draw(im)

    def text(x, y, words, size, room, fill="white"):
        face = os.path.join(ROOT, "game", "fonts", "ui", "IBMPlexSans-SemiBold.ttf")   # has the Polish letters
        font = ImageFont.truetype(face, size)
        while d.textlength(words, font=font) > room and size > 20:
            size -= 2
            font = ImageFont.truetype(face, size)
        d.text((x, y), words, fill=fill, font=font, anchor="mm")
    for i, (words, src) in enumerate((("BEFORE", before), ("AFTER", after), ("REAL PLACE", real))):
        im.paste(fitted(src, ratio, w), (i * (w + gap), top))
        text(i * (w + gap) + w / 2, top / 2, words, 60, w)
    line = " - ".join(t for t in (title, "Real view: " + (note or "Google 3D Tiles, same camera")) if t)
    text(im.size[0] / 2, top + h + foot / 2, line, 44, im.size[0] - 40, (255, 214, 120) if note else "white")
    im.save(path, quality=92)


def read_key(text):
    """The rows of a key file: (u, v, name, where on the old screenshot or None when it isn't there)."""
    rows = []
    for line in text.splitlines():
        if line.strip() and not line.startswith("#"):
            u, v, name = line.split(None, 2)
            name, _, old = (part.strip() for part in name.partition(" @ "))
            new = (float(u), float(v))
            rows.append(new + (name, None if old == "-" else tuple(map(float, old.split())) if old else new))
    return rows


def numbered(path, shot, frame, rows, title="", ratio=0.5625):
    """F's screenshot and the same frame, both with a number on each named building, and the names."""
    from PIL import Image, ImageDraw, ImageFont
    w, gap, top = 1080, 24, 130
    h = round(w / ratio)
    im = Image.new("RGB", (3 * w + 2 * gap, top + h), (16, 20, 26))
    d = ImageDraw.Draw(im)

    def font(size):
        return ImageFont.truetype(os.path.join(ROOT, "game", "fonts", "ui", "IBMPlexSans-SemiBold.ttf"), size)

    def tag(x, y, n):
        d.ellipse((x - 31, y - 31, x + 31, y + 31), fill=(20, 60, 170), outline="white", width=4)
        d.text((x, y), str(n), fill="white", font=font(38), anchor="mm")
    for i, (words, src) in enumerate((("YOUR SCREENSHOT", shot), ("NEW PICTURE", frame))):
        im.paste(fitted(src, ratio, w), (i * (w + gap), top))
        d.text((i * (w + gap) + w / 2, top / 2), words, fill="white", font=font(60), anchor="mm")
    x0 = 2 * (w + gap)
    d.text((x0 + 20, top / 2), title, fill=(255, 214, 120), font=font(56), anchor="lm")
    step = min(96, h / max(1, len(rows)))
    for n, (u, v, name, old) in enumerate(rows, 1):
        for x, at in ((0, old), (w + gap, (u, v))):
            if at:
                tag(x + min(w - 36, max(36, at[0] * w)), top + min(h - 36, max(36, at[1] * h)), n)
        y = top + step * (n - 0.5)
        tag(x0 + 50, y, n)
        size = 44
        while d.textlength(name, font=font(size)) > w - 130 and size > 24:
            size -= 2
        d.text((x0 + 105, y), name, fill="white", font=font(size), anchor="lm")
    im.save(path, quality=92)


def match_box(u, v, share, w, h):
    """The square cut round a point of the frame, pushed back inside the picture's edges."""
    side = round(share * w)
    x, y = (min(size - side, max(0, round(at * size) - side // 2)) for at, size in ((u, w), (v, h)))
    return x, y, x + side, y + side


def match(out, frame, real, rows, ratio=0.5625, share=0.3):
    """Each named thing twice at the same spot: the real place left, the game right, six things to a sheet."""
    from PIL import Image, ImageDraw, ImageFont
    a, b = fitted(real, ratio), fitted(frame, ratio)
    big, bar, gap, cols = 420, 40, 8, 2       # a 3D Tiles cut has no more detail than that, and big sheets cost tokens
    font = ImageFont.truetype(os.path.join(ROOT, "game", "fonts", "ui", "IBMPlexSans-SemiBold.ttf"), 26)
    per = 3 * cols
    for first in range(0, len(rows), per):
        im = Image.new("RGB", (2 * cols * (big + gap), 3 * (big + bar)), (16, 20, 26))
        d = ImageDraw.Draw(im)
        for k, (u, v, name, _) in enumerate(rows[first:first + per]):
            x, y = k % cols * 2 * (big + gap), k // cols * (big + bar)
            box = match_box(u, v, share, *a.size)
            for i, src in enumerate((a, b)):
                im.paste(src.crop(box).resize((big, big)), (x + i * (big + gap), y + bar))
            d.text((x + 12, y + bar / 2), "%d %s: real, game" % (first + k + 1, name), fill="white", font=font, anchor="lm")
        im.save(os.path.join(out, "match_%d.jpg" % (first // per + 1)), quality=90)


def match_table(rows):
    """The marks to fill in, one row a thing."""
    out = ["# Second look: every thing against the real place", "",
           "Marks 0 wrong, 1 differs, 2 right, - not to be seen. Evidence: the photo or view that settles it, with its date.", "",
           "| No. | What | Shape | Front | Roof | Colour | Beside it | Evidence | What to fix | Round |", "| --- |" + " --- |" * 9]
    out += ["| %d | %s | OPEN | | | | | | | 1 |" % (n, row[2]) for n, row in enumerate(rows, 1)]
    return "\n".join(out) + "\n"


def unmarked(text):
    """What keeps a filled-in match.md from being done. The last row of a number counts (round 2 comes under round 1)."""
    last = {}
    for line in text.splitlines():
        c = [x.strip() for x in line.strip().strip("|").split("|")]
        if len(c) == 10 and c[0].isdigit():
            last[int(c[0])] = c
    bad = []
    for n, c in sorted(last.items()):
        marks = c[2:7]
        if any(m not in ("0", "1", "2", "-") for m in marks):
            bad.append("%d %s: not marked" % (n, c[1]))
        elif "0" in marks:
            bad.append("%d %s: still wrong" % (n, c[1]))
    return bad or ([] if last else ["no rows"])


def labels(path, f, depth, shot):
    """The frame with the ledger's numbers: green READY, amber CHECK, red MODEL, blue letters ground."""
    try:
        from PIL import Image, ImageDraw, ImageFont
    except ImportError:
        print("reel_frame: no Pillow, labels.png skipped")
        return
    cam = depth.cam
    if shot:
        im = Image.open(shot).convert("RGB")
        iw, ih = im.size
        w, h = iw, round(iw / cam.ratio)
        if h > ih:
            w, h = round(ih * cam.ratio), ih
        im = im.crop(((iw - w) // 2, (ih - h) // 2, (iw - w) // 2 + w, (ih - h) // 2 + h))
    else:
        im = Image.new("RGB", (cam.w, cam.h))
        im.putdata([(60, 70, 60) if n < 0 else (90 + n * 37 % 120, 90 + n * 59 % 120, 90 + n * 83 % 120) for n in depth.id])
    im = im.resize((1080, round(1080 / cam.ratio)))
    d, font = ImageDraw.Draw(im), ImageFont.load_default(size=26)
    colour = {"READY": (40, 150, 70), "CHECK": (215, 140, 20), "MODEL": (205, 45, 45)}
    tags = [(p["px"], letter(i), (40, 95, 200)) for i, p in enumerate(f["patches"])]
    tags += [(h["px"], str(n), colour[h["status"]]) for n, h in enumerate(f["houses"], 1)]
    for (u, v), text, col in tags:
        x, y = u * im.size[0], v * im.size[1]
        r = 14 + 7 * len(text)
        d.rounded_rectangle((x - r, y - 19, x + r, y + 19), 9, fill=col, outline="white", width=2)
        d.text((x, y), text, fill="white", font=font, anchor="mm")
    im.save(path)


def selftest():
    bad = []

    def want(ok, what):
        if not ok:
            bad.append(what)
    cam = Camera(100.0, 10.0, 50.0, 30.0, -25.0, 120.0, 0.5625)
    want(cam.project(100.0, 10.0, 50.0) == (cam.w / 2, cam.h / 2, 0.0), "the focus is the picture's middle")
    x, z, t = cam.at_height(30.0, 300.0, 4.0)
    c, r, t2 = cam.project(x, 4.0, z)
    want(max(abs(c - 30.0), abs(r - 300.0), abs(t - t2)) < 1e-6, "project and at_height undo each other")
    want(cam.project(100.0, 20.0, 50.0)[1] < cam.h / 2, "higher is up")
    # Yaw 0 looks north (-z): what lies south is closer, east is to the right.
    north = Camera(0.0, 0.0, 0.0, 0.0, -30.0, 100.0, 1.0)
    want(north.project(0, 0, 10)[2] > 0 > north.project(0, 0, -10)[2], "yaw 0 looks north")
    want(north.project(10, 0, 0)[0] > north.w / 2, "east is right at yaw 0")

    def sq(x, z, s):
        return [x - s, z - s, x + s, z - s, x + s, z + s, x - s, z + s]
    data = {"buildings": [{"p": sq(0, 10, 10), "h": 30.0, "name": "Front", "kind": "yes"},
                          {"p": sq(0, -15, 4), "h": 5.0, "name": "Hidden", "kind": "yes"},
                          {"p": sq(35, 0, 6), "h": 12.0, "name": "", "kind": "yes"}],
            "areas": [{"k": "grass", "p": sq(-30, 0, 12)}], "roads": [{"p": [-50, 35, 50, 35], "w": 6, "k": "primary", "name": "Test"}],
            "paths": [], "rails": [], "trams": [{"p": [-50, 35, 50, 35]}], "parked": [-30, 0, 0, 0, 0, -30, 0, 0],
            "shelters": [], "pois": [{"k": "address", "name": "Boczna 1", "x": 35, "z": 0}]}
    sites = [{"key": "front", "kind": "model"}]
    rows = {"front": {"name": "Front house", "spec": "s.md", "spec_kind": "tiles", "next": ""}}
    f, _ = look(north, data, {"lots": []}, None, {"front": [sq(0, 10, 11)]}, sites, rows)
    got = {h["name"] or h["address"]: h for h in f["houses"]}
    want(got.get("Front house", {}).get("status") == "READY", "a checked model is READY")
    want("Hidden" not in got, "a house behind another drops out")
    want(got.get("Boczna 1", {}).get("status") == "MODEL", "a plain house is MODEL under its address")
    want(any(p["kind"] == "grass" for p in f["patches"]), "the lawn is a patch")
    want(f["lines"].get("trams", {}).get("way") == "straight across" and f["streets"][0]["bus"], "tram and bus street are seen")
    want(f["parked"] == 1, "a parked car behind the house is not counted, one in the open is")
    want(status_of("model", {"spec": "s", "spec_kind": "photo", "next": ""})[0] == "CHECK", "photo-only shape is CHECK")
    want((cell(0.0, 0.0), cell(0.5, 0.5), cell(1.0, 1.0)) == ("A1", "B3", "C5"), "the cells cover the frame")
    want(compare_sheet(f, "x").count("| OPEN |") == CELLS[0] * CELLS[1], "every cell waits for a verdict")
    want(not may_hold_google(os.path.join(ROOT, "docs", "x.jpg")), "Google imagery is refused in the repository")
    want(may_hold_google(os.path.join(ROOT, "refs", "a", "x.jpg")), "refs/ may hold Google imagery")
    want(read_key("# x\n0.5 0.25 Hotel Bristol\n") == [(0.5, 0.25, "Hotel Bristol", (0.5, 0.25))], "a key row is a place and a name")
    want([row[3] for row in read_key("0.5 0.25 A @ 0.4 0.3\n0.5 0.25 B @ -\n")] == [(0.4, 0.3), None],
         "a key row can sit elsewhere on the old screenshot, or not be there")
    want(match_box(0.0, 1.0, 0.3, 1000, 2000) == (0, 1700, 300, 2000), "a thing at the edge is cut out whole")
    want(match_table(read_key("0.5 0.25 A\n0.1 0.2 B\n")).count("| OPEN |") == 2, "every thing waits for its marks")
    row = "| 1 | A | %s | 2 | 2 | 2 | - | photo | | 1 |\n"
    want(unmarked(match_table(read_key("0.5 0.25 A\n"))) and unmarked(row % "0") and unmarked("") and not unmarked(row % "1"),
         "a table is done when every row has marks and none is 0")
    want(not unmarked(row % "0" + row % "2"), "the later round counts")
    import promo_shot
    stamp = {"x": 1, "y": 2, "z": 3, "yaw": 4, "tilt": 20, "frame_m": 100, "hour": None, "date": None, "rain": False}
    want("--camview=0" in promo_shot.flags(stamp).split(), "a shot's flags hold the pitch against other driving views")
    want("| 1 |" in markdown(f, "x"), "the ledger has a first row")
    for b in bad:
        print("reel_frame selftest: FAIL " + b)
    print("reel_frame selftest: %s" % ("FAILED" if bad else "OK"))
    return 1 if bad else 0


def main(argv):
    if "--selftest" in argv:
        return selftest()
    opt = dict(a[2:].split("=", 1) for a in argv if a.startswith("--") and "=" in a)
    shots = [a for a in argv if not a.startswith("--")]
    if "numbered" in opt:
        if not all(k in opt for k in ("shot", "frame", "key")):
            sys.exit("reel_frame: --numbered needs --shot=, --frame= and --key=")
        with open(opt["key"], encoding="utf-8") as fh:
            rows = read_key(fh.read())
        numbered(opt["numbered"], opt["shot"], opt["frame"], rows, opt.get("title", ""))
        print("reel_frame: %d named buildings -> %s" % (len(rows), opt["numbered"]))
        return 0
    if "marked" in opt:
        with open(opt["marked"], encoding="utf-8") as fh:
            bad = unmarked(fh.read())
        print("reel_frame: " + ("; ".join(bad) if bad else "every row marked, nothing wrong left"))
        return 1 if bad else 0
    if "match" in opt:
        if not all(k in opt for k in ("key", "frame", "real")):
            sys.exit("reel_frame: --match needs --key=, --frame= and --real=")
        out = opt["match"]
        if not may_hold_google(out):
            sys.exit("reel_frame: --match writes Google imagery, so its folder must be under refs/ or outside the repository")
        with open(opt["key"], encoding="utf-8") as fh:
            rows = read_key(fh.read())
        os.makedirs(out, exist_ok=True)
        match(out, opt["frame"], opt["real"], rows)
        table = os.path.join(out, "match.md")
        if not os.path.exists(table):       # marks already given are kept
            with open(table, "w", encoding="utf-8") as fh:
                fh.write(match_table(rows))
        print("reel_frame: %d things to mark -> %s" % (len(rows), table))
        return 0
    if "triple" in opt:
        if not all(k in opt for k in ("before", "after", "real")):
            sys.exit("reel_frame: --triple needs --before=, --after= and --real=")
        if not may_hold_google(opt["triple"]):
            sys.exit("reel_frame: --triple holds Google imagery: write it outside the repository or under refs/")
        triple(opt["triple"], opt["before"], opt["after"], opt["real"], opt.get("title", ""), opt.get("note", ""))
        print("reel_frame: before, after and the real place -> " + opt["triple"])
        return 0
    if len(shots) + ("flags" in opt) != 1:
        sys.exit(__doc__)
    if shots:
        import promo_shot
        s = promo_shot.read(promo_shot.Img(shots[0]))
        if s is None:
            sys.exit("reel_frame: no stamp in the screenshot (promo_shot.py says what to do), or pass --flags=")
        flags, ratio = promo_shot.flags(s), s["ratio"]
    else:
        flags, ratio = opt["flags"], 0.5625
    cam = cam_from_flags(flags, ratio)

    def load(rel):
        path = os.path.join(ROOT, rel)
        if not os.path.exists(path):
            sys.exit("reel_frame: %s is missing (python3 -I tools/map_pack.py fetch)" % rel)
        with open(path, encoding="utf-8") as fh:
            return json.load(fh)
    sites_path, zones_path = site_files(opt.get("sites"), opt.get("zones"))
    import model_tracker
    tracked = model_tracker.build(sites_path)
    rows = {k: r for r in tracked["rows"] for k in r["keys"] if r["id"] == k}
    f, depth = look(cam, load("game/map/centrum.json"), load("game/map/lots.json"), load("game/map/terrain.json"),
                    load(zones_path), tracked["sites"], rows)
    out = opt.get("out", os.path.join(ROOT, "build", "reel"))
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, "frame.md"), "w", encoding="utf-8") as fh:
        fh.write(markdown(f, flags))
    with open(os.path.join(out, "frame.json"), "w", encoding="utf-8") as fh:
        json.dump({"flags": flags, **f}, fh, ensure_ascii=False, indent=1)
    labels(os.path.join(out, "labels.png"), f, depth, shots[0] if shots else "")
    if "real" in opt:
        game = opt.get("game") or (shots[0] if shots else "")
        if not game:
            sys.exit("reel_frame: --real needs the game's picture too (--game=STILL.png)")
        if not may_hold_google(out):
            sys.exit("reel_frame: --real writes Google imagery, so --out must be under refs/ or outside the repository")
        pairs(out, game, opt["real"], ratio)
        sheet = os.path.join(out, "compare.md")
        if not os.path.exists(sheet):       # verdicts already filled in are kept
            with open(sheet, "w", encoding="utf-8") as fh:
                fh.write(compare_sheet(f, flags))
    by = {k: sum(h["status"] == k for h in f["houses"]) for k in ("READY", "CHECK", "MODEL")}
    print("reel_frame: %d houses (%s), %d patches of ground -> %s" % (
        len(f["houses"]), ", ".join("%d %s" % (v, k) for k, v in by.items()), len(f["patches"]), out))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
