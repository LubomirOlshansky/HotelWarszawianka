"""Bake OpenStreetMap courtyard lawns and asphalt lots for the bare-ground shader.

Usage: python3 -I tools/bake_ground_mix.py [osm_demo.json]
The raw Overpass file defaults to data/work/demo/osm_demo.json. Read the grid from
ao.bin and the drawn surfaces from centrum.json and lots.json. Write grounds.bin with an
<IIfff header (width, height, x0, z0, metres per texel), then green/asphalt bytes
in row order. Also refresh tools/ground_mix_parking.json for CI without raw OSM.
"""
import argparse
from dataclasses import dataclass
import json
import math
from pathlib import Path
import struct
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bake_osm import point_in_poly, project, ring_area, stitch
from bake_sectors import lot_records

ROOT = Path(__file__).resolve().parents[1]
OSM = ROOT / "data/work/demo/osm_demo.json"
MAP = ROOT / "game/map"
PARKING = ROOT / "tools/ground_mix_parking.json"
HEADER = struct.Struct("<IIfff")
PX = 2.0
# The far proxy still gets an asphalt colour here. The near ground shader sees
# this value below its asphalt threshold because the lot has its own polygon.
POLYGON_PARKING = 1
# Residential, commercial, institutions, unmapped green, industrial/fuel, parking.
CLASSES = ((217, 0), (64, 0), (204, 0), (255, 0), (0, 255), (0, 255))
INSTITUTIONS = {"school", "kindergarten", "university", "college", "hospital", "place_of_worship"}


@dataclass(frozen=True)
class Grid:
    width: int
    height: int
    x0: float
    z0: float
    px: float

    @classmethod
    def from_header(cls, file):
        with file.open("rb") as source:
            return cls(*HEADER.unpack(source.read(HEADER.size)))

    @property
    def size(self):
        return self.width * self.height

    def columns(self, left, right):
        """Return the half-open range of columns with centres in [left, right)."""
        first = math.ceil((left - self.x0) / self.px - 0.5)
        end = math.ceil((right - self.x0) / self.px - 0.5)
        return max(0, first), min(self.width, end)

    def rows(self, top, bottom):
        first = math.ceil((top - self.z0) / self.px - 0.5)
        end = math.ceil((bottom - self.z0) / self.px - 0.5)
        return range(max(0, first), min(self.height, end))

    def rectangle(self, rect):
        left, top, right, bottom = rect
        return self.polygon([[(left, top), (right, top), (right, bottom), (left, bottom)]])

    def polygon(self, rings):
        """Yield pixel spans by even-odd scanline fill, including multipolygon holes."""
        edges = [(ax, az, bx, bz) for ring in rings
                 for (ax, az), (bx, bz) in zip(ring, ring[1:] + ring[:1]) if az != bz]
        if not edges:
            return
        top = min(min(az, bz) for _, az, _, bz in edges)
        bottom = max(max(az, bz) for _, az, _, bz in edges)
        for row in self.rows(top, bottom):
            z = self.z0 + (row + 0.5) * self.px
            crosses = sorted(ax + (z - az) * (bx - ax) / (bz - az)
                             for ax, az, bx, bz in edges if (az > z) != (bz > z))
            offset = row * self.width
            for a, b in zip(crosses[::2], crosses[1::2]):
                first, end = self.columns(a, b)
                if first < end:
                    yield offset + first, offset + end

    def disc(self, x, z, radius):
        for row in self.rows(z - radius, z + radius):
            dz = self.z0 + (row + 0.5) * self.px - z
            dx = math.sqrt(max(0.0, radius * radius - dz * dz))
            first, end = self.columns(x - dx, x + dx)
            if first < end:
                offset = row * self.width
                yield offset + first, offset + end

    def ribbon(self, points, radius):
        """Cover the strip and its round joins and ends by distance to the polyline."""
        for (ax, az), (bx, bz) in zip(points, points[1:]):
            length = math.hypot(bx - ax, bz - az)
            if length:
                dx = (bz - az) * radius / length
                dz = (ax - bx) * radius / length
                yield from self.polygon([[(ax + dx, az + dz), (bx + dx, bz + dz),
                                          (bx - dx, bz - dz), (ax - dx, az - dz)]])
        for x, z in points:
            yield from self.disc(x, z, radius)


