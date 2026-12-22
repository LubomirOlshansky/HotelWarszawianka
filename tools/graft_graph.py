"""Splice a freshly baked lane graph's new edges into the committed map's graph (PT-63, 2026-12-03).

Usage: python3 -I tools/graft_graph.py FRESH.json BASE.json [OUT.json]
       python3 -I tools/graft_graph.py --selftest   (the splice rules on a synthetic graph; no map, verify step `graftgraph`)

FRESH is a full bake (tools/bake_all.sh --roads) with the bake_osm change; BASE is the committed
game/map/centrum.json. A fresh OpenStreetMap bake drifts: other keys (trees3d, parked, barrier
gates...) and a few of the graph's own edges (Krucza, Marszałkowska: a vertex moved by a metre or
three) come out different, and the race bench and the lane-assist check feel that. So this keeps
BASE whole and takes from FRESH only what the change adds:

- every BASE edge stays at its index, as it is (its s0/s1 trims come from FRESH where FRESH has
  the same polyline: a new road meeting its end changes the junction's trim);
- a BASE edge that FRESH splits (a new service road meets it in the middle: Solec, Czerniakowska,
  Wybrzeże Szczecińskie) becomes FRESH's pieces, the first at its index, the rest appended; its
  stop lines (`st`) move to the piece they lie on; a portal leaving through its end follows the last;
- FRESH's `service` edges (bake_osm GRAPH_SERVICE and GRAPH_LINKS) are appended, their nodes joined
  to BASE's nodes at the same place (0.05 m) or appended;
- FRESH's other edges that match nothing in BASE (the drift) are left out and listed;
- `scc` is worked out again (bake_osm's rule: the biggest strongly connected part, portals count);
  `ctrl` and `portals` stay BASE's; then tools/lane_links.py's post-pass writes `lk`/`tl`
  and tools/bus_stops.py lays the stops' paint again (`markings`: a split kerb edge moves a line).
  Signal poles are reconciled against the final graph.

Every other key of BASE is kept byte for byte. Prints what it did; deterministic.

The Mac recipe (data/raw is only there):
    cp game/map/centrum.json build/centrum.base.json
    tools/bake_all.sh --roads
    python3 -I tools/graft_graph.py game/map/centrum.json build/centrum.base.json game/map/centrum.json
    python3 -I tools/bake_sectors.py && godot --path game --resolution 320x180 --script res://tools/bake_city.gd
    python3 -I tools/check_map_data.py
"""
import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bus_stops  # noqa: E402  (the stops' paint, laid along the graph's kerb lanes)
import lane_links  # noqa: E402  (the lane links post-pass, RT-2)
import signal_bindings  # noqa: E402

NEAR = 0.05


def pts(e):
    p = e["p"]
    return [(p[k], p[k + 1]) for k in range(0, len(p), 2)]


def same(a, b):
    return len(a) == len(b) and all(math.dist(p, q) <= NEAR for p, q in zip(a, b))


def length(ps):
    return sum(math.dist(p, q) for p, q in zip(ps, ps[1:]))


def scc_of(n_nodes, edges, portals):
    """bake_osm.bake_graph's rule: 1 for the nodes of the biggest strongly connected part."""
    out = {}
    for e in edges:
        out.setdefault(e["a"], []).append(e["b"])
    for i, j, _ in portals:
        out.setdefault(edges[i]["b"], []).append(edges[j]["a"])
    order, low, on_stack, stack, comps, counter = {}, {}, set(), [], [], [0]
    for root in range(n_nodes):
        if root in order:
            continue
        work = [(root, iter(out.get(root, [])))]
        order[root] = low[root] = counter[0]
        counter[0] += 1
        stack.append(root)
        on_stack.add(root)
        while work:
            v, it = work[-1]
            advanced = False
            for w in it:
                if w not in order:
                    order[w] = low[w] = counter[0]
                    counter[0] += 1
                    stack.append(w)
                    on_stack.add(w)
                    work.append((w, iter(out.get(w, []))))
                    advanced = True
                    break
                elif w in on_stack:
                    low[v] = min(low[v], order[w])
            if advanced:
                continue
            work.pop()
            if work:
                low[work[-1][0]] = min(low[work[-1][0]], low[v])
            if low[v] == order[v]:
                comp = []
                while True:
                    x = stack.pop()
                    on_stack.discard(x)
                    comp.append(x)
                    if x == v:
                        break
                comps.append(comp)
    biggest = set(max(comps, key=len)) if comps else set()
    return [1 if n in biggest else 0 for n in range(n_nodes)]


