#!/usr/bin/env python3
"""Run or summarise the A0 destination census with Python 3 isolated mode.

    python3 -I tools/place_exposure.py 03a --seed 17 --repeat 2
    python3 -I tools/place_exposure.py --matrix core
    python3 -I tools/place_exposure.py --matrix shortlist 03 14 31 --size 65
    python3 -I tools/place_exposure.py --read build/place-census/*.json --json

Use GODOT or --godot to select the executable. Engine output and unique reports
go under build/place-census. An ID without a suffix runs both approaches.
"""
from __future__ import annotations

import argparse
from collections import defaultdict
import json
import math
import os
from pathlib import Path
import re
import statistics
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "build/place-census"
SEEDS = (17, 43, 101)
IDS = tuple(f"{i:02}" for i in range(1, 40))
CONTROLS = ("kiosk", "patelnia", "schodki")
PASS = re.compile(r"(?:0[1-9]|[12][0-9]|3[0-9]|kiosk|patelnia|schodki)[ab]")
CONFIG = ("date", "weekday", "season", "quality", "traffic_level", "camera_size", "camera_pitch")
COUNTS = ("view", "ahead", "visible_ahead", "local")


def validate(row: dict) -> None:
    """Reject missing results or a run that stopped before its entire sampling window."""
    if not isinstance(row, dict) or row.get("schema") != 1 or not PASS.fullmatch(row.get("place_pass", "")):
        raise ValueError("invalid place report identity")
    if row.get("status") == "unavailable" and row.get("completed") is False:
        if row.get("destination") and row.get("reason", "").startswith("no legal"):
            return
    if row.get("status") != "complete" or row.get("completed") is not True:
        raise ValueError(f"{row['place_pass']}: {row.get('reason', 'incomplete report')}")
    start, end, window = (row[key] for key in ("effective_start", "effective_end", "window"))
    if not row["edges"] or not math.isclose(row["route_metres"], 240.0, abs_tol=0.02):
        raise ValueError(f"{row['place_pass']}: incomplete route")
    if not math.isclose(row["stationary_seconds"], 4.0) or not math.isclose(window["seconds"], 12.0):
        raise ValueError(f"{row['place_pass']}: incomplete sampling time")
    if window["id"] != row["place_pass"] or len(window["samples"]) != 60:
        raise ValueError(f"{row['place_pass']}: incomplete samples")
    required = {*CONFIG, "hour", "weather", "wetness", "place_seed", "seeds"}
    if not required.issubset(start) or not required.issubset(end):
        raise ValueError(f"{row['place_pass']}: incomplete effective configuration")
    for sample in window["samples"]:
        if any(not isinstance(sample["total"][key], int) or sample["total"][key] < 0 for key in COUNTS):
            raise ValueError(f"{row['place_pass']}: invalid counts")
    for key in ("frontage_seconds", "continuous", "exposed", "by_owner", "longest_quiet_seconds"):
        if key not in window:
            raise ValueError(f"{row['place_pass']}: missing {key}")



def read_report(path: Path) -> dict:
    content = path.read_text().lstrip()
    if content.startswith("{"):
        return json.loads(content)
    marker = "street report: "
    reports = [line.removeprefix(marker) for line in content.splitlines() if line.startswith(marker)]
    if len(reports) != 1:
        raise ValueError(f"{path.name}: expected one street report")
    return json.loads(reports[0])


def clock(hour: float) -> str:
    minutes = round(hour * 60) % 1440
    return f"{minutes // 60:02}:{minutes % 60:02}"


def percentile(values: list[float], fraction: float) -> float:
    return sorted(values)[math.ceil(fraction * len(values)) - 1]


