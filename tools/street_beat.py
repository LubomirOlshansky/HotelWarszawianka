#!/usr/bin/env python3
"""The beat of the street: how often something staged happens on a drive, and how often it repeats.

    python3 -I tools/street_beat.py REPORT.json [...]
    python3 -I tools/street_beat.py --before OLD.json [...] --after NEW.json [...]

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
"""
from collections import Counter, defaultdict
import json
import sys

KIND_GAP = 300.0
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
    else:
        table("The beat (docs/design/eventful-drives.md)", args)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
