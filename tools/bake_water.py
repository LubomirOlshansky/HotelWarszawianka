"""Bake the surface map for v0.9's water and wet streets: one RGBA texel per 2 m over the map.

Usage: python3 -I tools/bake_water.py game/map

Reads  game/map/centrum.json (water areas, fountains, plazas, paving, footways, roads,
       carriageway areas, bridge decks), game/map/terrain.json (the ground under decks)
Writes game/map/water.bin: uint32 width, uint32 height, float32 x0, z0, metres per pixel,
       then width*height RGBA bytes:
  R  distance to the shore inside water, 4 per metre (255 = 64 m or more; 0 off the
     water): the river's depth colour and the shore foam (ground.gdshader)
  G  the way the water flows, an angle: 128 = north, +-127 = +-180 degrees (east is
     positive); only where B says river. On dry ground under a bridge deck (more than 2
     texels from any water) the light of the lamps hung under the deck instead, 160 = one
     lamp's full brightness (bake_lights.py under_deck_light; ground.gdshader reads it
     only under a deck, where the lamp-light map holds the deck's own lamps). On dry road and
     paving with no deck over it and more than 2 texels from any deck or water texel: how
     deep the rain's standing water lies (ADR-0036): 255 = the deepest (a kerb's gutter, a
     dip), graded over a few texels so the shaders' threshold (it falls as the street gets
     wetter) cuts sub-texel shapes; 0 = none. Gutters run along the carriageway's edges,
     broken into lengths; dips are a sparse seeded set on roads and paving.
  B  what the top surface is: 0 nothing that reflects (grass, buildings, rails),
     64 paving (plazas, footways, paved squares), 128 road (strips, carriageway areas,
     bridge decks), 192 still water (ponds, fountains), 255 the river (flowing):
     post.gdshader's reflections and the wet sheen use it
  A  the height of a bridge deck over this point, (y + 32) * 4 (0 = no deck): the
     ground and water under a deck get no lamp pools (the lamps stand on the deck)

The river flows north. Its direction per row of the map comes from the middle of the
main river body in that row, smoothed along the river, so the flow turns with the
banks; ponds and fountains (water bodies under 20,000 m2) are still. Map-edge water
doesn't count as shore (the river runs off the map).
"""
import json
import math
import os
import struct
import sys

PX = 2.0
RIVER_AREA = 20000.0
# Wide basins with a shallow pale floor: (x, z, radius), and the farthest "shore" their water may show in metres, or
# their middle would turn as dark as a lake's. The park fountain by the Palace (game/scripts/palace_basins.gd).
SHALLOW = [(-1298.8, 24.0, 12.5)]
SHALLOW_REACH = 3.0
NONE, PAVING, ROAD, STILL, RIVER = 0, 64, 128, 192, 255
# Fountains that are a water mirror on flush granite (a point inside each ring): they reflect like
# still water but are no water to drive into. The same list as map_builder.gd's DRY_FOUNTAINS.
DRY_FOUNTAINS = [
    (515.0, -660.5),  # upper Vistula boulevard
    (1316.55, -2289.18),  # Skwer Markowska pavement fountain
]
# Standing water (ADR-0036): a gutter is deepest at the carriageway's edge texel (2 m from the
# nearest non-road texel) and gone GUTTER_REACH m in; GUTTER_CELL m noise cells break it into
# lengths (GUTTER_KEEP: the share kept). Dips: one chance in DIP_ODDS per DIP_CELL m cell, a
# disc DIP_R m across at most. GUARD m round any deck or water texel stays 0, so the filtered
# G byte never mixes with the river's flow or the under-deck lamps (ADR-0031).
GUTTER_REACH = 5.5
GUTTER_CELL = 9.0
GUTTER_KEEP = (0.32, 0.52)
DIP_CELL = 14.0
DIP_ODDS = 0.08
DIP_R = (1.6, 3.6)
GUARD = 6.0


def inside(pt, poly):
    """Whether point pt lies inside polygon poly (even-odd rule)."""
    x, z = pt
    hit = False
    j = len(poly) - 1
    for i in range(len(poly)):
        (xi, zi), (xj, zj) = poly[i], poly[j]
        if (zi > z) != (zj > z) and x < (xj - xi) * (z - zi) / (zj - zi) + xi:
            hit = not hit
        j = i
    return hit


def ring(flat):
    return list(zip(flat[0::2], flat[1::2]))


def area(poly):
    s = 0.0
    for (ax, az), (bx, bz) in zip(poly, poly[1:] + poly[:1]):
        s += ax * bz - bx * az
    return abs(s) * 0.5