def splice(base_g, fresh_g):
    bn = base_g["nodes"]
    nodes = [(bn[k], bn[k + 1]) for k in range(0, len(bn), 2)]
    fn = fresh_g["nodes"]
    fnodes = [(fn[k], fn[k + 1]) for k in range(0, len(fn), 2)]
    at = {}
    for i, p in enumerate(nodes):
        at.setdefault((round(p[0], 1), round(p[1], 1)), i)

    def node_for(p):
        key = (round(p[0], 1), round(p[1], 1))
        if key not in at:
            at[key] = len(nodes)
            nodes.append(p)
        return at[key]

    edges = [dict(e) for e in base_g["edges"]]
    fresh = fresh_g["edges"]
    fresh_by = {}
    for j, f in enumerate(fresh):
        fresh_by.setdefault((round(f["p"][0], 1), round(f["p"][1], 1)), []).append(j)
    used = set()
    trims = 0
    unmatched = []
    for i, e in enumerate(edges):
        ep = pts(e)
        hit = [j for j in fresh_by.get((round(ep[0][0], 1), round(ep[0][1], 1)), []) if same(pts(fresh[j]), ep)]
        if hit:
            used.add(hit[0])
            f = fresh[hit[0]]
            if (f["s0"], f["s1"]) != (e["s0"], e["s1"]):
                e["s0"], e["s1"] = f["s0"], f["s1"]
                trims += 1
        else:
            unmatched.append(i)

    split_last, splits, kept = {}, [], []
    for i in unmatched:
        e = edges[i]
        ep = pts(e)
        chain, pos = [], 0
        while pos < len(ep) - 1:
            nxt = None
            for j in fresh_by.get((round(ep[pos][0], 1), round(ep[pos][1], 1)), []):
                if j in used or fresh[j]["k"] == "service":
                    continue
                fp = pts(fresh[j])
                if len(fp) >= 2 and pos + len(fp) <= len(ep) and same(fp, ep[pos:pos + len(fp)]):
                    nxt = j
                    break
            if nxt is None:
                break
            chain.append(nxt)
            pos += len(pts(fresh[nxt])) - 1
        if pos != len(ep) - 1 or len(chain) < 2:
            kept.append(f"{e['name'] or e['k']} at {ep[0][0]:.0f},{ep[0][1]:.0f}")
            continue
        used.update(chain)
        stops = e.get("st", [])
        start = 0.0
        pieces = []
        for n, j in enumerate(chain):
            f = fresh[j]
            fp = pts(f)
            ln = length(fp)
            piece = {k: v for k, v in f.items() if k not in ("lk", "tl", "st")}
            piece["a"] = e["a"] if n == 0 else node_for(fp[0])
            piece["b"] = e["b"] if n == len(chain) - 1 else node_for(fp[-1])
            last = n == len(chain) - 1
            mine = [[round(s - start, 2), c, g] for s, c, g in stops if start <= s < start + ln or (last and s >= start)]
            if mine:
                piece["st"] = mine
            pieces.append(piece)
            start += ln
        edges[i] = pieces[0]
        for piece in pieces[1:]:
            edges.append(piece)
        split_last[i] = len(edges) - 1
        splits.append(f"{e['name']} at {ep[0][0]:.0f},{ep[0][1]:.0f} into {len(chain)}")

    added = 0
    dropped = []
    for j, f in enumerate(fresh):
        if j in used:
            continue
        if f["k"] != "service":
            dropped.append(f"{f['name'] or f['k']} at {f['p'][0]:.0f},{f['p'][1]:.0f}")
            continue
        fp = pts(f)
        e = {k: v for k, v in f.items() if k not in ("lk", "tl", "st")}
        e["a"], e["b"] = node_for(fp[0]), node_for(fp[-1])
        edges.append(e)
        added += 1

    portals = [[split_last.get(i, i), j, c] for i, j, c in base_g["portals"]]
    graph = dict(base_g)
    graph["nodes"] = [round(v, 1) for p in nodes for v in p]
    graph["edges"] = edges
    graph["portals"] = portals
    graph["scc"] = scc_of(len(nodes), edges, portals)
    report = {
        "service edges added": added, "base edges split": splits, "trims taken": trims,
        "base edges kept (fresh differs, drift)": kept, "fresh edges left out (drift)": dropped,
    }
    return graph, report


