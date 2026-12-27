#!/usr/bin/env python3
"""Streets that run through a building in the open: joined where the bake leaves a gap (2026-12-23).

    python3 -I tools/open_passages.py [MAP_DIR]          joins them on MAP_DIR/centrum.json (idempotent)
    python3 -I tools/open_passages.py --dry [MAP_DIR]    prints what it would do, changes nothing
    python3 -I tools/open_passages.py --check [MAP_DIR]  exit 1 unless every one can be driven through
                                                         (verify.sh step `openpassages`)
    python3 -I tools/open_passages.py --list [MAP_DIR]   the streets still cut under a building
    python3 -I tools/open_passages.py --selftest [MAP_DIR]   breaks a copy of the map in memory (a pavement
                                                         gone, the street round the hole cut off, a stale
                                                         `scc`) and proves --check sees each one

OpenStreetMap maps the stretch of a street under a building as its own way, `tunnel=building_passage`.
bake_osm.py leaves every such way out (check_roads C7), because most lead through a gate or a wall the
game draws shut: a road there would run traffic into a wall. Where the building's model really is
open, that rule leaves a hole: no asphalt, no kerbs, and a lane graph that ends on both sides, so
traffic turns round and a route goes the long way. PASSAGES lists the open ones; each is joined here
on the finished map (bake_osm.py calls `apply` before lane_links; check_post_passes.py proves it a
fixed point). A place joins the list only once its model is open from the ground up.

For each place, between the two road ends `a` and `b`:
- `roads`: one more piece with the width, kind and name of the road at `b`;
- `graph`: its two directions, appended (no edge changes its index), and the trims of the edges that
  used to end there set as at any plain join of two ways; `scc` worked out again;
- `kerbs` and `markings`: the lines that stop at `b` run on to `a`: onto the line that waits there,
  or, for lane and cycle paint with nothing to meet, PAINT_SHORT before the end;
- `paths`: the pavements either side, cut by the same rule (`walks`: their two ends each). They are
  looked for and joined on their own: a map with the street through and a pavement missing is not done.

--check works the lane graph's connectivity out again from its edges: the stored `scc` flags are what a
broken map would still claim.

Deterministic, standard library only. After it: tools/bake_sectors.py, bake_city.gd.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
KEY = "open_passages"
# m: the cut where the new piece joins its street. bake_osm.bake_graph cuts 1.5 m at a plain join of two
# ways, for the bend between them; a passage runs dead straight on, and 1.5 m would leave only 2 m of
# the 6 m edge before the bridge to drive on (tools/road_truth.py R7).
TRIM = 0.5
SAME = 0.15         # m: two ends this close are one point
ALONG = 1.2         # m: a line that stops at the hole stops this near its edge, along the street
MEET = 0.8          # m: a line's other half waits this near where it comes out
SIDE = 1.0          # m outside the asphalt where the street's own kerb may stand
NEAR = 150.0        # m: a map with no road this near the place does not hold it
PAINT_SHORT = 1.0   # m: lane and cycle paint with nothing to meet ends this far before the hole's end
JOINED = ("edge",)  # paint that must meet its other half; the rest may end in the open

PASSAGES = [
    {
        # OSM Plac Krasińskich (tertiary, three lanes) under the glass wing of the Institute of
        # National Remembrance, 7.2 m clear (landmarks/sad_najwyzszy.gd). Street View 2026-09: one
        # carriageway, its lines and both pavements run straight through.
        "id": "ipn_bridge",
        "a": (-1353.3, -1775.9), "b": (-1345.4, -1764.1),
        "walks": [((-1362.5, -1770.4), (-1355.1, -1758.3)), ((-1344.4, -1781.2), (-1337.0, -1769.1))],
    },
]


def _pts(flat):
    return list(zip(flat[0::2], flat[1::2]))


def _at(p, q, reach=SAME):
    return math.dist(p, q) <= reach


def _road_at(out, p):
    """The one road that ends at p, or None."""
    hits = [r for r in out["roads"] if _at(_pts(r["p"])[0], p) or _at(_pts(r["p"])[-1], p)]
    return hits[0] if len(hits) == 1 else None


def _node(graph, p):
    for i, q in enumerate(_pts(graph["nodes"])):
        if _at(q, p):
            return i
    return -1


def _length(pts):
    return sum(math.dist(p, q) for p, q in zip(pts, pts[1:]))


def joined(out, place):
    """Whether one road piece and both lane directions already run from a to b."""
    a, b = place["a"], place["b"]
    road = any(len(r["p"]) == 4 and {True} == {_at(p, q) for p, q in zip(_pts(r["p"]), (a, b))} for r in out["roads"])
    na, nb = _node(out["graph"], a), _node(out["graph"], b)
    ends = {(e["a"], e["b"]) for e in out["graph"]["edges"] if e["a"] in (na, nb)}
    return road and na >= 0 and nb >= 0 and (na, nb) in ends and (nb, na) in ends


def missing_walks(out, place):
    """The place's pavements that no path runs along from end to end."""
    have = [(p[0], p[-1]) for p in (_pts(w["p"]) for w in out["paths"]) if len(p) > 1]
    return [(p, q) for p, q in place["walks"]
            if not any((_at(a, p) and _at(b, q)) or (_at(a, q) and _at(b, p)) for a, b in have)]


