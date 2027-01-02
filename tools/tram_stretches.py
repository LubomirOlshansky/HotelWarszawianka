#!/usr/bin/env python3
"""Regenerate the tram finish corridors from the city survey.

Usage:
    python3 -I tools/tram_stretches.py [--check] [--map game/map/centrum.json]

--check exits 1 if the checked-in table differs. Ground tracks are matched to
nearby parallel named roads, then clipped at the named junctions or stops.
Each corridor belongs to one directed source track, including at junctions.
"""
from __future__ import annotations

import argparse
import json
import math
from pathlib import Path
import re
from typing import NamedTuple


ROOT = Path(__file__).resolve().parents[1]
TABLE = ROOT / "game/data/tram_beds.json"
BUILDER = ROOT / "game/scripts/map_builder.gd"
START = "Świętokrzyska – Królewska"
# The trial's old end planes, used to keep the Hoża subsection when matching its two tracks.
HOZA_START = (-775.0, 631.0)
HOZA_END = (-574.0, 1175.0)
ALEJE = "Aleje Jerozolimskie"
MARSZALKOWSKA = "Marszałkowska"
JANA_PAWLA = "Aleja Jana Pawła II"
SLOMINSKIEGO = "Zygmunta Słomińskiego"
SOLIDARNOSCI = "Aleja „Solidarności”"
HALF_WIDTH = 12.0
ROAD_REACH = 35.0
SAMPLE = 2.0
Point = tuple[float, float]


class Segment(NamedTuple):
    a: Point
    b: Point
    length: float
    direction: Point


def add(p, q, scale=1.0):
    return p[0] + q[0] * scale, p[1] + q[1] * scale


def delta(p, q):
    return p[0] - q[0], p[1] - q[1]


def dot(p, q):
    return p[0] * q[0] + p[1] * q[1]


def points(flat):
    return list(zip(flat[::2], flat[1::2]))


def segments(line):
    for a, b in zip(line, line[1:]):
        d = delta(b, a)
        length = math.hypot(*d)
        if length:
            yield Segment(a, b, length, (d[0] / length, d[1] / length))


def mean(line):
    return tuple(sum(coords) / len(line) for coords in zip(*line))


def centre(roads, name):
    return mean([p for seg in roads[name] for p in (seg.a, seg.b)])


def junction(roads, street, cross):
    # Divided roads often end at the junction box rather than meeting at a vertex.
    pairs = [(math.dist(a, b), a, b) for s in roads[street] for a in (s.a, s.b)
             for t in roads[cross] for b in (t.a, t.b)]
    distance, a, b = min(pairs)
    if distance > 60.0:
        raise ValueError(f"No mapped junction for {street} / {cross} ({distance:.0f} m)")
    mid = mean([a, b])
    near = [mean([a, b]) for d, a, b in pairs
            if d <= distance + 12.0 and math.dist(a, mid) < 65.0]
    return mean(near)


def between(a, b):
    axis = delta(b, a)
    length2 = dot(axis, axis)
    return lambda p: 0.0 <= dot(delta(p, a), axis) <= length2


def close_to(p, seg):
    s = dot(delta(p, seg.a), seg.direction)
    q = add(seg.a, seg.direction, max(0.0, min(s, seg.length)))
    return math.dist(p, q)


def aligned(p, heading, roads):
    return any(abs(dot(heading, seg.direction)) >= 0.88 and close_to(p, seg) <= ROAD_REACH
               for seg in roads)


def intervals(track, matches, step):
    start = None
    s = 0.0
    for leg in track:
        count = math.ceil(leg.length / step)
        width = leg.length / count
        for i in range(count):
            p = add(leg.a, leg.direction, (i + 0.5) * width)
            if matches(p, leg.direction):
                if start is None:
                    start = s + i * width
            elif start is not None:
                yield start, s + i * width
                start = None
        s += leg.length
    if start is not None:
        yield start, s


def clipped_line(track, start, end):
    line = []
    s = 0.0
    for leg in track:
        last = s + leg.length
        if last > start and s < end:
            if not line:
                line.append(add(leg.a, leg.direction, max(0.0, start - s)))
            line.append(add(leg.a, leg.direction, min(leg.length, end - s)))
        s = last
    return line


def turn(a, b, c):
    return (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])


