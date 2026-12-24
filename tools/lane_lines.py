"""Lane lines that run on through a lane change (F, 2026-12-23: "why is this road spoiled"): where a
street goes from two lanes to three (or back), its dashed lines drift with the lanes along the taper
and the extra line starts or ends beside them, instead of all of them stopping and starting again
half a lane aside.

    python3 -I tools/lane_lines.py [MAP.json] [--dry] [--list]
        rewrites the map in place (a fixed point: a second run changes nothing, the changes done are
        remembered in the map's `lane_lines`); --dry and --list change nothing and measure every
        lane change once more, --list with its `--at=` and what it is ("fits" when it needs nothing).
    python3 -I tools/lane_lines.py --check [MAP.json] [--list]
        exit 1 when a lane change was never looked at, or when more lane changes than CHECK_BROKEN
        have a line that breaks off beside its own continuation (verify.sh step `lanelines`; a ratchet: lower it, never raise it).

Why. OpenStreetMap cuts a street into ways, each with its own lane count, and the bake paints each
way's lines across its own width, so at a node where the count changes every line jumps by half a
lane. tools/lane_tapers.py made the asphalt and its kerbs drift there over a real taper; the lines on
it stayed where they were, and tools/road_layers.py could only end them before the jump.

What, on the finished map (check_post_passes.py runs it before road_layers, which makes the wheel
tracks from the lines drawn here):

1. Changes: a node where exactly two streets' ways meet end to end and their lanes do not match in
   number or place. A frame runs along the street, the wide side at u < 0, the narrow one at u > 0,
   as far as the taper needs and at most half the way to the next change or junction.
2. Which lane goes on in which: the lane graph's own link (tools/lane_links.py), so the paint
   agrees with where the cars drive. A line between two lanes that both go on goes on between them;
   the line between the two directions stays that line; any other line ends.
3. Paint: a line that goes on is one line, drifting from its place on one way to its place on the
   next while the asphalt widens (at least RATIO m along per metre aside). A line that ends keeps its
   lane's width from its neighbour and stops where the lane beside it gets narrower than LANE_OPEN.
4. Cars: the lane graph's edges bend with the lanes (a kept lane runs through the node without a
   jump; before, 510 of them jumped over 1 m), and the arrows in those lanes move with them.

Lines that an area's own pass placed (`src`), car parks, hatching, zebras and stop lines stay as they
are. No kerb or asphalt moves here (road_layers.py fits the kerbs). A change whose lanes in the graph
do not match the paint is left alone and said so. Deterministic, standard library only.
"""
import json
import math
import os
import sys
from collections import Counter, defaultdict

TOOLS = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOLS)
import lane_changes as lc  # noqa: E402
import lane_links as ll  # noqa: E402
import lane_tapers as lt  # noqa: E402
import bus_stops  # noqa: E402
import parked_thin as pt  # noqa: E402
import snap_props  # noqa: E402
import road_fixes as rf  # noqa: E402
import road_layers as rl  # noqa: E402
import road_smooth as rs  # noqa: E402

KEY = "lane_lines"
VERSION = 1
CHECK_BROKEN = 91   # (137 before the pass; what is left lies across zebras and junction mouths)
KINDS = ("lane", "centre", "solid", "bus")
STRONG = ("lane", "centre", "solid", "bus")
REACH = 70.0        # m each side of the node the frame may run
RATIO = 10.0        # m along per metre aside a line may drift at its quickest
SETTLED = 0.12      # m: the asphalt's width counts as settled this near its value further on
SEAT = 0.9          # m: a painted line this near a lane's border is that border
LANE_OPEN = 2.2     # m: a lane narrower than this gets no line beside it yet
MEET = 0.25         # m aside two line ends may be and still be one line
BRIDGE = 14.0       # m of missing paint by the node (road_layers' cut, the node's own gap) joined across
BEND_MIN = 0.15     # m: a smaller sideways move of the cars' line is none
BEND_MAX = 6.0      # m: a bigger one is no lane change
BEND_STEP = 4.0     # m between the points of a moved lane-graph edge
# Lane points where the ground falls away beside the old lane (check_walk.gd HOLE and SAG found them): an
# edge that would bend to within LEDGE_R of one keeps its line, or the cars hover or dip there.
LEDGES = ((-360.0, -1515.7), (-365.9, -1513.3),     # Nowy Zjazd's ramp above Wybrzeże Gdańskie, 1.2 m
          (-2855.5, -2539.0))                       # Błońska, 0.3 m
LEDGE_R = 3.5         # m
HARD_GAP = 1.5      # m from a lane's middle to a railing or wall: half a bus and a little
KINK = 15.0         # degrees at one point of a moved edge that is no smooth drift
LINE_MIN = 4.0      # m: a shorter new line is not drawn
SHIFT_MAX = 3.6     # m: a lane that moves further aside belongs to another street
EDGE_MIN = 1.3      # m: a new line nearer to the asphalt's edge is a wrong reading of the lanes
LANE_LAP = 1.8      # m: lanes with their middles nearer than this are a graph the paint can't follow
NEAR = 25.0         # m from the node where a line's end counts for the check
SIDE_MIN = 0.35     # m aside at which two line ends no longer read as one line
SIDE_MAX = 2.2      # m aside at which they are two lines
STEP = 1.0
JOIN = 3.0          # m over which a new line meets the paint it runs on from
STRAY = 8           # m of paint beside a change that is on no lane border: something else is drawn there
BLIP = 30.0         # m: two changes closer than this are one
SHORT = 4.0         # m: a change with less street than this on a side is left alone
CROSS_CLEAR = 1.5   # m from a zebra, cycle crossing or stop line where a line may end but not run on


