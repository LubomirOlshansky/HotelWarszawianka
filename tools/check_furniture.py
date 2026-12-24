#!/usr/bin/env python3
"""Validate the catalogue and, with --map=DIR, the complete pilot placement layer.

Usage: python3 -I tools/check_furniture.py [--map=game/map] [--baseline=LIGHTS.bin]
"""
import json
import math
from pathlib import Path
import re
import struct
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bake_furniture as pilot

ROOT = Path(__file__).resolve().parents[1]
CATALOGUE = ROOT / "game/data/street_furniture.json"
FIELDS = {
    "id", "family", "factory", "batch", "front", "height_m", "footprint_m", "heads",
    "classes", "zones", "source", "owner", "shadow", "tier", "triangles", "interaction",
}
ELIGIBILITY = {
    "classes": {"arterial", "collector", "local"},
    "zones": {"office", "tenement", "mdm", "praga", "old_town", "royal_route"},
    "source": {"mapped", "gap", "override"},
}
# Retained ceilings for the legacy meshes, plus the current single and double LED budgets.
CEILINGS = {
    "lamp": (36, 36), "lantern": (156, 156), "kp_lamp": (440, 440),
    "bent_arm": (102, 102), "single_pendant": (204, 204),
    "double_pendant": (332, 332), "candelabra": (576, 576),
    "led_single": (80, 80), "led_double": (128, 176), "add_road_sign": (61, 61),
}
HEAD_COUNTS = {"double_pendant": 2, "led_double": 2, "candelabra": 8, "add_road_sign": 0}


def unique_object(pairs):
    obj = {}
    for key, value in pairs:
        if key in obj:
            raise ValueError(f"duplicate property {key!r}")
        obj[key] = value
    return obj


def within_metres(value):
    return type(value) in (int, float) and -math.inf < value < math.inf


def choices(values, allowed, allow_empty):
    return (isinstance(values, list) and (allow_empty or bool(values))
            and all(isinstance(v, str) and v in allowed for v in values)
            and len(set(values)) == len(values))


def validate_kind(row):
    kind = row["id"]
    factory = row["factory"]
    sign = kind == pilot.SIGN
    if not sign and (not isinstance(kind, str) or not re.fullmatch(r"lamp(?:\.[a-z][a-z0-9_]*)+", kind)):
        raise ValueError(f"invalid kind ID {kind!r}")
    expected_factory = {pilot.SIGN: "add_road_sign", "lamp.legacy": "lamp", "lamp.kp": "kp_lamp"}.get(
        kind, kind.removeprefix("lamp.").replace(".", "_")
    )
    if factory != expected_factory or factory not in CEILINGS:
        raise ValueError(f"{kind}: no matching factory")
    specimen = factory == "led_double"
    batch = {"led_double": "specimen", "led_single": "lamp", "add_road_sign": "places"}.get(factory, factory)
    if (row["family"] != ("sign" if sign else "lamp") or row["batch"] != batch
            or row["owner"] != ("furniture_dressing" if sign else "map_builder")):
        raise ValueError(f"{kind}: incompatible family, batch or owner")
    if row["shadow"] != ("off" if specimen or sign else "small") or row["tier"] != "all":
        raise ValueError(f"{kind}: unexpected shadow or tier policy")
    fronts = ("-Z",) if sign else ("+X", "-X", "+Z", "-Z", "radial")
    if row["front"] not in fronts or row["interaction"] != "existing":
        raise ValueError(f"{kind}: unknown front or interaction")
    for field, allowed in ELIGIBILITY.items():
        if not choices(row[field], allowed, allow_empty=specimen) or (specimen and row[field]):
            raise ValueError(f"{kind}: invalid {field} eligibility")
    height, foot = row["height_m"], row["footprint_m"]
    if not within_metres(height) or height <= 0 or not isinstance(foot, list) or len(foot) != 2:
        raise ValueError(f"{kind}: invalid dimensions")
    if not all(within_metres(side) and side > 0 for side in foot):
        raise ValueError(f"{kind}: invalid footprint")
    ceilings = row["triangles"]
    if (not isinstance(ceilings, list) or len(ceilings) != 2
            or any(type(n) is not int or n <= 0 for n in ceilings)
            or ceilings[0] > ceilings[1]
            or any(n > cap for n, cap in zip(ceilings, CEILINGS[factory]))):
        raise ValueError(f"{kind}: invalid triangle ceilings")
    heads = row["heads"]
    if not isinstance(heads, list) or len(heads) != HEAD_COUNTS.get(factory, 1):
        raise ValueError(f"{kind}: wrong number of heads")
    positions = set()
    for head in heads:
        if not isinstance(head, dict) or set(head) != {"local_m", "channel"}:
            raise ValueError(f"{kind}: invalid head fields")
        channel = {"kp_lamp": "neutral", "candelabra": "candelabra"}.get(factory, "street")
        xyz = head["local_m"]
        if (head["channel"] != channel or not isinstance(xyz, list) or len(xyz) != 3
                or not all(within_metres(n) for n in xyz) or not 0 < xyz[1] <= height):
            raise ValueError(f"{kind}: invalid head socket or channel")
        if tuple(xyz) in positions:
            raise ValueError(f"{kind}: duplicate head socket")
        positions.add(tuple(xyz))