def simple_ring(ring):
    edges = list(zip(ring, ring[1:] + ring[:1]))
    return not any(turn(a, b, c) * turn(a, b, d) < 0 and turn(c, d, a) * turn(c, d, b) < 0
                   for i, (a, b) in enumerate(edges) for c, d in edges[i + 2:])


def hull(ring):
    def side(ordered):
        out = []
        for p in ordered:
            while len(out) > 1 and turn(out[-2], out[-1], p) <= 0:
                out.pop()
            out.append(p)
        return out[:-1]

    ordered = sorted(set(ring))
    return side(ordered) + side(reversed(ordered))


def corridor(line):
    # Offset each vertex along its miter. Cap the miter where rails diverge.
    legs = list(segments(line))
    left, right = [], []
    for i, p in enumerate(line):
        before = legs[max(0, i - 1)].direction
        after = legs[min(i, len(legs) - 1)].direction
        tangent = add(before, after)
        length = math.hypot(*tangent)
        normal = (-tangent[1] / length, tangent[0] / length) if length else (-after[1], after[0])
        width = HALF_WIDTH / max(0.5, dot(normal, (-after[1], after[0])))
        left.append(add(p, normal, width))
        right.append(add(p, normal, -width))
    ring = [(round(x, 2), round(z, 2)) for x, z in left + right[::-1]]
    # An offset can fold at the inside of a short tram switch. Use its outer
    # envelope there. The source interval still ends at the same point on the track.
    if not simple_ring(ring):
        ring = hull(ring)
    return [v for p in ring for v in p]


def green_survey():
    # Keep the precise source and square ends of MapBuilder._track_pieces.
    block = BUILDER.read_text().split("const GREEN_TRACKS := ", 1)[1].split("\nconst ", 1)[0]
    groups = []
    for raw, width in re.findall(r"\[((?:\s*Vector2\([^)]+\),?)+)\s*\],\s*([.\d]+)\]", block):
        line = [(float(x), float(z)) for x, z in re.findall(r"Vector2\(([-.\d]+), ([-.\d]+)\)", raw)]
        groups.append((list(segments(line)), float(width)))
    if not groups:
        raise ValueError("No GREEN_TRACKS survey in MapBuilder")

    def contains(point):
        for legs, width in groups:
            for i, leg in enumerate(legs):
                s = dot(delta(point, leg.a), leg.direction)
                if (i or s >= 0.0) and (i < len(legs) - 1 or s <= leg.length) and close_to(point, leg) < width:
                    return True
        return False

    return contains


def surveyed_intervals(track, beds, contains):
    # _track_pieces steps along each piece of a mapped bed, ending the old
    # classification at the first sample of the new one.
    for bed_start, bed_end in beds:
        start = None
        s = bed_start
        for leg in segments(clipped_line(track, bed_start, bed_end)):
            count = math.ceil(leg.length)
            for i in range(count + 1):
                d = leg.length * i / count
                if contains(add(leg.a, leg.direction, d)):
                    if start is None:
                        start = s + d
                elif start is not None:
                    yield start, s + d
                    start = None
            s += leg.length
        if start is not None:
            yield start, s


