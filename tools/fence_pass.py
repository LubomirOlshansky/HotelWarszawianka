"""Decide which mapped fences can be left out of the built city.

    python3 -I tools/fence_pass.py             # refresh remove in game/data/fence_answers.json
    python3 -I tools/fence_pass.py --check     # fail if a removed id names a protected line (a hazard, a hand-kept
                                               # fence); a list older than the map is only a note
    python3 -I tools/fence_pass.py --report    # print the refreshed plan without writing
    python3 -I tools/fence_pass.py --selftest  # synthetic geometry and protections

Reads the committed centrum.json. The answer file is the only output.
"""

import argparse
from collections import Counter, defaultdict
from dataclasses import dataclass
import json
import math
from pathlib import Path
import sys
import tempfile

TOOLS = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))

from object_types import (
    LOOKS, KEEP_HEIGHT, KINDS, PARALLEL, SITE_WALLS, angle_off, length, pairs, seg_dist, stable_id,
)

GAME = TOOLS.parent / "game"
ANSWERS = GAME / "data/fence_answers.json"
LINE_KEYS = set("k p ty tc sc hs h ft g ge fv2 hz st m src".split())
KEEP_TYPES = set("stadium_fence rail_tram parapet_concrete deck_railing rail_waterfront "
                 "guard_rail low_wall hoarding basin_rim removed".split())
# A mapped railing between tram tracks this short, with no other one near its ends, closes nothing: from
# behind the car it reads as scrap left on the pavement (Ratusz, 2026-12-31). STAIR: its reason is a flight of steps.
LOOSE_TYPES = {"rail_tram", "rail_street", "bars_black"}
LOOSE, LOOSE_RUN, LOOSE_GAP, TRACK, STAIR = 12.0, 24.0, 8.0, 8.0, 4.0


class Segments:
    """Index segments by the 10 m cells in their bounds, with optional padding."""

    def __init__(self):
        self.cells = defaultdict(list)

    @staticmethod
    def keys(a, b, pad):
        for x in range(math.floor((min(a[0], b[0]) - pad) / 10), math.floor((max(a[0], b[0]) + pad) / 10) + 1):
            for z in range(math.floor((min(a[1], b[1]) - pad) / 10), math.floor((max(a[1], b[1]) + pad) / 10) + 1):
                yield x, z

    def add(self, pts, tag, pad=0.0):
        for a, b in zip(pts, pts[1:]):
            if a == b:
                continue
            segment = (a, b, tag, math.atan2(b[1] - a[1], b[0] - a[0]))
            for key in self.keys(a, b, pad):
                self.cells[key].append(segment)

    def near(self, pt, radius=0.0):
        seen = set()
        for key in self.keys(pt, pt, radius):
            for segment in self.cells.get(key, ()):
                if id(segment) not in seen:
                    seen.add(id(segment))
                    yield segment


def samples(pts):
    for a, b in zip(pts, pts[1:]):
        count = math.ceil(math.dist(a, b) / 2.0)
        direction = math.atan2(b[1] - a[1], b[0] - a[0])
        for i in range(count):
            t = (i + 0.5) / count
            yield (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t), direction


def close_parallel(pt, direction, segment, distance):
    a, b, _, bearing = segment
    return angle_off(direction, bearing) < PARALLEL and seg_dist(pt, a, b) < distance


def stadium_line(line, pts):
    """Match CityBarriers.stadium_fence_line, including its untagged perimeter pieces."""
    if (line["k"] != "fence" or line.keys() & {"h", "hz", "ft", "st"}
            or line.get("ty") not in {"mesh_panel", "chain_link", "fence_plain", "stadium_fence"}):
        return False
    center = tuple(sum(axis) / len(pts) for axis in zip(*pts))
    return 195.0 <= math.dist(center, (1480.5, -605.1)) <= 345.0


@dataclass
class Line:
    id: str
    kind: str
    type: str
    pts: list
    metres: float
    height: float
    eligible: bool
    loose: bool
    tagged: bool
    drawn: bool