def summarise(rows: list[dict]) -> list[dict]:
    """Aggregate complete passes by effective configuration and apply the A0 admission rule."""
    groups = defaultdict(list)
    for row in rows:
        validate(row)
        start = row.get("effective_start") or row.get("requested", {})
        key = (row["place_pass"], *(start.get(k) for k in CONFIG), start.get("hour"),
               start.get("weather"), row["status"])
        groups[key].append(row)
    results = []
    for key, group in sorted(groups.items(), key=lambda item: tuple(map(str, item[0]))):
        pass_id, date, weekday, season, quality, traffic, size, pitch, hour, weather, status = key
        result = dict(place_pass=pass_id, date=date, weekday=weekday, season=season, quality=quality,
                      traffic=traffic, camera_size=size, camera_pitch=pitch, clock=clock(hour) if hour is not None else None,
                      weather=weather, status=status, phone_verdict="Pending")
        results.append(result)
        if status == "unavailable":
            result.update(admission="unavailable", reason=group[0]["reason"])
            continue
        by_seed = defaultdict(list)
        controls = []
        for row in group:
            cfg, window = row["effective_start"], row["window"]
            seed = cfg["place_seed"]
            if seed < 0:
                controls.append(cfg["seeds"]["sample"])
            else:
                by_seed[seed].append(window)
        windows = [row["window"] for row in group if row["effective_start"]["place_seed"] >= 0]
        windows = windows or [row["window"] for row in group]
        seed_metrics = {}
        for seed, repeats in by_seed.items():
            seed_metrics[seed] = {
                "frontage_seconds": min(w["frontage_seconds"] for w in repeats),
                "local_p50": statistics.median(statistics.median(s["total"]["local"] for s in w["samples"]) for w in repeats),
                "continuous": max(w["continuous"] for w in repeats),
                "gap": min(w["longest_quiet_seconds"] for w in repeats),
            }
        visible = [seed_metrics[s] for s in SEEDS if s in seed_metrics and seed_metrics[s]["frontage_seconds"] >= 2.0]
        quiet = [m for m in visible if m["local_p50"] < 3 and m["continuous"] == 0 and m["gap"] >= 9.0]
        still = [m for m in visible if m["local_p50"] >= 3 and m["continuous"] == 0 and m["gap"] >= 9.0]
        if pass_id.startswith("04") and result["clock"] == "02:00":
            admission = "deliberately quiet control"
        elif not any(w["frontage_seconds"] >= 2.0 for w in windows):
            admission = "frontage below 2 s"
        elif not set(SEEDS).issubset(seed_metrics):
            admission = "pending seed coverage"
        elif len(quiet) >= 2:
            admission = "quiet candidate"
        elif len(still) >= 2:
            admission = "populated, motionless candidate"
        else:
            admission = "no candidate"
        window_counts = [s["total"] for w in windows for s in w["samples"]]
        gaps = [w["longest_quiet_seconds"] for w in windows]
        verdicts = {row.get("phone_verdict", "Pending") for row in group}
        result.update(
            seeds=sorted(by_seed), production_seed_controls=sorted(controls), seed_metrics=seed_metrics,
            view_mean=statistics.mean(s["view"] for s in window_counts),
            ahead_mean=statistics.mean(s["ahead"] for s in window_counts),
            visible_ahead_mean=statistics.mean(s["visible_ahead"] for s in window_counts),
            local_p50=statistics.median(s["local"] for s in window_counts),
            actions_placed=sum(owner["placed"] for w in windows for owner in w["by_owner"].values()),
            actions_seen=sum(w["exposed"] for w in windows),
            continuous=sum(w["continuous"] for w in windows),
            gap_p50=statistics.median(gaps), gap_p90=percentile(gaps, 0.90), gap_max=max(gaps),
            phone_verdict=verdicts.pop() if len(verdicts) == 1 else "Disputed", admission=admission,
            opening_mission_relevance=max(row.get("opening_mission_relevance", int(result["clock"] == "11:00"))
                                          for row in group),
            failed_pass_fraction=len(quiet) / len(SEEDS),
        )
    # A confirmed failure is a measured quiet candidate with an explicit phone verdict.
    confirmed = [row for row in results if row.get("phone_verdict") == "Confirmed failure"
                 and row["admission"] == "quiet candidate"]
    confirmed.sort(key=lambda r: (-r["failed_pass_fraction"], -r["gap_max"], r["visible_ahead_mean"],
                                  -r["opening_mission_relevance"], r["place_pass"]))
    for i, row in enumerate(confirmed, 1):
        row["rank"] = i
    return results


