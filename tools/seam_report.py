"""List every old map element that touches a seam of a planned graft (north-east corner, step 2).

Usage:
    python3 -I tools/seam_report.py [--map=game/map/centrum.json] [--piece=test|corner]
                                    [--tol=0.6] [--json=OUT.json] [--md=OUT.md]

The corner (docs/design/ne-corner.md) joins the old map along two seams: the south seam
z = -2045.62 (BBOX's north edge) and the west seam x = -1706.12 (BBOX_NORTH's east edge). The
test piece (--piece=test, the default) is x -1706.12..-450 of the corner, so only the west part
of the south seam applies; its own east edge (x -450) lies mid-river inside the corner and has no
old elements.

For each element of centrum.json (every list of {"p": [...]} records, the graph's edges, portals
and signal controllers) whose polyline crosses or touches a seam within --tol metres, the report
gives: the key and index (what the graft-proof spec's "stubs" name), kind and name, the seam,
where it crosses, its heading there, and the flags the seam spec decides on:
  END     a vertex ends on the seam: the bake cut it at the map's edge (a road end, a kerb cap,
          a clipped area); the scratch bake's piece continues it
  CROSS   it runs through the seam (the bake let it overhang: trams, rails, old buildings)
  JUNC    for roads and graph edges: the old-side graph node nearest the crossing is a
          junction (3+ edges) within 40 m, so the collar is two-sided there (plan: the join)
  SIGNAL  a signal controller within 55 m of the crossing
  PORTAL  a graph portal sits on the seam (old seam portals go when the graph is rebuilt)
Read-only; matching each element to the scratch bake's OSM ids comes when that bake exists.
Exit 0.
"""
import json
import math
import os
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
OUTSIDE = (-1706.12, -2775.4, 2181.7, -2045.62)
PIECES = {"test": (-1706.12, -2775.4, -450.0, -2045.62), "corner": OUTSIDE}
SKIP_KEYS = {"trees3d", "trees3d_crown"}


def seams(piece):
    x0, z0, x1, z1 = piece
    out = [("S", (x0, z1), (x1, z1))]
    if x0 <= OUTSIDE[0] + 1e-6:
        out.append(("W", (x0, z0), (x0, z1)))
    return out


def crossings(p, seam, tol):
    """Points where the polyline p meets the seam segment: (x, z, heading deg, vertex_on_seam)."""
    name, (ax, az), (bx, bz) = seam
    pts = [(p[i], p[i + 1]) for i in range(0, len(p) - 1, 2)]
    hits = []
    horiz = name == "S"
    line = az if horiz else ax
    lo, hi = (min(ax, bx), max(ax, bx)) if horiz else (min(az, bz), max(az, bz))
    for i, (x, z) in enumerate(pts):
        c = z if horiz else x
        t = x if horiz else z
        if abs(c - line) <= tol and lo - tol <= t <= hi + tol:
            j = i + 1 if i + 1 < len(pts) else i - 1
            if j < 0:
                continue
            hd = math.degrees(math.atan2(pts[j][0] - x, -(pts[j][1] - z))) % 360
            hits.append((round(x, 2), round(z, 2), round(hd), True, i in (0, len(pts) - 1)))
    for (x, z), (x2, z2) in zip(pts, pts[1:]):
        c, c2 = (z, z2) if horiz else (x, x2)
        if (c - line) * (c2 - line) < 0:
            f = (line - c) / (c2 - c)
            px, pz = x + f * (x2 - x), z + f * (z2 - z)
            t = px if horiz else pz
            if lo - tol <= t <= hi + tol and not any(abs(px - h[0]) < tol and abs(pz - h[1]) < tol for h in hits):
                hd = math.degrees(math.atan2(x2 - x, -(z2 - z))) % 360
                hits.append((round(px, 2), round(pz, 2), round(hd), False, False))
    return hits


