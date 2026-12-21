"""Graft the north-east corner from a scratch bake into the map, and prove the rest unchanged.

Usage (Mac; derived map files never leave data/build folders and are never committed):
    python3 -I tools/graft_corner.py MAIN_DIR SCRATCH_DIR OUT_DIR [--band=60] [--fallback=key,key]
                                     [--examples=3]

MAIN_DIR: main's game/map (centrum.json, ao.bin, lights.bin, water.bin, terrain.json, lod2.*), best
a control bake: the same worktree and chain without AW_SCRATCH_RECT, so the proof sees only what the
corner changed and not what newer bake code changes map-wide.
SCRATCH_DIR: the same files from the scratch bake of the whole rectangle (bake_osm.py with
AW_SCRATCH_RECT=1, docs/design/ne-corner.md). OUT_DIR: where the merged map is written.

The lean method (F, 3 Dec 2026: no separate test piece, and the old map may be adjusted where it
meets the corner): one bake makes the whole map, so the merged map is the scratch bake itself,
with `outside` emptied. Its lane graph, deck groups and every index agree with themselves because
one bake made them. The proof (tools/graft_proof.py, "unordered" mode) then shows that away from
the corner and the seam band (BAND metres into the old map along the south and west seams) every
list holds exactly main's elements and every raster pixel is main's (outside the band grown by
the rasters' reach). Where a key fails because main carries something the bake does not reproduce,
--fallback=key,... takes main's elements away from the zone and the scratch bake's in it for that
list (only for lists no other list refers to by index). The spec used is written to
OUT_DIR/graft_spec.json and the report to OUT_DIR/graft_report.txt. Exit 0 when proven.
"""
import json
import os
import re
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import graft_proof  # noqa: E402
import signal_bindings  # noqa: E402

RASTER_REACH = 120.0   # metres: water's shore distance runs 64 m, AO and light pools less (plan: >= 120 m)
INDEXED = {"graph", "decks", "tunnels", "trees3d", "trees3d_crown", "garages", "garage_doors"}


EDGE_SLACK = 20.0  # metres past the map's own north and east edges (a tram halt drawn 4.5 m past the top)


def zone_rects(outside, band):
    x0, z0, x1, z1 = outside
    outside = [x0, z0 - EDGE_SLACK, x1 + EDGE_SLACK, z1]
    south = [x0 - band, z1, x1, z1 + band]       # z grows south: the old map lies at z > z1
    west = [x0 - band, z0, x0, z1 + band]         # the old map lies at x < x0
    return [list(outside)], [south, west]


def _has(d, path):
    for k in path.split("."):
        if not isinstance(d, dict) or k not in d:
            return False
        d = d[k]
    return True


def grow(rects, m):
    return [[r[0] - m, r[1] - m, r[2] + m, r[3] + m] for r in rects]


def roof_anchor(bounds, outside, cell=4.0):
    """map_builder.gd's roof grid anchor (x0, z0) for a map with these outside parts."""
    import math
    x0, z0 = bounds[0], bounds[1]
    for o in outside:
        ox0, oz0, ox1, oz1 = o
        if oz0 <= bounds[1] + 0.05 and oz1 < bounds[3]:
            z0 = oz1 - math.ceil((oz1 - bounds[1]) / cell - 1e-4) * cell
        if ox0 <= bounds[0] + 0.05 and ox1 < bounds[2]:
            x0 = ox1 - math.ceil((ox1 - bounds[0]) / cell - 1e-4) * cell
    return round(x0, 3), round(z0, 3)


