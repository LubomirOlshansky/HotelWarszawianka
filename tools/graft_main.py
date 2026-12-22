"""Put a grafted north-east area on main's map: main everywhere away from the corner and its seam band.

Usage (after tools/graft_corner.py has written OUT_DIR/centrum.json and OUT_DIR/graft_spec.json):
    python3 -I tools/graft_main.py passes MAP_DIR
    python3 -I tools/graft_main.py patch MAIN_DIR OUT_DIR
    python3 -I tools/graft_main.py ground MAIN_DIR SCRATCH_CENTRUM MAP_DIR SPEC
    python3 -I tools/graft_main.py rasters MAIN_DIR BAKED_DIR OUT_DIR SPEC
    python3 -I tools/graft_main.py idem MAIN_DIR MAP_DIR SPEC

graft_corner.py makes the merged map from one scratch bake. The bake chain does not reproduce main's
committed map exactly (main carries passes newer than the bake that made the corner, and a few
edges, tree records and light phases a fresh bake draws a little differently), so the proof against
main's committed map (the audit's base, 4 Dec 2026) fails far from the corner. These steps close that
gap without changing a single index the lane graph, the decks or the sector split rely on:

  passes   main's post passes (tools/check_post_passes.py's list, then centralna_ground) on
           MAP_DIR/centrum.json, repeated until a fixed point.
  patch    away from the zone (spec region + band): graph edges with the same ends, light
           controllers at the same place and tree records within 1 m take main's values in place;
           edges whose shape differs pair by kind and both ends within 5 m; trees main has and the
           map lacks are appended with their crown values; road_profiles spots take main's; main's
           elements that carry a deck group (`dk`) are renumbered to the map's groups. Run
           graft_corner with --fallback for the lists no index refers to (roads, paths, buildings,
           markings, kerbs, ...) first.
  ground   terrain.json: main's cells outside the zone, the map's inside; lod2.json keep_osm
           re-indexed to the map's building order (main's kept outlines by main's index, the
           corner's by the scratch map's index); lod2.bin and lod2.json footprints: main's
           triangles and rings away from the zone, the map's in it.
  rasters  ao.bin, lights.bin and water.bin: main's pixels outside spec raster_windows, the
           freshly baked ones (BAKED_DIR, tools/bake_ao.py etc. on the final map) inside; the
           lights trailer keeps main's extra lamps away from the zone and the map's in it.

  idem     the proof that the finished map is a fixed point: a copy of MAP_DIR/centrum.json alone (no
           terrain.json) in a temp folder goes through passes and patch again and must come out byte
           for byte the same. Exit 1 if not.

Then tools/graft_proof.py MAIN_DIR OUT_DIR --spec=SPEC shows what is left (pass counters only on
4 Dec 2026). Every write goes to the map or out folder named on the command line, never elsewhere.
"""
import json
import math
import os
import struct
from array import array
import sys
from collections import Counter, defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import graft_proof as gp  # noqa: E402
import signal_bindings  # noqa: E402

IGN = {"a", "b", "lk", "tn", "st", "dk"}


def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def save(d, path):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(d, f, separators=(",", ":"), ensure_ascii=False)


def zone_of(spec_path):
    p = gp.Proof(load(spec_path))
    return p.region + p.band


def inz(pts, zone):
    return any(gp.inside(q, zone) for q in pts)


def deck_groups(m, o):
    """Main's deck group number -> the map's, by pieces equal but for `g`; order kept for the rest."""
    canon = lambda e: json.dumps({k: v for k, v in e.items() if k != "g"}, sort_keys=True)
    og = defaultdict(set)
    for e in o["decks"]["pieces"]:
        og[canon(e)].add(e["g"])
    votes = defaultdict(Counter)
    for e in m["decks"]["pieces"]:
        for g in og.get(canon(e), ()):
            votes[e["g"]][g] += 1
    out, shift = {}, 0
    for g in range(m["decks"]["groups"]):
        if votes[g]:
            out[g] = votes[g].most_common(1)[0][0]
            shift = out[g] - g
        else:
            out[g] = g + shift
    return out