class Grid:
    def __init__(self, x0, z0, w, h):
        self.x0, self.z0, self.w, self.h = x0, z0, w, h

    def fill(self, buf, poly, value, mode="set"):
        """Scanline fill (even-odd) of a polygon, at pixel centres."""
        if len(poly) < 3:
            return
        zs = [p[1] for p in poly]
        j0 = max(0, int((min(zs) - self.z0) / PX))
        j1 = min(self.h - 1, int((max(zs) - self.z0) / PX) + 1)
        n = len(poly)
        for j in range(j0, j1 + 1):
            zc = self.z0 + (j + 0.5) * PX
            xs = []
            for k in range(n):
                ax, az = poly[k]
                bx, bz = poly[(k + 1) % n]
                if (az > zc) != (bz > zc):
                    xs.append(ax + (zc - az) * (bx - ax) / (bz - az))
            xs.sort()
            row = j * self.w
            for a, b in zip(xs[0::2], xs[1::2]):
                i0 = max(0, int(math.ceil((a - self.x0) / PX - 0.5)))
                i1 = min(self.w - 1, int(math.floor((b - self.x0) / PX - 0.5)))
                for i in range(i0, i1 + 1):
                    if mode == "max":
                        buf[row + i] = max(buf[row + i], value)
                    else:
                        buf[row + i] = value

    def strip(self, buf, pts, half, value, shift=0.0, heights=None):
        """A polyline `half` metres either side (its line moved `shift` to the right);
        with `heights` (one per point), writes the interpolated height (max) instead."""
        for k in range(len(pts) - 1):
            (ax, az), (bx, bz) = pts[k], pts[k + 1]
            length = math.hypot(bx - ax, bz - az)
            if length < 0.01:
                continue
            dx, dz = (bx - ax) / length, (bz - az) / length
            rx, rz = -dz, dx
            ax, az, bx, bz = ax + rx * shift, az + rz * shift, bx + rx * shift, bz + rz * shift
            lo_x = min(ax, bx) - half - PX
            hi_x = max(ax, bx) + half + PX
            lo_z = min(az, bz) - half - PX
            hi_z = max(az, bz) + half + PX
            i0 = max(0, int((lo_x - self.x0) / PX))
            i1 = min(self.w - 1, int((hi_x - self.x0) / PX))
            j0 = max(0, int((lo_z - self.z0) / PX))
            j1 = min(self.h - 1, int((hi_z - self.z0) / PX))
            for j in range(j0, j1 + 1):
                zc = self.z0 + (j + 0.5) * PX
                row = j * self.w
                for i in range(i0, i1 + 1):
                    xc = self.x0 + (i + 0.5) * PX
                    t = ((xc - ax) * dx + (zc - az) * dz) / length
                    if t < -0.02 or t > 1.02:
                        continue
                    across = abs((xc - ax) * rx + (zc - az) * rz)
                    if across > half:
                        continue
                    if heights is None:
                        buf[row + i] = value
                    else:
                        y = heights[k] + (heights[k + 1] - heights[k]) * min(1.0, max(0.0, t))
                        code = max(1, min(255, int(round((y + 32.0) * 4.0))))
                        buf[row + i] = max(buf[row + i], code)


def distance(water, w, h):
    """Chamfer distance (metres) from each water pixel to the nearest dry one; pixels
    beyond the map's edge count as water."""
    inf = 1e9
    d = [inf if water[k] else 0.0 for k in range(w * h)]
    a, b = PX, PX * math.sqrt(2.0)
    for j in range(h):
        row = j * w
        for i in range(w):
            k = row + i
            v = d[k]
            if v == 0.0:
                continue
            if i > 0:
                v = min(v, d[k - 1] + a)
            if j > 0:
                v = min(v, d[k - w] + a)
                if i > 0:
                    v = min(v, d[k - w - 1] + b)
                if i < w - 1:
                    v = min(v, d[k - w + 1] + b)
            d[k] = v
    for j in range(h - 1, -1, -1):
        row = j * w
        for i in range(w - 1, -1, -1):
            k = row + i
            v = d[k]
            if v == 0.0:
                continue
            if i < w - 1:
                v = min(v, d[k + 1] + a)
            if j < h - 1:
                v = min(v, d[k + w] + a)
                if i < w - 1:
                    v = min(v, d[k + w + 1] + b)
                if i > 0:
                    v = min(v, d[k + w - 1] + b)
            d[k] = v
    return d


def _hash(i, j, seed):
    """A stable 0..1 hash of an integer cell (the same on every machine)."""
    n = (i * 374761393 + j * 668265263 + seed * 2147483647) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFFFF) / float(0xFFFFFF)


def _vnoise(x, z, seed):
    """Value noise on unit cells (smoothstep blend of four cell hashes)."""
    i, j = math.floor(x), math.floor(z)
    fx, fz = x - i, z - j
    ux, uz = fx * fx * (3 - 2 * fx), fz * fz * (3 - 2 * fz)
    a, b = _hash(i, j, seed), _hash(i + 1, j, seed)
    c, d = _hash(i, j + 1, seed), _hash(i + 1, j + 1, seed)
    return (a + (b - a) * ux) + ((c + (d - c) * ux) - (a + (b - a) * ux)) * uz


