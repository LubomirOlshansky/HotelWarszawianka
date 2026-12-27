"""Reconcile visible traffic signal heads with the finished lane graph (SF-01).

    python3 -I tools/signal_bindings.py --check [MAP.json]
    python3 -I tools/signal_bindings.py --report [MAP.json]
    python3 -I tools/signal_bindings.py --apply [MAP.json]
    python3 -I tools/signal_bindings.py --selftest

The default map is game/map/centrum.json. --report emits Markdown on stdout.
--apply replaces only the JSON value graph.poles. The Python apply(data) pass
changes that same field in memory. Old pole pairs are used only for the report.
"""
import argparse
from collections import Counter, defaultdict
from dataclasses import dataclass
import json
import math
import os
from pathlib import Path
import re
import tempfile


CELL = 32
RADIUS = 30
AXIS_LIMIT = 35
SCORE_GAP = 3
GROUND = ("ground", 0)
UNBOUND = (-1, 0)
KIT_OFFSETS = (1.0, 1.6, 2.2)
DEFAULT_MAP = Path(__file__).resolve().parents[1] / "game" / "map" / "centrum.json"


@dataclass(frozen=True)
class Stop:
    pos: tuple
    tangent: tuple
    controller: int
    group: int
    edge: int
    distance: float
    road: str
    level: tuple
    kerbs: tuple

    @property
    def pair(self):
        return self.controller, self.group


@dataclass(frozen=True)
class Pole:
    pos: tuple
    yaw: float
    level: tuple | None = GROUND

    @property
    def front(self):
        return math.sin(self.yaw), math.cos(self.yaw)


@dataclass(frozen=True)
class Candidate:
    stop: Stop
    distance: float
    angle: float
    facing: bool
    kerb_gap: float
    same_level: bool

    @property
    def eligible(self):
        return self.same_level and self.angle <= AXIS_LIMIT

    @property
    def score(self):
        return self.distance + 0.2 * self.angle


class Grid:
    def __init__(self):
        self.cells = defaultdict(list)

    def add(self, row, a, b=None, pad=0):
        b = a if b is None else b
        for cell in self.cover(a, b, pad):
            self.cells[cell].append(row)

    def near(self, at, radius):
        for cell in self.cover(at, at, radius):
            yield from self.cells.get(cell, ())

    @staticmethod
    def cover(a, b, pad):
        xs, zs = zip(a, b)
        for x in range(math.floor((min(xs) - pad) / CELL), math.floor((max(xs) + pad) / CELL) + 1):
            for z in range(math.floor((min(zs) - pad) / CELL), math.floor((max(zs) + pad) / CELL) + 1):
                yield x, z


def points(flat):
    return list(zip(flat[::2], flat[1::2]))


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1]


def delta(a, b):
    return a[0] - b[0], a[1] - b[1]


def axis_error(a, b):
    return math.degrees(math.acos(min(1.0, abs(dot(a, b)))))


def edge_level(edge):
    if edge.get("tn", -1) >= 0:
        return "tunnel", edge["tn"]
    if edge.get("dk", -1) >= 0:
        return "deck", edge["dk"]
    if edge.get("br") or edge.get("bridge"):
        return "bridge", -1
    return GROUND


def stop_records(graph):
    """Yield directed stops sampled by cumulative polyline distance, as in LaneGraph."""
    for index, edge in enumerate(graph.get("edges", ())):
        if not edge.get("st"):
            continue
        p = points(edge["p"])
        segments = []
        run = 0.0
        for a, b in zip(p, p[1:]):
            length = math.dist(a, b)
            if length:
                segments.append((run, length, a, b))
                run += length
        if not segments:
            raise ValueError(f"edge {index} has stops on an empty polyline")
        half_lane = edge.get("lw", 3.25) / 2
        first = edge.get("o", 0) - half_lane
        last = first + 2 * half_lane * edge.get("n", 1)
        for s, controller, group in edge["st"]:
            start, length, a, b = next((seg for seg in segments if s < seg[0] + seg[1]), segments[-1])
            dx, dz = delta(b, a)
            t = max(0.0, min(1.0, (s - start) / length))
            yield Stop((a[0] + t * dx, a[1] + t * dz), (dx / length, dz / length),
                       controller, group, index, s, edge.get("name", ""), edge_level(edge), (first, last))