def validate():
    data = json.loads(CATALOGUE.read_text(encoding="utf-8"), object_pairs_hook=unique_object)
    if (not isinstance(data, dict) or set(data) != {"version", "face_scale", "kinds"}
            or type(data["version"]) is not int or data["version"] != 1
            or data["face_scale"] != 1.2 or not isinstance(data["kinds"], list)):
        raise ValueError("expected version 1, face scale 1.2 and a kinds array")
    seen = set()
    factories = set()
    for row in data["kinds"]:
        if not isinstance(row, dict) or set(row) != FIELDS:
            raise ValueError("kind fields differ from the catalogue schema")
        validate_kind(row)
        kind = row["id"]
        if kind in seen:
            raise ValueError(f"duplicate kind ID {kind}")
        seen.add(kind)
        factories.add(row["factory"])
    if len(seen) != len(factories) or factories != CEILINGS.keys():
        raise ValueError("expected one catalogue row per known factory")
    return len(seen)


def require(test, message):
    if not test:
        raise ValueError(message)


def verify_placements(state, lamps, signs, heads):
    placements = lamps + signs
    require(len({p.id for p in placements}) == len(placements), "duplicate placement ID")
    require(len({p.p for p in placements}) == len(placements), "duplicate physical support")
    require(all(state.frame.inside(p) and p not in state.styled for p in state.replaced),
            "suppression claims a non-pilot or authored lamp")
    for i, p in enumerate(placements):
        require(all(math.isfinite(v) for v in (*p.p, p.yaw)), f"{p.id}: nonfinite transform")
        reason = state.place_reason(p.p, pilot.FOOT if p.kind == pilot.SINGLE else pilot.SIGN_FOOT, p.level_id)
        require(not reason, f"{p.id}: support overlaps {reason}")
        require(all(math.dist(p.p, q.p) >= pilot.MIN_SUPPORT for q in placements[:i]),
                f"{p.id}: competing physical support")
    require(len(heads) == len(lamps), "each single needs exactly one pool centre")
    socket, = next(kind["heads"] for kind in json.loads(CATALOGUE.read_text())["kinds"]
                   if kind["id"] == pilot.SINGLE)
    x, y, z = socket["local_m"]
    for index, (lamp, head) in enumerate(zip(lamps, heads)):
        chain, side = lamp.row.split(":")
        sections = list(road_sections(state.data, state.frame, chain, state.frame.project(lamp.target)[0]))
        centres = [centre for source, centre, direction, half in sections
                   if source == lamp.band and (side == "kerb") ==
                   ((lamp.p[0] - centre[0]) * -direction[1] + (lamp.p[1] - centre[1]) * direction[0] > 0)
                   and math.dist(centre, lamp.p) >= half - .25
                   and abs((lamp.p[0] - centre[0]) * direction[0] + (lamp.p[1] - centre[1]) * direction[1]) < 3.2]
        require(centres and lamp.level == 0, f"{lamp.id}: no compatible carriageway")
        dx, dz = math.cos(lamp.yaw), -math.sin(lamp.yaw)
        require(any(math.dist(centre, lamp.target) < .2 and
                    ((centre[0] - lamp.p[0]) * dx + (centre[1] - lamp.p[1]) * dz)
                    / math.dist(centre, lamp.p) > .999 for centre in centres),
                f"{lamp.id}: arm or target disagrees with the served carriageway")
        expected = (lamp.p[0] + dx * x - dz * z, lamp.p[1] + dz * x + dx * z, y)
        require(head[3:] == [pilot.WARM, index, 0] and math.dist(head[:3], expected) < .001,
                f"{lamp.id}: wrong transformed socket, channel or owner")

    hits = {(f"paths[{index}]", chain): (s, half, cross)
            for index, chain, s, half, cross in pilot.crossing_hits(state)}
    seen = {}
    for sign in signs:
        front = (-math.sin(sign.yaw), -math.cos(sign.yaw))
        require(sign.kind == pilot.SIGN, f"{sign.id}: boarding signs belong to existing assemblies")
        key = (sign.evidence, sign.approach)
        require(key in hits and sign.level == 0, f"{sign.id}: no drawn zebra approach")
        s, half, cross = hits[key]
        require(all(abs(s - other) > 4. for other in seen.setdefault(sign.approach, [])),
                f"{sign.id}: duplicate approach")
        seen[sign.approach].append(s)
        sections = [entry for entry in road_sections(state.data, state.frame, sign.approach,
                                                      state.frame.project(sign.p)[0]) if entry[0] == sign.band]
        require(sections, f"{sign.id}: no carriageway at sign")
        _, centre, direction, width = min(sections, key=lambda entry: math.dist(entry[1], sign.p))
        require(pilot.dot(front, direction) < -.995, f"{sign.id}: sign faces away from traffic")
        require(pilot.dot(pilot.sub(sign.p, centre), pilot.right(direction)) > width,
                f"{sign.id}: sign on the wrong side")
        setback = pilot.dot(pilot.sub(cross, sign.p), direction) - half
        require(.85 <= setback <= 3.15, f"{sign.id}: sign outside 1–3 m setback ({setback:.2f} m)")


