#!/usr/bin/env python3
"""The beat of the street: how often something staged happens on a drive, and how often it repeats.

    python3 -I tools/street_beat.py REPORT.json [...]
    python3 -I tools/street_beat.py --before OLD.json [...] --after NEW.json [...]
    python3 -I tools/street_beat.py --districts REPORT.json [...] [--json OUT.json]

Reads the JSON reports of tools/street_sample.sh, which prints this table after its own. A moment
counts once the player could read it. Only staged ones count (docs/design/eventful-drives.md, pack 1):
  big    a scene with police, the ambulance or the fire engine, the wedding
  small  a delivery van, a bump, a club's performance, a scooter's wipeout, phone stop or convoy
         or a surprise of a place scene
People who jump out of the player's own way are printed apart: the player makes those happen.

Columns, per route and hour, over all its seeds:
  small, big, /min   moments seen, and both together per moving minute
  quiet s            the longest stretch without one, the drive's start and end included
  repeats            the same kind seen twice within KIND_GAP s
  missed             placed on the street and never seen
  no room            tries that found no spot on the way (0 in reports from before the beat)

--districts reads drives of tools/street_districts.sh. Each second and each moment belongs to the district
(game/data/districts.json) the car was in then, so a way that cuts through the next district counts there:
  /min, +-           moments per minute, and one standard error of a count that small
  staged             the same without the roof loads, which only fill a street that stayed empty
  kinds              different kinds seen
  dull %             the share of the driving when the last moment was more than DULL s ago
  worst s            the longest stretch without a moment that ended, or was cut off, in the district
  people             walkers and crowds in the picture, mean over the drives that were sent there
--json writes the same rows, and each dull stretch with its way, for a map.
"""
from collections import Counter, defaultdict
import json
from pathlib import Path
import sys

KIND_GAP = 300.0
DULL = 60.0
DISTRICTS = Path(__file__).resolve().parents[1] / "game/data/districts.json"
ROAD_OWNERS = ("crash_scenes", "road_life", "place_scenes")
SMALL_FAMILIES = {"running_club", "cycling_pack", "scooter_mob", "scooter_wipeout", "scooter_phone"}


def size_of(event):
    """"big", "small" or None. The families decide, so a report from before the beat, which filed the
    clubs and scooters as background, counts the same way."""
    if event["owner"] in ROAD_OWNERS:
        return {"major_authored": "big", "small_authored": "small"}.get(event["category"])
    return "small" if event["family"] in SMALL_FAMILIES else None


def seen_at(event):
    if event["owner"] in ROAD_OWNERS:
        return event["moment_times"].get("exposed")
    return event["times"].get("exposed", event["moment_times"].get("exposed"))


def read(path):
    with open(path, encoding="utf-8") as report:
        run = json.load(report)
    seen, missed, dives = [], Counter(), 0
    for event in run["instances"].values():
        size = size_of(event)
        at = seen_at(event)
        if event["family"] == "walker_dive":
            dives += at is not None
        if size is None:
            continue
        if at is not None:
            seen.append((at, size, event["family"]))
        elif "placed" in event["times"]:
            missed[event["family"]] += 1
    seen.sort()
    marks = [0.0, *(at for at, _, _ in seen), run["elapsed_seconds"]]
    last, repeats = {}, Counter()
    for at, _, family in seen:
        if at - last.get(family, -KIND_GAP) < KIND_GAP:
            repeats[family] += 1
        last[family] = at
    config = run["effective_start"]
    minutes = round(float(config["hour"]) * 60)
    return {"key": (config["route"], f"{minutes // 60:02}:{minutes % 60:02}"), "moving": run["moving_seconds"],
            "seen": seen, "quiet": max(b - a for a, b in zip(marks, marks[1:])), "repeats": repeats,
            "missed": missed, "no_room": Counter(run.get("no_room", {})), "dives": dives}


def table(title, paths):
    groups = defaultdict(list)
    for path in paths:
        drive = read(path)
        groups[drive["key"]].append(drive)
    print(title)
    print(f"{'Route':14}{'Hour':7}{'Drives':>7}{'Min':>6}{'Small':>7}{'Big':>5}{'/min':>7}{'Quiet s':>9}"
          f"{'Repeats':>9}{'Missed':>8}{'No room':>9}{'Dives':>7}")
    for (route, hour), drives in sorted(groups.items()):
        sizes = Counter(size for drive in drives for _, size, _ in drive["seen"])
        minutes = sum(drive["moving"] for drive in drives) / 60.0
        counts = [sum(sum(drive[key].values()) for drive in drives) for key in ("repeats", "missed", "no_room")]
        print(f"{route:14}{hour:7}{len(drives):7}{minutes:6.1f}{sizes['small']:7}{sizes['big']:5}"
              f"{sizes.total() / minutes:7.2f}{max(drive['quiet'] for drive in drives):9.0f}"
              f"{counts[0]:9}{counts[1]:8}{counts[2]:9}{sum(drive['dives'] for drive in drives):7}")
    drives = [drive for group in groups.values() for drive in group]
    kinds = Counter(family for drive in drives for _, _, family in drive["seen"])
    for label, rows in (("Seen", kinds), *((name, sum((drive[key] for drive in drives), Counter()))
                        for name, key in (("Repeats", "repeats"), ("Missed", "missed"), ("No room", "no_room")))):
        print(f"{label}: " + (", ".join(f"{kind} {count}" for kind, count in rows.most_common()) or "none"))


