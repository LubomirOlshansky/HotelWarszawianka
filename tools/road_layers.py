"""Road layers that agree (F, 2026-12-23: "why is this road spoiled"): the asphalt, the white lines
and the tram beds of the finished map are stored apart and moved by separate passes; this one runs
after them all and makes the layers fit the asphalt that is really drawn.

    python3 -I tools/road_layers.py [MAP.json] [--dry]
        rewrites the map in place (a fixed point: a second run changes nothing); --dry measures only.
    python3 -I tools/road_layers.py --check [MAP.json] [--list]
        exit 1 when more is left than the CHECK_* ratchets (verify.sh step `roadlayers`; lower them,
        never raise them). --list prints every place left with its `--at=`.

Why. tools/lane_tapers.py widened the asphalt of Marszałkowska by Ogród Saski (-1113, -263) for a
third lane, with its kerb and edge line, but not the tram bed (`medians`), which stayed drawn over
the new asphalt as a brown wedge. Each road check looked at one layer, so all of them passed.

What:
1. Beds: a tram bed's or grass strip's cross-section ends at the kerb by the asphalt's edge, or where
   the asphalt starts when no kerb is there (over BED_IN m inside it). A cross-section with no ground
   of its own (a street crossing the bed) is left alone.
   Before that the kerbs themselves go to the asphalt's edge: where a road gets wider or narrower the
   old kerb often stayed inside it (635 places, 7 km on 2026-12-24: the taper passes moved a kerb only
   where it stood by the edge they changed), and some stood out in the bed, off their road.
2. Kerb lines: the white edge line painted along a kerb becomes `gutter`, a soft dark strip of dirt.
   Warsaw's streets have no such line (11 random spots looked at on street photos, 2026-12-23: none
   has it, from Okopowa to Senatorska); we drew some 300 km, and it doubled every jog of the kerb.
   Kept: lines with no kerb beside them for KEEP_FREE m or more, those on a bridge deck, round hatching
   and painted islands, in car parks and any that an area's own pass placed (`src`).
3. Lane changes: by a node where two ways of one street with different lane counts meet, a dashed line
   that jogs sideways (WIGGLE degrees one way and back within WIGGLE_LEN m) stops WIGGLE_CLEAR m before
   the jog and starts again after it, as a real line ends before the lane does.
4. Kerb tails: by the same nodes, a kerb's last few metres turned across the road go.
5. Wheel tracks: the middle of each painted lane as a `track` line, from the lines and kerbs drawn. The
   game lays both `track` and `gutter` as strips of asphalt that ground.gdshader darkens.
"""
import json
import math
import os
import sys
from collections import defaultdict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import road_smooth as rs  # noqa: E402

BED_IN = 0.35       # m of bed over the asphalt that nobody sees (the kerb covers it)
KERB_OUT = 0.6      # m outside the bed's side at which a kerb is still its own
BED_STEP = 0.1      # m: how finely a cross-section is tested
BED_LAP = 0.2       # m of bed left over the asphalt's edge, so that no gap opens between cross-sections
BED_EVERY = 2.0     # m between cross-sections beside a trimmed one, so that the bed follows a bend
BED_MIN = 0.3       # m: a narrower strip of ground left is no bed
TAPER_MIN = 0.3     # m a way's width changes by to count as widening
KERB_EVERY = 0.5    # m between the places of its edge that are looked at
KERB_SEAT = 0.25    # m: a kerb this near the asphalt's edge stands on it
KERB_MOVE = 0.4     # m: a stretch of kerb that is nowhere further off than this stays
KERB_IN = 3.2       # m inside the edge a kerb may stand and still be that edge's
STRIP_MIN = 1.6     # m of a strip between two carriageways that must be left when a kerb moves
KERB_SKIP = 3       # points (about 1 m each) that may miss inside one stretch
LOOSE_MAX = 2.0     # m off the asphalt a kerb in a bed may stand and still be that road's
LOOSE_MOVE = 0.7    # m: less, and the two rules could push one kerb to and fro
LOOSE_LEN = 5       # points of it, at least
LOOSE_COS = 0.94    # a stretch that turns more than this (20 degrees) is an island's round end
NOSE_THIN = 0.6     # m: a strip this narrow has run out
NOSE_WIDE = 1.2     # m: and this wide again at its very end, it is a stray triangle
KERB_BESIDE = 1.2   # m: a kerb this close to an edge line is the one it runs along
KEEP_FREE = 12.0    # m of edge line with no kerb beside it that is a line of its own
HATCH_NEAR = 1.2    # m: an edge line this close to hatching outlines it
WIGGLE = 7.0        # degrees each way
WIGGLE_LEN = 12.0   # m
WIGGLE_CLEAR = 5.0  # m a line ends before its jog and starts after it (less, and the two ends read as a jog)
NODE_NEAR = 25.0    # m from the node where the lane count changes
LINE_MIN = 3.0      # m: a shorter piece of a dashed line is dropped
TAIL_LEN = 4.0      # m of kerb at its end that may be a tail
TAIL_TURN = 55.0    # degrees off the kerb's own run
GUTTER_MIN = 4.0    # m: a shorter dark strip is a spot
TRACK_LINES = ("lane", "centre", "bus", "solid")   # the lines that bound a lane
TRACK_STEP = 2.0    # m between the places where a lane's middle is measured
LANE_WIDE = (2.4, 4.6)   # m a lane may be wide to get wheel tracks
TRACK_JUMP = 0.3    # m a lane's middle may move in TRACK_STEP m; more ends the tracks there
TRACK_MIN = 10.0    # m: shorter tracks are a spot
TRACK_APART = 1.4   # m: closer than this is the same lane, found from its other line
ROUNDS = 6
CHECK_BEDS = 0      # bed cross-sections still over the asphalt
CHECK_EDGE_M = 0    # m of white line left along kerbs
CHECK_KERBS = 0     # kerbs left inside the asphalt of a widening road, or loose in a bed beside it
CHECK_WIGGLES = 0   # lane lines that jog at a lane change
CHECK_TAILS = 0     # kerb tails across the road at a lane change