def nearby(pole, stops):
    """Keep all radius hits for diagnostics before level, axis and group filtering."""
    for stop in stops:
        distance = math.dist(pole.pos, stop.pos)
        if distance <= RADIUS:
            front = pole.front
            dx, dz = stop.tangent
            lateral = dot(delta(pole.pos, stop.pos), (-dz, dx))
            yield Candidate(stop, distance, axis_error(front, stop.tangent),
                            dot(front, stop.tangent) < 0,
                            min(abs(lateral - kerb) for kerb in stop.kerbs),
                            stop.level == pole.level)


def candidate_key(hit):
    # The score sets order and the 3 m margin. Facing and kerb fit break equal scores.
    return hit.score, not hit.facing, hit.kerb_gap, hit.stop.edge, hit.stop.distance


def by_group(hits):
    distinct = {}
    for hit in sorted(hits, key=candidate_key):
        distinct.setdefault(hit.stop.pair, hit)
    return list(distinct.values())


def candidate_bindings(pole, stops):
    """Check local stops for level and alignment and grade their directed kerb fit."""
    return list(nearby(pole, stops.near(pole.pos, RADIUS)))


def approach_anchor(stop):
    """A source stop's geometry survives graph edge and controller renumbering."""
    return [*stop.pos, *stop.tangent, stop.road]


def resolve_binding(pole, candidates, source):
    """Resolve source provenance first, then geometry. Return (pair, reason)."""
    if source.get("decorative"):
        return UNBOUND, "decorative"
    if source.get("unbound"):
        return UNBOUND, "override"
    if not candidates:
        return UNBOUND, "no_stop"
    aligned = [hit for hit in candidates if hit.angle <= AXIS_LIMIT]
    level = [hit for hit in aligned if hit.eligible]
    anchor = source.get("approach")
    if anchor:
        confirmed = by_group(hit for hit in level if hit.stop.road == anchor[4]
                             and math.dist(hit.stop.pos, anchor[:2]) <= 1
                             and dot(hit.stop.tangent, anchor[2:4]) >= math.cos(math.radians(10)))
        if len(confirmed) == 1:
            return confirmed[0].stop.pair, "source"
    if not aligned:
        return UNBOUND, "axis"
    if not level:
        return UNBOUND, "level"
    choices = by_group(level)
    if len(choices) > 1 and choices[1].score - choices[0].score < SCORE_GAP:
        return UNBOUND, "ambiguous"
    return choices[0].stop.pair, "local"


def raised_geometry(data):
    """Index non-ground road corridors, including decks with missing road-level tags."""
    grid = Grid()
    rows = [(r, edge_level(r), r.get("w", 0) / 2 + abs(r.get("c", 0)))
            for r in data.get("roads", ()) if edge_level(r) != GROUND]
    for level, geometry in (
        ("deck", data.get("decks", {})), ("tunnel", data.get("tunnels", {})),
    ):
        for part in geometry.get("pieces", ()):
            if level != "deck" or part.get("k") == "road":
                rows.append((part, (level, part.get("g", -1)), max(part.get("l", 0), part.get("r", 0))))
    for row, level, width in rows:
        p = points(row["p"])
        for a, b in zip(p, p[1:]):
            length = math.dist(a, b)
            if length:
                dx, dz = delta(b, a)
                reach = width + 2.2
                grid.add((a, (dx / length, dz / length), length, reach, level), a, b, reach)
    return grid


def raised_levels(grid, at, front):
    for a, tangent, length, reach, level in grid.near(at, 0):
        if axis_error(front, tangent) > AXIS_LIMIT:
            continue
        offset = delta(at, a)
        s = max(0, min(length, dot(offset, tangent)))
        if math.hypot(offset[0] - s * tangent[0], offset[1] - s * tangent[1]) <= reach:
            yield level


def levelled_stops(data, geometry):
    for stop in stop_records(data["graph"]):
        if stop.level == ("bridge", -1):
            decks = {level for level in raised_levels(geometry, stop.pos, stop.tangent) if level[0] == "deck"}
            if len(decks) == 1:
                stop = Stop(stop.pos, stop.tangent, *stop.pair, stop.edge, stop.distance,
                            stop.road, decks.pop(), stop.kerbs)
        yield stop