def _smooth(e0, e1, v):
    t = min(1.0, max(0.0, (v - e0) / (e1 - e0)))
    return t * t * (3 - 2 * t)


def standing_water(kind, deck, water, w, h, x0, z0):
    """The G byte's standing water on dry land (ADR-0036): gutters along the carriageway's
    edges and sparse dips, 0..255, and 0 within GUARD m of any deck or water texel."""
    road = bytearray(1 if kind[k] == ROAD and not deck[k] else 0 for k in range(w * h))
    to_edge = distance(road, w, h)
    wet_or_deck = bytearray(1 if (deck[k] or water[k]) else 0 for k in range(w * h))
    clear = distance(bytearray(1 - v for v in wet_or_deck), w, h)
    out = bytearray(w * h)
    for j in range(h):
        zc = z0 + (j + 0.5) * PX
        row = j * w
        for i in range(w):
            k = row + i
            if kind[k] not in (ROAD, PAVING) or wet_or_deck[k] or clear[k] <= GUARD:
                continue
            xc = x0 + (i + 0.5) * PX
            depth = 0.0
            if road[k]:
                g = min(1.0, max(0.0, (GUTTER_REACH - to_edge[k]) / (GUTTER_REACH - PX)))
                if g > 0.0:
                    depth = g * _smooth(GUTTER_KEEP[0], GUTTER_KEEP[1], _vnoise(xc / GUTTER_CELL, zc / GUTTER_CELL, 7))
            ci, cj = math.floor(xc / DIP_CELL), math.floor(zc / DIP_CELL)
            for di in (-1, 0, 1):
                for dj in (-1, 0, 1):
                    a, b = ci + di, cj + dj
                    if _hash(a, b, 11) >= DIP_ODDS:
                        continue
                    cx = (a + 0.2 + 0.6 * _hash(a, b, 13)) * DIP_CELL
                    cz = (b + 0.2 + 0.6 * _hash(a, b, 17)) * DIP_CELL
                    r = DIP_R[0] + (DIP_R[1] - DIP_R[0]) * _hash(a, b, 19)
                    d = math.hypot(xc - cx, zc - cz)
                    if d < r + PX:
                        depth = max(depth, min(1.0, 1.6 * (r + PX - d) / (r + PX)))
            if depth > 0.0:
                out[k] = max(0, min(255, int(round(min(1.0, depth) * 255))))
    return out