def holds(area, x, z):
    """Whether the polygon [x, z, x, z, ...] holds the point (even-odd rule)."""
    inside = False
    points = list(zip(area[::2], area[1::2]))
    for (ax, az), (bx, bz) in zip(points, points[1:] + points[:1]):
        if (az > z) != (bz > z) and x < (bx - ax) * (z - az) / (bz - az) + ax:
            inside = not inside
    return inside


def districts(paths, out=None):
    areas = json.loads(DISTRICTS.read_text(encoding="utf-8"))["districts"]
    where = {}

    def district(x, z):
        key = (x, z)
        if key not in where:
            where[key] = next((d["id"] for d in areas if any(holds(a, x, z) for a in d["areas"])), "")
        return where[key]

    rows = defaultdict(lambda: {"seconds": 0.0, "dull": 0.0, "worst": 0.0, "seen": Counter(), "big": 0,
                                "hours": defaultdict(lambda: [0.0, 0]), "people": [], "drives": 0})
    stretches, blocked = [], defaultdict(Counter)
    for path in paths:
        drive = read(path)
        with open(path, encoding="utf-8") as report:
            run = json.load(report)
        trail = run.get("trail", [])
        if not trail:
            sys.exit(f"street_beat: {path} has no trail, drive it with tools/street_districts.sh")
        sent, hour = drive["key"][0].removeprefix("district:"), drive["key"][1]
        rows[sent]["drives"] += 1
        rows[sent]["people"].append(sum(run["people"][who]["mean_in_view"] for who in ("pedestrians", "crowds")))
        blocked[sent].update(drive["no_room"])

        def at(seconds):
            return min(trail, key=lambda point: abs(point[0] - seconds))

        times = [0.0, *(when for when, _, _ in drive["seen"])]
        for when, size, family in drive["seen"]:
            row = rows[district(*at(when)[1:])]
            row["seen"][family] += 1
            row["big"] += size == "big"
            row["hours"][hour][1] += 1
        last = 0
        for (now, x, z), after in zip(trail, [*(point[0] for point in trail[1:]), run["elapsed_seconds"]]):
            while last + 1 < len(times) and times[last + 1] <= now:
                last += 1
            row = rows[district(x, z)]
            row["seconds"] += after - now
            row["hours"][hour][0] += after - now
            row["dull"] += (after - now) * (now - times[last] > DULL)
            row["worst"] = max(row["worst"], after - times[last])
        for a, b in zip(times, [*times[1:], run["elapsed_seconds"]]):
            if b - a > DULL:
                stretches.append({"seconds": round(b - a), "hour": hour, "sent": sent,
                                  "way": [point[1:] for point in trail if a <= point[0] <= b]})
    result = []
    for name, row in rows.items():
        if not name or row["seconds"] < 60.0:
            continue
        minutes, count = row["seconds"] / 60.0, row["seen"].total()
        staged = sum(n for family, n in row["seen"].items() if not family.startswith("roof_"))
        result.append({"district": name, "minutes": round(minutes, 1), "moments": count, "big": row["big"],
                       "rate": count / minutes, "error": max(count, 1) ** 0.5 / minutes, "staged": staged / minutes,
                       "kinds": len({f if not f.startswith("roof_") else "roof" for f in row["seen"]}),
                       "dull": 100.0 * row["dull"] / row["seconds"], "worst": round(row["worst"]),
                       "people": sum(row["people"]) / max(len(row["people"]), 1),
                       "hours": {hour: [round(s / 60.0, 1), n] for hour, (s, n) in sorted(row["hours"].items())},
                       "seen": dict(row["seen"].most_common()), "no_room": dict(blocked[name].most_common())})
    result.sort(key=lambda row: row["staged"])
    hours = sorted({hour for row in result for hour in row["hours"]})
    print(f"{'District':14}{'Min':>6}{'Seen':>6}{'Big':>5}{'/min':>7}{'+-':>6}{'Staged':>8}{'Kinds':>7}{'Dull %':>8}"
          f"{'Worst s':>9}{'People':>8}" + "".join(f"{hour:>8}" for hour in hours))
    for row in result:
        by_hour = "".join(f"{n / m:8.2f}" if (m := row["hours"].get(hour, [0, 0])[0]) >= 3 else f"{'-':>8}"
                          for hour in hours for n in [row["hours"].get(hour, [0, 0])[1]])
        print(f"{row['district']:14}{row['minutes']:6.1f}{row['moments']:6}{row['big']:5}{row['rate']:7.2f}{row['error']:6.2f}"
              f"{row['staged']:8.2f}{row['kinds']:7}{row['dull']:8.0f}{row['worst']:9}{row['people']:8.1f}{by_hour}")
    if out:
        Path(out).write_text(json.dumps({"districts": result, "stretches": stretches}), encoding="utf-8")


def main(args):
    if not args or args[0] in ("-h", "--help"):
        print(__doc__)
        return 0 if args else 2
    if args[0] == "--before":
        if "--after" not in args:
            print("street_beat: --before needs --after", file=sys.stderr)
            return 2
        split = args.index("--after")
        table("Before", args[1:split])
        print()
        table("After", args[split + 1:])
    elif args[0] == "--districts":
        out = None
        if "--json" in args:
            split = args.index("--json")
            out = args[split + 1]
            args = args[:split] + args[split + 2:]
        districts(args[1:], out)
    else:
        table("The beat (docs/design/eventful-drives.md)", args)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