def barrier_rows(data, overrides, hard):
    items = overrides.get("items", {})
    protected = set(items) | overrides.get("hard_lines", {}).keys() | overrides.get("types", {}).keys() | hard.keys()
    for line in data["lines"]:
        kind, flat = line["k"], line["p"]
        pts = pairs(flat)
        if kind not in KINDS:
            continue
        sid = stable_id(kind, flat)
        ty = line.get("ty", "")
        site = next((style for point, style in SITE_WALLS if pts and math.dist(pts[0], point) < 0.5), None)
        drawn = ty != "removed" and site != "" and items.get(sid, [None])[0] != "REMOVE"
        metres = length(pts)
        default_height = LOOKS.get(ty, {}).get("h", KEEP_HEIGHT.get(ty, 1.9 if kind == "wall" else 0.0))
        height = line.get("h") or line.get("hs") or default_height
        free = (len(pts) >= 2 and drawn and sid not in protected and site is None and not line.keys() - LINE_KEYS
                and not line.keys() & {"hz", "st"} and line.get("tc") not in {"photo", "override"})
        loose = free and line.get("ft") == "railing" and ty in LOOSE_TYPES and metres < LOOSE
        eligible = (free and ty not in KEEP_TYPES and not ty.startswith("balustrade") and not stadium_line(line, pts)
                    and (kind == "fence" or (kind == "wall" and metres < 6.0)))
        yield Line(sid, kind, ty or "(untyped)", pts, metres, height, eligible, loose, line.get("tc") == "tag", drawn)


def double_witness(other, row, removed):
    return other.id != row.id and other.id not in removed and (
        other.kind == "hedge" or (other.kind == "wall" and other.height >= 1.2)
        or (other.kind == "fence" and other.metres >= row.metres))


def evidence(i, rows, barriers, houses, roads, removed):
    """Each rule needs its own evidence. One particular barrier must cover a duplicate."""
    row = rows[i]
    points = list(samples(row.pts))
    if not points:
        return set(), set()
    doubles = Counter()
    rules = set()
    if row.kind == "fence":
        for pt, direction in points:
            doubles.update({s[2] for s in barriers.near(pt, 1.8)
                            if double_witness(rows[s[2]], row, removed) and close_parallel(pt, direction, s, 1.8)})
        if sum(any(close_parallel(pt, direction, s, 1.6) for s in houses.near(pt, 1.6))
               for pt, direction in points) / len(points) > 0.7:
            rules.add("house")
    if not row.tagged:
        if row.metres < 6.0 and all(
                all(seg_dist(end, a, b) > 1.5 for a, b, j, _ in barriers.near(end, 1.5) if j != i)
                and all(seg_dist(end, a, b) > 1.5 for a, b, _, _ in houses.near(end, 1.5))
                for end in (row.pts[0], row.pts[-1])):
            rules.add("crumb")
        if row.kind == "fence" and sum(any(seg_dist(pt, a, b) < half_width - 0.3
                                           for a, b, half_width, _ in roads.near(pt))
                                      for pt, _ in points) / len(points) > 0.5:
            rules.add("road")
    witnesses = {rows[j].id for j, count in doubles.items() if count / len(points) > 0.7}
    if witnesses:
        rules.add("double")
    return witnesses, rules


def loose_railings(data, rows, barriers):
    """The short railings by the tram tracks that belong to nothing longer."""
    tracks, stairs = Segments(), Segments()
    for flat in data.get("trams", []):
        tracks.add(pairs(flat["p"] if isinstance(flat, dict) else flat), None, TRACK)
    for flight in data.get("steps", []):
        stairs.add(pairs(flight["p"]), None, STAIR)
    out = set()
    for i, row in enumerate(rows):
        if not row.loose:
            continue
        near = {s[2] for end in (row.pts[0], row.pts[-1]) for s in barriers.near(end, LOOSE_GAP)
                if s[2] != i and seg_dist(end, s[0], s[1]) < LOOSE_GAP}
        if (all(rows[j].kind == "fence" for j in near)
                and all(seg_dist(end, s[0], s[1]) > 1.5 for end in (row.pts[0], row.pts[-1])
                        for s in barriers.near(end, 1.5) if s[2] != i)
                and row.metres + sum(rows[j].metres for j in near) < LOOSE_RUN
                and any(seg_dist(row.pts[0], s[0], s[1]) < TRACK for s in tracks.near(row.pts[0]))
                and not any(seg_dist(end, s[0], s[1]) < STAIR for end in row.pts for s in stairs.near(end))):
            out.add(i)
    return out


