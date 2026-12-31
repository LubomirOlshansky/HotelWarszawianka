"""Compare interleaved --view-bench logs. Usage: python3 -I tools/view_pairs.py --city runtime|prebuilt [--budget] old1 new1 [old2 new2 ...]."""

import argparse
import json
import math
import statistics
from pathlib import Path


def require_city(row, city):
    for phase in ("start", "end"):
        if row[phase]["prebuilt"] is not (city == "prebuilt"):
            raise ValueError(f"expected {city} city at {phase}")


def read(path, city):
    lines = path.read_text(encoding="utf-8").splitlines()
    rows = [json.loads(line.removeprefix("view result ")) for line in lines if line.startswith("view result ")]
    if len(rows) != 1 or any("ERROR:" in line for line in lines):
        raise ValueError(f"{path} needs one error-free completed run")
    row = rows[0]
    require_city(row, city)
    start = row["start"]
    for phase in ("start", "end"):
        if not isinstance(row[phase].get("gfx"), dict):
            raise ValueError(f"{path} missing graphics overrides at {phase}")
    if start["gfx"] != row["end"]["gfx"]:
        raise ValueError(f"{path} gfx mismatch between start and end")
    if start["request"] == "live":
        raise ValueError("score capped live drives separately")
    expected = {"behind": "high", "switch": "high", "classic": "classic", "inside": "cabin"}
    if start["camera"] != expected.get(start["request"]) or start["owner"] != "player" or row["other_camera_frames"]:
        raise ValueError(f"{path} changed camera or owner")
    if start["cap"] or not start["held"] or start["physics"] or start["mask"] or start["events"]:
        raise ValueError(f"{path} needs the uncapped, fixed-quality route rig")
    if start["renderer"] != "mobile" or start["output"] != "(2400, 1080)" or start["style"] != 0:
        raise ValueError(f"{path} needs Mobile, 2400x1080 and Sharp")
    if start["choice"] not in (0, 5) or start["tier"] != {0: "Low", 5: "Blocks"}[start["choice"]]:
        raise ValueError(f"{path} did not draw the requested Blocks or Low tier")
    seconds = row["moving_s"]
    speed = {"marszalkowska": 40, "hoza": 34, "powisle": 24, "aleje": 40}[start["route"]]
    if not math.isclose(row["distance_m"], seconds * speed / 3.6, abs_tol=0.01):
        raise ValueError(f"{path} incomplete distance")
    if not row.get("completed", start["headless"]) or seconds <= 0 or row["physics_ticks"] <= 0:
        raise ValueError(f"{path} incomplete route")
    if not start["headless"] and (not start["sector_meshes"] or not row["main_draws"]):
        raise ValueError(f"{path} did not render the city")
    if not start["headless"] and (seconds != 120 or start["seed"] != 17):
        raise ValueError(f"{path} needs 120 moving seconds and seed 17")
    if start["request"] == "switch" and not any(line.startswith("view switch ") for line in lines):
        raise ValueError(f"{path} missing first switch")
    return row


def match_config(config, budget):
    if not budget:
        return config
    comparable = config.copy()
    comparable.pop("internal")
    comparable.pop("scale")
    comparable["gfx"] = {key: value for key, value in config["gfx"].items() if key not in ("budget", "scale")}
    return comparable


def compare(paths, budget, city):
    if len(paths) % 2:
        raise ValueError("supply one baseline and one candidate per pair")
    ratios = []
    reference = None
    for a, b in zip(paths[::2], paths[1::2]):
        before, after = read(a, city), read(b, city)
        for row in (before, after):
            config = match_config(row["start"], budget)
            final = match_config(row["end"], budget)
            if set(config) - final.keys():
                raise ValueError("missing final configuration")
            if reference is None:
                reference = config
            for other in (reference, final):
                for key, value in config.items():
                    if other[key] != value:
                        raise ValueError(f"{key} mismatch ({value} vs {other[key]})")
            if row["start"]["internal"] != row["end"]["internal"]:
                raise ValueError("internal size changed during drive")
        for key in ("distance_m", "moving_s"):
            if not math.isclose(before[key], after[key], abs_tol=0.01) or before[key] <= 0:
                raise ValueError(f"{key} mismatch")
        old, new = before["start"]["internal"], after["start"]["internal"]
        if budget and (old, new) != ("(800, 360)", "(600, 270)"):
            raise ValueError("skip budget trial unless Low changes from 800×360 to 600×270")
        print(f"{a.name} -> {b.name}  {old} -> {new}  {before['distance_m']:.1f} m")
        for key in ("n:traffic active", "n:traffic submitted", "n:traffic beams", "n:traffic bytes",
                    "main_draws", "main_tris", "shadow_draws", "shadow_tris", "gpu"):
            print(f"  {key}  {before[key]:.2f} -> {after[key]:.2f}")
        for key in ("us:traffic", "n:traffic drive", "n:traffic write", "n:traffic upload",
                    "physics_ms", "process_ms", "submit_ms", "frame_ms"):
            if key not in before["distribution"] and reference["headless"]:
                continue
            x, y = (row["distribution"][key] for row in (before, after))
            print(f"  {key} median/p95  {x['median']:.2f}/{x['p95']:.2f} -> {y['median']:.2f}/{y['p95']:.2f}")
        if not reference["headless"]:
            for key in ("fps", "physics_ticks", "mem_static", "mem_video", "pipelines"):
                print(f"  {key}  {before[key]:.2f} -> {after[key]:.2f}")
            for key in ("busy_p99_ms", "slowest_busy_frame_ms", "forced", "missing_frames"):
                print(f"  stream {key}  {before['stream'][key]:.2f} -> {after['stream'][key]:.2f}")
            ratios.append(after["fps"] / before["fps"])
    if ratios:
        print(f"{len(ratios)} rendered pairs, median FPS ratio {statistics.median(ratios):.3f}")
    else:
        print("Headless counts only")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--city", choices=("runtime", "prebuilt"), required=True)
    parser.add_argument("--budget", action="store_true", help="require different internal resolutions")
    parser.add_argument("paths", nargs="+", type=Path)
    args = parser.parse_args()
    try:
        compare(args.paths, args.budget, args.city)
    except (OSError, KeyError, ValueError) as error:
        parser.error(str(error))