class Frame:
    """The street through a node as one line: u along it (0 at the node), off to its right."""

    def __init__(self, back, ahead):
        """back, ahead: the points from the node outwards on the u < 0 and the u > 0 side."""
        pts = back[::-1] + ahead[1:]
        cum = rs.cumulative(pts)
        zero = cum[len(back) - 1]
        self.u0, self.u1 = -zero, cum[-1] - zero
        self.pts = [lt._at(pts, cum, s, 0.0) for s in cum]
        self.cum = [s - zero for s in cum]
        seg = [rs.unit(a, b) or (1.0, 0.0) for a, b in zip(pts, pts[1:])]
        self.seg = seg
        self.nrm = []
        for i in range(len(pts)):
            a, b = seg[max(i - 1, 0)], seg[min(i, len(seg) - 1)]
            x, z = -(a[1] + b[1]), a[0] + b[0]
            n = math.hypot(x, z) or 1.0
            x, z = x / n, z / n
            d = max(x * -b[1] + z * b[0], 0.5)
            self.nrm.append((x / d, z / d))

    def seek(self, u):
        i = 0
        while i < len(self.seg) - 1 and self.cum[i + 1] <= u:
            i += 1
        return i

    def at(self, u, off):
        i = self.seek(u)
        n = self.cum[i + 1] - self.cum[i]
        t = min(max((u - self.cum[i]) / n, 0.0), 1.0) if n > 1e-6 else 0.0
        a, b, na, nb = self.pts[i], self.pts[i + 1], self.nrm[i], self.nrm[i + 1]
        return (a[0] + (b[0] - a[0]) * t + (na[0] + (nb[0] - na[0]) * t) * off,
                a[1] + (b[1] - a[1]) * t + (na[1] + (nb[1] - na[1]) * t) * off)

    def dir(self, u):
        return self.seg[self.seek(u)]

    def put(self, x, z):
        """(u, off) of a point beside the frame, or None past its ends."""
        best = None
        for i, (a, d) in enumerate(zip(self.pts, self.seg)):
            n = self.cum[i + 1] - self.cum[i]
            along = (x - a[0]) * d[0] + (z - a[1]) * d[1]
            t = min(max(along, 0.0), n)
            off = (x - a[0]) * -d[1] + (z - a[1]) * d[0]
            far = math.hypot(along - t, off)
            if best is None or far < best[0] - 1e-6:
                best = (far, self.cum[i] + t, off, along - t, i)
        _, u, off, over, i = best
        if (over < -0.3 and i == 0) or (over > 0.3 and i == len(self.seg) - 1):
            return None
        return u, off