def main(map_dir):
    data = json.load(open(os.path.join(map_dir, "centrum.json")))
    x0, z0, x1, z1 = data["bounds"]
    w = int(math.ceil((x1 - x0) / PX))
    h = int(math.ceil((z1 - z0) / PX))
    g = Grid(x0, z0, w, h)
    kind = bytearray(w * h)
    deck = bytearray(w * h)

    # What reflects: paving, then roads over it, then water over everything.
    for a in data["areas"]:
        if a["k"] == "plaza":
            g.fill(kind, ring(a["p"]), PAVING)
    for s in data.get("surfaces", []):
        if s["k"] in ("paving", "granite"):
            g.fill(kind, ring(s["p"]), PAVING)
    # Car parks (tools/bake_lots.py) darken in rain like the street, so they hold puddles too:
    # asphalt reflects as a road, pavers and gravel as paving (Astra review 2026-12-13: 313 of
    # 359 Powiśle bay centres had no wet mask). Before roads, so a drive through a lot keeps ROAD.
    lots_path = os.path.join(map_dir, "lots.json")
    if os.path.exists(lots_path):
        for lot in json.load(open(lots_path))["lots"]:
            g.fill(kind, ring(lot["p"]), ROAD if lot.get("s", "asphalt") == "asphalt" else PAVING)
    for p in data["paths"]:
        if p["k"] in ("foot", "cycle"):
            g.strip(kind, ring(p["p"]), float(p["w"]) * 0.5, PAVING)
    for r in data["roads"]:
        g.strip(kind, ring(r["p"]), float(r["w"]) * 0.5, ROAD, float(r.get("c", 0.0)))
    for c in data.get("carriage", []):
        g.fill(kind, ring(c["p"]), ROAD)
    water = bytearray(w * h)
    river = bytearray(w * h)
    for a in data["areas"]:
        if a["k"] != "water":
            continue
        poly = ring(a["p"])
        flowing = area(poly) >= RIVER_AREA
        g.fill(water, poly, 1)
        g.fill(kind, poly, RIVER if flowing else STILL)
        if flowing:
            g.fill(river, poly, 1)
    for s in data.get("surfaces", []):
        if s["k"] == "fountain":
            poly = ring(s["p"])
            if any(inside(q, poly) for q in DRY_FOUNTAINS):
                g.fill(kind, poly, STILL)  # a water mirror: it reflects, but it is dry ground
                continue
            g.fill(water, poly, 1)
            g.fill(kind, poly, STILL)
    # Bridge decks: their top is a road or a footway; the height goes into A.
    for piece in data.get("decks", {}).get("pieces", []):
        pts = ring(piece["p"])
        half = (float(piece["l"]) + float(piece["r"])) * 0.5 + 0.2
        shift = (float(piece["r"]) - float(piece["l"])) * 0.5
        g.strip(deck, pts, half, 0, shift, piece["h"])
        if piece["k"] in ("road", "path"):
            g.strip(kind, pts, half, ROAD if piece["k"] == "road" else PAVING, shift)

    dist = distance(water, w, h)
    for x, z, r in SHALLOW:
        for j in range(max(0, int((z - r - z0) / PX)), min(h, int((z + r - z0) / PX) + 1)):
            for i in range(max(0, int((x - r - x0) / PX)), min(w, int((x + r - x0) / PX) + 1)):
                dist[j * w + i] = min(dist[j * w + i], SHALLOW_REACH)
    shore = bytearray(min(255, int(round(dist[k] * 4.0))) if water[k] else 0 for k in range(w * h))

    # The river's direction: the middle of the river in each row, smoothed along z.
    mids = []
    for j in range(h):
        row = j * w
        xs = [i for i in range(w) if river[row + i]]
        mids.append(sum(xs) / len(xs) * PX + x0 if xs else None)
    known = [(j, m) for j, m in enumerate(mids) if m is not None]
    smooth = [None] * h
    reach = int(120.0 / PX)
    for j, _ in known:
        near = [m for jj, m in known if abs(jj - j) <= reach]
        smooth[j] = sum(near) / len(near)
    flow = bytearray(w * h)
    for j in range(h):
        if smooth[j] is None:
            continue
        a = smooth[max(0, j - 10)] if smooth[max(0, j - 10)] is not None else smooth[j]
        b = smooth[min(h - 1, j + 10)] if smooth[min(h - 1, j + 10)] is not None else smooth[j]
        # Northwards (towards -z): from row j+10 to row j-10.
        fx = a - b
        fz = -20.0 * PX
        ang = math.atan2(fx, -fz)                 # 0 = north, + = east
        code = max(1, min(255, int(round(128 + ang / math.pi * 127))))
        row = j * w
        for i in range(w):
            if river[row + i]:
                flow[row + i] = code

    # The lamps under the viaducts (night-drive reel, 2026-12-07): on dry ground only, two texels
    # clear of any water, so the filtered texel never mixes them with the river's flow.
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import bake_lights
    under, n_under = bake_lights.under_deck_light(map_dir, x0, z0, w, h, PX)
    under_px = 0
    for k in range(w * h):
        if not under[k] or not deck[k]:
            continue
        i, j = k % w, k // w
        if any(water[jj * w + ii] for jj in range(max(0, j - 2), min(h, j + 3))
               for ii in range(max(0, i - 2), min(w, i + 3))):
            continue
        flow[k] = under[k]
        under_px += 1

    # Standing water on dry land (ADR-0036): G, where no flow or under-deck lamp lies.
    puddles = standing_water(kind, deck, water, w, h, x0, z0)
    puddle_px = 0
    for k in range(w * h):
        if puddles[k] and not flow[k]:
            flow[k] = puddles[k]
            puddle_px += 1

    out = bytearray(w * h * 4)
    out[0::4] = shore
    out[1::4] = flow
    out[2::4] = kind
    out[3::4] = deck
    path = os.path.join(map_dir, "water.bin")
    with open(path, "wb") as f:
        f.write(struct.pack("<IIfff", w, h, x0, z0, PX))
        f.write(bytes(out))
    counts = {}
    for v in kind:
        counts[v] = counts.get(v, 0) + 1
    deep = max(dist[k] for k in range(w * h) if water[k]) if any(water) else 0
    angles = sorted(set(flow[k] for k in range(w * h) if river[k]) - {0})
    print("%s: %dx%d at %.0f m, water %d px (deepest %.0f m from a shore), river flow %.0f..%.0f degrees, "
          "paving %d, road %d, still water %d, river %d, under decks %d px (%d lit by %d lamps under them), "
          "standing water %d px" % (
              path, w, h, PX, sum(water), deep,
              (angles[0] - 128) / 127 * 180 if angles else 0, (angles[-1] - 128) / 127 * 180 if angles else 0,
              counts.get(PAVING, 0), counts.get(ROAD, 0), counts.get(STILL, 0), counts.get(RIVER, 0),
              sum(1 for v in deck if v), under_px, n_under, puddle_px))


if __name__ == "__main__":
    main(sys.argv[1])