def road_sections(data, frame, chain, station):
    """Get the centre and width directly from the mapped road vertices and offsets."""
    for source, road in enumerate(data["roads"]):
        if (road.get("name") != pilot.STREET or not road.get("oneway")
                or road.get("dk", -1) >= 0 or "tn" in road or road.get("bridge")):
            continue
        points = list(zip(road["p"][::2], road["p"][1::2]))
        widths = road.get("wv", [road["w"]] * len(points))
        offsets = road.get("cv", [road.get("c", 0.)] * len(points))
        for i, (a, b) in enumerate(zip(points, points[1:])):
            sa, sb = frame.project(a)[0], frame.project(b)[0]
            length = math.dist(a, b)
            if (length < .05 or abs(sb - sa) < .85 * length or (sb > sa) != (chain == "north")
                    or not min(sa, sb) <= station <= max(sa, sb)):
                continue
            f = (station - sa) / (sb - sa)
            dx, dz = (b[0] - a[0]) / length, (b[1] - a[1]) / length
            lateral = (1 - f) * offsets[i] + f * offsets[i + 1]
            centre = ((1 - f) * a[0] + f * b[0] - dz * lateral, (1 - f) * a[1] + f * b[1] + dx * lateral)
            yield source, centre, (dx, dz), ((1 - f) * widths[i] + f * widths[i + 1]) / 2


STOP_KERB_AT = (-993.8, -11.43)   # the shelter's stop kerb on Marszałkowska


def verify_boarding(state):
    owners = pilot.boarding_owners(state)
    # The stop's painted kerb by its place, not its row: any pass that adds or drops a line moves the rows.
    stop = next((f"markings[{i}]" for i, m in enumerate(state.data["markings"])
                 if m["k"] == "stopkerb" and math.dist(m["p"][:2], STOP_KERB_AT) < 1.0), "stop kerb by Centrum")
    for assembly in ("platforms[169]", stop):
        require(owners.get(assembly) == ["embedded_shelter_flag"],
                f"{assembly}: expected one embedded shelter flag owner")
    require("first_scene_stop" in owners.get("platforms[83]", []), "First Scene stop lost its platform claim")


def sample(grid, texels, p):
    w, h, x0, z0, px = grid
    col, row = math.floor((p[0] - x0) / px), math.floor((p[1] - z0) / px)
    require(0 <= col < w and 0 <= row < h, "sample lies outside the light grid")
    i = 2 * (row * w + col)
    return texels[i], texels[i + 1]


def coverage(state, grid, texels):
    roads = {**state.data, "roads": [road for road in state.data["roads"] if road.get("name") == pilot.STREET]}
    sections = {"north": [], "south": []}
    for chain in sections:
        for s in range(math.ceil(state.frame.s0), math.floor(state.frame.s1) + 1):
            sections[chain].append([centre for _, centre, _, _ in road_sections(roads, state.frame, chain, s)
                                    if state.frame.inside(centre)])
    runs = {}
    for chain, stations in sections.items():
        longest = current = 0
        for centres in stations:
            dark = any(not any(sample(grid, texels, centre)) for centre in centres)
            current = current + 1 if dark else 0
            longest = max(current, longest)
        runs[chain] = longest
    return runs


