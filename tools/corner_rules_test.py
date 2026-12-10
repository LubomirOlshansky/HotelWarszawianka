"""Exercise the corner rules on a synthetic OSM export and flat terrain.

Usage: python3 -I tools/corner_rules_test.py
"""
import contextlib
import io
import json
from pathlib import Path
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bake_osm

REGION = (-100.0, -35.0, 95.0, 35.0)


def fixture():
    elements = []

    def node(x, z, **tags):
        nid = len(elements) + 1
        elements.append({"type": "node", "id": nid, "lat": bake_osm.LAT0 - z / bake_osm.M_PER_DEG_LAT,
                         "lon": bake_osm.LON0 + x / bake_osm.M_PER_DEG_LON, "tags": tags})
        return nid

    def way(ids, **tags):
        elements.append({"type": "way", "id": 1000 + len(elements), "nodes": ids, "tags": tags})

    zebra = node(-65, 0, highway="crossing", crossing="zebra")
    unmarked = node(-40, 0, highway="crossing", crossing="unmarked", **{"crossing:markings": "yes"})
    signal = node(-12, 0, highway="crossing", crossing="traffic_signals")
    mapped = node(15, 0, highway="crossing", crossing="marked")
    unknown = node(38, 0, highway="crossing")
    no_paint = node(58, 0, crossing="uncontrolled", **{"crossing:markings": "no"})
    marked = node(75, 0, **{"crossing": "yes", "crossing:markings": "zebra"})
    way([node(-85, 0), zebra, unmarked, signal, mapped, unknown, no_paint, marked, node(88, 0)],
        highway="residential", name="Corner road", surface="sett",
        **{"parking:right": "lane", "width": "8"})
    way([node(15, -7), mapped, node(15, 7)], highway="footway", footway="crossing")
    node(-65, -4.2, kerb="flush")
    node(-40, 4, kerb="lowered")
    node(5, 6, barrier="kerb", kerb="raised")
    node(5, 45, kerb="lowered")
    way([node(-70, 54), node(-50, 54, highway="crossing", crossing="zebra"), node(-30, 54)],
        highway="residential", name="Outside road", surface="asphalt", **{"parking:right": "on_kerb"})
    way([node(-110, 25), node(110, 25)], highway="residential", name="Seam road", surface="asphalt",
        **{"parking:lane:both": "half_on_kerb", "parking:right": "no"})
    way([node(-85, -25), node(-60, -25)], highway="service", name="Parking sides",
        **{"parking:both": "street_side", "parking:left": "on_kerb", "parking:right:width": "2.3"})
    way([node(-45, -25), node(-20, -25)], highway="service", name="Separate parking",
        **{"parking:lane:both": "parallel", "parking:lane:both:parallel": "separate"})
    for x, surface in ((0, "paving_stones"), (10, "concrete:plates"), (20, "fine_gravel"),
                       (30, "earth"), (40, "unhewn_cobblestone"), (50, "asphalt"), (60, "unknown")):
        way([node(x, 10), node(x, 20)], highway="footway", surface=surface)
    way([node(70, 45), node(70, 55)], highway="footway", surface="paved")
    # A bridge exercises the normal deck solver, which expects a structure to solve.
    way([node(35, 75), node(80, 75)], highway="residential", bridge="yes", name="Outside bridge")
    return {"elements": elements}


def bake_fixture(region=None):
    with tempfile.TemporaryDirectory(prefix="corner-rules-") as tmp:
        directory = Path(tmp)
        source = directory / "osm.json"
        output = directory / "map.json"
        source.write_text(json.dumps(fixture()), encoding="utf-8")
        (directory / "terrain.json").write_text(
            json.dumps({"x0": -200, "z0": -200, "step": 200, "nx": 3, "nz": 3, "h": [0] * 9}),
            encoding="utf-8")
        # GRAPH_SERVICE and GRAPH_LINKS (#1297) name Warsaw's own service roads by place, and
        # centralna_ground paves Centralna's own hall; the synthetic map has neither, and both stop
        # the bake when their places are missing. The corner rules don't depend on them.
        import centralna_ground
        saved = bake_osm.GRAPH_SERVICE, bake_osm.GRAPH_LINKS, centralna_ground.apply
        bake_osm.GRAPH_SERVICE, bake_osm.GRAPH_LINKS = [], []
        centralna_ground.apply = lambda data: False
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                options = {"corner_rules": region} if region is not None else {}
                bake_osm.main(source, source, output, source, source, **options)
        finally:
            bake_osm.GRAPH_SERVICE, bake_osm.GRAPH_LINKS, centralna_ground.apply = saved
        return output.read_bytes()


