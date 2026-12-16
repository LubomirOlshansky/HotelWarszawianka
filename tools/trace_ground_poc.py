#!/usr/bin/env python3
"""Trace lawn candidates from the aligned 220 m courtyard crop (requires Pillow).

    python3 -I tools/trace_ground_poc.py ortho_a.png --output candidates.json --preview trace.png

Green in the preview is confident vegetation. Amber marks unknown pixels and
white outlines are simplified candidates. Review against the photo and the
map before updating game/data/ground_poc.json, where the walks and entries
are authored by hand. The orthophoto stays outside the project.
"""

import argparse
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter


BOX = (-66, 475, 154, 695)
PX_PER_M = 4
SIZE = (880, 880)
MIN_AREA = 30 * PX_PER_M**2
TOLERANCE = 0.8 * PX_PER_M
MAP = Path(__file__).resolve().parents[1] / "game/map/centrum.json"


def pixel(x, z):
    return (x - BOX[0]) * PX_PER_M, (z - BOX[1]) * PX_PER_M


def points(flat):
    return [pixel(x, z) for x, z in zip(flat[::2], flat[1::2])]


def reaches_crop(poly, margin=0):
    x, y = zip(*poly)
    return (max(x) >= -margin and min(x) <= SIZE[0] + margin
            and max(y) >= -margin and min(y) <= SIZE[1] + margin)


def unknown_mask(city):
    mask = Image.new("L", SIZE)
    draw = ImageDraw.Draw(mask)
    for kind in ("buildings", "carriage"):
        for item in city.get(kind, []):
            poly = points(item["p"])
            if reaches_crop(poly):
                draw.polygon(poly, fill=255)
    for kind in ("roads", "paths"):
        for item in city.get(kind, []):
            if item.get("bridge") or "dk" in item or "tn" in item:
                continue
            width = max(1, round(item["w"] * PX_PER_M))
            poly = points(item["p"])
            if not reaches_crop(poly, width):
                continue
            draw.line(poly, fill=255, width=width, joint="curve")
            for x, y in (poly[0], poly[-1]):
                r = width / 2
                draw.ellipse((x - r, y - r, x + r, y + r), fill=255)
    tree = iter(city.get("trees3d", []))
    for x, z, _, radius, _, _ in zip(tree, tree, tree, tree, tree, tree):
        x, y = pixel(x, z)
        r = radius * PX_PER_M
        if -r <= x <= SIZE[0] + r and -r <= y <= SIZE[1] + r:
            draw.ellipse((x - r, y - r, x + r, y + r), fill=255)
    return mask


def classify(photo, city, threshold):
    excluded = bytearray(unknown_mask(city).tobytes())
    channels = iter(photo.tobytes())
    vegetation = bytearray()
    for i, (r, g, b) in enumerate(zip(channels, channels, channels)):
        # Blue-black shadows also occur away from the mapped crown centres.
        if g < 72:
            excluded[i] = 255
        vegetation.append(255 if not excluded[i] and 2 * g - r - b >= threshold else 0)
    unknown = Image.frombytes("L", SIZE, bytes(excluded))
    lawn = Image.frombytes("L", SIZE, bytes(vegetation)).filter(ImageFilter.MedianFilter(5))
    lawn.paste(0, mask=unknown)
    return lawn, unknown


def rings(mask):
    """Trace pixel boundaries clockwise, keeping diagonally touching lawns separate."""
    w, h = mask.size
    filled = mask.load()
    edges = {}

    def edge(start, direction):
        edges.setdefault(start, set()).add(direction)

    for y in range(h):
        for x in range(w):
            if not filled[x, y]:
                continue
            if y == 0 or not filled[x, y - 1]:
                edge((x, y), 0)
            if x == w - 1 or not filled[x + 1, y]:
                edge((x + 1, y), 1)
            if y == h - 1 or not filled[x, y + 1]:
                edge((x + 1, y + 1), 2)
            if x == 0 or not filled[x - 1, y]:
                edge((x, y + 1), 3)
    steps = ((1, 0), (0, 1), (-1, 0), (0, -1))
    while edges:
        start = point = next(iter(edges))
        direction = min(edges[start])
        ring = []
        while True:
            ring.append(point)
            edges[point].remove(direction)
            if not edges[point]:
                del edges[point]
            dx, dy = steps[direction]
            point = point[0] + dx, point[1] + dy
            if point == start:
                break
            turns = ((direction + 1) % 4, direction, (direction - 1) % 4, (direction + 2) % 4)
            direction = next(t for t in turns if t in edges[point])
        yield ring


def area(ring):
    return sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(ring, ring[1:] + ring[:1])) / 2


def simplify(line):
    """Douglas-Peucker, using distance to the finite chord."""
    if len(line) <= 2:
        return line
    ax, ay = line[0]
    dx, dy = line[-1][0] - ax, line[-1][1] - ay
    length_sq = dx * dx + dy * dy

    def distance(point):
        x, y = point[0] - ax, point[1] - ay
        t = min(1, max(0, (x * dx + y * dy) / length_sq)) if length_sq else 0
        return math.hypot(x - t * dx, y - t * dy)

    split = max(range(1, len(line) - 1), key=lambda i: distance(line[i]))
    if distance(line[split]) <= TOLERANCE:
        return [line[0], line[-1]]
    return simplify(line[:split + 1])[:-1] + simplify(line[split:])


def candidates(lawn):
    for ring in rings(lawn):
        if area(ring) < MIN_AREA:
            continue  # Negative rings are holes, marked in the review image.
        # Split the closed ring at opposite ends of its longest dimension.
        x, y = zip(*ring)
        axis = int(max(y) - min(y) > max(x) - min(x))
        start = min(range(len(ring)), key=lambda i: ring[i][axis])
        ring = ring[start:] + ring[:start]
        end = max(range(len(ring)), key=lambda i: ring[i][axis])
        poly = simplify(ring[:end + 1])[:-1] + simplify(ring[end:] + ring[:1])[:-1]
        if area(poly) >= MIN_AREA:
            yield poly


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ortho", type=Path, help="880×880 north-up crop of the proof box")
    parser.add_argument("--map", type=Path, default=MAP, help="centrum.json footprint and ribbon data")
    parser.add_argument("--exg", type=int, default=23, help="minimum 2G − R − B")
    parser.add_argument("--output", type=Path, required=True, help="candidate JSON")
    parser.add_argument("--preview", type=Path, help="optional review image")
    args = parser.parse_args()
    with Image.open(args.ortho) as src:
        photo = src.convert("RGB")
    if photo.size != SIZE:
        parser.error("the aligned orthophoto crop must be 880×880")
    city = json.loads(args.map.read_text())
    lawn, unknown = classify(photo, city, args.exg)
    polys = list(candidates(lawn))
    beds = [[(BOX[0] + x / PX_PER_M, BOX[1] + y / PX_PER_M) for x, y in poly] for poly in polys]
    data = {"box": BOX, "beds": beds, "walks": [], "entries": []}
    args.output.write_text(json.dumps(data, indent=2) + "\n")
    if args.preview:
        photo.paste("#c59751", mask=unknown.point(lambda p: p // 3))
        photo.paste("#54dd55", mask=lawn.point(lambda p: p // 3))
        draw = ImageDraw.Draw(photo)
        for poly in polys:
            draw.line(poly + poly[:1], fill="white", width=2)
        photo.save(args.preview)
    print(f"{len(beds)} lawn candidates for review")


if __name__ == "__main__":
    main()