class Street:
    """The drawn ways and the lane graph, ready to be read along a frame."""

    def __init__(self, out):
        self.out = out
        self.roads = out["roads"]
        self.ways = [lt.Way(r) for r in self.roads]
        self.at = defaultdict(list)
        for i, r in enumerate(self.roads):
            if r["k"] in rs.MINOR or len(r["p"]) < 4:
                continue
            p = self.ways[i].pts
            for k, q in enumerate(p):
                self.at[lt.nkey(q)].append((i, k == 0, k == len(p) - 1))
        self.edges, self.G, self.outs, self.rev = ll.build(out)
        self.egrid = defaultdict(set)
        for i, g in enumerate(self.G):
            if int(self.edges[i].get("cf", 0)):
                continue
            for a, b in zip(g.P, g.P[1:]):
                n = max(1, int(math.dist(a, b) / 6.0))
                for t in range(n + 1):
                    self.egrid[(int((a[0] + (b[0] - a[0]) * t / n) // 12), int((a[1] + (b[1] - a[1]) * t / n) // 12))].add(i)

    def through(self, key, way=None):
        """The two way ends that meet at the node with nothing else there: [(way, at its end)] or None."""
        L = self.at.get(key, ())
        if len(L) != 2 or L[0][0] == L[1][0] or not all(s != e for _, s, e in L):
            return None
        (a, _, ea), (b, _, eb) = L
        if int(self.roads[a].get("dk", -1)) != int(self.roads[b].get("dk", -1)):
            return None
        u, v = lt.end_info(self.ways[a], ea)[1], lt.end_info(self.ways[b], eb)[1]
        if u is None or v is None or u[0] * v[0] + u[1] * v[1] > -rs.CHAIN_COS:
            return None
        return [(a, ea), (b, eb)]

    def differ(self, a, b):
        A, B = self.roads[a], self.roads[b]
        return A.get("lanes") != B.get("lanes") or abs(A["w"] - B["w"]) > 0.3 or \
            abs(float(A.get("c", 0.0))) > 0.05 or abs(float(B.get("c", 0.0))) > 0.05 or bool(A.get("oneway")) != bool(B.get("oneway"))

    def walk(self, way, at_end):
        """From a node out along `way`: (points, half the way to what stops it, [(way, at_end, u)],
        whether a junction stops it, the first change passed with under BLIP m of street before it)."""
        pts, parts, got, seen, base, blip = [], [], 0.0, set(), 0.0, None
        i, last = way, at_end
        while True:
            seen.add(i)
            p = self.ways[i].pts[::-1] if last else self.ways[i].pts
            pts += p if not pts else p[1:]
            parts.append((i, last, got))
            got += self.ways[i].len
            if got >= 2 * REACH:
                return pts, REACH, parts, False, blip
            nxt = self.through(lt.nkey(p[-1]))
            if nxt is None:
                return pts, got, parts, True, blip
            j, lj = nxt[1] if nxt[0][0] == i else nxt[0]
            if j in seen:
                return pts, got, parts, True, blip
            if self.differ(i, j):
                if got - base >= BLIP:
                    return pts, base + (got - base) * 0.5, parts, False, blip
                base = got          # a scrap of street between two changes belongs to both
                blip = lt.nkey(p[-1]) if blip is None else blip
            i, last = j, lj

    def edge_at(self, parts, u, side):
        """The asphalt's edge u m out from the node, in the away frame (side 0 left, 1 right)."""
        for i, last, s0 in reversed(parts):
            if u >= s0 - 1e-6:
                return lt.away_edge(self.ways[i], last, u - s0, side)
        return lt.away_edge(self.ways[parts[0][0]], parts[0][1], 0.0, side)

    def lanes(self, f, u, dk):
        """The lanes across the frame at u: [(offset of the middle, width, +1 along u or -1, edge, lane)],
        left to right, or None when the graph has no street there."""
        x, z = f.at(u, 0.0)
        d = f.dir(u)
        best = {}
        for i in {i for a in (-1, 0, 1) for b in (-1, 0, 1) for i in self.egrid.get((int(x // 12) + a, int(z // 12) + b), ())}:
            if int(self.edges[i].get("dk", -1)) != dk:
                continue
            pr = self.G[i].project((x, z))
            if pr is None or pr[0] > 0.6:
                continue
            c = pr[3][0] * d[0] + pr[3][1] * d[1]
            if abs(c) < 0.9:
                continue
            w = 1 if c > 0 else -1
            if w not in best or pr[0] < best[w][0]:
                best[w] = (pr[0], i, pr[2])
        rows = []
        for w, (_, i, aside) in best.items():
            g = self.G[i]
            for k in range(g.n):
                rows.append(((g.lane_off(k) - aside) * w, g.lw, w, i, k))
        return sorted(rows) or None


def borders(lanes):
    """The lines between neighbouring lanes: [(offset, between the two directions)]"""
    return [((a[0] + a[1] / 2 + b[0] - b[1] / 2) / 2, a[2] != b[2]) for a, b in zip(lanes, lanes[1:])]


def follow(st, e, g):
    """[(lane of edge e, lane of edge g)] through the graph's links along the street between them
    (straightest way on at each node), or None when g is not reached."""
    got = [(k, k) for k in range(st.G[e].n)]
    for _ in range(12):
        if e == g:
            return got
        on = [x for x in st.outs[int(st.edges[e]["b"])] if x != st.rev[e]]
        if not on:
            return None
        ge = st.G[e]
        turn = lambda x: ll.angle(ge.direction(ge.s1), st.G[x].direction(st.G[x].s0))
        x = g if g in on else min(on, key=lambda x: abs(turn(x)))
        step = dict(lc.lanes_of(st.edges, e, x, ge, st.G[x], turn(x)))
        got = [(k, step[j]) for k, j in got if j in step]
        e = x
    return None


def pair_lanes(st, W, N):
    """{index in W: index in N} of the lanes that go on, by the graph's links in the way cars drive."""
    got = {}
    for sign in (1, -1):
        A, B = (W, N) if sign > 0 else (N, W)     # cars go from A to B
        a = [(q[4], k, q[3]) for k, q in enumerate(A) if q[2] == sign]
        b = {q[4]: k for k, q in enumerate(B) if q[2] == sign}
        if not a or not b:
            continue
        e, g = a[0][2], next(q[3] for q in B if q[2] == sign)
        pairs = follow(st, e, g)
        if pairs is None:
            q = max(-(st.G[e].n - 1), int((st.G[g].n - st.G[e].n) / 2))
            pairs = [(k, min(max(k + q, 0), st.G[g].n - 1)) for k in range(st.G[e].n)]
        idx = {lane: k for lane, k, _ in a}
        take = defaultdict(list)
        for k, j in pairs:
            if k in idx and j in b:
                take[j].append((abs(A[idx[k]][0] - B[b[j]][0]), k))
        # of two lanes that merge into one, the nearer goes on; as near, the one beside the lanes that do
        sure = {j: min(q)[1] for j, q in take.items() if len(q) == 1 or sorted(q)[1][0] - min(q)[0] > 0.3}
        for j, q in take.items():
            if j not in sure:
                close = [c for c in q if c[0] <= min(q)[0] + 0.3]
                sure[j] = min(close, key=lambda c: (min((abs(c[1] - k) for o, k in sure.items() if abs(o - j) == 1), default=0), c))[1]
        for j, k in sure.items():
            i, n = idx[k], b[j]
            got[i if sign > 0 else n] = n if sign > 0 else i
    return got


def pair_lines(W, N, on):
    """{border of W: border of N} that are one line."""
    got = {}
    bw, bn = borders(W), borders(N)
    for i in range(len(W) - 1):
        for j in range(len(N) - 1):
            if bw[i][1] != bn[j][1]:
                continue
            both = on.get(i) == j and on.get(i + 1) == j + 1
            if bw[i][1] or both:
                got[i] = j
    # two lanes that go on side by side with a lane between them that ends: its left line goes on
    for j in range(len(N) - 1):
        if j in got.values() or bn[j][1]:
            continue
        i = next((a for a, b in on.items() if b == j), None)
        k = next((a for a, b in on.items() if b == j + 1), None)
        if i is not None and k is not None and k > i and i not in got:
            got[i] = j
    return got


def dense(p):
    out = [p[0]]
    for a, b in zip(p, p[1:]):
        n = max(1, int(math.ceil(math.dist(a, b) / STEP)))
        out += [(a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n) for k in range(1, n + 1)]
    return out


class Change:
    """One lane change: its frame, lanes, lines and what to paint."""

    def __init__(self, st, key, ends):
        self.key = key
        self.why = ""
        (a, ea), (b, eb) = ends
        # the side with more lanes (or more asphalt) is u < 0
        size = lambda w, end: (lambda r: (int(r.get("lanes") or 0), r["w"]))(st.roads[st.walk(w, end)[2][-1][0]])
        if size(a, ea) < size(b, eb):
            (a, ea), (b, eb) = (b, eb), (a, ea)
        self.dk = int(st.roads[a].get("dk", -1))
        pa, self.ra, self.pa, self.ja, xa = st.walk(a, ea)
        pb, self.rb, self.pb, self.jb, xb = st.walk(b, eb)
        self.twin = any(x is not None and x < key for x in (xa, xb))   # the change next to it does both
        self.f = f = Frame(pa, pb)
        xs, zs = [p[0] for p in f.pts], [p[1] for p in f.pts]
        f.box = (min(xs) - 14, min(zs) - 14, max(xs) + 14, max(zs) + 14)
        f.lo, f.hi = -min(self.ra, REACH), min(self.rb, REACH)
        self.st = st

    def edges(self, u):
        """(left, right) of the asphalt at u in the frame."""
        if u >= 0:
            return self.st.edge_at(self.pb, u, 0), self.st.edge_at(self.pb, u, 1)
        return -self.st.edge_at(self.pa, -u, 1), -self.st.edge_at(self.pa, -u, 0)

    def plan(self, shift):
        """(from, to): the stretch of u the lines drift over, for the biggest shift aside."""
        lo, hi = self.f.lo, self.f.hi
        n = int(hi - lo)
        us = [lo + (hi - lo) * k / max(n, 1) for k in range(n + 1)]
        e = [self.edges(u) for u in us]
        w = [b - a for a, b in e]
        j = len(us) - 1
        i = first = next(k for k, u in enumerate(us) if u >= -65.0)
        while i < j and abs(w[i] - w[first]) < SETTLED:
            i += 1
        far = [k for k, u in enumerate(us) if u <= 65.0][-1]
        j = far
        while j > i and abs(w[j] - w[far]) < SETTLED:
            j -= 1
        a, b = us[max(i - 1, 0)], us[min(j + 1, len(us) - 1)]
        if a > 0.0:
            a = 0.0
        if b < a:
            b = a
        want = RATIO * shift
        if b - a < want:          # on the wide side first: there is room beside the lines there
            a = max(lo, b - want)
        if b - a < want:
            b = min(hi, a + want)
        return a, b


def crossings(out):
    """Zebras, cycle crossings and stop lines, as points on a grid."""
    g = defaultdict(list)
    for p in [q["p"] for q in out.get("paths", []) if q["k"] in ("zebra", "cyclecross")] + [m["p"] for m in out["markings"] if m["k"] == "stop"]:
        for x, z in dense(rs.pts_of(p)):
            g[(int(x // 4), int(z // 4))].append((x, z))
    return g


def crossed(g, x, z, r):
    i, j = int(x // 4), int(z // 4)
    return any((a - x) ** 2 + (b - z) ** 2 < r * r for u in (-1, 0, 1) for v in (-1, 0, 1) for a, b in g.get((i + u, j + v), ()))


def own(m):
    return m["k"] in KINDS and not (m.get("src") or m.get("lot") or m.get("hatch"))


def read_lines(ch, marks):
    """The lines along the frame: [(mark, [(u, off)] or None per dense point, the dense points)]"""
    f, got = ch.f, []
    for m in marks:
        p = m["p"]
        if int(m.get("dk", -1)) != ch.dk or max(p[0::2]) < f.box[0] or min(p[0::2]) > f.box[2] or max(p[1::2]) < f.box[1] or min(p[1::2]) > f.box[3]:
            continue
        pts = dense(rs.pts_of(p))
        rows, hit = [], 0
        for k, q in enumerate(pts):
            at = f.put(*q)
            if at is not None:
                l, r = ch.edges(at[0])
                a, b = pts[max(k - 1, 0)], pts[min(k + 1, len(pts) - 1)]
                d, v = rs.unit(a, b), f.dir(at[0])
                if not (l - 0.5 < at[1] < r + 0.5) or d is None or abs(d[0] * v[0] + d[1] * v[1]) < 0.8:
                    at = None
            hit += at is not None
            rows.append((at, m["k"]))
        if hit > 1:
            got.append((m, rows, pts))
    return got


def read_places(lines, want, lo, hi, near):
    """([(offset, kind, u) or None per lane border of `want`], paint that is on none of them): each
    painted line's usual offset within lo..hi by `near`, and the place nearest to `near` where the
    paint has that offset. As many lines as borders are taken in order (some ways' lines were spread
    over a wider street than their lanes in the graph), else each border takes the line on it."""
    found = []
    least = 5 if hi - lo > 8.0 else 2       # paint that is there for so many metres is a line
    for _, rows, _ in lines:
        got = sorted((abs(at[0] - near), at, kind) for at, kind in rows if at and lo <= at[0] <= hi)
        if len(got) < min(least, 3):
            continue
        got = got[:25]
        off = sorted(at[1] for _, at, _ in got)[len(got) // 2]
        clean = [q for q in got if abs(q[1][1] - off) < 0.1] or got[:1]
        found.append((clean[0][0], off, clean[0][2], clean[0][1][0], len(got)))
    found.sort()
    seen = []
    for q in found:             # the pieces of one line count once, the nearest speaks for it
        if q[4] < least and seen:
            continue
        same = next((k for k, o in enumerate(seen) if abs(q[1] - o[1]) <= SEAT), None)
        if same is None:
            seen.append(q)
        elif STRONG.index(q[2]) > STRONG.index(seen[same][2]):
            seen[same] = seen[same][:2] + (q[2],) + seen[same][3:]     # a dashed line under a solid one: the solid one counts
    seen.sort(key=lambda q: q[1])
    if len(seen) == len(want) and all(abs(q[1] - w[0]) < 2 * SEAT for q, w in zip(seen, want)):
        return [(q[1], q[2], q[3]) for q in seen], 0
    out = []
    for w in want:
        q = min(seen, key=lambda q: abs(q[1] - w[0]), default=None)
        out.append((q[1], q[2], q[3]) if q and abs(q[1] - w[0]) <= SEAT else None)
    return out, sum(q[4] >= STRAY and all(p is None or p[0] != q[1] for p in out) for q in seen)


def twin_centres(lines):
    """Whether two centre lines run side by side as the halves of one double line: a street painted by
    hand (Karowa, karowa_park.py DOUBLE), whose paint `paint` would draw again as a single line."""
    at = [{round(q[0]): q[1] for q, kind in rows if q and kind == "centre"} for _, rows, _ in lines]
    return any(sum(0.25 < abs(a[u] - b[u]) < 0.45 for u in a.keys() & b.keys()) >= 5 for i, a in enumerate(at) for b in at[:i])


def solve(ch, lines):
    """What the change should look like: ch.new, [(kind, [(u, off), ...])] over a..b and on to the
    paint left outside it, and ch.go, {index in W: index in N}. ch.why says why one is left alone."""
    st, f = ch.st, ch.f
    lo, hi = f.lo, f.hi
    if -lo < SHORT or hi < SHORT:
        ch.why = "short"
        return
    W, N = st.lanes(f, lo + 0.5, ch.dk), st.lanes(f, hi - 0.5, ch.dk)
    if not W or not N:
        ch.why = "no lane graph"
        return
    ch.W, ch.N = W, N
    if any(q[0] - p[0] < LANE_LAP for L in (W, N) for p, q in zip(L, L[1:])):
        ch.why = "lanes on top of each other"
        return
    ch.go = go = pair_lanes(st, W, N)
    if not go:
        ch.why = "no lane goes on"
        return
    bw, bn = borders(W), borders(N)
    ch.shift = max(abs(W[i][0] - N[j][0]) for i, j in go.items())
    if ch.shift > SHIFT_MAX:
        ch.why = "lanes too far aside"
        return
    a, over = ch.plan(ch.shift)
    ch.a, ch.b = a, b = a, max(over, 0.0)    # a drift that is over before the node: the new places up to it
    ch.t = t = lambda u: lt.ease((u - a) / (over - a)) if over > a + 0.01 else float(u > a)
    pw, odd_w = read_places(lines, bw, lo, min(a + 0.5, 0.0), a)
    pn, odd_n = read_places(lines, bn, max(b - 0.5, 0.0), hi, b)
    if bw and not any(pw):
        pw, odd_w = read_places(lines, bw, lo, 0.0, a)
    if bn and not any(pn):
        pn, odd_n = read_places(lines, bn, 0.0, hi, b)
    ends = [at[0] for _, rows, _ in lines for at, _ in rows if at]
    if not any(pw) and not any(pn):
        ch.why = "no lines"
        ch.new = []
        return
    if odd_w or odd_n:
        ch.why = "lines off the lanes"
        return
    first = min(ends) if ch.ja else -1e9    # by a junction the lines keep the length they have
    last = max(ends) if ch.jb else 1e9
    side = lambda q, wide: ((ch.edges(lo if wide else hi)[0] - (q[0][0] - q[0][1] / 2)), (ch.edges(lo if wide else hi)[1] - (q[-1][0] + q[-1][1] / 2)))
    mw, mn = side(W, True), side(N, False)
    free = lambda u, s: ch.edges(u)[s] - (mw[s] + (mn[s] - mw[s]) * t(u))      # the lanes' own edge

    def reach(u_paint, u_from, off, sign):
        """Where a new line starts: at the paint left beyond the drift when that is near and no
        crossing lies between, else at the drift's end."""
        gap = (u_from - u_paint) * sign
        if 0.0 <= gap <= BRIDGE and not any(crossed(ch.cross, *f.at(u_from - sign * k, off), CROSS_CLEAR) for k in range(int(gap) + 1)):
            return u_paint
        return u_from

    ch.new, ch.ends = [], []
    same = pair_lines(W, N, go)
    done_w, done_n = set(), set()
    for i, j in same.items():
        if pw[i] and pn[j]:
            (o0, k0, u0), (o1, k1, u1) = pw[i], pn[j]
            u0, u1 = reach(u0, a, o0, 1), reach(u1, b, o1, -1)
            line = [(u, o0 + (o1 - o0) * t(u)) for u in steps(u0, u1, a, b)]
            ch.new += [(k0, line)] if k0 == k1 else [(k0, [q for q in line if q[0] <= 0.0]), (k1, [q for q in line if q[0] >= 0.0])]
            done_w.add(i)
            done_n.add(j)
    for own, places, done, wide in ((W, pw, done_w, True), (N, pn, done_n, False)):
        mates = go if wide else {j: i for i, j in go.items()}
        far = N if wide else W
        for i, at in enumerate(places):
            if at is None or i in done:
                continue
            off, kind, u_paint = at
            left, right = i in mates, i + 1 in mates
            if left == right:
                near = min(mates, key=lambda k: abs(k - i - 0.5))
                left = near <= i
            else:
                near = i if left else i + 1
            s = 1 if left else 0        # the side on which the lane beside the line ends
            beyond = [k for k in mates if (k > i if s else k <= i)]
            count = (len(own) - 1 - i if s else i + 1) if not beyond else (min(beyond) - i - 1 if s else i - max(beyond))
            p = (lambda u: t(u)) if wide else (lambda u: 1.0 - t(u))
            lane = lambda k, u: own[k][0] + (far[mates[k]][0] - own[k][0]) * p(u)
            wall = (lambda u: free(u, s)) if not beyond else \
                (lambda u, k=(min(beyond) if s else max(beyond)): lane(k, u) + (own[k][1] / 2) * (-1 if s else 1))
            sign = 1 if wide else -1
            line, room = [], None
            for u in steps(*((reach(u_paint, a, off, 1), b, a, b) if wide else (a, reach(u_paint, b, off, -1), a, b)))[::sign]:
                o = off + lane(near, u) - own[near][0]
                if count <= 0:
                    if (u > 0.0) == wide and u != 0.0:
                        break       # a line the next way does not paint: to the node
                else:
                    wide_here = (wall(u) - o) * (1 if s else -1) / count
                    room = min(LANE_OPEN, 0.75 * wide_here) if room is None else room
                    if wide_here < max(room, 1.0):
                        break
                line.append((u, o))
            if line:
                ch.ends.append(f.at(*line[-1]))     # where the lane beside it opens or closes
            ch.new.append((kind, line[::sign]))
    ch.new = [(k, [q for q in line if first - 0.5 <= q[0] <= last + 0.5]) for k, line in ch.new]
    ch.new = [(k, piece) for k, line in ch.new for piece in clear(ch, line)]
    if any(not l + EDGE_MIN < o < r - EDGE_MIN for _, line in ch.new for u, o in line for l, r in [ch.edges(u)]):
        ch.why = "too near the kerb"


def steps(u0, u1, a, b):
    n = max(1, int(math.ceil((b - a) / 2.0)))
    return sorted({u for u in [u0, u1, 0.0] + [a + (b - a) * k / n for k in range(n + 1)] if u0 <= u <= u1})


def clear(ch, line):
    """The line's pieces off the crossings, LINE_MIN m or longer (or joined to paint on either side)."""
    if len(line) < 2:
        return []
    fine = [line[0]]
    for p, q in zip(line, line[1:]):
        n = max(1, int(math.ceil((q[0] - p[0]) / STEP)))
        fine += [(p[0] + (q[0] - p[0]) * k / n, p[1] + (q[1] - p[1]) * k / n) for k in range(1, n + 1)]
    out, cur = [], []
    for q in fine:
        if crossed(ch.cross, *ch.f.at(*q), CROSS_CLEAR):
            out.append(cur)
            cur = []
        else:
            cur.append(q)
    out.append(cur)
    return [p for p in out if len(p) > 1 and (p[-1][0] - p[0][0] >= LINE_MIN or p[0] == fine[0] or p[-1] == fine[-1])]


def fits(ch, lines):
    """Whether the paint already is what `solve` wants over the drift."""
    have = [at for _, rows, _ in lines for at, _ in rows if at and ch.a + 0.6 < at[0] < ch.b - 0.6]
    want = [q for _, line in ch.new for q in line if ch.a + 0.6 < q[0] < ch.b - 0.6]
    near = lambda p, qs: any(abs(p[0] - q[0]) < 1.1 and abs(p[1] - q[1]) < MEET for q in qs)
    miss = sum(not near(p, want) for p in have), sum(not near(p, have) for p in want)
    return max(miss) <= 2, miss


def paint(out, ch, lines):
    """Cuts the old lines out of the drift and draws the new ones, each joined to the paint it runs on from."""
    gone, kept, f = set(), [], ch.f
    los, his = [ch.a], [ch.b]
    for _, line in ch.new:
        los.append(line[0][0])
        his.append(line[-1][0])
    for m, rows, pts in lines:
        cur, cut = [], False
        pieces = []
        for (at, _), p in zip(rows, pts):
            inside = at is not None and (ch.a < at[0] < ch.b or any(
                line[0][0] < at[0] < line[-1][0] and abs(at[1] - line_at(line, at[0])) < 0.5 for _, line in ch.new))
            if inside:
                cut = True
                pieces.append(cur)
                cur = []
            else:
                cur.append(p)
        pieces.append(cur)
        if cut:
            gone.add(id(m))
            kept += [[m, p] for p in pieces if len(p) > 1]
    fresh = []
    for kind, line in ch.new:
        pts = [f.at(*q) for q in line]
        proto = {"k": kind}
        for flip in (False, True):       # its start, then its end
            pts = pts[::-1] if flip else pts
            best, v = None, next((v for v in (rs.unit(pts[0], q) for q in pts[1:]) if v), (1.0, 0.0))
            for piece in kept:
                m, p = piece
                if m["k"] != kind:
                    continue
                for back in (False, True):
                    q = p if back else p[::-1]      # q starts at the end nearest the new line
                    d = math.dist(q[0], pts[0])
                    side = abs((q[0][0] - pts[0][0]) * -v[1] + (q[0][1] - pts[0][1]) * v[0])
                    if d < 2.2 and side < MEET and (best is None or d < best[0]):
                        best = (d, piece, q)
            if best:
                kept.remove(best[1])
                proto = {k: v for k, v in best[1][0].items() if k != "p"}
                # the last metres of both give way to one straight piece, so that no kink is left
                pts = trim(best[2], JOIN)[::-1] + (trim(pts, 1.0) if rs.length(pts) > 3.0 else pts[-1:])
            pts = pts[::-1] if flip else pts
        if rs.length(pts) < LINE_MIN:
            continue
        if ch.dk >= 0:
            proto["dk"] = ch.dk
        fresh.append({**proto, "p": rs.flat_of(rs.simplify(pts, 0.03))})
    out["markings"] = [m for m in out["markings"] if id(m) not in gone] \
        + [{**m, "p": rs.flat_of(rs.simplify(p, 0.03))} for m, p in kept if rs.length(p) >= LINE_MIN] + fresh


def trim(pts, by):
    """The line without its first `by` metres (its last point at least)."""
    return rl.shorten(pts[::-1], by)[::-1] or pts[-1:]


def line_at(line, u):
    for p, q in zip(line, line[1:]):
        if p[0] <= u <= q[0]:
            return p[1] + (q[1] - p[1]) * (u - p[0]) / max(q[0] - p[0], 1e-6)
    return line[-1][1]


def goals(ch, sign):
    """[(its place among the wide side's lanes of this direction, among the narrow side's, its middle as
    a function of u)] of the lanes that go on in one direction, left to right in the frame."""
    w = [i for i, q in enumerate(ch.W) if q[2] == sign]
    n = [j for j, q in enumerate(ch.N) if q[2] == sign]
    return [(w.index(i), n.index(j), lambda u, a=ch.W[i][0], b=ch.N[j][0]: a + (b - a) * ch.t(u))
            for i, j in sorted(ch.go.items()) if ch.W[i][2] == sign]


def hard_lines(out):
    """What a car can't drive through beside a road (railings, walls, guards), in the crossings' form."""
    segs = []
    for key in ("lines", "guards", "walls"):
        for m in out.get(key, []):
            if m.get("k") not in ("hedge", "platform"):
                q = rs.pts_of(m["p"])
                segs += list(zip(q, q[1:]))
    grid = defaultdict(list)
    for a, b in segs:
        n = max(1, int(math.dist(a, b) // 4.0) + 1)
        for c in {(int((a[0] + (b[0] - a[0]) * t / n) // 8), int((a[1] + (b[1] - a[1]) * t / n) // 8)) for t in range(n + 1)}:
            grid[c].append((a, b))
    return grid


def nearest_hard(grid, p):
    cx, cz = int(p[0] // 8), int(p[1] // 8)
    return min((rs.seg_dist(p, a, b) for i in (-1, 0, 1) for j in (-1, 0, 1) for a, b in grid.get((cx + i, cz + j), ())), default=99.0)


def into_hard(grid, old, new, g):
    """Whether a lane of the edge moved from `old` to `new` comes too near a railing or wall that it
    kept clear of before: the asphalt was widened round some that still stand on the old kerb."""
    for k in range(g.n):
        off = g.lane_off(k)
        for i in range(len(new)):
            a, b = new[max(i - 1, 0)], new[min(i + 1, len(new) - 1)]
            n = math.dist(a, b) or 1.0
            side = (-(b[1] - a[1]) / n * off, (b[0] - a[0]) / n * off)
            was, now = (nearest_hard(grid, (q[0] + side[0], q[1] + side[1])) for q in (old[i], new[i]))
            if now < HARD_GAP and now < was - 0.05:
                return True
    return False


def parked_cars(out):
    """(the parked cars by 16 m cell, the whole graph's parked_thin.Lanes for its junctions)."""
    flat, grid = out.get("parked", []), defaultdict(list)
    for i in range(0, len(flat) - pt.STRIDE + 1, pt.STRIDE):
        grid[(int(flat[i] // 16), int(flat[i + 1] // 16))].append(tuple(map(float, flat[i:i + 3])))
    return grid, pt.Lanes(out)


def into_parked(parked, e, old, new):
    """Whether the edge `e` moved from `old` to `new` runs a lane into a parked car, or right past one at
    a junction, that it kept clear of (parked_thin.py's rules). The lane stays then, not the car: lots.json
    names the parked cars by their place in the list, so none may leave it here."""
    grid, whole = parked
    one = lambda p: pt.Lanes({"graph": {"edges": [dict(e, p=rs.flat_of(p), dk=-1)], "nodes": []}})
    was, now = one(old), one(new)

    def bad(lanes, car):
        gaps = pt.lane_gaps(lanes, car)
        return pt.in_lane(lanes, car) or bool(gaps) and min(gaps)[0] < pt.JUNCTION_EDGE and whole.near_junction(car[0], car[1], pt.JUNCTION_R)

    cells = {(int(x // 16) + i, int(z // 16) + j) for x, z in dense(new) for i in (-1, 0, 1) for j in (-1, 0, 1)}
    return any(bad(now, car) and not bad(was, car) for c in cells for car in grid.get(c, ()))


def shelters(out):
    """The points of every stop shelter's roof that may not stand in a lane (check_stops.py K3)."""
    flat, half, points = out.get("shelters", []), snap_props.HALF_ROOF, []
    for i in range(0, len(flat) - 2, 3):
        x, z, yaw = flat[i:i + 3]
        c, s = math.cos(yaw), math.sin(yaw)
        points += [(x + c * u + s * w, z - s * u + c * w) for u in (0.15 - half, 0.0, half - 0.15) for w in (0.15 - snap_props.FRONT, 0.0, snap_props.BACK)]
    return points


def into_shelter(points, e, old, new):
    """Whether the edge `e` moved from `old` to `new` runs a lane into a stop's shelter. The shelter
    stays on its footway, the lane keeps its line."""
    box = (min(p[0] for p in new) - 20.0, min(p[1] for p in new) - 20.0, max(p[0] for p in new) + 20.0, max(p[1] for p in new) + 20.0)
    near = [q for q in points if box[0] < q[0] < box[2] and box[1] < q[1] < box[3]]
    if not near:
        return False
    was, now = (snap_props.World({"graph": {"edges": [dict(e, p=rs.flat_of(p))]}}) for p in (old, new))
    return any(now.in_lane(*q, 0.0) and not was.in_lane(*q, 0.0) for q in near)


def bend(out, ch):
    """Moves the lane graph's edges sideways along the drift, so that the cars keep to their lanes
    as drawn and cross the node without a jump, and the arrows in those lanes with them. Returns
    the edges moved."""
    st, f = ch.st, ch.f
    along = defaultdict(list)       # edge: the places of its lanes seen along the frame
    n = max(2, int((ch.b - ch.a) / 3.0))
    for k in range(n + 1):
        u = ch.a + (ch.b - ch.a) * k / n
        for off, _, sign, i, lane in st.lanes(f, u, ch.dk) or ():
            along[(i, sign)].append((u, lane, off))
    moved = {}
    for (i, sign), seen in sorted(along.items()):
        g, e = st.G[i], st.edges[i]
        want = goals(ch, sign)
        if not want or i in moved:
            continue
        us = [q[0] for q in seen]
        ends = [r[0] if r else (f.u0 if math.dist(p, f.pts[0]) < math.dist(p, f.pts[-1]) else f.u1) for p in (g.P[0], g.P[-1]) for r in [f.put(*p)]]
        mid = sum(ends) / 2       # the side of the node the edge lies on
        ref = ch.a if mid < 0 else ch.b
        if ch.a + 1.0 < min(ends) and max(ends) < ch.b - 1.0:
            ref = mid             # a scrap of street inside the drift
        lanes = sorted((g.lane_off(k) * sign for k in range(g.n)))
        counts = [sum(q[2] == sign for q in L) for L in (ch.W, ch.N)]
        if ref != mid and g.n == counts[ref == ch.b and mid >= 0]:
            pairs = [(w, lanes[j if mid >= 0 else i]) for i, j, w in want]
        else:       # a scrap between two changes: matched in order where they lie closest
            fn = [w for _, _, w in want]
            q = min((abs(sum(w(ref) - m for w, m in zip(fn[max(-q, 0):], lanes[max(q, 0):])) / c), abs(q), q)
                    for q in range(-len(fn) + 1, len(lanes)) for c in [min(len(fn) - max(-q, 0), len(lanes) - max(q, 0))] if c >= min(len(fn), len(lanes)))[2]
            pairs = list(zip(fn[max(-q, 0):], lanes[max(q, 0):]))
        aside = lambda u, pairs=pairs: sum(w(u) - m for w, m in pairs) / len(pairs)
        if ref != mid and abs(aside(ref)) > SETTLED * 3:
            continue        # its lanes lie elsewhere already where the drift starts: not this street's
        if max(abs(aside(u)) for u in us) < BEND_MIN or max(abs(aside(u)) for u in us) > BEND_MAX:
            continue
        pts, new, was = [], [], []
        for a, b in zip(g.P, g.P[1:]):
            k = max(1, int(math.ceil(math.dist(a, b) / BEND_STEP))) if any(
                r and ch.a - BEND_STEP <= r[0] <= ch.b + BEND_STEP for r in (f.put(*a), f.put(*b))) or crosses(ch, a, b) else 1
            pts += [(a[0] + (b[0] - a[0]) * t / k, a[1] + (b[1] - a[1]) * t / k) for t in range(k)]
        pts.append(g.P[-1])
        for p in pts:
            r = f.put(*p)
            if r and ch.a - 0.05 <= r[0] <= ch.b + 0.05 and abs(r[1]) < 3.0:
                x, z = f.at(r[0], r[1] + aside(r[0]))
                new.append((x, z))
            else:
                new.append(p)
        if sharpest(new) > max(KINK, sharpest(pts) + 5.0):
            continue        # the drift does not fit this edge's own bends
        if e.get("br") or into_hard(ch.hard, pts, new, g):
            continue        # a deck keeps its parapets where they were
        if into_parked(ch.parked, e, pts, new) or into_shelter(ch.shelters, e, pts, new) or any(math.dist(p, q) < LEDGE_R for p in dense(new) for q in LEDGES):
            continue
        old_cum, new_cum = rs.cumulative(pts), rs.cumulative(new)

        def at(s):
            k = 0
            while k < len(old_cum) - 2 and old_cum[k + 1] < s:
                k += 1
            n = old_cum[k + 1] - old_cum[k]
            return round(new_cum[k] + (new_cum[k + 1] - new_cum[k]) * ((s - old_cum[k]) / n if n > 1e-9 else 0.0), 2)
        moved[i] = (sign, aside)
        e["p"] = rs.flat_of(new)
        for key in ("s0", "s1"):
            e[key] = at(float(e[key]))
        if "st" in e:
            e["st"] = [[at(float(q[0]))] + list(q[1:]) for q in e["st"]]
        st.G[i] = ll.Edge(e)
    for s in out.get("symbols", []):
        if s["k"] not in ("arrow", "bus", "taxi") or not (f.box[0] < s["x"] < f.box[2] and f.box[1] < s["z"] < f.box[3]):
            continue
        r = f.put(s["x"], s["z"])
        if r is None or not ch.a < r[0] < ch.b:
            continue
        l, rr = ch.edges(r[0])
        v = f.dir(r[0])
        c = v[0] * s["d"][0] + v[1] * s["d"][1]
        if not l < r[1] < rr or abs(c) < 0.9:
            continue
        for i, (sign, aside) in moved.items():
            us = [q[0] for q in along[(i, sign)]]
            if sign * c > 0 and min(us) - 3.0 <= r[0] <= max(us) + 3.0:
                x, z = f.at(r[0], r[1] + aside(r[0]))
                s["x"], s["z"] = round(x, 2), round(z, 2)
                break
    return moved


def sharpest(pts):
    """The biggest turn at one point of the line, degrees."""
    keep = [pts[0]] + [q for p, q in zip(pts, pts[1:]) if math.dist(p, q) > 0.3]
    return max((abs(rs.turn_deg(a, b, c)) for a, b, c in zip(keep, keep[1:], keep[2:])), default=0.0)


def crosses(ch, a, b):
    """Whether the long straight a-b passes the drift though neither of its ends is in it."""
    n = int(math.dist(a, b) / 8.0)
    return any(r and ch.a <= r[0] <= ch.b for k in range(1, n) for r in [ch.f.put(a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n)])


def changes(st):
    """Every lane change of the map, as Change."""
    found = []
    for key in sorted(st.at):
        ends = st.through(key)
        if ends and st.differ(ends[0][0], ends[1][0]):
            ch = Change(st, key, ends)
            if not ch.twin and not in_design(st.boxes, *key):
                found.append(ch)
    return found


def in_design(boxes, x, z):
    return any(b[0] <= x <= b[1] and b[2] <= z <= b[3] for b in boxes)


def run(out, dry=False, listing=None):
    """Redraws every lane change that is not done yet; `lane_lines` in the map remembers the done
    ones by node (their windows may run right up to the next one, so the finished paint cannot be
    told from a street's own) and where a line starts or stops because the lane beside it does (`ends`,
    read by street_pass.py's L2)."""
    st = Street(out)
    st.boxes = ll._design_boxes(out)
    done = out.get(KEY, {}).get("done", [])
    seen = set(zip(done[0::2], done[1::2]))
    opens = list(out.get(KEY, {}).get("ends", []))
    cross, hard, parked, stops = crossings(out), hard_lines(out), parked_cars(out), shelters(out)
    count = Counter()
    todo = [ch for ch in changes(st) if ch.key not in seen]
    for ch in todo:                 # all read before any is painted or moved
        ch.cross, ch.hard, ch.parked, ch.shelters = cross, hard, parked, stops
    for ch in todo:
        lines = read_lines(ch, [m for m in out["markings"] if own(m)])
        solve(ch, lines)
        what = ch.why or ("a double line" if twin_centres(lines) else "")
        if not what:
            what = "fits" if fits(ch, lines)[0] else "redrawn"
        count[what] += 1
        if listing is not None:
            listing.append((ch, what))
        if dry:
            continue
        if what == "redrawn":
            paint(out, ch, lines)
        if what in ("redrawn", "fits"):
            opens += [round(v, 1) for p in ch.ends for v in p]
        if what in ("redrawn", "fits", "no lines"):
            ch.moved = bend(out, ch)
            count["edges"] += len(ch.moved)
        seen.add(ch.key)
    if not dry and todo:            # the redrawn lines stay out of zebras, junction mouths and boxes
        rs.cut_zebras(out)
        main_ribbons = rf.Ribbons(out, lambda r: r["k"] in rf.MAIN)
        mouths = rf.mouths(out, rf.junction_nodes(out), rf.Ribbons(out, lambda r: True))
        rf.cut_lines(out, rf.MouthIndex(mouths), main_ribbons)
        ll.apply(out)               # a bent edge meets the next at another angle: its links once more
        bus_stops.apply(out)        # the stops' zigzags and yellow lines lie along the bent kerb lanes
    if not dry:
        out[KEY] = {"v": VERSION, "done": [v for key in sorted(seen) for v in key], "ends": opens}
    return count


def broken(out):
    """[(x, z)]: ends of dashed lines by a lane change that have another line's end ahead of them, up to
    BRIDGE m on, but SIDE_MIN..SIDE_MAX m aside: one line drawn as two that miss each other."""
    st = Street(out)
    nodes = rs.Grid(32.0)
    for key in st.at:
        ends = st.through(key)
        if ends and st.differ(ends[0][0], ends[1][0]):
            nodes.add(key, *key)
    grid, ends = rs.Grid(16.0), []
    for i, m in enumerate(out["markings"]):
        q = rs.pts_of(m["p"])
        if not own(m) or len(q) < 2 or rs.length(q) < LINE_MIN:
            continue
        for p in (q, q[::-1]):
            v = rs.unit(p[min(2, len(p) - 1)], p[0])      # out of the line at its end
            if v and any(math.dist(k, p[0]) < NEAR for k in nodes.near(*p[0], NEAR)):
                ends.append((i, p[0], v, int(m.get("dk", -1))))
                grid.add(ends[-1], *p[0])
    found = {}
    for i, a, v, dk in ends:
        near = [(math.dist(a, b), abs(aside), b) for j, b, w, other in grid.near(*a, BRIDGE) if j != i and other == dk and v[0] * w[0] + v[1] * w[1] < -0.95
                for d in [(b[0] - a[0], b[1] - a[1])] for aside in [d[0] * -v[1] + d[1] * v[0]]
                if -1.0 < d[0] * v[0] + d[1] * v[1] < BRIDGE and abs(aside) < SIDE_MAX]
        if near and min(q[1] for q in near) > SIDE_MIN:       # none of them is its straight continuation
            b = min(near)[2]
            found[tuple(sorted((a, b)))] = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
    return sorted(found.values())


def apply(out):
    done = run(out)
    return "%d lane changes redrawn, %d already right, %d lane-graph edges moved with them, left alone: %s" % (
        done["redrawn"], done["fits"], done["edges"], ", ".join("%d %s" % (n, k) for k, n in done.most_common() if k not in ("redrawn", "fits", "edges")) or "none")


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    path = args[0] if args else os.path.join(TOOLS, "..", "game", "map", "centrum.json")
    with open(path, encoding="utf-8") as fh:
        d = json.load(fh)
    if "--check" in sys.argv:
        st = Street(d)
        st.boxes = ll._design_boxes(d)
        done = d.get(KEY, {}).get("done", [])
        done = set(zip(done[0::2], done[1::2]))
        new = [ch.key for ch in changes(st) if ch.key not in done]
        bad = broken(d)
        if "--list" in sys.argv:
            print("\n".join("  line broken off --at=%.1f,%.1f" % q for q in bad) + "\n".join("  not looked at --at=%.1f,%.1f" % q for q in new))
        ok = len(bad) <= CHECK_BROKEN and not new
        print("lane_lines: %s: lines broken off beside their continuation at a lane change %d (max %d), lane changes the pass has not seen %d (max 0)"
              % ("OK" if ok else "FAIL", len(bad), CHECK_BROKEN, len(new)))
        return 0 if ok else 1
    if "--dry" in sys.argv or "--list" in sys.argv:
        rows = []
        d.pop(KEY, None)            # every lane change once more, the done ones too
        print("lane_lines, measured only: %s" % dict(run(d, dry=True, listing=rows)))
        if "--list" in sys.argv:
            print("\n".join("  %s --at=%.1f,%.1f" % (what, *ch.key) for ch, what in rows))
        return 0
    print("lane_lines: " + apply(d))
    with open(path, "w", encoding="utf-8") as fh:
        json.dump(d, fh, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
