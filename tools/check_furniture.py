#!/usr/bin/env python3
"""Validate the street-furniture catalogue without Godot.

The Godot companion builds the registered meshes and checks their geometry and city placement.
"""
import json
import math
from pathlib import Path
import re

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
    "led_single": (80, 80), "led_double": (128, 176),
}
HEAD_COUNTS = {"double_pendant": 2, "led_double": 2, "candelabra": 8}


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
    if not isinstance(kind, str) or not re.fullmatch(r"lamp(?:\.[a-z][a-z0-9_]*)+", kind):
        raise ValueError(f"invalid kind ID {kind!r}")
    expected_factory = {"lamp.legacy": "lamp", "lamp.kp": "kp_lamp"}.get(
        kind, kind.removeprefix("lamp.").replace(".", "_")
    )
    if factory != expected_factory or factory not in CEILINGS:
        raise ValueError(f"{kind}: no matching factory")
    specimen = factory == "led_double"
    batch = {"led_double": "specimen", "led_single": "lamp"}.get(factory, factory)
    if row["family"] != "lamp" or row["batch"] != batch or row["owner"] != "map_builder":
        raise ValueError(f"{kind}: incompatible family, batch or owner")
    if row["shadow"] != ("off" if specimen else "small") or row["tier"] != "all":
        raise ValueError(f"{kind}: unexpected shadow or tier policy")
    if row["front"] not in ("+X", "-X", "+Z", "-Z", "radial") or row["interaction"] != "existing":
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


def main():
    try:
        count = validate()
    except (OSError, ValueError) as error:
        print(f"check_furniture: FAIL {error}")
        return 1
    print(f"check_furniture: OK ({count} kinds, factory names, socket declarations and budgets)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