def selftest():
    """The splice on a made-up graph: a kept edge with a new trim, a split edge with its stop lines and
    portal, a service edge joined to an old node, a drift edge left out, scc worked out again."""
    def edge(a, b, ps, k="secondary", name="", s0=0.0, s1=0.0, **kw):
        return dict(a=a, b=b, p=[v for q in ps for v in q], k=k, name=name, s0=s0, s1=s1, **kw)
    # Base: a square loop 0-1-2-3 (one way), and a dead end 3 -> 4 out of the loop.
    base = {"nodes": [0, 0, 100, 0, 100, 100, 0, 100, 0, 200], "ctrl": [], "poles": [], "edges": [
        edge(0, 1, [(0, 0), (100, 0)], name="A", s0=1.0),
        edge(1, 2, [(100, 0), (100, 50), (100, 100)], name="B", st=[[20.0, 0, 0], [80.0, 0, 1]]),
        edge(2, 3, [(100, 100), (0, 100)], name="C"),
        edge(3, 0, [(0, 100), (0, 0)], name="D"),
        edge(3, 4, [(0, 100), (0, 200)], name="E"),
    ], "portals": [[1, 2, 0]]}
    base["scc"] = scc_of(5, base["edges"], base["portals"])
    fresh = {"nodes": [], "edges": [
        edge(0, 1, [(0, 0), (100, 0)], name="A", s0=2.5),                        # same line, new trim
        edge(1, 5, [(100, 0), (100, 50)], name="B"),                             # B split at (100,50)
        edge(5, 2, [(100, 50), (100, 100)], name="B"),
        edge(2, 3, [(100, 100), (0, 100)], name="C"),
        edge(3, 0, [(0, 100), (0, 0)], name="D"),
        edge(3, 4, [(0, 100), (0, 200)], name="E"),
        edge(5, 6, [(100, 50), (150, 50)], k="service", name="S in"),          # a service spur off the split
        edge(6, 5, [(150, 50), (100, 50)], k="service", name="S out"),
        edge(7, 8, [(300, 300), (301.5, 300)], name="drift"),                    # a drifted town edge
    ]}
    g, rep = splice(base, fresh)
    bad, n = [], [0]
    def want(cond, what):
        n[0] += 1
        if not cond:
            bad.append(what)
    e = g["edges"]
    want(len(e) == 8, f"8 edges (5 kept, 1 piece appended, 2 service), got {len(e)}")
    want([x["name"] for x in e[:5]] == ["A", "B", "C", "D", "E"], "base edges keep their indices")
    want(e[0]["s0"] == 2.5 and rep["trims taken"] == 1, "the kept edge takes the fresh trim")
    want(e[1]["a"] == 1 and e[5]["b"] == 2 and e[1]["b"] == e[5]["a"], "the split pieces join old ends through one new node")
    want(e[1].get("st") == [[20.0, 0, 0]] and e[5].get("st") == [[30.0, 0, 1]], f"stop lines move to their piece: {e[1].get('st')} {e[5].get('st')}")
    want(g["portals"] == [[5, 2, 0]], f"a portal leaving the split edge follows its last piece: {g['portals']}")
    want(rep["service edges added"] == 2 and e[6]["a"] == e[1]["b"], "service edges join the split node")
    want(len(g["nodes"]) // 2 == 7, f"7 nodes (5 + split + spur end), got {len(g['nodes']) // 2}")
    want(len(rep["fresh edges left out (drift)"]) == 1, "the drift edge is left out and listed")
    want(g["scc"] == [1, 1, 1, 1, 0, 1, 1], f"scc: loop, split node and spur in, dead end out: {g['scc']}")
    want(base["edges"][1]["name"] == "B" and "st" in base["edges"][1], "BASE is not changed in place")
    print("graft_graph selftest: %s (%s)" % ("OK" if not bad else "FAIL", "; ".join(bad) or f"{n[0]} rules"))
    return 0 if not bad else 1


def main(fresh_path, base_path, out_path):
    fresh = json.load(open(fresh_path, encoding="utf-8"))
    base = json.load(open(base_path, encoding="utf-8"))
    skipped = sorted(k for k in set(fresh) | set(base) if k != "graph" and fresh.get(k) != base.get(k))
    old = base["graph"]
    base["graph"], report = splice(old, fresh["graph"])
    print("graft_graph: lane_links " + lane_links.apply(base))
    bus_stops.apply(base)  # a split kerb edge moves its stop's yellow kerb line (check_stops K6)
    signal_bindings.apply(base)
    import bake_furniture
    bake_furniture.apply(base, os.path.dirname(base_path))
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(base, f, ensure_ascii=False, separators=(",", ":"))
    new = base["graph"]
    print(f"graft_graph: edges {len(old['edges'])} -> {len(new['edges'])}, nodes {len(old['nodes']) // 2} -> "
          f"{len(new['nodes']) // 2}, connected {sum(old['scc'])} -> {sum(new['scc'])}")
    for k, v in report.items():
        print(f"graft_graph: {k}: {v if isinstance(v, int) else (len(v), v)}")
    print("graft_graph: other keys left as in BASE: " + (", ".join(skipped) or "none"))


if __name__ == "__main__":
    if sys.argv[1:] == ["--selftest"]:
        sys.exit(selftest())
    if len(sys.argv) not in (3, 4):
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) == 4 else sys.argv[2])