def stretches(city):
    roads = {}
    for row in city["roads"]:
        if row.get("name") and row.get("dk", -1) < 0 and row.get("tn", -1) < 0:
            roads.setdefault(row["name"], []).extend(segments(points(row["p"])))
    bound = lambda street, cross: junction(roads, street, cross)
    rondo_dm = centre(roads, "Rondo Romana Dmowskiego")
    zelazna = bound(ALEJE, "Żelazna")
    # Use the platform on Słomińskiego, west of the two platforms on Andersa.
    gdanski = min((mean(points(pl["p"])) for pl in city["platforms"]
                   if pl.get("tram") and pl.get("name") == "Dworzec Gdański"), key=lambda p: p[0])
    bankowy = centre(roads, "Plac Bankowy")
    entries = [
        ("SLABS", MARSZALKOWSKA, "Hoża", between(HOZA_START, HOZA_END)),
        ("SLABS", MARSZALKOWSKA, "Plac Zbawiciela – Aleje Jerozolimskie",
         between(centre(roads, "Plac Zbawiciela"), rondo_dm)),
        ("SLABS", ALEJE, "Rondo Dmowskiego – Rondo de Gaulle’a",
         between(rondo_dm, centre(roads, "Rondo Generała Charles'a de Gaulle'a"))),
        ("SLABS", ALEJE, "Dworzec Centralny", between(centre(roads, "Rondo Czterdziestolatka"),
                                                    bound(ALEJE, "Emilii Plater"))),
        ("SLABS", SLOMINSKIEGO, "Dworzec Gdański", lambda p: math.dist(p, gdanski) <= 110.0),
        ("GREEN", ALEJE, "Plac Zawiszy – Żelazna", between(centre(roads, "Plac Artura Zawiszy"), zelazna)),
        ("GREEN", JANA_PAWLA, "Rondo ONZ – Aleje Jerozolimskie",
         between(centre(roads, "Rondo ONZ"), centre(roads, "Rondo Czterdziestolatka"))),
        ("GREEN", MARSZALKOWSKA, START,
         between(bound(MARSZALKOWSKA, "Świętokrzyska"), bound(MARSZALKOWSKA, "Królewska"))),
        ("GRAVEL", SOLIDARNOSCI, "west of Plac Bankowy", lambda p: p[0] < bankowy[0]),
    ]
    entries.extend(("GRAVEL", street, "", lambda p: True) for street in (
        "Tytusa Chałubińskiego", "Aleja Niepodległości", "Grójecka", "Okopowa", "Kijowska", "Jagiellońska",
    ))
    tracks = [(row, list(segments(points(row["p"])))) for row in city["trams"] if row.get("dk", -1) < 0]
    rows = []
    seen_tracks = set()
    contains_green = green_survey()
    for row, track in tracks:
        key = tuple(row["p"][:2] + row["p"][-2:])
        if key in seen_tracks:
            raise ValueError(f"Duplicate tram endpoints {key}")
        seen_tracks.add(key)
        if not track:
            continue
        beds = row.get("bed", [])

        def append(kind, name, spans, batch=6):
            for start, end in spans:
                if end - start < 0.02:
                    continue
                line = clipped_line(track, start, end)
                rows.append(dict(name=name, kind=kind, batch=batch, track=key,
                                 metres=[round(start, 3), round(end, 3)], polygon=corridor(line)))

        xs, zs = zip(*(leg.a for leg in track), track[-1].b)
        x0, x1 = min(xs) - ROAD_REACH, max(xs) + ROAD_REACH
        z0, z1 = min(zs) - ROAD_REACH, max(zs) + ROAD_REACH
        for kind, street, label, in_range in entries:
            if kind == "GRAVEL" and not beds:
                continue
            named = [r for r in roads[street] if min(r.a[0], r.b[0]) <= x1
                     and max(r.a[0], r.b[0]) >= x0 and min(r.a[1], r.b[1]) <= z1
                     and max(r.a[1], r.b[1]) >= z0]
            if not named:
                continue
            spans = list(intervals(track, lambda p, d: in_range(p) and aligned(p, d, named), SAMPLE))
            if kind == "GRAVEL":
                spans = [(max(a, s), min(b, e)) for a, b in spans for s, e in beds if a < e and b > s]
            append(kind, f"{street} — {label}" if label else street, spans, 5 if label == START else 6)
        append("GREEN", "Prosta — mapped grass", surveyed_intervals(track, beds, contains_green))
    missing = {f"{street} — {label}" if label else street for _, street, label, _ in entries} - {
        row["name"] for row in rows
    }
    if missing:
        raise ValueError(f"No matching tracks: {', '.join(sorted(missing))}")
    return sorted(rows, key=lambda row: row["batch"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--map", type=Path, default=ROOT / "game/map/centrum.json")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    rows = stretches(json.loads(args.map.read_text()))
    body = ",\n".join("    " + json.dumps(row, ensure_ascii=False) for row in rows)
    output = '{\n  "default": "OLD",\n  "stretches": [\n' + body + '\n  ]\n}\n'
    if args.check:
        if not TABLE.exists() or TABLE.read_text() != output:
            parser.exit(1, "tram_stretches: table differs from the map. Regenerate it.\n")
    else:
        TABLE.write_text(output)
    print(f"tram_stretches: OK ({len(rows)} polygons)")


if __name__ == "__main__":
    main()