def legacy_kit(data):
    """Index the kerb positions encoded by the crossing kit's two-point stop markings.

    The stop endpoint, exact outward offset and perpendicular front together
    identify the generator. See the migration audit for crossings whose final
    markings no longer give a match.
    """
    grid = Grid()
    for line in data.get("markings", ()):
        if line["k"] != "stop" or len(line["p"]) != 4 or edge_level(line) != GROUND:
            continue
        a, b = points(line["p"])
        width = math.dist(a, b)
        if width < 4.0:
            continue
        vx, vz = delta(b, a)
        right = vx / width, vz / width
        for end, sign in ((a, -1), (b, 1)):
            rx, rz = right[0] * sign, right[1] * sign
            for offset in KIT_OFFSETS:
                at = end[0] + offset * rx, end[1] + offset * rz
                grid.add((at, (-rz, rx)), at, pad=0.04)
    return grid


def kit_match(pole, grid):
    front = pole.front
    return any(math.dist(pole.pos, at) <= 0.04 and dot(front, expected) >= 0.9999
               for at, expected in grid.near(pole.pos, 0))


def pole_key(row):
    return row["x"], row["z"], row["yaw"]


def sources_for(data):
    return {pole_key(row): row for row in data.get("signal_sources", ())}


def replace_signals(data, flat, old_rows):
    """Carry source identity with each surviving triple through a move or filter."""
    sources = sources_for(data)
    if sources or flat != data.get("signals", []):
        kit = legacy_kit(data)
        kept = []
        for old, new in zip(old_rows, zip(*[iter(flat)] * 3), strict=True):
            source = sources.get(tuple(old))
            if source is None and tuple(old) != new and kit_match(Pole(tuple(old[:2]), old[2]), kit):
                source = {"decorative": True}
            if source is not None:
                kept.append(dict(source, x=new[0], z=new[1], yaw=new[2]))
        if kept or "signal_sources" in data:
            data["signal_sources"] = kept
    data["signals"] = flat


def record_source_approaches(sources, graph, stop_sources):
    """Keep the generated side and the OSM node's own surviving directed stop."""
    stops = defaultdict(list)
    for stop in stop_records(graph):
        signal_id = stop_sources.get((stop.edge, *stop.pair))
        if signal_id is not None:
            stops[signal_id].append(stop)
    for source in sources:
        pole = Pole((source["x"], source["z"]), source["yaw"])
        hits = [hit for hit in nearby(pole, stops.get(source["osm_signal"], ()))
                if hit.angle <= AXIS_LIMIT and hit.stop.level == GROUND]
        road_level = source.pop("road_level")
        if not hits or road_level != list(GROUND):
            continue
        # Some OSM nodes can serve traffic in either direction. The generated
        # kerb and front help choose their representative within the same phase.
        if len(by_group(hits)) == 1:
            stop = min(hits, key=lambda hit: (not hit.facing, hit.kerb_gap, hit.score)).stop
            source["approach"] = approach_anchor(stop)
            source["level"] = list(GROUND)


def poles_with_sources(data, geometry):
    sources = sources_for(data)
    kit = legacy_kit(data)
    for x, z, yaw in zip(*[iter(data.get("signals", ()))] * 3):
        source = sources.get((x, z, yaw), {})
        pole = Pole((x, z), yaw)
        if source.get("level"):
            pole = Pole(pole.pos, yaw, tuple(source["level"]))
        elif any(raised_levels(geometry, pole.pos, pole.front)):
            pole = Pole(pole.pos, yaw, None)
        if not source and kit_match(pole, kit):
            source = {"decorative": True}
        yield pole, source


def decisions(data):
    graph = data["graph"]
    signals = data.get("signals", ())
    if len(signals) % 3:
        raise ValueError("signals length is not a multiple of three")
    geometry = raised_geometry(data)
    grid = Grid()
    for stop in levelled_stops(data, geometry):
        grid.add(stop, stop.pos)
    for pole, source in poles_with_sources(data, geometry):
        candidates = candidate_bindings(pole, grid)
        pair, reason = resolve_binding(pole, candidates, source)
        yield pole, pair, reason, candidates


def apply(data):
    """Rebuild exactly one controller/group pair per final pole."""
    if "graph" in data:
        data["graph"]["poles"] = [value for _, pair, _, _ in decisions(data) for value in pair]