def ground(item):
    return int(item.get("dk", -1)) < 0


class Points:
    """Points on a grid, for "is one within r"."""
    def __init__(self, cell):
        self.cell = cell
        self.grid = defaultdict(list)

    def add(self, x, z):
        self.grid[(math.floor(x / self.cell), math.floor(z / self.cell))].append((x, z))

    def add_line(self, pts, step):
        for x, z in dense(pts, step):
            self.add(x, z)

    def near(self, x, z, r):
        i, j, n = math.floor(x / self.cell), math.floor(z / self.cell), int(math.ceil(r / self.cell))
        for u in range(i - n, i + n + 1):
            for v in range(j - n, j + n + 1):
                for a, b in self.grid.get((u, v), ()):
                    if (a - x) ** 2 + (b - z) ** 2 <= r * r:
                        return True
        return False


def dense(pts, step):
    """The line with a point at least every `step` m, its own vertices kept."""
    out = [pts[0]]
    for a, b in zip(pts, pts[1:]):
        n = max(1, int(math.ceil(math.dist(a, b) / step)))
        out += [(a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n) for k in range(1, n + 1)]
    return out


# --- 1. beds ---------------------------------------------------------------------------------

def asphalt_sampler(out):
    """road_smooth's asphalt test with each road cut where a hidden stretch (a carriageway area draws
    it) starts and ends: the plain one counts a segment that is hidden only in part as drawn whole."""
    roads = []
    for r in out["roads"]:
        hide = r.get("hide")
        if not hide:
            roads.append(r)
            continue
        pts, wv, cv = rs.pts_of(r["p"]), r.get("wv"), r.get("cv")
        cuts = sorted({h for pair in hide for h in pair})
        q, w, c, s0 = [pts[0]], wv and [wv[0]], cv and [cv[0]], 0.0
        for k in range(1, len(pts)):
            n = math.dist(pts[k - 1], pts[k])
            for t in [(h - s0) / n for h in cuts if s0 + 0.01 < h < s0 + n - 0.01] + [1.0]:
                q.append((pts[k - 1][0] + (pts[k][0] - pts[k - 1][0]) * t, pts[k - 1][1] + (pts[k][1] - pts[k - 1][1]) * t))
                if wv:
                    w.append(wv[k - 1] + (wv[k] - wv[k - 1]) * t)
                if cv:
                    c.append(cv[k - 1] + (cv[k] - cv[k - 1]) * t)
            s0 += n
        cut = {**r, "p": rs.flat_of(q), "hide": [[a - 0.1, b + 0.1] for a, b in hide]}
        if wv:
            cut["wv"] = w
        if cv:
            cut["cv"] = c
        roads.append(cut)
    return rs._asphalt_sampler({**out, "roads": roads})[0]


class Kerbs:
    """The kerbs' pieces on a grid, for "where does this cross-section meet one"."""
    CELL = 10.0

    def __init__(self, out):
        self.grid = defaultdict(list)
        for k in out.get("kerbs", []):
            if ground(k):
                p = rs.pts_of(k["p"])
                for a, b in zip(p, p[1:]):
                    for c in self.cells(a, b):
                        self.grid[c].append((a, b))

    def cells(self, a, b):
        x0, x1, z0, z1 = (math.floor(v / self.CELL) for v in
                          (min(a[0], b[0]), max(a[0], b[0]), min(a[1], b[1]), max(a[1], b[1])))
        return [(u, v) for u in range(x0, x1 + 1) for v in range(z0, z1 + 1)]

    def along(self, left, ux, uz, lo, hi):
        """Metres along the cross-section at which kerbs cross it, lo..hi."""
        a = (left[0] + ux * lo, left[1] + uz * lo)
        b = (left[0] + ux * hi, left[1] + uz * hi)
        found = set()
        for cell in self.cells(a, b):
            for p, q in self.grid.get(cell, ()):
                dx, dz = q[0] - p[0], q[1] - p[1]
                den = ux * dz - uz * dx
                if abs(den) < 1e-9:
                    continue
                t = ((p[0] - left[0]) * dz - (p[1] - left[1]) * dx) / den
                s = ((p[0] - left[0]) * uz - (p[1] - left[1]) * ux) / den
                if 0.0 <= s <= 1.0 and lo <= t <= hi:
                    found.add(t)
        return found


