"""Graft a freshly baked lane graph onto the committed map (PT-63, 2026-12-03).

Usage: python3 -I tools/graft_graph.py FRESH.json BASE.json [OUT.json]

Takes the `graph` key from FRESH (a full bake, e.g. tools/bake_all.sh --roads) and puts it into
BASE (the committed game/map/centrum.json), every other key kept byte for byte, and writes OUT
(default BASE). Why: a fresh OpenStreetMap bake drifts in keys that have nothing to do with the
lane graph (trees3d, parked, barrier gates...; check_map_data fails on them), so a change that
only touches bake_osm.bake_graph lands as the graph alone. Prints the keys FRESH would also have
changed (left out on purpose) and the graph's edge and node counts before and after.
Then runs tools/lane_links.py's post-pass on the result (the graph's `lk`/`tl` lane links; a bake
run without it leaves them out, and check_post_passes fails), so OUT is a fixed point of it.

The Mac recipe (data/raw is only there):
    cp game/map/centrum.json build/centrum.base.json
    tools/bake_all.sh --roads
    python3 -I tools/graft_graph.py game/map/centrum.json build/centrum.base.json game/map/centrum.json
    python3 -I tools/bake_sectors.py && godot --path game --resolution 320x180 --script res://tools/bake_city.gd
    python3 -I tools/check_map_data.py
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lane_links  # noqa: E402  (the lane links post-pass, RT-2)


def main(fresh_path, base_path, out_path):
    fresh = json.load(open(fresh_path, encoding="utf-8"))
    base = json.load(open(base_path, encoding="utf-8"))
    skipped = sorted(k for k in set(fresh) | set(base) if k != "graph" and fresh.get(k) != base.get(k))
    old, new = base.get("graph", {}), fresh["graph"]
    base["graph"] = new
    print("graft_graph: lane_links " + lane_links.apply(base))
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(base, f, ensure_ascii=False, separators=(",", ":"))
    print(f"graft_graph: edges {len(old.get('edges', []))} -> {len(new['edges'])}, "
          f"nodes {len(old.get('nodes', [])) // 2} -> {len(new['nodes']) // 2}")
    print("graft_graph: other keys left as in BASE: " + (", ".join(skipped) or "none"))


if __name__ == "__main__":
    if len(sys.argv) not in (3, 4):
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) == 4 else sys.argv[2])