def validate(data):
    """Reconstruct all stops and check each stored pair without the matching grid."""
    graph = data.get("graph")
    if not isinstance(graph, dict):
        return ["missing or invalid graph"]
    poles = graph.get("poles")
    signals = data.get("signals", [])
    if not isinstance(poles, list) or not isinstance(signals, list):
        return ["graph.poles and signals must be arrays"]
    if len(signals) % 3 or len(poles) % 2 or len(poles) * 3 != len(signals) * 2:
        return [f"{len(signals)} signal values and {len(poles)} pole values have different record counts or strides"]
    geometry = raised_geometry(data)
    stops = list(levelled_stops(data, geometry))
    controllers = graph.get("ctrl", ())
    problems = []
    for i, (pole, source) in enumerate(poles_with_sources(data, geometry)):
        pair = tuple(poles[2 * i:2 * i + 2])
        c, g = pair
        if (any(type(value) is not int for value in pair)
                or (pair != UNBOUND and not (0 <= c < len(controllers) and 0 <= g < controllers[c][2]))):
            problems.append(f"pole {i}: invalid pair {pair}")
            continue
        hits = list(nearby(pole, stops))
        if pair != UNBOUND and not any(hit.stop.pair == pair and hit.eligible for hit in hits):
            problems.append(f"pole {i}: pair {pair} has no compatible stop within {RADIUS} m on its level")
            continue
        expected, reason = resolve_binding(pole, hits, source)
        if pair != expected:
            problems.append(f"pole {i}: stale pair {pair}, expected {expected} ({reason})")
    return problems


def pair_text(pair):
    return f"`[{pair[0]}, {pair[1]}]`" if len(pair) == 2 else "missing"


def candidate_text(hit):
    stop = hit.stop
    facing = "faces approach" if hit.facing else "reverse-facing"
    road = stop.road.replace("|", "\\|") or "unnamed"
    level = stop.level[0] if stop.level == GROUND else f"{stop.level[0]} {stop.level[1]}"
    return (f"{pair_text(stop.pair)}, edge {stop.edge}, {road}, {level}, "
            f"{hit.distance:.2f} m, {hit.angle:.2f}°, score {hit.score:.2f}, {facing}, kerb gap {hit.kerb_gap:.2f} m")


def report(data):
    graph = data["graph"]
    old = graph.get("poles", ())
    results = list(decisions(data))
    prior = [tuple(old[i:i + 2]) for i in range(0, len(old), 2)]
    stops = list(stop_records(graph))

    def before(i):
        return prior[i] if i < len(prior) else ()

    def old_distance(i):
        return min((math.dist(results[i][0].pos, stop.pos) for stop in stops if stop.pair == before(i)),
                   default=math.inf)

    bound_before = sum(len(pair) == 2 and pair[0] >= 0 for pair in prior)
    bound_after = sum(pair != UNBOUND for _, pair, _, _ in results)
    reasons = Counter(reason for _, pair, reason, _ in results if pair == UNBOUND)
    remote = sum(old_distance(i) > 100 for i in range(min(len(prior), len(results)))
                 if len(prior[i]) == 2 and prior[i][0] >= 0)
    changed = [(i, pole, pair, reason) for i, (pole, pair, reason, _) in enumerate(results) if pair != before(i)]
    raw_groups = [by_group(hit for hit in hits if hit.angle <= AXIS_LIMIT) for _, _, _, hits in results]
    competing = [i for i, hits in enumerate(raw_groups) if len(hits) > 1]
    print("# SF-01 signal binding migration\n")
    print("| State | Heads | Stored pairs | Bound | Explicitly unbound | Missing pairs |")
    print("| --- | ---: | ---: | ---: | ---: | ---: |")
    print(f"| Before | {len(results)} | {len(prior)} | {bound_before} | {prior.count(UNBOUND)} | {max(0, len(results) - len(prior))} |")
    print(f"| After | {len(results)} | {len(results)} | {bound_after} | {len(results) - bound_after} | 0 |\n")
    print(f"{len(changed)} heads have changed or newly written pairs. Of the previous bindings, "
          f"{remote} had no stop from their assigned pair within 100 m.\n")
    print("Unbound reasons in the rebuilt array\n")
    for reason in ("decorative", "no_stop", "axis", "level", "ambiguous", "override"):
        print(f"- `{reason}` {reasons[reason]}")
    print()
    if len(results) > 802:
        pole, pair, _, hits = results[802]
        print("## Pole 802\n")
        print(f"At {pole.pos}, the old pair {pair_text(before(802))} had its nearest stop {old_distance(802):.2f} m away.")
        selected = next((hit for hit in by_group(hits) if hit.stop.pair == pair), None)
        if selected:
            print(f"The replacement is {candidate_text(selected)}.")
        else:
            print(f"The replacement is {pair_text(pair)}.")
        print()
    print(f"## Competing groups ({len(competing)})\n")
    print("Candidates are shown before level and decorative exclusions. The score gap is between the two best distinct pairs.\n")
    print("| Pole | X, Z | Candidate groups in score order | Gap (m) | Result |")
    print("| ---: | --- | --- | ---: | --- |")
    for i in competing:
        pole, pair, reason, _ = results[i]
        ranked = raw_groups[i]
        descriptions = "<br>".join(candidate_text(hit) for hit in ranked)
        print(f"| {i} | {pole.pos} | {descriptions} | {ranked[1].score - ranked[0].score:.2f} | {pair_text(pair)} ({reason}) |")

    print("\n## Level review\n")
    print("| Pole | X, Z | Pole level | Nearby level evidence | Result |")
    print("| ---: | --- | --- | --- | --- |")
    for i, (pole, pair, reason, hits) in enumerate(results):
        evidence = [hit for hit in hits if hit.stop.level != GROUND or (reason == "level" and hit.angle <= AXIS_LIMIT)]
        if evidence:
            found = "<br>".join(candidate_text(hit) for hit in sorted(evidence, key=candidate_key))
            print(f"| {i} | {pole.pos} | {pole.level or 'unresolved'} | {found} | {pair_text(pair)} ({reason}) |")

    print("\n## Unbound heads\n")
    print("| Pole | X, Z | Before | Reason | Nearest stop within 30 m |")
    print("| ---: | --- | --- | --- | --- |")
    for i, (pole, pair, reason, hits) in enumerate(results):
        if pair == UNBOUND:
            hit = min(hits, key=lambda hit: hit.distance, default=None)
            print(f"| {i} | {pole.pos} | {pair_text(before(i))} | {reason} | {candidate_text(hit) if hit else '—'} |")

    print("\n## Changed pairs\n")
    print("| Pole | X, Z | Before | After | Reason |")
    print("| ---: | --- | --- | --- | --- |")
    for i, pole, pair, reason in changed:
        print(f"| {i} | {pole.pos} | {pair_text(before(i))} | {pair_text(pair)} | {reason} |")