def check_crossings(off, on):
    def fixture_zebras(data):
        return [p for p in data["paths"] if p["k"] == "zebra" and -100 <= p["p"][0] <= 95]

    old = fixture_zebras(off)
    assert len(old) == 1 and old[0]["p"][0] == 15, old
    zebras = fixture_zebras(on)
    assert len(zebras) == 4 and {p["p"][0] for p in zebras} == {-65, -12, 15, 75}, zebras
    assert all(set(p) == set(old[0]) and p["w"] == old[0]["w"] for p in zebras), zebras
    assert not any(m["k"] == "stop" for m in off["markings"])
    stops = [m["p"] for m in on["markings"] if m["k"] == "stop"]
    assert stops == [[-14.8, 0.1, -14.8, 3.9], [-9.2, -3.9, -9.2, -0.1]], stops
    assert off["graph"] == on["graph"]


def check_kerbs(data):
    kerbs = {(p["x"], p["z"]): p["k"] for p in data["kerb_drops"]}
    expected = {(x, z): "lowered" for x in (-65, -40, -12, 15, 38, 58, 75) for z in (-4, 4)}
    del expected[(-65, -4)]
    expected.update({(-65, -4.2): "flush", (5, 6): "raised"})
    assert len(data["kerb_drops"]) == len(expected) and kerbs == expected, kerbs


def check_parking_and_surface(off, on):
    roads = {r["name"]: r for r in on["roads"]}
    parking = on["street_parking"]
    assert [(p["side"], p["k"], p["w"]) for p in parking] == [
        ("right", "lane", 2.0), ("left", "half_on_kerb", 2.0), ("left", "on_kerb", 2.0), ("right", "lane", 2.3)
    ], parking
    assert all(z == roads["Corner road"]["w"] / 2 for z in parking[0]["p"][1::2]), parking[0]
    seam = parking[1]["p"]
    assert seam[::2] == [REGION[0], REGION[2]], seam
    assert all(z == round(25 - roads["Seam road"]["w"] / 2, 1) for z in seam[1::2]), seam
    assert off["parked"] == on["parked"]
    assert {name: r["sf"] for name, r in roads.items() if "sf" in r} == {"Corner road": "sett"}
    surfaces = {p["p"][0]: p["sf"] for p in on["paths"] if "sf" in p}
    assert surfaces == {0: "paving", 10: "concrete", 20: "gravel", 30: "unpaved", 40: "sett", 50: "asphalt"}, surfaces
    assert not ({"kerb_drops", "street_parking"} & off.keys())
    assert not any("sf" in item for item in off["roads"] + off["paths"] + off["tunnels"]["roads"])

    # Two adjacent cycle strips keep their material boundary, and untagged strips still join.
    cycle = [{"k": "cycle", "w": 2, "p": [0, 0, 20, 0]}, {"k": "cycle", "w": 2, "p": [20, 0, 40, 0]}]
    assert len(bake_osm.cycleways.tidy(cycle)[0]) == 1
    for p, sf in zip(cycle, ("sett", "asphalt")):
        p["sf"] = sf
    assert bake_osm.cycleways.tidy(cycle)[0] == cycle


def main():
    off, on = map(json.loads, (bake_fixture(), bake_fixture(REGION)))
    check_crossings(off, on)
    check_kerbs(on)
    check_parking_and_surface(off, on)
    # Road fixes can run the synthetic zebra back to the road edge, across the corner seam.
    seam_region = (-100, -35, 95, 2.58)
    seam = json.loads(bake_fixture(seam_region))
    zebras = [p for p in seam["paths"] if p["k"] == "zebra" and p["p"][0] in (-65, -12, 75)]
    assert len(zebras) == 3 and all(max(p["p"][1::2]) == seam_region[3] for p in zebras), zebras
    stops = [m["p"] for m in seam["markings"] if m["k"] == "stop"]
    assert len(stops) == 2 and max(stops[0][1::2]) == seam_region[3], stops
    assert all("_corner_zebra" not in p for p in seam["paths"])
    print("corner_rules: OK (crossings, kerbs, parking, surfaces, seam and switch off)")


if __name__ == "__main__":
    main()
