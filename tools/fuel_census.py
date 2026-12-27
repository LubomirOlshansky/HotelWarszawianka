"""Read-only census of every fuel-tagged OSM element inside the map's box, with the reason each was kept or dropped.

    pip install osmium          (pyosmium; only this helper needs it)
    python3 -I tools/fuel_census.py EXTRACT.osm.pbf [--out=build/fuel_census/census.json]

Petrol-stations plan (docs/design/petrol-stations.md, PR 1). Writes one file, nothing else: no
bake, no commit of derived data. Takes nodes, ways and relations (areas) tagged amenity=fuel,
shop=fuel, or building=roof/man_made=canopy near a fuel tag, inside bake_osm.HULL plus PAD.
For each element it records the centre, its tags, the game coordinates, and a `status`:
  poi:<id>        matches a fuel POI of game/map/centrum.json within 120 m
  not-in-map:...  outside the map's bounds
  missed:...      inside the map but no POI: the likely reason (relation, no road within DOOR_REACH, no alias)
Real brand names stay in this local file (never shipped, never committed).
"""
import json
import math
import os
import sys

TOOLS = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(TOOLS)
sys.path.insert(0, TOOLS)
import bake_osm  # noqa: E402

PAD = 0.003


def main(argv):
    import osmium
    args = [a for a in argv if not a.startswith("--")]
    if not args:
        print(__doc__)
        return 2
    out_path = next((a.split("=", 1)[1] for a in argv if a.startswith("--out=")),
                    os.path.join(ROOT, "build", "fuel_census", "census.json"))
    cm = json.load(open(os.path.join(ROOT, "game", "map", "centrum.json"), encoding="utf-8"))
    pois = [p for p in cm["pois"] if p["k"] == "fuel"]
    b = cm["bounds"]  # xmin, zmin, xmax, zmax
    s, w, n, e = bake_osm.HULL
    s, w, n, e = s - PAD, w - PAD, n + PAD, e + PAD

    def game(lat, lon):
        x, z = bake_osm.project(lat, lon)
        return round(x, 1), round(z, 1)

    found = []
    fp = osmium.FileProcessor(args[0], osmium.osm.NODE | osmium.osm.WAY | osmium.osm.AREA) \
        .with_locations().with_areas()
    for o in fp:
        tags = {t.k: t.v for t in o.tags}
        if not tags:
            continue
        fuel = tags.get("amenity") == "fuel" or tags.get("shop") == "fuel" or any(k.startswith("fuel:") for k in tags)
        if not fuel:
            continue
        if o.is_node():
            lat, lon, kind = o.location.lat, o.location.lon, "node"
        elif o.is_area():
            ring = [(nd.lat, nd.lon) for nd in next(iter(o.outer_rings()))]
            if not ring:
                continue
            lat = sum(p[0] for p in ring) / len(ring)
            lon = sum(p[1] for p in ring) / len(ring)
            kind = "relation" if o.from_way() is False else "way"
        else:
            continue
        if not (s <= lat <= n and w <= lon <= e):
            continue
        x, z = game(lat, lon)
        near = [p["id"] for p in pois if math.hypot(p["x"] - x, p["z"] - z) < 120]
        if near:
            status = "poi:" + near[0]
        elif not (b[0] <= x <= b[2] and b[1] <= z <= b[3]):
            status = "not-in-map: outside the bounds"
        elif kind == "relation":
            status = "missed: relation (osm_commerce_cut reads nodes and ways only)"
        else:
            status = "missed: no fuel POI (check DOOR_REACH 70 m and JOB_ROADS frontage, or no brand alias)"
        found.append({"osm": ("w" if kind != "node" else "n") + str(o.orig_id() if o.is_area() else o.id),
                      "kind": kind, "x": x, "z": z, "status": status,
                      "brand": tags.get("brand"), "name": tags.get("name"), "operator": tags.get("operator"),
                      "tags": tags})
    seen, rows = set(), []
    for r in found:  # an area comes with its way: keep one row per osm id
        if r["osm"] not in seen:
            seen.add(r["osm"])
            rows.append(r)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    json.dump({"count": len(rows), "elements": rows}, open(out_path, "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    for r in rows:
        print(r["osm"], r["x"], r["z"], r["status"], r["name"] or r["brand"] or "")
    print("fuel_census: %d fuel elements -> %s" % (len(rows), out_path))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