def member_span(raw, start, name):
    """Return the value span of a direct JSON object member."""
    decoder = json.JSONDecoder()
    whitespace = re.compile(r"\s*")
    i = whitespace.match(raw, start + 1).end()
    while raw[i] != "}":
        key, end = decoder.raw_decode(raw, i)
        colon = whitespace.match(raw, end).end()
        i = whitespace.match(raw, colon + 1).end()
        _, end = decoder.raw_decode(raw, i)
        if key == name:
            return i, end
        delimiter = whitespace.match(raw, end).end()
        if raw[delimiter] == "}":
            break
        i = whitespace.match(raw, delimiter + 1).end()
    raise ValueError(f"missing JSON member {name}")


def rewrite_poles(raw, poles):
    graph, _ = member_span(raw, re.match(r"\s*", raw).end(), "graph")
    start, end = member_span(raw, graph, "poles")
    return raw[:start] + json.dumps(poles, separators=(",", ":")) + raw[end:]


def selftest():
    def edge(x, c, *, angle=0, **level):
        dx, dz = 10 * math.sin(angle), 10 * math.cos(angle)
        return {"p": [x - dx, -dz, x + dx, dz], "st": [[10.0, c, 0]], **level}

    def fixture(signals=(3, 103, 203), edges=None):
        return {"signals": [v for x in signals for v in (x, 0, math.pi)], "graph": {
            "poles": [0, 0, 1, 0, 2, 0],
            "ctrl": [[x, 0, 1, 0] for x in (0, 100, 200)],
            "edges": [edge(x, c) for c, x in enumerate((0, 100, 200))] if edges is None else edges,
        }}

    def expect(data, pairs):
        apply(data)
        got = data["graph"]["poles"]
        assert got == [v for pair in pairs for v in pair], (got, pairs)
        assert not validate(data), validate(data)
        apply(data)
        assert data["graph"]["poles"] == got

    data = fixture()
    del data["signals"][3:6]
    assert validate(data)
    expect(data, [(0, 0), (2, 0)])
    data["signals"] = data["signals"][3:] + data["signals"][:3]
    assert validate(data)
    expect(data, [(2, 0), (0, 0)])
    data["signals"][3:3] = [103, 0, math.pi]
    expect(data, [(2, 0), (1, 0), (0, 0)])
    expect(fixture((3,), [edge(0, 0), edge(1, 0), edge(8, 1)]), [(0, 0)])
    expect(fixture((3,), [edge(0, 0), edge(3, 1, angle=math.pi / 2)]), [(0, 0)])
    expect(fixture((3,), [edge(3, 1, angle=math.pi / 2)]), [UNBOUND])
    expect(fixture((3,), [edge(3, 0, dk=4, br=1), edge(8, 1)]), [(1, 0)])
    expect(fixture((3,), [edge(3, 0, tn=2), edge(8, 1)]), [(1, 0)])
    data = fixture((3,), [edge(3, 0, br=1), edge(8, 1)])
    data["decks"] = {"pieces": [{"k": "road", "g": 4, "l": 2, "r": 2, "p": [3, -10, 3, 10]}]}
    expect(data, [UNBOUND])
    data["signal_sources"] = [{"x": 3, "z": 0, "yaw": math.pi, "level": ["deck", 4]}]
    expect(data, [(0, 0)])

    data = fixture((3,), [edge(0, 0), edge(2, 1)])
    expect(data, [UNBOUND])
    assert next(decisions(data))[2] == "ambiguous"
    data["signal_sources"] = [{"x": 3, "z": 0, "yaw": math.pi, "osm_signal": 10,
                               "side": 1, "road_level": ["ground", 0]}]
    record_source_approaches(data["signal_sources"], data["graph"], {(0, 0, 0): 10})
    expect(data, [(0, 0)])
    data["graph"]["edges"].reverse()
    data["graph"]["edges"][1]["st"][0][1] = 2
    expect(data, [(2, 0)])

    data = fixture((3,), [edge(0, 0)])
    data["markings"] = [{"k": "stop", "p": [4, 0, 10, 0]}]
    expect(data, [UNBOUND])
    assert next(decisions(data))[2] == "decorative"
    replace_signals(data, [4, 1, math.pi], [(3, 0, math.pi)])
    data["markings"].clear()
    expect(data, [UNBOUND])
    assert next(decisions(data))[2] == "decorative"
    data["graph"]["poles"] = [0.0, 0]
    assert validate(data)
    data["graph"]["poles"] = [2, 0]
    assert validate(data)
    data["graph"]["poles"] = None
    assert validate(data)
    expect(fixture((32,), [edge(62, 0)]), [(0, 0)])
    expect(fixture((32,), [edge(62.01, 0)]), [UNBOUND])
    raw = ' { "nested": {"poles": [9]}, "graph": {"poles": [7], "other": "Ż"} }\r\n'
    assert rewrite_poles(raw, [-1, 0]) == raw.replace("[7]", "[-1,0]")
    print("signal_bindings selftest: OK")
    return 0


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    modes = parser.add_mutually_exclusive_group(required=True)
    for mode in ("check", "report", "apply", "selftest"):
        modes.add_argument("--" + mode, action="store_true")
    parser.add_argument("map", nargs="?", type=Path)
    args = parser.parse_args(argv)
    if args.selftest:
        if args.map is not None:
            parser.error("--selftest does not take a map")
        return selftest()
    path = args.map or DEFAULT_MAP
    try:
        raw = path.read_bytes().decode("utf-8")
        data = json.loads(raw)
        if args.report:
            report(data)
            return 0
        if args.apply:
            apply(data)
        problems = validate(data)
        if problems:
            for problem in problems:
                print(f"signal_bindings: FAIL {problem}")
            return 1
        if args.apply:
            updated = rewrite_poles(raw, data["graph"]["poles"])
            if updated != raw:
                temp = tempfile.NamedTemporaryFile(dir=path.parent, delete=False)
                staged = Path(temp.name)
                try:
                    with temp:
                        temp.write(updated.encode("utf-8"))
                    staged.chmod(path.stat().st_mode)
                    staged.replace(path)
                finally:
                    staged.unlink(missing_ok=True)
        graph_poles = data["graph"]["poles"]
        unbound = graph_poles[::2].count(-1)
        print(f"signal_bindings: OK {len(graph_poles) // 2 - unbound} bound, {unbound} unbound")
        return 0
    except (OSError, ValueError, KeyError) as error:
        print(f"signal_bindings: FAIL {error}")
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