def passes(map_dir):
    import check_post_passes as cpp
    import centralna_ground
    path = os.path.join(map_dir, "centrum.json")
    d = load(path)
    for rnd in range(4):
        before = cpp.canon(d)
        for name, run in cpp.passes(map_dir):
            b = cpp.canon(d)
            msg = run(d)
            if cpp.canon(d) != b:
                print(rnd, name, str(msg)[:200])
        centralna_ground.apply(d)
        if cpp.canon(d) == before:
            break
    signal_bindings.apply(d)
    save(d, path)
    print("passes: fixed point after round", rnd)


def patch(main_dir, out_dir):
    m = load(os.path.join(main_dir, "centrum.json"))
    path = os.path.join(out_dir, "centrum.json")
    o = load(path)
    zone = zone_of(os.path.join(out_dir, "graft_spec.json"))
    n = Counter()

    def pts(e):
        return [(e["p"][i], e["p"][i + 1]) for i in range(0, len(e["p"]), 2)]

    def take(e, src):
        for x in list(e):
            if x not in IGN and x not in src:
                del e[x]
        for x, v in src.items():
            if x not in IGN:
                e[x] = v

    def ends(e):
        return (round(e["p"][0], 1), round(e["p"][1], 1), round(e["p"][-2], 1), round(e["p"][-1], 1))

    me = {ends(e): e for e in m["graph"]["edges"]}
    for e in o["graph"]["edges"]:
        src = me.get(ends(e))
        if src and not inz(pts(e), zone) and \
                {x: v for x, v in src.items() if x not in IGN} != {x: v for x, v in e.items() if x not in IGN}:
            before = json.dumps(e, sort_keys=True)
            take(e, src)
            n["edges same ends"] += json.dumps(e, sort_keys=True) != before
    canon = lambda e: json.dumps({k: v for k, v in e.items() if k not in IGN}, sort_keys=True)
    cm, co = Counter(canon(e) for e in m["graph"]["edges"]), Counter(canon(e) for e in o["graph"]["edges"])
    mo = [e for e in (json.loads(x) for x in (cm - co).elements()) if not inz(pts(e), zone)]
    oc = set((co - cm).elements())
    d2 = lambda a, b: (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2
    for e in o["graph"]["edges"]:
        if canon(e) not in oc or inz(pts(e), zone):
            continue
        for j, src in enumerate(mo):
            if src["k"] == e["k"] and d2(src["p"][:2], e["p"][:2]) < 25 and d2(src["p"][-2:], e["p"][-2:]) < 25:
                before = json.dumps(e, sort_keys=True)
                take(e, src)
                mo.pop(j)
                n["edges reshaped"] += json.dumps(e, sort_keys=True) != before
                break
    mc = {(round(r[0], 1), round(r[1], 1)): r for r in m["graph"]["ctrl"]}
    for i, r in enumerate(o["graph"]["ctrl"]):
        k = (round(r[0], 1), round(r[1], 1))
        if k in mc and mc[k] != r and not inz([(r[0], r[1])], zone):
            o["graph"]["ctrl"][i] = list(mc[k])
            n["light controllers"] += 1
    st = gp.STRIDES["trees3d"][0]
    rec = lambda lst: Counter(tuple(lst[i:i + st]) for i in range(0, len(lst), st))
    extra_m = [r for r in (rec(m["trees3d"]) - rec(o["trees3d"])).elements() if not inz([r[:2]], zone)]
    extra_o = set(r for r in (rec(o["trees3d"]) - rec(m["trees3d"])).elements() if not inz([r[:2]], zone))
    used = set()
    for i in range(0, len(o["trees3d"]), st):
        r = tuple(o["trees3d"][i:i + st])
        if r not in extra_o:
            continue
        free = [j for j in range(len(extra_m)) if j not in used]
        best = min(free, key=lambda j: d2(extra_m[j], r), default=None)
        if best is not None and d2(extra_m[best], r) < 1.0:
            o["trees3d"][i:i + st] = list(extra_m[best])
            used.add(best)
            n["trees moved"] += 1
    have = rec(o["trees3d"])
    for i in range(0, len(m["trees3d"]), st):
        r = tuple(m["trees3d"][i:i + st])
        if have[r] > 0:
            have[r] -= 1
        elif not inz([r[:2]], zone):
            o["trees3d"].extend(r)
            o["trees3d_crown"].append(m["trees3d_crown"][i // st])
            n["trees appended"] += 1
    # Deck groups: a deck in the corner renumbers every group after it, and the lists taken from main
    # (graft_corner --fallback: roads, paths, markings, kerbs, ...) still carry main's numbers in `dk`.
    # Lanes and rails read only their own group's pieces (TD-31 PR 4), so a stale number drops a car
    # off a bridge (LEVEL 5-7 m on Trasa Łazienkowska). Map main's groups to the map's by their pieces
    # and renumber main's elements away from the zone.
    gmap = deck_groups(m, o)
    for key, lst in o.items():
        if not isinstance(lst, list) or not isinstance(m.get(key), list):
            continue
        cm_ = Counter(json.dumps(e, sort_keys=True) for e in m[key] if isinstance(e, dict) and "dk" in e)
        for e in lst:
            if not isinstance(e, dict) or "dk" not in e or gmap.get(e["dk"], e["dk"]) == e["dk"]:
                continue
            c = json.dumps(e, sort_keys=True)
            if cm_[c] > 0 and not ("p" in e and inz(pts(e), zone)):
                cm_[c] -= 1
                e["dk"] = gmap[e["dk"]]
                n["deck group numbers"] += 1
    # The same for graph edges main has and the map took as they are (tools/graft_graph.py appends
    # main's new service edges with main's group numbers), matched but for their node and link fields.
    ce = lambda e: json.dumps({k: v for k, v in e.items() if k not in IGN - {"dk"}}, sort_keys=True)
    cm_ = Counter(ce(e) for e in m["graph"]["edges"] if "dk" in e)
    for e in o["graph"]["edges"]:
        if "dk" not in e or gmap.get(e["dk"], e["dk"]) == e["dk"] or inz(pts(e), zone):
            continue
        c = ce(e)
        if cm_[c] > 0:
            cm_[c] -= 1
            e["dk"] = gmap[e["dk"]]
            n["edge deck group numbers"] += 1
    # A scanned tree the corner's bake put just past the map's north edge (1350, -2776.3: check_outline O4)
    # is pulled onto the edge, not dropped, so no tree index after it moves.
    b = o["bounds"]
    for i in range(0, len(o["trees3d"]), st):
        x, z = o["trees3d"][i], o["trees3d"][i + 1]
        cx, cz = min(max(x, b[0]), b[2]), min(max(z, b[1]), b[3])
        if (cx, cz) != (x, z) and math.dist((x, z), (cx, cz)) < 2.0:
            o["trees3d"][i], o["trees3d"][i + 1] = cx, cz
            n["trees onto the map's edge"] += 1
    # Buildings in main's order: graft_corner's fallback puts main's outlines away from the zone first
    # and the bake's in it after, so every outline after main's first one in the seam band moved down
    # (sites and checks name outlines by index: check_sites' Zagłębie row 7127-7140, DESKA's shells).
    # Every main outline in the zone is also the bake's, the same, so the list becomes main's list as it
    # is, then the bake's other outlines in the zone. lod2.json's keep_osm follows the move.
    ob = o["buildings"]
    bc = lambda e: json.dumps(e, sort_keys=True)
    pool = defaultdict(list)
    for i, e in enumerate(ob):
        pool[bc(e)].append(i)
    order = []
    for e in m["buildings"]:
        if not pool[bc(e)]:
            order = None
            break
        order.append(pool[bc(e)].pop(0))
    if order is None:
        print("patch: buildings left in the map's order (a main outline is not in the map)")
    else:
        taken = set(order)
        order += [i for i in range(len(ob)) if i not in taken]
        if order != list(range(len(ob))):
            o["buildings"] = [ob[i] for i in order]
            n["buildings back to main's index"] += sum(1 for k, i in enumerate(order) if k != i)
            lpath = os.path.join(out_dir, "lod2.json")
            if os.path.exists(lpath):
                lod = load(lpath)
                new_of = {i: k for k, i in enumerate(order)}
                lod["keep_osm"] = sorted(new_of[i] for i in lod["keep_osm"])
                save(lod, lpath)
    for name, v in m.get("road_profiles", {}).get("spots", {}).items():
        if name in o["road_profiles"]["spots"] and o["road_profiles"]["spots"][name] != v:
            o["road_profiles"]["spots"][name] = v
            n["road profile spots"] += 1
    signal_bindings.apply(o)
    import bake_furniture
    bake_furniture.apply(o, out_dir)
    save(o, path)
    print("patch:", dict(n))


LOD2_WIDTHS = (3, 3, 4, 2, 2)  # floats per vertex: position, normal, colour, UV, UV2 (bake_gugik.py)


def lod2_read(path):
    with open(path, "rb") as f:
        n = struct.unpack("<I", f.read(4))[0]
        arrs = []
        for w in LOD2_WIDTHS:
            a = array("f")
            a.fromfile(f, n * w)
            arrs.append(a)
        if f.read(1):
            sys.exit(f"graft_main ground: {path} is longer than its {n} vertices")
    return arrs, n


def tri_centre(pos, t):
    i = t * 9
    return ((pos[i] + pos[i + 3] + pos[i + 6]) / 3.0, (pos[i + 2] + pos[i + 5] + pos[i + 8]) / 3.0)


def ground(main_dir, scratch_centrum, map_dir, spec_path):
    zone = zone_of(spec_path)
    a = load(os.path.join(main_dir, "terrain.json"))
    tpath = os.path.join(map_dir, "terrain.json")
    b = load(tpath)
    if any(a[k] != b[k] for k in ("x0", "z0", "step", "nx", "nz")):
        sys.exit("graft_main ground: the terrain grids differ")
    n = 0
    for j in range(a["nz"]):
        for i in range(a["nx"]):
            k = j * a["nx"] + i
            if not gp.inside((a["x0"] + i * a["step"], a["z0"] + j * a["step"]), zone) and b["h"][k] != a["h"][k]:
                b["h"][k] = a["h"][k]
                n += 1
    with open(tpath, "w", encoding="utf-8") as f:
        json.dump(b, f, separators=(",", ":"))
    canon = lambda e: json.dumps(e, sort_keys=True)
    mb = load(os.path.join(main_dir, "centrum.json"))["buildings"]
    sb = load(scratch_centrum)["buildings"]
    ob = load(os.path.join(map_dir, "centrum.json"))["buildings"]
    lpath = os.path.join(map_dir, "lod2.json")
    ml, ol = load(os.path.join(main_dir, "lod2.json")), load(lpath)
    mkeep, skeep = set(ml["keep_osm"]), set(ol["keep_osm"])
    mi, si = defaultdict(list), defaultdict(list)
    for i, e in enumerate(mb):
        mi[canon(e)].append(i)
    for i, e in enumerate(sb):
        si[canon(e)].append(i)
    keep, miss = [], 0
    for i, e in enumerate(ob):
        c = canon(e)
        p = [(e["p"][k], e["p"][k + 1]) for k in range(0, len(e["p"]), 2)]
        if not inz(p, zone) and mi[c]:
            kept = mi[c].pop(0) in mkeep
        elif si[c]:
            kept = si[c].pop(0) in skeep
        else:
            kept, miss = False, miss + 1
        if kept:
            keep.append(i)
    ol["keep_osm"] = keep
    # lod2.bin is one vertex soup (bake_gugik.py: positions, normals, colours, UVs, UV2s, one vertex per
    # corner, three per triangle) with no record of which model a triangle is from. Main's triangles
    # away from the zone, the map's in it (by the triangle's centre), so the old map's LoD2 models are
    # main's again and agree with main's keep_osm (the scratch bake keeps a few others: lod2 faces moved
    # in check_solids' sectors). Footprint rings the same way, by their centre.
    ma, mn = lod2_read(os.path.join(main_dir, "lod2.bin"))
    oa, on = lod2_read(os.path.join(map_dir, "lod2.bin"))
    keep_m = [t for t in range(mn // 3) if not gp.inside(tri_centre(ma[0], t), zone)]
    keep_o = [t for t in range(on // 3) if gp.inside(tri_centre(oa[0], t), zone)]
    out = []
    for arr_m, arr_o, w in zip(ma, oa, LOD2_WIDTHS):
        a = array("f")
        for t in keep_m:
            a.extend(arr_m[t * 3 * w:(t + 1) * 3 * w])
        for t in keep_o:
            a.extend(arr_o[t * 3 * w:(t + 1) * 3 * w])
        out.append(a)
    count = (len(keep_m) + len(keep_o)) * 3
    with open(os.path.join(map_dir, "lod2.bin"), "wb") as f:
        f.write(struct.pack("<I", count))
        for a in out:
            a.tofile(f)
    ring_c = lambda r: (sum(r[0::2]) / (len(r) // 2), sum(r[1::2]) / (len(r) // 2))
    ol["footprints"] = [r for r in ml["footprints"] if not gp.inside(ring_c(r), zone)] + \
                       [r for r in ol["footprints"] if gp.inside(ring_c(r), zone)]
    ol["vertices"] = count
    save(ol, lpath)
    import bake_furniture
    path = os.path.join(map_dir, "centrum.json")
    city = load(path)
    bake_furniture.apply(city, map_dir, ol)
    save(city, path)
    print(f"ground: {n} terrain cells back to main's; keep_osm {len(keep)} outlines, {miss} unmatched; "
          f"lod2.bin {len(keep_m)} main triangles away from the zone + {len(keep_o)} the map's in it")
    return 1 if miss else 0


def rasters(main_dir, baked_dir, out_dir, spec_path):
    spec = load(spec_path)
    zone = zone_of(spec_path)
    for name in ("ao.bin", "lights.bin", "water.bin"):
        with open(os.path.join(main_dir, name), "rb") as f:
            a = f.read()
        with open(os.path.join(baked_dir, name), "rb") as f:
            b = f.read()
        if a[:gp.HEADER.size] != b[:gp.HEADER.size]:
            sys.exit(f"graft_main rasters: {name} headers differ")
        w, h, x0, z0, m = gp.HEADER.unpack(a[:gp.HEADER.size])
        bpp = 4 if name == "water.bin" else 2
        body = gp.HEADER.size + w * h * bpp
        out = bytearray(a[:body])
        for r in spec["raster_windows"]:
            r = gp.norm_rect(r)
            c0, c1 = max(0, int((r[0] - x0) // m)), min(w, int((r[2] - x0) // m) + 1)
            r0, r1 = max(0, int((r[1] - z0) // m)), min(h, int((r[3] - z0) // m) + 1)
            for row in range(r0, r1):
                s = gp.HEADER.size + row * w * bpp
                out[s + c0 * bpp:s + c1 * bpp] = b[s + c0 * bpp:s + c1 * bpp]
        if name == "lights.bin":
            ta, tb = gp.trailer(a[body:]), gp.trailer(b[body:])
            keep = [ta[i:i + 3] for i in range(0, len(ta), 3) if not gp.inside((ta[i], ta[i + 1]), zone)]
            keep += [tb[i:i + 3] for i in range(0, len(tb), 3) if gp.inside((tb[i], tb[i + 1]), zone)]
            flat = [v for t in keep for v in t]
            out += struct.pack("<I", len(keep)) + struct.pack(f"<{len(flat)}f", *flat)
        else:
            out += a[body:]
        with open(os.path.join(out_dir, name), "wb") as f:
            f.write(bytes(out))
        print("rasters:", name, "merged")


def idem(main_dir, map_dir, spec_path):
    import shutil
    import tempfile
    src = os.path.join(map_dir, "centrum.json")
    with tempfile.TemporaryDirectory(prefix="graft_idem_") as tmp:
        shutil.copy2(src, os.path.join(tmp, "centrum.json"))
        shutil.copy2(spec_path, os.path.join(tmp, "graft_spec.json"))
        passes(tmp)
        patch(main_dir, tmp)
        with open(src, "rb") as f, open(os.path.join(tmp, "centrum.json"), "rb") as g:
            same = f.read() == g.read()
    print("idem:", "OK (passes and patch leave the map byte for byte, without terrain.json)" if same
          else "FAIL (a second run changes the map)")
    return 0 if same else 1


def main(argv):
    if not argv:
        print(__doc__.strip().splitlines()[2])
        return 2
    cmd, args = argv[0], [os.path.realpath(a) for a in argv[1:]]
    want = {"passes": 1, "patch": 2, "ground": 4, "rasters": 4, "idem": 3}
    if want.get(cmd) != len(args):
        print(__doc__)
        return 2
    return {"passes": passes, "patch": patch, "ground": ground, "rasters": rasters, "idem": idem}[cmd](*args) or 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
