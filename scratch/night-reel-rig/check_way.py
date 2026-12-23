#!/usr/bin/env python3
"""Does the car drive with the traffic in every shot of a cut? Checks each take's line against the map's lane graph.

  python3 -I check_way.py CENTRUM.json EDIT.json TAKES.json [TAKES.json ...]
Prints one line per shot: ok, WRONG WAY (only lanes of the other direction there), or off the lanes.
Lane edges run a to b, their lanes lie to the right of the line (o = first lane's offset, lw = width).
"""
import json, math, sys
edges = json.load(open(sys.argv[1]))['graph']['edges']; edit = json.load(open(sys.argv[2]))
takes = {}
for f in sys.argv[3:]:
    for t in json.load(open(f)): takes.setdefault(t['name'], t)
S = []
for e in edges:
    p = e['p']; q = [(p[i], p[i + 1]) for i in range(0, len(p) - 1, 2)]
    S += [(a, b, e['o'], e['o'] + (e['n'] - 1) * e['lw'], e.get('name', '')) for a, b in zip(q, q[1:]) if a != b]

def at(L, w):
    for a, b in zip(L, L[1:]):
        s = math.dist(a, b)
        if s and w <= s: return [a[i] + (b[i] - a[i]) * w / s for i in (0, 1)], ((b[0] - a[0]) / s, (b[1] - a[1]) / s)
        w -= s
    return L[-1], (0, 0)

def way(pos, h):
    """Best fit for the car's own direction and for the opposite one: (metres from the nearest lane, street)."""
    best = {1: (99, ''), -1: (99, '')}
    for a, b, o0, o1, n in S:
        l = math.dist(a, b); u = ((b[0] - a[0]) / l, (b[1] - a[1]) / l); r = (pos[0] - a[0], pos[1] - a[1])
        t = r[0] * u[0] + r[1] * u[1]
        if not -2 < t < l + 2: continue
        side = r[0] * -u[1] + r[1] * u[0]          # + is right of the edge (x east, z south)
        off = max(o0 - side, side - o1, 0); dot = u[0] * h[0] + u[1] * h[1]
        if abs(dot) > .75: k = 1 if dot > 0 else -1; best[k] = min(best[k], (round(off, 1), n))
    return best

cuts = edit['cuts']
for i, c in enumerate(cuts):
    t = takes.get(c['cloud']); end = cuts[i + 1]['at'] if i + 1 < len(cuts) else edit['seconds']
    if not t: print(f"{c['at']:6.2f} {c['cloud']:5} no take row"); continue
    out = []
    for k in range(4):
        s = c['in'] + (end - c['at']) * k / 3; pos, h = at(t['line'], t['start'] + t['speed'] * s); w = way(pos, h)
        out.append('ok' if w[1][0] <= 1.6 and w[1][0] <= w[-1][0] + .5 else f"WRONG WAY({w[1][0]}/{w[-1][0]})" if w[-1][0] <= 1.6 else f"off({w[1][0]}/{w[-1][0]})")
    print(f"{c['at']:6.2f} {c['cloud']:5} {w[1][1] or w[-1][1]:28} {' '.join(out)}")