def bed_span(left, right, asphalt, kerbs):
    """(from, to) metres along left->right that are the bed's own: its longest ground, out to the
    first kerb beyond it (asphalt between a bed and its kerb is not road, it stays covered). None
    when the cross-section needs no change."""
    w = math.dist(left, right)
    if w < BED_MIN:
        return None
    ux, uz = (right[0] - left[0]) / w, (right[1] - left[1]) / w
    n = int(w / BED_STEP)
    on = [asphalt(left[0] + ux * k * BED_STEP, left[1] + uz * k * BED_STEP) for k in range(n + 1)] + [True]
    best, start = (0, 0), None
    for k, hit in enumerate(on):
        if not hit and start is None:
            start = k
        elif hit and start is not None:
            if k - start > best[1] - best[0]:
                best = (start, k)
            start = None
    a, b = best[0] * BED_STEP, w if best[1] > n else (best[1] - 1) * BED_STEP
    if b - a < BED_MIN or (a <= BED_IN and w - b <= BED_IN):
        return None
    at = kerbs.along(left, ux, uz, -KERB_OUT, w + KERB_OUT)
    lo = max(max((t for t in at if t <= a + BED_LAP), default=a - BED_LAP), 0.0) if a > BED_IN else 0.0
    hi = min(min((t for t in at if t >= b - BED_LAP), default=b + BED_LAP), w) if w - b > BED_IN else w
    return (lo, hi) if lo > BED_IN or w - hi > BED_IN else None


def beds(out, asphalt):
    """[(median, index of its cross-section, new left, new right)]"""
    found = []
    kerbs = Kerbs(out)
    for m in out.get("medians", []):
        if not ground(m):
            continue
        s = m["s"]
        for i in range(0, len(s) - 3, 4):
            left, right = (s[i], s[i + 1]), (s[i + 2], s[i + 3])
            span = bed_span(left, right, asphalt, kerbs)
            if span:
                w = math.dist(left, right)
                at = [(left[0] + (right[0] - left[0]) * t / w, left[1] + (right[1] - left[1]) * t / w) for t in span]
                found.append((m, i, at[0], at[1]))
    return found