def main(argv):
    opts = dict(a[2:].split("=", 1) if "=" in a else (a[2:], "1") for a in argv if a.startswith("--"))
    if "help" in opts:
        print(__doc__)
        return 0
    path = opts.get("map", os.path.join(ROOT, "game", "map", "centrum.json"))
    piece = PIECES[opts.get("piece", "test")]
    tol = float(opts.get("tol", 0.6))
    with open(path, encoding="utf-8") as f:
        d = json.load(f)
    g = d["graph"]
    nodes = g["nodes"]
    deg = [0] * (len(nodes) // 2)
    for e in g["edges"]:
        deg[e["a"]] += 1
        deg[e["b"]] += 1
    juncs = [(nodes[2 * i], nodes[2 * i + 1]) for i in range(len(deg)) if deg[i] >= 6]  # 3+ two-way links
    ctrls = [(c[0], c[1]) for c in g.get("ctrl", [])]
    rows = []
    lists = [(k, v) for k, v in d.items() if k not in SKIP_KEYS and isinstance(v, list) and v and isinstance(v[0], dict)]
    lists.append(("graph.edges", g["edges"]))
    for seam in seams(piece):
        for key, lst in lists:
            for i, el in enumerate(lst):
                p = el.get("p") or el.get("s")
                if not isinstance(p, list) or len(p) < 4 or not isinstance(p[0], (int, float)):
                    continue
                for x, z, hd, on_vertex, at_end in crossings(p, seam, tol):
                    flags = ["END" if at_end else ("VERTEX" if on_vertex else "CROSS")]
                    if key in ("roads", "graph.edges", "trams"):
                        nj = min((math.hypot(x - jx, z - jz) for jx, jz in juncs), default=1e9)
                        if nj <= 40:
                            flags.append("JUNC%.0f" % nj)
                        ns = min((math.hypot(x - cx, z - cz) for cx, cz in ctrls), default=1e9)
                        if ns <= 55:
                            flags.append("SIGNAL%.0f" % ns)
                    rows.append({"seam": seam[0], "key": key, "i": i, "k": el.get("k", ""), "name": el.get("name", ""),
                                 "x": x, "z": z, "heading": hd, "flags": flags,
                                 "w": el.get("w"), "lanes": el.get("lanes", el.get("n")), "dk": el.get("dk")})
    for i, pt in enumerate(g.get("portals", [])):
        a = pt[0] if isinstance(pt, list) else None
        for ni in (pt[:2] if isinstance(pt, list) else []):
            if not isinstance(ni, int) or 2 * ni + 1 >= len(nodes):
                continue
            x, z = nodes[2 * ni], nodes[2 * ni + 1]
            for seam in seams(piece):
                if crossings([x, z, x + 0.01, z + 0.01], seam, tol):
                    rows.append({"seam": seam[0], "key": "graph.portals", "i": i, "k": "portal", "name": "", "x": x, "z": z,
                                 "heading": None, "flags": ["PORTAL"], "w": None, "lanes": None, "dk": None})
        del a
    rows.sort(key=lambda r: (r["seam"], r["x"] if r["seam"] == "S" else r["z"], r["key"], r["i"]))
    by_key = {}
    for r in rows:
        by_key[r["key"]] = by_key.get(r["key"], 0) + 1
    summary = {"piece": piece, "tol": tol, "elements": len({(r["key"], r["i"]) for r in rows}), "by_key": by_key,
               "junction_crossings": sum(1 for r in rows if r["key"] == "roads" and any(f.startswith("JUNC") for f in r["flags"])),
               "signal_crossings": sum(1 for r in rows if r["key"] == "roads" and any(f.startswith("SIGNAL") for f in r["flags"]))}
    if "json" in opts:
        with open(opts["json"], "w", encoding="utf-8") as f:
            json.dump({"summary": summary, "rows": rows}, f, indent=1, ensure_ascii=False)
    if "md" in opts:
        with open(opts["md"], "w", encoding="utf-8") as f:
            f.write("| seam | key | i | kind | name | x | z | heading | w | lanes | flags |\n|---|---|---|---|---|---|---|---|---|---|---|\n")
            for r in rows:
                f.write(f"| {r['seam']} | {r['key']} | {r['i']} | {r['k']} | {r['name']} | {r['x']} | {r['z']} | "
                        f"{r['heading']} | {r['w'] or ''} | {r['lanes'] or ''} | {' '.join(r['flags'])} |\n")
    print("seam_report:", json.dumps(summary, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