def merge_fallback(main_list, scratch_list, path, p):
    """Main's elements away from the zone, then the scratch bake's in it."""
    stride, has_xz = graft_proof.STRIDES.get(path, (0, False))
    zone = p.region + p.band

    def recs(lst):
        return [lst[i:i + stride] for i in range(0, len(lst), stride)] if stride else lst

    def in_zone(el):
        pts = p.el_points(el, stride, has_xz)
        return bool(pts) and any(graft_proof.inside(q, zone) for q in pts)

    out = [el for el in recs(main_list) if not in_zone(el)] + [el for el in recs(scratch_list) if in_zone(el)]
    return [v for el in out for v in el] if stride else out


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    opts = dict(a[2:].split("=", 1) if "=" in a else (a[2:], "1") for a in argv if a.startswith("--"))
    if len(args) != 3:
        print(__doc__)
        return 2
    main_dir, scratch_dir, out_dir = args
    band = float(opts.get("band", 60))
    with open(os.path.join(main_dir, "centrum.json"), encoding="utf-8") as f:
        old = json.load(f)
    with open(os.path.join(scratch_dir, "centrum.json"), encoding="utf-8") as f:
        new = json.load(f)
    if not old.get("outside"):
        print("graft_corner: main's map has no `outside` left; nothing to graft")
        return 2
    region, band_rects = zone_rects(old["outside"][0], band)
    spec = {"region": region, "band": band_rects, "unordered": True,
            "append": sorted(k for k, v in new.items() if isinstance(v, list)),
            "changed": ["outside"], "new_keys": sorted(set(new) - set(old)),
            "raster_windows": grow(region + band_rects, RASTER_REACH), "raster_nudge": 8,
            # Per-index lists the bake recomputes over the whole graph (proved by check_map_data and the
            # drive checks), the edges' node numbers, and the deck group count the corner's decks raise.
            "rewrite": ["graph.scc", "graph.poles", "graph.portals", "signal_sources", "trees3d_crown"],
            "ignore_fields": {"graph.edges": ["a", "b", "lk", "tn", "st"], "decks.pieces": ["g"], "decks.piers": ["g"]},
            # Deck group numbers: one new deck in the corner renumbers the groups after it.
            "ignore_everywhere": ["dk"]}
    if old.get("decks", {}).get("groups") != new.get("decks", {}).get("groups"):
        spec["changed"].append("decks.groups")
    # Pass records that count or name what a pass did map-wide (they grow with the corner), and the
    # footbridge's deck group number (renumbered like every group).
    spec["changed"] += [k for k in ("road_fix_sites", "road_split_fixes", "object_types.osm", "object_types.ctx",
                                    "barrier_gates", "kladka.g") if _has(old, k) and _has(new, k)]
    # road_profiles spots are named by their place ("..._m646_m2038" = x -646, z -2038): one in the
    # corner or the band may change.
    zone = region + band_rects
    for name in new.get("road_profiles", {}).get("spots", {}):
        m = re.search(r"_(m?\d+)_(m?\d+)$", name)
        if m:
            x, z = (-float(v[1:]) if v.startswith("m") else float(v) for v in m.groups())
            if graft_proof.inside((x, z), [graft_proof.norm_rect(r) for r in zone]):
                spec["changed"].append("road_profiles.spots." + name)
    merged = dict(new)
    # The scratch bake's OSM ids ("oid") serve the seam tools only; the game map keeps none.
    for k, v in merged.items():
        if isinstance(v, list) and v and isinstance(v[0], dict) and any("oid" in el for el in v if isinstance(el, dict)):
            merged[k] = [{f: x for f, x in el.items() if f != "oid"} if isinstance(el, dict) else el for el in v]
    merged["outside"] = []
    # The 4 m roof grid's anchor as the old outline gave it (map_builder.gd load_data), pinned so the
    # old map's roof cells, helicopter heights and landmark tap cells don't move by 1.8 m.
    merged["roof_anchor"] = list(roof_anchor(old["bounds"], old["outside"]))
    spec["new_keys"] = sorted(set(spec["new_keys"]) | {"roof_anchor"})
    for k in old:
        if k not in merged:
            merged[k] = old[k]
            print(f"graft_corner: key {k} only in main's map, kept")
    p = graft_proof.Proof(spec)
    for k in [k for k in opts.get("fallback", "").split(",") if k]:
        if k in INDEXED or not isinstance(old.get(k, []), list) or not isinstance(new.get(k), list):
            print(f"graft_corner: --fallback={k} refused (an indexed structure or not a list)")
            return 2
        merged[k] = merge_fallback(old.get(k, []), new[k], k, p)
        if k == "signals" and ("signal_sources" in old or "signal_sources" in new):
            merged["signal_sources"] = merge_fallback(old.get("signal_sources", []),
                                                      new.get("signal_sources", []), "signal_sources", p)
        print(f"graft_corner: {k}: main's elements away from the corner, the scratch bake's in it")
    signal_bindings.apply(merged)
    os.makedirs(out_dir, exist_ok=True)
    with open(os.path.join(out_dir, "centrum.json"), "w", encoding="utf-8") as f:
        json.dump(merged, f, separators=(",", ":"), ensure_ascii=False)
    for name in os.listdir(scratch_dir):
        if name.endswith(".bin") or name == "terrain.json" or name.startswith("lod2."):
            shutil.copy2(os.path.join(scratch_dir, name), os.path.join(out_dir, name))
    with open(os.path.join(out_dir, "graft_spec.json"), "w", encoding="utf-8") as f:
        json.dump(spec, f, indent=1)
    lines = []
    rc = graft_proof.prove(main_dir, out_dir, spec, int(opts.get("examples", 3)), quiet=True, out=lines.append)
    with open(os.path.join(out_dir, "graft_report.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print("\n".join(lines))
    return rc


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