def scenarios(matrix: str | None, ids: list[str], args: argparse.Namespace) -> list[tuple]:
    if not matrix:
        return [(ids, args.date, args.clock, args.season, args.weather, args.quality, args.traffic, args.size)]
    weekday, saturday, winter = 20260717, 20260718, 20261211
    core = [(ids, weekday, time, "summer", weather, "high", "low", 40)
            for time, weather in (("11:00", "clear"), ("13:00", "clear"), ("19:00", "clear"),
                                  ("23:01", "clear"), ("23:01", "rain"))]
    if matrix == "core":
        return core
    def select(sites: tuple[str, ...]) -> list[str]:
        return [p for p in ids if p[:-1] in sites]
    if matrix == "supplemental":
        return (
            [(select(("30", "33", "34", "35", "36")), saturday, "01:15", "summer", w, "high", "low", 40)
             for w in ("clear", "rain")]
            + [(select(("37", "38")), weekday, t, "summer", w, "high", "low", 40)
               for t in ("22:29", "22:31", "23:15") for w in ("clear", "rain")]
            + [(select(("06", "10", "11", "12", "20", "21", "26", "28", "schodki")), saturday, t,
                "summer", "clear", "high", "low", 40) for t in ("13:00", "19:00")]
            + [(select(("04",)), saturday, "02:00", "summer", "clear", "high", "low", 40),
               (select(("31",)), weekday, "08:30", "summer", "clear", "high", "low", 40)]
        )
    if matrix == "winter":
        return [(ids, winter, t, "winter", w, "high", "low", 40)
                for t in ("13:00", "19:00", "23:01") for w in ("clear", "rain")]
    return [(p, d, t, s, w, q, traffic, args.size) for p, d, t, s, w, _, _, _ in core
            for q, traffic in (("low", "low"), ("medium", "normal"), ("high", "normal"), ("ultra", "busy"))]


def run(godot: str, place_pass: str, seed: int, owner_seed: int, date: int, time: str, season: str,
        weather: str, quality: str, traffic: str, size: int, timeout: int) -> dict:
    look = "night" if time >= "22:00" else "dusk" if time >= "18:00" else "day"
    prefix = f"{place_pass}_{date}_{time.replace(':', '')}_{weather}_{quality}_{traffic}_{size}_{seed}_{owner_seed}_"
    with tempfile.NamedTemporaryFile(dir=OUTPUT, prefix=prefix, suffix=".json", delete=False) as output:
        report = Path(output.name)
    log = report.with_suffix(".log")
    command = [
        godot, "--headless", "--path", "game", "--fixed-fps", "60", "--quit-after", "9000", "--",
        "--nosave", "--prebuilt", "--street-sample", f"--place-pass={place_pass}", "--place-clock-hold",
        f"--street-seed={seed}", f"--date={date}", f"--barriers={date}", f"--clock={time}", f"--time={look}",
        f"--season={season}", f"--weather={weather}", f"--traffic={traffic}", f"--quality={quality}",
        "--controls=classic", f"--size={size}", "--pitch=-30", "--governor=off",
        f"--street-report=res://../{report.relative_to(ROOT).as_posix()}",
    ]
    if owner_seed >= 0:
        command.append(f"--place-seed={owner_seed}")
    env = os.environ.copy()
    for name in ("XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME"):
        env.setdefault(name, str(OUTPUT / "runtime"))
    with log.open("w") as stream:
        process = subprocess.run(command, cwd=ROOT, env=env, stdout=stream, stderr=subprocess.STDOUT,
                                 timeout=timeout, check=False)
    try:
        row = json.loads(report.read_text())
        validate(row)
        hours, minutes = map(int, time.split(":"))
        requested = dict(date=date, hour=hours + minutes / 60, season=season, weather=weather,
                         quality=quality.capitalize(), traffic_level=traffic, camera_size=size, camera_pitch=-30,
                         street_seed=seed, place_seed=owner_seed)
        if row["place_pass"] != place_pass or process.returncode != (0 if row["completed"] else 2):
            raise ValueError("engine status or pass identity did not match the result")
        if row["completed"]:
            for side in ("effective_start", "effective_end"):
                cfg = row[side]
                for key in ("date", "season", "weather", "quality", "traffic_level", "camera_size", "camera_pitch", "place_seed"):
                    if cfg[key] != requested[key]:
                        raise ValueError(f"{side}: {key} was {cfg[key]!r}, expected {requested[key]!r}")
                if not cfg["clock_held"] or clock(cfg["hour"]) != time or cfg["seeds"]["sample"] != seed:
                    raise ValueError(f"{side}: clock or seed did not match the recipe")
        row["requested"] = requested
        report.write_text(json.dumps(row, ensure_ascii=False) + "\n")
    except (ValueError, KeyError, TypeError) as error:
        raise ValueError(f"{log.relative_to(ROOT)}: {error}") from error
    print(f"{report.relative_to(ROOT)} {row['status']}", file=sys.stderr)
    return row