def classify(tags):
    """Return the latest matching class, or None for a way with no ground treatment."""
    landuse = tags.get("landuse")
    amenity = tags.get("amenity")
    if amenity == "parking":
        if tags.get("parking", "surface") == "surface" and tags.get("location") not in {"roof", "rooftop"}:
            return 5
        return None
    if landuse in {"garages", "industrial"} or amenity == "fuel":
        return 4
    if (tags.get("leisure") in {"garden", "common", "dog_park", "schoolyard"}
            or tags.get("natural") in {"scrub", "grassland"}
            or landuse in {"grass", "village_green", "greenfield"}):
        return 3
    if amenity in INSTITUTIONS or landuse in {"education", "religious"}:
        return 2
    if landuse in {"commercial", "retail"}:
        return 1
    if landuse == "residential":
        return 0
    return None


def osm_polygons(path):
    for priority, ident, rings, area, _ in osm_surfaces(path):
        yield priority, ident, rings, area


def osm_surfaces(path):
    """Read closed ways and stitch multipolygons with bake_osm's projection and ring join."""
    elements = json.loads(path.read_bytes())["elements"]
    nodes = {e["id"]: (e["lat"], e["lon"]) for e in elements if e["type"] == "node"}
    ways = {e["id"]: e["nodes"] for e in elements if e["type"] == "way" and "nodes" in e}

    def coordinates(ids):
        if len(ids) >= 4 and ids[0] == ids[-1] and all(i in nodes for i in ids):
            return [project(*nodes[i]) for i in ids[:-1]]
        return []

    for element in elements:
        kind = element["type"]
        if kind == "node":
            continue
        priority = classify(element.get("tags", {}))
        if priority is None:
            continue
        ident = element["id"]
        if kind == "way":
            ring = coordinates(ways.get(ident, []))
            if ring:
                key = f"way/{ident}"
                yield priority, key, [ring], abs(ring_area(ring)), [(key, [ring])]
        elif kind == "relation":
            members = [m for m in element.get("members", []) if m["type"] == "way" and m["ref"] in ways]
            outer_ids = list(stitch([ways[m["ref"]] for m in members if m.get("role", "") in {"", "outer"}]))
            outer = [coordinates(r) for r in outer_ids]
            inner = [r for ids in stitch([ways[m["ref"]] for m in members if m.get("role") == "inner"])
                     if (r := coordinates(ids))]
            if any(outer):
                area = sum(abs(ring_area(r)) for r in outer) - sum(abs(ring_area(r)) for r in inner)
                key = f"relation/{ident}"
                rings = [r for r in outer + inner if r]
                parts = []
                if priority == 5:
                    # Keep the lot bake's indices, even if the fallback also has
                    # outer rings without an explicit OSM role.
                    explicit = {frozenset(ids): i for i, ids in enumerate(stitch(
                        [ways[m["ref"]] for m in members if m.get("role") == "outer"]))}
                    for ids, ring in zip(outer_ids, outer):
                        if ring:
                            part = f"{key}/{explicit.get(frozenset(ids), '')}"
                            parts.append((part, [ring, *(h for h in inner if point_in_poly(*h[0], ring))]))
                yield priority, key, rings, area, parts


def points(flat):
    return list(zip(flat[::2], flat[1::2]))


def paint(layer, spans, value):
    for first, end in spans:
        layer[first:end] = bytes([value]) * (end - first)


def playable_mask(city, grid):
    mask = bytearray(grid.size)
    paint(mask, grid.rectangle(city["bounds"]), 1)
    for rect in city.get("outside", []):
        paint(mask, grid.rectangle(rect), 0)
    return mask


def bare_mask(city, grid):
    """Rasterise the surfaces that visibly cover the base ground, at texel centres."""
    bare = playable_mask(city, grid)
    for key in ("buildings", "areas", "surfaces", "sand", "sandbars", "islands",
                "platforms", "ped_zones", "carriage"):
        for item in city.get(key, []):
            if key == "buildings" and item.get("mh", 0) >= 0.5:
                continue
            paint(bare, grid.polygon([points(item["p"])]), 0)
    for key in ("roads", "paths"):
        for item in city[key]:
            if not item.get("bridge"):
                paint(bare, grid.ribbon(points(item["p"]), item["w"] * 0.5), 0)
    return bare