def plan(data, overrides, hard):
    rows = list(barrier_rows(data, overrides, hard))
    barriers, houses, roads = Segments(), Segments(), Segments()
    groups = defaultdict(list)
    for i, row in enumerate(rows):
        if row.drawn:
            barriers.add(row.pts, i)
        groups[row.id].append(i)
    for building in data.get("buildings", []):
        pts = pairs(building["p"])
        if pts and not building.get("br"):
            houses.add(pts + pts[:1], None)
    for road in data.get("roads", []):
        if not road.get("bridge") and not road.get("tunnel"):
            half_width = road["w"] / 2
            roads.add(pairs(road["p"]), half_width, half_width)
    loose = loose_railings(data, rows, barriers)
    removed = {}
    retained = set()
    report = defaultdict(lambda: [0, 0.0])
    for sid, indices in groups.items():
        if all(i in loose for i in indices):
            removed[sid] = ["loose", round(sum(rows[i].metres for i in indices), 2)]
            for i in indices:
                report["loose", rows[i].type][0] += 1
                report["loose", rows[i].type][1] += rows[i].metres
    # Shorter lines give way first. A witness of a removed duplicate must survive the whole pass.
    for sid, indices in sorted(groups.items(), key=lambda group: (min(rows[i].metres for i in group[1]), group[0])):
        if sid in removed or sid in retained or not all(rows[i].eligible for i in indices):
            continue
        tests = [evidence(i, rows, barriers, houses, roads, removed) for i in indices]
        common = set.intersection(*(rules for _, rules in tests))
        rule = next((key for key in ("double", "house", "crumb", "road") if key in common), None)
        if rule is None:
            continue
        if rule == "double":
            retained.update(min(witnesses) for witnesses, _ in tests)
        removed[sid] = [rule, round(sum(rows[i].metres for i in indices), 2)]
        for i in indices:
            count = report[rule, rows[i].type]
            count[0] += 1
            count[1] += rows[i].metres
    return dict(sorted(removed.items())), report


def blocked(data, overrides, answers):
    """The listed ids that a protected line carries today. An id that left the map does no harm."""
    listed = answers["remove"]
    return sorted({row.id for row in barrier_rows(data, overrides, answers["hard"])
                   if row.id in listed and row.drawn and not (row.eligible or row.loose)})