def table(rows: list[dict]) -> None:
    print("| ID/dir | Date and clock/weather | Tier/traffic | Seeds | View mean | Ahead mean | Visible ahead | Local p50 | Actions placed/seen | Continuous ≥0.6 s | Gap p50/p90 | Phone verdict | Admission |")
    print("| --- | --- | --- | --- | ---: | ---: | ---: | ---: | --- | ---: | --- | --- | --- |")
    for r in rows:
        measurements = ["—"] * 8
        if r["status"] == "complete":
            measurements = [",".join(map(str, r["seeds"])) or "production",
                            *(f"{r[key]:.2f}" for key in ("view_mean", "ahead_mean", "visible_ahead_mean", "local_p50")),
                            f"{r['actions_placed']}/{r['actions_seen']}", str(r["continuous"]),
                            f"{r['gap_p50']:.2f}/{r['gap_p90']:.2f}"]
        verdict = r["phone_verdict"]
        if "rank" in r:
            verdict += f" (rank {r['rank']})"
        cells = [r["place_pass"], f"{r['date']} {r['clock']} {r['weather']}", f"{r['quality']}/{r['traffic']}",
                 *measurements, verdict, r["admission"]]
        print("| " + " | ".join(cells) + " |")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("passes", nargs="*")
    parser.add_argument("--read", nargs="+", type=Path)
    parser.add_argument("--matrix", choices=("core", "supplemental", "winter", "shortlist"))
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    parser.add_argument("--date", type=int, default=20260717)
    parser.add_argument("--clock", default="11:00")
    parser.add_argument("--season", choices=("summer", "winter"), default="summer")
    parser.add_argument("--weather", choices=("clear", "rain"), default="clear")
    parser.add_argument("--quality", choices=("low", "medium", "high", "ultra"), default="high")
    parser.add_argument("--traffic", choices=("low", "normal", "busy"), default="low")
    parser.add_argument("--size", type=int, choices=(40, 65), default=40)
    parser.add_argument("--seed", type=int, action="append")
    parser.add_argument("--production-owner-seeds", action="store_true")
    parser.add_argument("--repeat", type=int, default=1)
    parser.add_argument("--timeout", type=int, default=300)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    if args.repeat < 1 or args.timeout < 1 or any(s < 0 for s in args.seed or ()):
        parser.error("repeat and timeout must be positive, and seeds must be nonnegative")
    if not re.fullmatch(r"(?:[01][0-9]|2[0-3]):[0-5][0-9]", args.clock):
        parser.error("clock must be HH:MM")
    if args.read and (args.matrix or args.passes):
        parser.error("--read takes report files in place of a matrix or pass IDs")
    if args.matrix in ("shortlist", "winter") and not args.passes:
        parser.error("give the shortlisted sites and controls explicitly")
    if not (args.read or args.matrix or args.passes):
        parser.error("give one or more passes, a matrix, or --read files")
    try:
        if args.read:
            rows = [read_report(path) for path in args.read]
        else:
            OUTPUT.mkdir(parents=True, exist_ok=True)
            sites = args.passes or (IDS + CONTROLS if args.matrix == "supplemental" else IDS)
            passes = list(dict.fromkeys(p for s in sites for p in ((s + "a", s + "b") if s in IDS + CONTROLS else (s,))))
            if any(not PASS.fullmatch(p) for p in passes):
                raise ValueError("invalid pass ID")
            seeds = args.seed or SEEDS
            rows = []
            controls_done = set()
            for selected, *config in scenarios(args.matrix, passes, args):
                for p in selected:
                    for seed in seeds:
                        for _ in range(args.repeat):
                            rows.append(run(args.godot, p, seed, seed, *config, args.timeout))
                    if args.production_owner_seeds and p[:-1] not in controls_done:
                        control = run(args.godot, p, seeds[0], -1, *config, args.timeout)
                        rows.append(control)
                        if control["completed"]:
                            controls_done.add(p[:-1])
        summary = summarise(rows)
        if args.json:
            print(json.dumps(summary, ensure_ascii=False, indent=2))
        else:
            table(summary)
    except (KeyError, TypeError, ValueError, OSError, subprocess.TimeoutExpired) as error:
        print(f"place_exposure: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