def _lanes(out, place):
    """The two new edges, each with the lanes of the edge it continues, and the trims at the joins."""
    graph = out["graph"]
    edges = graph["edges"]
    na, nb = _node(graph, place["a"]), _node(graph, place["b"])
    if na < 0 or nb < 0:
        raise SystemExit(f"open_passages: {place['id']}: the lane graph has no end at the hole")
    away = [e for e in edges if e["a"] == nb]
    back = [e for e in edges if e["b"] == nb]
    if len(away) != 1 or len(back) != 1:
        raise SystemExit(f"open_passages: {place['id']}: expected one street, both ways, at the hole")
    for e in edges:
        if e["a"] in (na, nb) or e["b"] in (na, nb):
            length = _length(_pts(e["p"]))
            cut = min(TRIM, 0.4 * length)
            if e["a"] in (na, nb):
                e["s0"] = round(max(e["s0"], cut), 2)
            if e["b"] in (na, nb):
                e["s1"] = round(min(e["s1"], length - cut), 2)
    a, b = place["a"], place["b"]
    length = math.dist(a, b)
    for like, p, q, i, j in ((away[0], a, b, na, nb), (back[0], b, a, nb, na)):
        new = {k: like[k] for k in ("k", "n", "lw", "o", "v", "name", "br")}
        cut = min(TRIM, 0.4 * length)
        edges.append({"a": i, "b": j, "p": [*p, *q], "k": new["k"], "n": new["n"], "lw": new["lw"], "o": new["o"],
                      "v": new["v"], "s0": round(cut, 2), "s1": round(length - cut, 2), "name": new["name"], "br": new["br"]})


def _lines(out, place, width):
    """The kerbs and paint that stop at b carried on to a. Returns how many of each."""
    a, b = place["a"], place["b"]
    span = math.dist(a, b)
    ux, uz = (a[0] - b[0]) / span, (a[1] - b[1]) / span   # from b towards a
    notes = {}

    def local(p, o):
        dx, dz = p[0] - o[0], p[1] - o[1]
        return dx * ux + dz * uz, dx * -uz + dz * ux

    def ends(items, o):
        for m in items:
            pts = _pts(m["p"])
            for last in (False, True):
                s, t = local(pts[-1 if last else 0], o)
                if abs(s) <= ALONG and abs(t) <= width / 2 + SIDE:
                    yield m, last, t

    for key, groups in (("kerbs", [None]), ("markings", ["edge", "lane", "cycle", "cyclefill"])):
        for kind in groups:
            items = [m for m in out[key] if kind is None or m.get("k") == kind]
            waiting = [(m, last, t) for m, last, t in ends(items, a)]
            for m, last, t in list(ends(items, b)):
                meet = [w for w in waiting if abs(w[2] - t) <= MEET and w[0] is not m]
                if meet:
                    other = _pts(meet[0][0]["p"])
                    p = other[-1 if meet[0][1] else 0]
                elif kind is None or kind in JOINED:
                    raise SystemExit(f"open_passages: {place['id']}: a {kind or 'kerb'} line at {t:.1f} m has no other half")
                else:
                    reach = span - PAINT_SHORT
                    p = (round(b[0] + ux * reach - uz * t, 2), round(b[1] + uz * reach + ux * t, 2))
                m["p"] = [*m["p"], *p] if last else [*p, *m["p"]]
                notes[kind or "kerb"] = notes.get(kind or "kerb", 0) + 1
    return notes


