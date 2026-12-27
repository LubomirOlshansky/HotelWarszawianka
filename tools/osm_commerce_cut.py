"""Cut the shops, food places, banks, fuel and parcel lockers of the map's box out of an OSM extract.

    pip install osmium          (pyosmium; only this helper needs it, the bakes stay standard library)
    python3 -I tools/osm_commerce_cut.py EXTRACT.osm.pbf [--out=data/work/commerce/commerce.json]

Living-city phase 2 (2026-12-10). Overpass refuses this project's addresses, so the commerce layer
comes from a regional extract instead (Geofabrik's mazowieckie-latest.osm.pbf, ODbL). The output
has Overpass's JSON shape ({"elements": [...]}: tagged nodes with lat/lon, tagged ways with their
node ids, and those nodes), so tools/bake_street_pois.py reads it as it reads osm_demo.json:

    python3 -I tools/bake_street_pois.py --commerce game/map/centrum.json data/work/commerce/commerce.json

Kept: what bake_street_pois.COMMERCE (and the convenience shops) can use, inside bake_osm.HULL plus
PAD degrees.
"""
import json
import os
import sys

TOOLS = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(TOOLS)
sys.path.insert(0, TOOLS)
import bake_osm  # noqa: E402
import bake_street_pois  # noqa: E402

PAD = 0.003


def wanted(tags):
    return bake_street_pois.commerce_class(tags) is not None or tags.get("shop") == "convenience"


def main(argv):
    import osmium
    args = [a for a in argv if not a.startswith("--")]
    if not args:
        print(__doc__)
        return 2
    out_path = next((a.split("=", 1)[1] for a in argv if a.startswith("--out=")),
                    os.path.join(ROOT, "data", "work", "commerce", "commerce.json"))
    s, w, n, e = bake_osm.HULL
    s, w, n, e = s - PAD, w - PAD, n + PAD, e + PAD

    def inside(lat, lon):
        return s <= lat <= n and w <= lon <= e

    nodes, ways, need = [], [], set()
    for o in osmium.FileProcessor(args[0], osmium.osm.NODE | osmium.osm.WAY).with_locations():
        tags = {t.k: t.v for t in o.tags}
        if not tags or not wanted(tags):
            continue
        if o.is_node():
            if o.location.valid() and inside(o.location.lat, o.location.lon):
                nodes.append({"type": "node", "id": o.id, "lat": round(o.location.lat, 7),
                              "lon": round(o.location.lon, 7), "tags": tags})
        else:
            locs = [(nd.ref, nd.lat, nd.lon) for nd in o.nodes if nd.location.valid()]
            if not locs or not any(inside(la, lo) for _, la, lo in locs):
                continue
            ways.append({"type": "way", "id": o.id, "nodes": [r for r, _, _ in locs], "tags": tags})
            for r, la, lo in locs:
                need.add((r, round(la, 7), round(lo, 7)))
    have = {x["id"] for x in nodes}
    plain = [{"type": "node", "id": r, "lat": la, "lon": lo} for r, la, lo in sorted(need) if r not in have]
    els = sorted(nodes + plain, key=lambda x: x["id"]) + sorted(ways, key=lambda x: x["id"])
    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump({"version": 0.6, "generator": "osm_commerce_cut.py from " + os.path.basename(args[0]),
                   "elements": els}, f, ensure_ascii=False, separators=(",", ":"))
    print(f"osm_commerce_cut: {len(nodes)} tagged nodes, {len(ways)} ways -> {out_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