def refine(out, asphalt):
    """Adds cross-sections, BED_EVERY m apart, on both sides of each one that needs trimming."""
    where = defaultdict(set)
    for m, i, _, _ in beds(out, asphalt):
        where[id(m)].add(i // 4)
    for m in out.get("medians", []):
        hit = where.get(id(m))
        if not hit:
            continue
        rows = [m["s"][i:i + 4] for i in range(0, len(m["s"]) - 3, 4)]
        new = rows[:1]
        for k in range(1, len(rows)):
            a, b = rows[k - 1], rows[k]
            n = 1
            if k in hit or k - 1 in hit:
                n = max(1, int(math.ceil(max(math.dist(a[:2], b[:2]), math.dist(a[2:], b[2:])) / BED_EVERY - 0.05)))
            new += [[round(u + (v - u) * t / n, 2) for u, v in zip(a, b)] for t in range(1, n)] + [b]
        m["s"] = [v for row in new for v in row]


# --- 1b. kerbs of a road that gets wider or narrower ----------------------------------------------

def edge_points(out):
    """[(edge point, direction along the road, outward normal)] every KERB_EVERY m along both sides of
    the drawn ways whose width changes (`wv`), where the way draws its own asphalt."""
    found = []
    for r in out["roads"]:
        wv = r.get("wv")
        if r["k"] in rs.MINOR or not wv or not ground(r) or max(wv) - min(wv) < TAPER_MIN:
            continue
        pts, cv = rs.pts_of(r["p"]), r.get("cv") or [float(r.get("c", 0.0))] * len(wv)
        s0 = 0.0
        for k, (a, b) in enumerate(zip(pts, pts[1:])):
            n, u = math.dist(a, b), rs.unit(a, b)
            if u is None:
                continue
            for q in range(max(1, int(round(n / KERB_EVERY)))):
                t = (q + 0.5) / max(1, int(round(n / KERB_EVERY)))
                if any(h[0] - 0.5 <= s0 + n * t <= h[1] + 0.5 for h in r.get("hide", ())):
                    continue
                w, c = wv[k] + (wv[k + 1] - wv[k]) * t, cv[k] + (cv[k + 1] - cv[k]) * t
                for side in (-1, 1):
                    out_n = (-u[1] * side, u[0] * side)
                    off = c * side + w / 2
                    found.append(((a[0] + (b[0] - a[0]) * t + out_n[0] * off, a[1] + (b[1] - a[1]) * t + out_n[1] * off), u, out_n))
            s0 += n
    return found


def bed_sampler(out):
    """Whether a tram bed or a grass strip covers a point."""
    quads = defaultdict(list)
    for m in out.get("medians", []):
        s = m["s"]
        for i in range(0, len(s) - 7, 4) if ground(m) else ():
            q = [(s[i], s[i + 1]), (s[i + 2], s[i + 3]), (s[i + 6], s[i + 7]), (s[i + 4], s[i + 5])]
            for u in range(math.floor(min(p[0] for p in q) / 8.0), math.floor(max(p[0] for p in q) / 8.0) + 1):
                for v in range(math.floor(min(p[1] for p in q) / 8.0), math.floor(max(p[1] for p in q) / 8.0) + 1):
                    quads[(u, v)].append(q)
    return lambda x, z: any(rs._poly_hit(q, x, z) for q in quads.get((math.floor(x / 8.0), math.floor(z / 8.0)), ()))


def taper_kerbs(out, asphalt):
    """[(kerb, its new points)]: the kerbs that stand inside the asphalt beside a changing width go
    out to its edge. A kerb that has another one on the edge outside it (an island's) stays, and so
    does a strip's between two carriageways that would be left under STRIP_MIN m wide."""
    bed, thin = bed_sampler(out), set()
    kerbs = [k for k in out.get("kerbs", []) if ground(k) and len(k["p"]) >= 4]
    near, dens = defaultdict(list), []
    for i, k in enumerate(kerbs):
        q = rs.pts_of(k["p"])
        d = dense(q, 1.0)
        ring = len(q) > 3 and math.dist(q[0], q[-1]) < 0.5
        dens.append((d, ring))
        for j, p in enumerate(d):
            u = rs.unit(d[max(j - 1, 0)], d[min(j + 1, len(d) - 1)])
            near[(math.floor(p[0] / 3.0), math.floor(p[1] / 3.0))].append((i, j, p, u))
    move = defaultdict(dict)
    for e, u, n in edge_points(out):
        own, taken = {}, False
        for a in (-1, 0, 1):
            for b in (-1, 0, 1):
                for i, j, p, ku in near.get((math.floor(e[0] / 3.0) + a, math.floor(e[1] / 3.0) + b), ()):
                    dx, dz = p[0] - e[0], p[1] - e[1]
                    if abs(dx * u[0] + dz * u[1]) > 0.75 or ku is None or abs(ku[0] * u[0] + ku[1] * u[1]) < 0.85:
                        continue
                    inside = -(dx * n[0] + dz * n[1])
                    if abs(inside) <= KERB_SEAT:
                        taken = True
                    elif KERB_SEAT < inside < KERB_IN and not dens[i][1] and (not own or inside < min(own.values())[0]):
                        own = {(i, j): (inside,)}
        if own and not taken:
            inside = min(own.values())[0]
            if bed(e[0] - n[0] * inside / 2, e[1] - n[1] * inside / 2) and any(
                    asphalt(e[0] + n[0] * q, e[1] + n[1] * q) for q in (0.5, 1.0, STRIP_MIN)):
                thin.update(own)
        if own and not taken and not asphalt(e[0] + n[0] * 0.5, e[1] + n[1] * 0.5):
            for (i, j), (inside,) in own.items():
                move[i][j] = (n[0] * inside, n[1] * inside)
    found = []
    for i, hits in sorted(move.items()):
        d = dens[i][0]
        new = shifted(d, hits, 3, lambda run, i=i: any((i, j) in thin for j in range(run[0] - KERB_SKIP, run[-1] + KERB_SKIP + 1)))
        if new != d:
            found.append((kerbs[i], rs.simplify(new, 0.03), d, new))
    return found


def loose_kerbs(out, asphalt):
    """[(kerb, its new points)]: kerbs that stand out in a tram bed or a grass strip, off the asphalt
    they belong to, go back to its edge."""
    bed, found = bed_sampler(out), []
    for k in out.get("kerbs", []):
        q = rs.pts_of(k["p"]) if ground(k) else []
        if len(q) < 2 or (len(q) > 3 and math.dist(q[0], q[-1]) < 0.5):
            continue
        d = dense(q, 1.0)
        if not any(bed(*p) for p in d):
            continue
        hits = {}
        for j, p in enumerate(d):
            u = rs.unit(d[max(j - 1, 0)], d[min(j + 1, len(d) - 1)])
            if u is None:
                continue
            at = []
            for n in ((-u[1], u[0]), (u[1], -u[0])):
                on = [asphalt(p[0] + n[0] * t * BED_STEP, p[1] + n[1] * t * BED_STEP) for t in range(int(LOOSE_MAX / BED_STEP) + 1)]
                at.append((on.index(True) * BED_STEP if True in on else None, n))
            # asphalt on one side only: a thin strip's kerb between two carriageways has its place
            near = [q for q in at if q[0] is not None]
            if len(near) == 1 and near[0][0] > KERB_SEAT:
                t, n = near[0]
                if bed(p[0] + n[0] * t / 2, p[1] + n[1] * t / 2):
                    hits[j] = (n[0] * t, n[1] * t)
        dirs = {j: rs.unit(d[max(j - 1, 0)], d[min(j + 1, len(d) - 1)]) for j in hits}

        def round_end(run):
            a, b = dirs[run[0]], dirs[run[-1]]
            return a[0] * b[0] + a[1] * b[1] < LOOSE_COS
        hits = {j: tuple(sum(v[x] for v in w) / len(w) for x in (0, 1))
                for j in hits for w in [[hits[q] for q in range(j - 3, j + 4) if q in hits]]}
        new = shifted(d, hits, LOOSE_LEN, round_end, LOOSE_MOVE)
        if new != d:
            found.append((k, rs.simplify(new, 0.03), d, new))
    return found


def follow(out, moved):
    """The dark strip and the edge line beside a moved kerb go with it, and its lowered places."""
    near = rs.Grid(4.0)
    for _, _, old, new in moved:
        for a, b in zip(old, new):
            near.add((a, (b[0] - a[0], b[1] - a[1])), *a)
    for m in out["markings"]:
        if m["k"] not in ("gutter", "edge") or not ground(m) or m.get("src") or m.get("lot") or m.get("hatch"):
            continue
        q = rs.pts_of(m["p"])
        if len(q) > 3 and math.dist(q[0], q[-1]) < 0.5:
            continue
        d, new = dense(q, 1.0), []
        for x, z in d:
            best = min(((math.dist(a, (x, z)), v) for a, v in near.near(x, z, KERB_BESIDE)), default=None)
            new.append((x + best[1][0], z + best[1][1]) if best and best[0] <= KERB_BESIDE else (x, z))
        if new != d:
            m["p"] = rs.flat_of(rs.simplify(new, 0.05))
    for drop in out.get("kerb_drops", []):
        x, z = drop["x"], drop["z"]
        best = min(((math.dist(a, (x, z)), v) for a, v in near.near(x, z, KERB_BESIDE)), default=None)
        if best and best[0] <= KERB_BESIDE:
            drop["x"], drop["z"] = round(x + best[1][0], 1), round(z + best[1][1], 1)


def shifted(d, hits, least, stop=lambda run: False, move=KERB_MOVE):
    """The points `d` with those in `hits` {index: (dx, dz)} moved, stretch by stretch: a stretch may
    miss KERB_SKIP points inside (they go with their neighbours) and has at least `least` points."""
    js, runs = sorted(hits), []
    for j in js:
        if runs and j - runs[-1][-1] <= KERB_SKIP:
            runs[-1].append(j)
        else:
            runs.append([j])
    new = list(d)
    for run in runs:
        if len(run) < least or stop(run) or max(math.hypot(*hits[j]) for j in run) < move:
            continue
        for j in range(run[0], run[-1] + 1):
            lo, hi = max(q for q in run if q <= j), min(q for q in run if q >= j)
            t = (j - lo) / (hi - lo) if hi > lo else 0.0
            new[j] = tuple(d[j][x] + hits[lo][x] + (hits[hi][x] - hits[lo][x]) * t for x in (0, 1))
    return new


def noses(out):
    """Cuts a strip's end that flares again after it has already run out to a point. Returns how many."""
    n = 0
    for m in out.get("medians", []):
        if not ground(m):
            continue
        rows = [m["s"][i:i + 4] for i in range(0, len(m["s"]) - 3, 4)]
        wide = [math.dist(r[:2], r[2:]) for r in rows]
        while len(rows) > 3 and wide[-1] > NOSE_WIDE > NOSE_THIN > wide[-2]:
            rows, wide, n = rows[:-1], wide[:-1], n + 1
        while len(rows) > 3 and wide[0] > NOSE_WIDE > NOSE_THIN > wide[1]:
            rows, wide, n = rows[1:], wide[1:], n + 1
        if len(rows) * 4 != len(m["s"]):
            m["s"] = [v for r in rows for v in r]
    return n


# --- 2. white lines along kerbs ----------------------------------------------------------------

def gutters(pts, beside):
    """The stretches of the line that run along a kerb, GUTTER_MIN m or longer."""
    runs, cur = [], []
    for p, hit in list(zip(pts, beside)) + [(None, False)]:
        if hit:
            cur.append(p)
        else:
            runs.append(cur)
            cur = []
    return [r for r in runs if len(r) > 1 and rs.length(r) >= GUTTER_MIN]


def split_edges(out):
    """(markings whose white lines along kerbs became the gutter's dark strip, metres of them)"""
    kerbs = Points(2.0)
    for k in out.get("kerbs", []):
        if ground(k):
            kerbs.add_line(rs.pts_of(k["p"]), 0.5)
    hatch = Points(2.0)
    for m in out.get("markings", []):
        if m["k"] == "stripe":
            hatch.add_line(rs.pts_of(m["p"]), 0.5)
    keep, gone = [], 0.0
    for m in out.get("markings", []):
        if m["k"] != "edge" or not ground(m) or m.get("src") or m.get("lot") or m.get("hatch"):
            keep.append(m)
            continue
        q = rs.pts_of(m["p"])
        if len(q) < 2 or (len(q) > 3 and math.dist(q[0], q[-1]) < 0.5):
            keep.append(m)   # a painted island's closed outline
            continue
        pts = dense(q, 1.0)
        beside = [kerbs.near(x, z, KERB_BESIDE) and not hatch.near(x, z, HATCH_NEAR) for x, z in pts]
        runs, cur = [], []
        for p, hit in zip(pts, beside):
            if hit:
                runs.append(cur)
                cur = []
            else:
                cur.append(p)
        runs.append(cur)
        if len(runs) == 1:
            keep.append(m)   # no kerb anywhere along it
            continue
        left = 0.0
        for run in gutters(pts, beside):
            keep.append({"k": "gutter", "p": rs.flat_of(rs.simplify(run, 0.05))})
        for run in runs:
            hatched = len(run) > 1 and sum(hatch.near(x, z, HATCH_NEAR) for x, z in run) > len(run) / 2
            if len(run) > 1 and (rs.length(run) >= KEEP_FREE or hatched):
                left += rs.length(run)
                keep.append({**m, "p": rs.flat_of(rs.simplify(run, 0.03))})
        gone += rs.length(q) - left
    return keep, gone


# --- 3 and 4. lane changes ---------------------------------------------------------------------

def lane_change_nodes(out):
    """The nodes where exactly two named-street ways meet end to end with different lane counts."""
    at = defaultdict(list)
    for r in out["roads"]:
        if r["k"] in rs.MINOR or not ground(r):
            continue
        p = rs.pts_of(r["p"])
        for i, q in enumerate(p):
            at[(round(q[0], 1), round(q[1], 1))].append((r, i in (0, len(p) - 1)))
    nodes = Points(NODE_NEAR)
    for q, ways in at.items():
        if len(ways) == 2 and ways[0][1] and ways[1][1]:
            a, b = ways[0][0], ways[1][0]
            if a.get("lanes") != b.get("lanes") or abs(a["w"] - b["w"]) > 0.8:
                nodes.add(*q)
    return nodes


def wiggle(pts):
    """(i, j): the first stretch of vertices where the line turns WIGGLE one way and back within
    WIGGLE_LEN m, or None."""
    turns, s = [], 0.0
    for i in range(1, len(pts) - 1):
        a, b, c = pts[i - 1], pts[i], pts[i + 1]
        s += math.dist(a, b)
        if math.dist(a, b) < 0.02 or math.dist(b, c) < 0.02:
            continue
        ux, uz, vx, vz = b[0] - a[0], b[1] - a[1], c[0] - b[0], c[1] - b[1]
        turns.append((i, s, math.degrees(math.atan2(ux * vz - uz * vx, ux * vx + uz * vz))))
    for k, (i, s0, _) in enumerate(turns):
        one = two = 0.0
        for j, s1, t in turns[k:]:
            if s1 - s0 > WIGGLE_LEN:
                break
            one, two = one + max(t, 0.0), two + max(-t, 0.0)
            if one > WIGGLE and two > WIGGLE:
                while k + 1 < len(turns) and abs(turns[k][2]) < 1.0:
                    k += 1   # the jog starts at its first real turn
                return turns[k][0], j
    return None


def cut_wiggles(m, nodes):
    """The line's pieces without its jogs by a lane change, or None when it has none there."""
    pts = rs.pts_of(m["p"])
    pieces, start, cut = [], 0, False
    while True:
        hit = wiggle(pts[start:])
        if hit is None:
            break
        i, j = start + hit[0], start + hit[1]
        if nodes.near(*pts[(i + j) // 2], NODE_NEAR):
            cut = True
            pieces.append(pts[:i + 1] if not pieces else pts[start:i + 1])
        else:
            pieces.append(pts[start:j + 1])   # a jog elsewhere stays
            pieces.append(None)
        start = j
    if not cut:
        return None
    pieces.append(pts[start:])
    out, join, bare = [], False, set()   # bare: the pieces that start after a jog taken out
    for p in pieces:
        if p is None:
            join = True
        elif join:
            out[-1] = out[-1] + p[1:]
            join = False
        else:
            if out:
                bare.add(len(out))
            out.append(p)
    ended = []
    for k, p in enumerate(out):
        p = shorten(p, WIGGLE_CLEAR) if k + 1 in bare else p
        ended.append(shorten(p[::-1], WIGGLE_CLEAR)[::-1] if k in bare else p)
    return [p for p in ended if len(p) > 1 and rs.length(p) >= LINE_MIN]


def shorten(pts, by):
    """The line without its last `by` metres ([] when it is no longer than that)."""
    pts = list(pts)
    while len(pts) > 1:
        n = math.dist(pts[-1], pts[-2])
        if n > by:
            t = by / n
            return pts[:-1] + [(pts[-1][0] + (pts[-2][0] - pts[-1][0]) * t, pts[-1][1] + (pts[-2][1] - pts[-1][1]) * t)]
        by -= n
        pts.pop()
    return []


def kerb_tail(pts, asphalt, nodes):
    """How many points of the kerb's end (its last ones) are a tail turned across the road."""
    if len(pts) < 3 or not nodes.near(*pts[-1], NODE_NEAR):
        return 0
    s = 0.0
    for i in range(len(pts) - 1, 1, -1):
        s += math.dist(pts[i], pts[i - 1])
        if s > TAIL_LEN:
            return 0
        k = i - 2
        while k > 0 and math.dist(pts[k], pts[i - 1]) < 1.0:
            k -= 1
        ux, uz = pts[i - 1][0] - pts[k][0], pts[i - 1][1] - pts[k][1]
        vx, vz = pts[-1][0] - pts[i - 1][0], pts[-1][1] - pts[i - 1][1]
        turn = abs(math.degrees(math.atan2(ux * vz - uz * vx, ux * vx + uz * vz)))
        mid = ((pts[-1][0] + pts[i - 1][0]) / 2, (pts[-1][1] + pts[i - 1][1]) / 2)
        n = math.hypot(vx, vz)
        if turn > TAIL_TURN and n > 0.6 and all(
                asphalt(mid[0] - vz / n * d, mid[1] + vx / n * d) for d in (-0.6, 0.6)):
            return len(pts) - i
    return 0


def tails(out, asphalt, nodes):
    """[(kerb, its points without the tails)]"""
    found = []
    for k in out.get("kerbs", []):
        if not ground(k):
            continue
        pts = rs.pts_of(k["p"])
        new = pts
        for _ in (0, 1):   # its end, then its start
            n = kerb_tail(new, asphalt, nodes)
            new = (new[:-n] if n else new)[::-1]
        if len(new) != len(pts):
            found.append((k, new))
    return found


# --- 5. wheel tracks ---------------------------------------------------------------------------

def lane_side(pts, side, walls):
    """[(x, z) or None]: every TRACK_STEP m along a line, the middle of the lane on its right
    (side 1) or left (-1), measured to the next line or kerb."""
    out = []
    for a, b in zip(pts, pts[1:]):
        n = math.dist(a, b)
        if n < 0.02:
            continue
        ux, uz = -(b[1] - a[1]) / n * side, (b[0] - a[0]) / n * side
        k = max(1, int(round(n / TRACK_STEP)))
        for t in range(k):
            at = (a[0] + (b[0] - a[0]) * (t + 0.5) / k, a[1] + (b[1] - a[1]) * (t + 0.5) / k)
            d = min(walls.along(at, ux, uz, 1.0, LANE_WIDE[1]), default=0.0)
            out.append((at[0] + ux * d / 2, at[1] + uz * d / 2, d) if d >= LANE_WIDE[0] else None)
    return out


def tracks(out):
    """The middles of the painted lanes, as `track` lines: the ground shader darkens the asphalt
    0.75 m either side of them. Made afresh from the lines and kerbs, so they follow what is drawn."""
    asphalt = asphalt_sampler(out)
    levels = defaultdict(list)
    for m in out["markings"]:
        if m["k"] in TRACK_LINES:
            levels[int(m.get("dk", -1))].append(m)
    found = []
    for dk, lines in sorted(levels.items()):
        walls = Kerbs({"kerbs": [{"p": m["p"]} for m in lines] + [{"p": m["p"]} for m in out["markings"] if m["k"] == "edge" and int(m.get("dk", -1)) == dk]
                       + [{"p": k["p"]} for k in out["kerbs"] if int(k.get("dk", -1)) == dk]})
        taken = Points(2.0)
        for m in sorted(lines, key=lambda m: -rs.length(rs.pts_of(m["p"]))):
            for side in (1, -1):
                runs, cur = [], []
                for q in lane_side(rs.pts_of(m["p"]), side, walls) + [None]:
                    ok = q and not taken.near(q[0], q[1], TRACK_APART) and (dk >= 0 or asphalt(q[0], q[1]))
                    if cur and (not ok or abs(q[2] - cur[-1][2]) / 2 > TRACK_JUMP or math.dist(q[:2], cur[-1][:2]) > 3 * TRACK_STEP):
                        runs.append(cur)
                        cur = []
                    if ok:
                        cur.append(q)
                for run in runs:
                    if len(run) < 3 or rs.length([q[:2] for q in run]) < TRACK_MIN:
                        continue
                    pts = [run[0][:2]] + [tuple(sum(q[i] for q in run[k - 1:k + 2]) / 3 for i in (0, 1)) for k in range(1, len(run) - 1)] + [run[-1][:2]]
                    taken.add_line(pts, 1.0)
                    line = {"k": "track", "p": rs.flat_of(rs.simplify(pts, 0.06))}
                    if dk >= 0:
                        line["dk"] = dk
                    found.append(line)
    return found


def tone_wear(out):
    """Keep wear strips in the colour of a road with a surveyed asphalt tone."""
    from object_audit import seg_d

    toned = []
    for road in out["roads"]:
        if not road.get("wear_tone"):
            continue
        points = rs.pts_of(road["p"])
        width = max(road.get("wv", [road["w"]])) * 0.5 + 0.6
        xs, zs = zip(*points)
        box = min(xs) - width, min(zs) - width, max(xs) + width, max(zs) + width
        toned.append((box, list(zip(points, points[1:])), width, road["tone"]))
    if not toned:
        return
    for mark in out["markings"]:
        if mark["k"] not in ("track", "gutter") or not ground(mark):
            continue
        points = rs.pts_of(mark["p"])
        if len(points) < 2:
            continue
        i = (len(points) - 1) // 2
        a, b = points[i:i + 2]
        x, z = (a[0] + b[0]) * 0.5, (a[1] + b[1]) * 0.5
        nearby = [(seg_d((x, z), a, b)[0], width, tone) for box, segs, width, tone in toned
                  if box[0] <= x <= box[2] and box[1] <= z <= box[3] for a, b in segs]
        gap, width, tone = min(nearby, default=(math.inf, 0, None))
        if gap < width:
            mark["tone"] = tone


# --- the pass ----------------------------------------------------------------------------------

def measure(out, asphalt=None, kerbs=True):
    asphalt = asphalt or asphalt_sampler(out)
    nodes = lane_change_nodes(out)
    marks, edge_m = split_edges(out)
    return {"beds": beds(out, asphalt), "kerbs": taper_kerbs(out, asphalt) + loose_kerbs(out, asphalt) if kerbs else [], "marks": marks, "edge_m": edge_m,
            "wiggles": [(m, p) for m in marks if m["k"] == "lane" for p in [cut_wiggles(m, nodes)] if p is not None],
            "tails": tails(out, asphalt, nodes)}


def apply(out):
    """Fits the layers in place; returns a one-line summary. Repeated until nothing changes (a cut
    can leave a new end), so a second run finds nothing."""
    asphalt = asphalt_sampler(out)      # no step here moves asphalt
    kerbs = noses(out)
    for _ in range(ROUNDS):             # first: beds and gutters go by the kerbs
        moved = taper_kerbs(out, asphalt) + loose_kerbs(out, asphalt)
        follow(out, moved)
        for k, new, _, _ in moved:
            k["p"] = rs.flat_of(new)
        kerbs += len(moved)
        if not moved:
            break
    if kerbs:
        rs.seat_edges(out)              # the white lines left keep inside the kerbs that moved
    total = [0, 0.0, 0, 0]
    for _ in range(ROUNDS):
        done = _fit(out, asphalt)
        if not any(done):
            break
        total = [a + b for a, b in zip(total, done)]
    lanes = tracks(out)
    out["markings"] = [m for m in out["markings"] if m["k"] != "track"] + lanes
    tone_wear(out)
    return (f"{total[0]} bed cross-sections off the asphalt, {total[1] / 1000:.1f} km of white line "
            f"along kerbs now a dark gutter, {total[2]} lane lines ended before a jog, {total[3]} kerb tails cut, "
            f"{kerbs} kerbs moved to the edge of their road, "
            f"{sum(rs.length(rs.pts_of(m['p'])) for m in lanes) / 1000:.0f} km of lanes with wheel tracks")


def _fit(out, asphalt):
    refine(out, asphalt)
    m = measure(out, asphalt, kerbs=False)
    for med, i, a, b in m["beds"]:
        med["s"][i:i + 4] = [round(a[0], 2), round(a[1], 2), round(b[0], 2), round(b[1], 2)]
    cut = {id(line): pieces for line, pieces in m["wiggles"]}
    out["markings"] = [x for line in m["marks"] for x in
                       ([line] if id(line) not in cut else [{**line, "p": rs.flat_of(p)} for p in cut[id(line)]])]
    for k, new in m["tails"]:
        k["p"] = rs.flat_of(new)
    return len(m['beds']), m['edge_m'], len(m['wiggles']), len(m['tails'])


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    path = args[0] if args else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game", "map", "centrum.json")
    with open(path, encoding="utf-8") as fh:
        d = json.load(fh)
    if "--check" in sys.argv or "--dry" in sys.argv:
        m = measure(d)
        if "--list" in sys.argv:
            for what, x, z in [("bed", *b[2]) for b in m["beds"]] + [("lane line", *w[0]["p"][:2]) for w in m["wiggles"]] \
                    + [("kerb off the edge", *k[0]["p"][:2]) for k in m["kerbs"]] + [("kerb tail", *t[1][0]) for t in m["tails"]]:
                print(f"  {what} --at={x:.1f},{z:.1f}")
        ok = len(m["beds"]) <= CHECK_BEDS and m["edge_m"] <= CHECK_EDGE_M + 0.5 \
            and len(m["wiggles"]) <= CHECK_WIGGLES and len(m["tails"]) <= CHECK_TAILS \
            and len(m["kerbs"]) <= CHECK_KERBS
        print(f"road_layers: {'OK' if ok else 'FAIL'}: bed cross-sections over the asphalt {len(m['beds'])} (max {CHECK_BEDS}), "
              f"white line along kerbs {m['edge_m']:.0f} m (max {CHECK_EDGE_M}), jogging lane lines at a lane change "
              f"{len(m['wiggles'])} (max {CHECK_WIGGLES}), kerb tails {len(m['tails'])} (max {CHECK_TAILS}), "
              f"kerbs off the edge of their road {len(m['kerbs'])} (max {CHECK_KERBS})")
        return 0 if (ok or "--check" not in sys.argv) else 1
    print("road_layers: " + apply(d))
    with open(path, "w", encoding="utf-8") as fh:
        json.dump(d, fh, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