def selftest():
    def fence(p, **extra):
        return dict(k="fence", p=p, ty="fence_plain", **extra)

    double = fence([0, 0, 12, 0], tc="tag")
    witness = fence([-2, 1, 14, 1])
    house = fence([20, 11, 32, 11], tc="tag")
    crumb = dict(k="wall", p=[40, 0, 44, 0], ty="wall_plaster")
    road = fence([50, 0, 63, 0])
    building = {"p": [18, 0, 34, 0, 34, 10, 18, 10]}
    street = {"p": [48, 0, 65, 0], "w": 4}
    data = {"lines": [double, witness, house, crumb, road], "roads": [street], "buildings": [building]}

    def sid(line):
        return stable_id(line["k"], line["p"])

    expected = {sid(double): ["double", 12.0], sid(house): ["house", 12.0],
                sid(crumb): ["crumb", 4.0], sid(road): ["road", 13.0]}
    assert plan(data, {}, {})[0] == expected, "one removal per rule, with the duplicate witness retained"
    assert plan(dict(data, lines=list(reversed(data["lines"]))), {}, {})[0] == expected, "stable order"
    for row in (dict(road, hz="drop"), dict(road, st="fence_railing"), dict(road, tc="photo"),
                dict(road, tc="override"), dict(road, tc="tag"), dict(road, ground_work=True),
                dict(road, ty="balustrade_rail"), dict(road, ty="guard_rail")):
        assert not plan(dict(data, lines=[row]), {}, {})[0], row
    for key in ("items", "hard_lines", "types"):
        assert not plan(dict(data, lines=[road]), {key: {sid(road): ["HARD"]}}, {})[0], key
    assert not plan(dict(data, lines=[road]), {}, {sid(road): "owner exception"})[0]
    assert not plan(dict(data, lines=[road, dict(road, tc="photo", p=[50, 0.2, 63, 0.2])]), {}, {})[0]
    assert not plan(dict(data, lines=[road, dict(road, p=[56.5, 0])]), {}, {})[0], "shared street id"
    assert not plan(dict(data, roads=[dict(street, bridge=True)], lines=[road]), {}, {})[0]
    assert not plan(dict(data, lines=[dict(crumb, p=[40, 0, 46, 0])]), {}, {})[0]
    assert not plan(dict(data, lines=[crumb, fence([39, 0, 39, -8])]), {}, {})[0], "attached end"
    assert not plan(dict(data, lines=[dict(house, p=[19, 11, 19, 23])]), {}, {})[0], "perpendicular wall"
    assert not plan(dict(data, lines=[double, dict(witness, k="wall", h=1.19)]), {}, {})[0]
    assert plan(dict(data, lines=[double, dict(witness, k="wall", hs=1.2)]), {}, {})[0] == {sid(double): ["double", 12.0]}
    assert plan(dict(data, lines=[double, dict(witness, k="hedge")]), {}, {})[0] == {sid(double): ["double", 12.0]}
    assert not plan({"lines": [fence([1728, -605, 1732, -605])]}, {}, {})[0], "stadium perimeter"
    listed = {"remove": {sid(road): ["road", 13.0], "barrier:fence:9:9": ["crumb", 1.0]}, "hard": {}}
    assert not blocked(dict(data, lines=[road]), {}, listed)
    assert blocked(dict(data, lines=[dict(road, hz="drop")]), {}, listed) == [sid(road)]
    piece = dict(k="fence", p=[0, 0, 9, 0], ty="rail_tram", ft="railing", tc="tag")
    by_track = {"lines": [piece], "trams": [[-20, 3, 40, 3]]}
    assert plan(by_track, {}, {})[0] == {sid(piece): ["loose", 9.0]}, "a railing alone between the tracks"
    assert not plan(dict(by_track, trams=[]), {}, {})[0], "no track"
    assert not plan(dict(by_track, steps=[{"p": [10, 0, 12, 0]}]), {}, {})[0], "a stair's railing"
    assert not plan(dict(by_track, lines=[piece, dict(piece, p=[12, 0, 40, 0])]), {}, {})[0], "a gap in a long row"
    assert not blocked(by_track, {}, {"remove": {sid(piece): ["loose", 9.0]}, "hard": {}})
    start = SITE_WALLS[0][0]
    assert not plan({"lines": [fence([*start, start[0] + 4, start[1]])]}, {}, {})[0], "site wall"
    print("fence_pass: selftest OK")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--selftest", action="store_true")
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--report", action="store_true")
    args = parser.parse_args()
    if args.selftest:
        selftest()
        return 0
    answers = json.loads(ANSWERS.read_text(encoding="utf-8"))
    data = json.loads((GAME / "map/centrum.json").read_text(encoding="utf-8"))
    overrides = json.loads((GAME / "data/road_objects.json").read_text(encoding="utf-8"))
    removed, report = plan(data, overrides, answers["hard"])
    print(f"fence_pass: {len(removed)} ids, {sum(count for count, _ in report.values())} lines, "
          f"{sum(metres for _, metres in report.values()):.1f} m")
    if not args.check:
        for (rule, ty), (count, metres) in sorted(report.items()):
            print(f"  {rule:<6} {ty:<22} {count:>4} {metres:>8.1f} m")
    if args.check:
        kept = blocked(data, overrides, answers)
        if kept:
            print("fence_pass: FAIL: remove names protected lines: " + ", ".join(kept[:8]))
            return 1
        if answers["remove"] != removed:
            print("fence_pass: note: the map moved on since the list was made; python3 -I tools/fence_pass.py refreshes it")
        print("fence_pass: check OK")
    elif not args.report and answers["remove"] != removed:
        answers["remove"] = removed
        # Keep the reviewable rows compact and leave the owner's values intact.
        header = json.dumps({key: value for key, value in answers.items() if key != "remove"}, indent=2, ensure_ascii=False)
        records = ",\n".join(f"    {json.dumps(sid)}: {json.dumps(answer)}" for sid, answer in removed.items())
        with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=ANSWERS.parent, delete=False) as f:
            pending = Path(f.name)
            try:
                f.write(header[:-2] + ',\n  "remove": {\n' + records + "\n  }\n}\n")
                f.close()
                pending.chmod(ANSWERS.stat().st_mode & 0o777)
                pending.replace(ANSWERS)
            finally:
                pending.unlink(missing_ok=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