def light_parts(path):
    raw = path.read_bytes()
    require(len(raw) >= 24, "truncated light grid")
    w, h, x0, z0, px = struct.unpack_from("<IIfff", raw)
    end = 20 + w * h * 2
    require(w > 0 and h > 0 and len(raw) >= end + 4 and px > 0
            and all(math.isfinite(v) for v in (x0, z0, px)), "invalid light grid dimensions")
    count, = struct.unpack_from("<I", raw, end)
    require(len(raw) == end + 4 + 12 * count, "invalid light-pool trailer length")
    return (w, h, x0, z0, px), raw[20:end], raw[end + 4:]


def outside_proof(state, baseline, current):
    grid, before, old_trailer = light_parts(baseline)
    new_grid, after, new_trailer = light_parts(current)
    require(new_grid == grid, "outside comparison uses different light grids")
    def transforms(trailer):
        return b"".join(trailer[i:i + 12] for i in range(0, len(trailer), 12)
                        if not state.frame.inside(struct.unpack_from("<ff", trailer, i)))
    old_outside = transforms(old_trailer)
    require(transforms(new_trailer) == old_outside, "legacy generated transforms outside the pilot differ")
    # Compare texel pairs in bulk. Only differences need a frame calculation.
    w, h, x0, z0, px = grid
    changed = 0
    for row in range(h):
        start = 2 * w * row
        end = start + 2 * w
        if before[start:end] == after[start:end]:
            continue
        for col in range(w):
            i = start + 2 * col
            if before[i:i+2] != after[i:i+2]:
                changed += 1
                require(state.frame.inside((x0 + (col + .5) * px, z0 + (row + .5) * px)),
                        "a light texel outside the pilot differs")
    mapped = sum(not state.frame.inside(p) for p in state.mapped)
    print(f"check_furniture: outside identity ({mapped} unchanged source lamps, "
          f"{len(old_outside) // 12} byte-identical generated transforms, {changed} changed texels all inside)")


def verify_map(directory, baseline=None):
    data, lod2 = [json.loads((directory / f).read_text(encoding="utf-8")) for f in ("centrum.json", "lod2.json")]
    require(pilot.validate_records(data), "missing furniture records in centrum.json")
    state, lamps, signs, heads = pilot.resolve(data, lod2)
    verify_placements(state, lamps, signs, heads)
    verify_boarding(state)
    expected = pilot.serialize(state, lamps, signs, heads)
    require(all(data[key] == expected[key] for key in pilot.FIELDS), "published rows differ from verified placement")
    grid, texels, trailer = light_parts(directory / "lights.bin")
    current = set(struct.iter_unpack("<fff", trailer))
    replaced = {tuple(row) for row in state.spec["legacy_generated_trailer"]}
    require(current.isdisjoint(replaced), "lights.bin retains superseded generated supports")
    minimum = min(sample(grid, texels, head[:2])[0] for head in heads)
    require(minimum > 100, f"warm pool too dim at a pilot socket (minimum {minimum}/255)")
    runs = coverage(state, grid, texels)
    legacy_runs = state.spec["legacy_zero_light_runs_m"]
    if baseline is not None:
        outside_proof(state, baseline, directory / "lights.bin")
        old_grid, old_texels, old_trailer = light_parts(baseline)
        old_rows = set(struct.iter_unpack("<fff", old_trailer))
        require(current == old_rows - replaced, "light trailer differs from the expected effective support set")
        require(coverage(state, old_grid, old_texels) == legacy_runs,
                "recorded centreline limits differ from the legacy grid")
    require(all(runs[chain] <= legacy_runs[chain] for chain in runs),
            f"centreline zero-light run exceeds legacy (pilot {runs}, legacy {legacy_runs})")
    print(f"check_furniture: minimum warm sample {minimum}/255; longest zero-light runs "
          f"north {runs['north']} m / south {runs['south']} m (legacy {legacy_runs['north']} / {legacy_runs['south']} m)")
    return len(lamps), len(signs)


def main():
    try:
        count = validate()
        directory = next((Path(arg.split("=", 1)[1]) for arg in sys.argv[1:] if arg.startswith("--map=")), None)
        baseline = next((Path(arg.split("=", 1)[1]) for arg in sys.argv[1:] if arg.startswith("--baseline=")), None)
        if directory is not None:
            lamps, signs = verify_map(directory, baseline)
            print(f"check_furniture: verified {lamps} supports, sockets and pools and {signs} sign owners")
    except (OSError, ValueError, KeyError) as error:
        print(f"check_furniture: FAIL {error}")
        return 1
    print(f"check_furniture: OK ({count} kinds, factory names, socket declarations and budgets)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