def connected(graph):
    """Per node, 1 when it is in the city's one big connected part, from the edges as they are."""
    import graft_graph
    return graft_graph.scc_of(len(graph["nodes"]) // 2, graph["edges"], graph["portals"])


def _covers(out, place):
    """Whether this map has any road near the place: a bake of another box (tools/corner_rules_test.py's
    small street) has nothing to join there. A street that only moved still stops the bake."""
    a = place["a"]
    return any(math.dist(p, a) < NEAR for r in out["roads"] for p in _pts(r["p"]))


def apply(out):
    """Joins every PASSAGES place the map still has open; returns one line for the bake log."""
    done = []
    street = False
    for place in PASSAGES:
        if not _covers(out, place):
            continue
        walks = missing_walks(out, place)
        for p, q in walks:
            out["paths"].append({"p": [*p, *q], "w": 2.2, "k": "foot"})
        if joined(out, place):
            if walks:
                done.append(f"{place['id']} ({len(walks)} pavement)")
            continue
        street = True
        ra, rb = _road_at(out, place["a"]), _road_at(out, place["b"])
        if ra is None or rb is None or ra is rb:
            raise SystemExit(f"open_passages: {place['id']}: no two road ends at the hole (the street moved: measure it again)")
        if ra["k"] != rb["k"] or abs(ra["w"] - rb["w"]) > 0.05:
            raise SystemExit(f"open_passages: {place['id']}: the street is not the same on both sides")
        notes = _lines(out, place, rb["w"])
        out["roads"].append({"p": [*place["a"], *place["b"]], **{k: rb[k] for k in ("w", "k", "oneway", "lanes", "name", "bridge")}})
        _lanes(out, place)
        done.append("%s (%.1f m, %s)" % (place["id"], math.dist(place["a"], place["b"]),
                                       ", ".join(f"{n} {k}" for k, n in sorted(notes.items()))))
    if street:
        out["graph"]["scc"] = connected(out["graph"])
    return ("joined " + "; ".join(done)) if done else "nothing to join"


def _inside(p, ring):
    hit = False
    for (ax, az), (bx, bz) in zip(ring, ring[-1:] + ring[:-1]):
        if (az > p[1]) != (bz > p[1]) and p[0] < ax + (p[1] - az) * (bx - ax) / (bz - az):
            hit = not hit
    return hit


def cut_streets(out):
    """The streets (no service roads) whose two halves face each other across a hole under a building:
    [(name, metres, a, b)]. What `tunnel=building_passage` left out, read from the map alone."""
    use = {}
    for r in out["roads"]:
        for p in _pts(r["p"]):
            use[p] = use.get(p, 0) + 1
    tips = []
    for r in out["roads"]:
        pts = _pts(r["p"])
        if r["k"] == "service":
            continue
        for tip, before in ((pts[0], pts[1]), (pts[-1], pts[-2])):
            if use[tip] == 1 and tip != before:
                d = math.dist(tip, before)
                tips.append((tip, ((tip[0] - before[0]) / d, (tip[1] - before[1]) / d), r))
    found = []
    for i, (a, da, ra) in enumerate(tips):
        for b, db, rb in tips[i + 1:]:
            d = math.dist(a, b)
            if ra is rb or not 0.5 < d < 45.0:
                continue
            w = ((b[0] - a[0]) / d, (b[1] - a[1]) / d)
            if da[0] * w[0] + da[1] * w[1] < 0.85 or db[0] * w[0] + db[1] * w[1] > -0.85:
                continue
            mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
            if any(abs(h["p"][0] - mid[0]) < 300 and _inside(mid, _pts(h["p"])) for h in out["buildings"]):
                found.append((ra["name"] or "(no name)", round(d, 1), a, b))
    return sorted(found)


def check(out):
    bad = []
    graph = out["graph"]
    scc = connected(graph)
    for p in PASSAGES:
        walks = len(missing_walks(out, p))
        if walks:
            bad.append(f"{p['id']} ({walks} of {len(p['walks'])} pavements missing)")
        if not joined(out, p):
            bad.append(p["id"] + " (the street)")
            continue
        ends = [_node(graph, p[e]) for e in "ab"]
        if not all(scc[i] for i in ends):
            bad.append(p["id"] + " (cut off from the city)")
        elif not all(graph["scc"][i] for i in ends):
            bad.append(p["id"] + " (the stored scc says it is cut off)")
    return bad


def selftest(out):
    """Problems found by breaking copies of a good map; the map itself is left as it was."""
    import copy
    problems = []

    def expect(what, m, word):
        found = check(m)
        if (word not in "; ".join(found)) if word else found:
            problems.append(f"{what}: --check says {found or 'OK'}, expected {word or 'OK'}")

    def part():
        # Only what a check or a repair touches is copied: the whole map is 20 MB.
        return {**out, "paths": list(out["paths"]), "graph": copy.deepcopy(out["graph"])}

    expect("the map as it is", out, "")
    place = PASSAGES[0]
    for gone in (place["walks"], place["walks"][:1]):
        m = part()
        m["paths"] = [w for w in m["paths"] if not any(
            {True} == {_at(_pts(w["p"])[k], e) for k, e in ((0, p), (-1, q))} for p, q in gone)]
        expect(f"{len(gone)} pavements gone", m, "pavements missing")
        apply(m)
        expect(f"{len(gone)} pavements gone, then joined again", m, "")
        if len(m["paths"]) != len(out["paths"]):
            problems.append(f"{len(gone)} pavements gone: the repair left {len(m['paths'])} paths of {len(out['paths'])}")
    m = part()
    ends = {_node(m["graph"], place[e]) for e in "ab"}
    for e in m["graph"]["edges"]:   # turned back on themselves: the portals name edges by their index
        if (e["a"] in ends) != (e["b"] in ends):
            e["a"] = e["b"] = e["b"] if e["a"] in ends else e["a"]
    expect("the street cut on both sides, scc as stored", m, "cut off from the city")
    m = part()
    m["graph"]["edges"] = [e for e in m["graph"]["edges"] if not (e["a"] in ends and e["b"] in ends)]
    expect("the lanes under the building gone", m, "the street")
    m = part()
    for i in ends:
        m["graph"]["scc"][i] = 0
    expect("a stale scc", m, "stored scc")
    return problems


def main(argv):
    flags = {a for a in argv if a.startswith("--")}
    args = [a for a in argv if not a.startswith("--")]
    if flags - {"--dry", "--check", "--list", "--selftest"}:
        print(__doc__)
        return 2
    path = os.path.join(args[0] if args else os.path.join(HERE, "..", "game", "map"), "centrum.json")
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--list" in flags:
        rows = cut_streets(out)
        for name, d, a, b in rows:
            print(f"  {name}: {d} m, --at={a[0]},{a[1]} to {b[0]},{b[1]}")
        print(f"open_passages: {len(rows)} streets are still cut under a building")
        return 0
    if "--selftest" in flags:
        problems = selftest(out)
        for p in problems:
            print("  " + p)
        print("open_passages selftest: " + ("FAIL" if problems else "OK"))
        return 1 if problems else 0
    if "--check" in flags:
        bad = check(out)
        print("open_passages: " + ("FAIL, not joined: " + ", ".join(bad) if bad else f"OK ({len(PASSAGES)} joined, pavements and all)"))
        return 1 if bad else 0
    before = json.dumps(out)
    print("open_passages: " + apply(out))
    if json.dumps(out) != before and "--dry" not in flags:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
        print(f"wrote {path}")
    return 0


if __name__ == "__main__":
    sys.path.insert(0, HERE)
    sys.exit(main(sys.argv[1:]))