def pave_margins(green, city, grid):
    for key, margin in (("roads", 3.0), ("paths", 1.0)):
        for item in city[key]:
            paint(green, grid.ribbon(points(item["p"]), item["w"] * 0.5 + margin), 0)
    for item in city["buildings"]:
        footprint = points(item["p"])
        if not footprint:
            continue
        paint(green, grid.polygon([footprint]), 0)
        paint(green, grid.ribbon(footprint + footprint[:1], 2.0), 0)


def blur(layer, grid):
    """A one-texel box blur; carry the edge pixels outward and round only after both axes."""
    w, h = grid.width, grid.height
    out = bytearray(grid.size)
    for row in range(h):
        above, here, below = max(0, row - 1) * w, row * w, min(h - 1, row + 1) * w
        sums = [a + b + c for a, b, c in zip(layer[above:above + w], layer[here:here + w],
                                               layer[below:below + w])]
        out[here:here + w] = bytes((a + b + c + 4) // 9 for a, b, c in
                                   zip([sums[0]] + sums, sums, sums[1:] + [sums[-1]]))
    return out


def coverage(bare, green, asphalt):
    """Return bare texel count, then green, asphalt and their union above half strength."""
    total = bare.count(1)
    green_count = asphalt_count = union = 0
    for is_bare, g, a in zip(bare, green, asphalt):
        if is_bare:
            green_count += g > 127
            asphalt_count += a > 127 or a == POLYGON_PARKING
            union += g > 127 or a > 127 or a == POLYGON_PARKING
    return total, green_count, asphalt_count, union


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("osm", type=Path, default=OSM, nargs="?")
    args = parser.parse_args()
    city = json.loads((MAP / "centrum.json").read_bytes())
    ao = Grid.from_header(MAP / "ao.bin")
    grid = Grid(math.ceil(ao.width * ao.px / PX), math.ceil(ao.height * ao.px / PX), ao.x0, ao.z0, PX)
    green, asphalt = bytearray(grid.size), bytearray(grid.size)
    geometry = MAP / "lots.json"
    lots_geometry = lot_records(json.loads(geometry.read_bytes())) if geometry.exists() else []
    drawn_lots = {lot.get("id") for lot in lots_geometry}
    lots = []
    for priority, ident, rings, area, parts in sorted(osm_surfaces(args.osm), key=lambda polygon: polygon[0]):
        g, a = CLASSES[priority]
        drawn_parts = [part for key, part in parts if key in drawn_lots] if priority == 5 else []
        spans = list(grid.polygon(rings))
        paint(green, spans, g)
        paint(asphalt, spans, a)
        for part in drawn_parts:
            paint(asphalt, grid.polygon(part), POLYGON_PARKING)
        if priority == 5 and area > 300:
            lots.append([ident, rings])
    pave_margins(green, city, grid)
    green = blur(green, grid)
    pixels = bytearray(grid.size * 2)
    pixels[::2], pixels[1::2] = green, asphalt
    total, g, a, union = coverage(bare_mask(city, grid), green, asphalt)
    with (MAP / "grounds.bin").open("wb") as dest:
        dest.write(HEADER.pack(grid.width, grid.height, grid.x0, grid.z0, grid.px))
        dest.write(pixels)
    # These independent OSM outlines let smoke CI check every large lot on a fresh clone.
    with PARKING.open("w", encoding="utf-8") as dest:
        dest.write("[\n" + ",\n".join(json.dumps(lot, separators=(",", ":")) for lot in lots) + "\n]\n")
    print(f"grounds: {grid.width}x{grid.height} at {grid.px:g} m/px, {len(lots)} large surface parking lots")
    print(f"grounds coverage: {total:,} bare texels, green {g / total:.2%}, "
          f"asphalt {a / total:.2%}, either {union / total:.2%}")


if __name__ == "__main__":
    main()
