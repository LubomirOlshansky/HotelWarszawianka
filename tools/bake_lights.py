"""Bake the street-lamp light map for the night look: a pool of light on the
ground under every lamp, the streets' warm white or the neutral white, cut off where a
building stands between the lamp and the ground (pools stop at walls). The
ground, facade and tree shaders add it as emission when the lights are on, so
1.8k lamps cost one texture read instead of 1.8k lights.

Usage: python3 -I tools/bake_lights.py game/map

Reads  game/map/centrum.json (lamps, roads, paths, buildings), game/map/lod2.json (footprints)
       and game/data/mdm_shop_lights.json (oriented shop fronts and arcade depths)
       and game/data/garden_lights.json (a place's own small lights)
Writes lights.bin with citywide RG8 pools and generated support transforms.
The pilot's compact support and socket records come from centrum.json.


Night plan C2 (2026-11-29): Warsaw's streets are LED now, warm white (about 3000-3500 K); the
sodium orange is gone. The first byte ("sodium" in the code, a name kept for the history) is
the streets' warm white; the second ("led") the neutral white of the lamps by footpaths and in
parks (no street within 14 m), the stadium's ring and the named streets in NEUTRAL_STREETS
(Krakowskie Przedmieście's white croziers, F's night photos). Before C2 a hash of the name put
about a quarter of the streets on the second channel.
"""
import json
import math
import os
import struct
import sys
from pathlib import Path
from tempfile import NamedTemporaryFile
from time import perf_counter

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bake_furniture
import mlotek_carpark

PX = 1.0             # metres per pixel (matches ao.bin)
RADIUS = {"sodium": 15.0, "led": 12.0}
PEAK = {"sodium": 1.0, "led": 0.9}
ARM = 1.2            # the lamp head hangs 1.2 m out from the pole (map_builder.gd)
RAYS = 240           # shadow rays per lamp
STEP = 0.5           # ray march step, metres
SINK = 1.5           # light reaches this far into a wall (lights the facade's own pixels)
SCALE = 160.0        # byte value of brightness 1.0
NEUTRAL_STREETS = {"Krakowskie Przedmieście"}  # named streets on the neutral-white channel (C2)
# Keep the square's historic pastorałki on the warm-white channel. Their small
# pools leave the church and the shop displays legible beyond the pavements.
PLAC_TRZECH_KRZYZY = (-100.0, 590.0)
PLAC_TRZECH_KRZYZY_REACH = 100.0
PASTORAL_RADIUS = 12.5
PASTORAL_PEAK = 0.78
BRIDGE_SPACING = 34.0  # metres between the lamps added along bridges
BRIDGE_MIN_LENGTH = 40.0  # shorter bridge ways get no generated lamp station
BRIDGE_POOL_ALONG = 25.0  # metres down the carriageway from a lamp head
BRIDGE_POOL_ACROSS = 7.0  # metres across a standard 6 m carriageway
BRIDGE_POOL_WIDEN = 0.8  # metres of extra reach per metre of width above 6 m
BRIDGE_POOL_SKIRT = 0.30
BRIDGE_POOL_CORE = 0.85
BRIDGE_POOL_CORE_R = 2.10  # metres, keeps the bright spot small for river reflections
ROAD_KINDS = {"primary", "primary_link", "secondary", "secondary_link", "tertiary", "tertiary_link",
              "residential", "living_street", "unclassified", "service"}


def fill_polygon(grid, w, h, x0, z0, poly):
    """Scanline fill (even-odd) of a polygon in metres."""
    zs = [p[1] for p in poly]
    j0 = max(0, int((min(zs) - z0) / PX))
    j1 = min(h - 1, int((max(zs) - z0) / PX) + 1)
    n = len(poly)
    for j in range(j0, j1 + 1):
        zc = z0 + (j + 0.5) * PX
        xs = []
        for k in range(n):
            ax, az = poly[k]
            bx, bz = poly[(k + 1) % n]
            if (az > zc) != (bz > zc):
                xs.append(ax + (zc - az) * (bx - ax) / (bz - az))
        xs.sort()
        row = j * w
        for a, b in zip(xs[0::2], xs[1::2]):
            i0 = max(0, int((a - x0) / PX + 0.5))
            i1 = min(w - 1, int((b - x0) / PX - 0.5))
            for i in range(i0, i1 + 1):
                grid[row + i] = 1


class RoadIndex:
    """Points every 4 m along the streets, bucketed in 32 m cells, with the street's name."""

    CELL = 32.0

    def __init__(self, roads):
        self.cells = {}
        for r in roads:
            if r["k"] not in ROAD_KINDS:
                continue
            name = r.get("name") or ""
            half = float(r.get("w", 6.0)) * 0.5
            flat = r["p"]
            pts = list(zip(flat[0::2], flat[1::2]))
            shift = float(r.get("c", 0.0))   # map round 2: the drawn carriageway's centre
            for (ax, az), (bx, bz) in zip(pts, pts[1:]):
                length = math.hypot(bx - ax, bz - az)
                steps = max(1, int(length / 2.0))
                for s in range(steps + 1):
                    t = s / steps
                    x, z = ax + (bx - ax) * t, az + (bz - az) * t
                    if shift and length > 0:
                        x, z = x - (bz - az) / length * shift, z + (bx - ax) / length * shift
                    key = (int(math.floor(x / self.CELL)), int(math.floor(z / self.CELL)))
                    self.cells.setdefault(key, []).append((x, z, half, name, r["k"]))

    def nearest(self, x, z, named=False):
        """(distance to the kerb, name, kind) of the closest street (`named`: with a name), or None."""
        ci, cj = int(math.floor(x / self.CELL)), int(math.floor(z / self.CELL))
        best = None
        for dj in (-1, 0, 1):
            for di in (-1, 0, 1):
                for (px, pz, half, name, kind) in self.cells.get((ci + di, cj + dj), ()):
                    if named and not name:
                        continue
                    d = math.hypot(px - x, pz - z) - half
                    if best is None or d < best[0]:
                        best = (d, name, kind)
        return best


def bridge_lamps(roads):
    """Lamps every BRIDGE_SPACING metres along both edges of every bridge carriageway
    (OpenStreetMap maps none on Most Poniatowskiego). The arm leans over the road;
    the bake-only profile carries the road tangent and transverse reach."""
    out = []
    for r in roads:
        if not r.get("bridge") or r["k"] in ("service", "footway", "path"):
            continue
        flat = r["p"]
        pts = list(zip(flat[0::2], flat[1::2]))
        length = sum(math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts, pts[1:]))
        if length < BRIDGE_MIN_LENGTH:
            continue
        width = float(r.get("w", 7.0))
        side_off = width * 0.5 + 0.2
        # Wider roads need more reach so the centre still catches light between stations.
        across = BRIDGE_POOL_ACROSS + BRIDGE_POOL_WIDEN * max(0.0, width - 6.0)
        shift = float(r.get("c", 0.0))  # the carriageway's centre, right of the way's line
        count = max(1, int(length // BRIDGE_SPACING))
        start = (length - (count - 1) * BRIDGE_SPACING) * 0.5
        for k in range(count):
            at = start + k * BRIDGE_SPACING
            run = 0.0
            for (ax, az), (bx, bz) in zip(pts, pts[1:]):
                seg = math.hypot(bx - ax, bz - az)
                if seg > 0 and run + seg >= at:
                    t = (at - run) / seg
                    x, z = ax + (bx - ax) * t, az + (bz - az) * t
                    dx, dz = (bx - ax) / seg, (bz - az) / seg
                    for side in (-1.0, 1.0):
                        nx, nz = -dz * side, dx * side
                        # Arm towards the road's middle: (cos a, -sin a) = -n.
                        a = math.atan2(nz, -nx)
                        off = side_off + shift * side
                        out.append((x + nx * off, z + nz * off, a, (dx, dz, across)))
                    break
                run += seg
    return out


class CarriageIndex:
    """Map round 2: the ground's carriageway areas (`carriage`, dk none), for a point-in-area test."""
    CELL = 32.0

    def __init__(self, carriage):
        self.cells = {}
        self.polys = []
        for c in carriage:
            if c.get("dk") is not None:
                continue
            q = list(zip(c["p"][0::2], c["p"][1::2]))
            k = len(self.polys)
            self.polys.append(q)
            xs, zs = [p[0] for p in q], [p[1] for p in q]
            for i in range(int(math.floor(min(xs) / self.CELL)), int(math.floor(max(xs) / self.CELL)) + 1):
                for j in range(int(math.floor(min(zs) / self.CELL)), int(math.floor(max(zs) / self.CELL)) + 1):
                    self.cells.setdefault((i, j), []).append(k)

    def hit(self, x, z):
        for k in self.cells.get((int(math.floor(x / self.CELL)), int(math.floor(z / self.CELL))), ()):
            q = self.polys[k]
            inside = False
            for (ax, az), (bx, bz) in zip(q, q[1:] + q[:1]):
                if (az > z) != (bz > z) and x < ax + (z - az) * (bx - ax) / (bz - az):
                    inside = not inside
            if inside:
                return True
        return False


STREET_KINDS = {"primary", "secondary", "tertiary", "residential", "unclassified"}   # map round 2: the streets (named, see street_lamps)
STREET_SPACING = 34.0  # map round 2: lamps along a main street's stretch OpenStreetMap leaves unlit...
LAMP_GAP = 22.0        # ...where no lamp (mapped or added) stands within this of the kerb point
APPROACH_SPACING = 20.0  # map round 2 (D7): lamps along a structure's approaches on the ground
DECK_LAMP_AIR = 2.0    # map round 2: a lamp this far over the ground on a deck lights only the deck
THROUGH_STREET = 600.0 # ...and a named residential street this long or longer (all its ways; Nowy Świat 1.1 km)
# Night streets (2026-11-02, BACKLOG "From map review B"): at 34 m a side, staggered, a lamp's
# pool (its lit bands reach 9-12 m, night.gdshaderinc POOL_STEPS) left dark gaps along the wide
# avenues, and Al. Jerozolimskie and Nowy Świat read much darker than Marszałkowska, whose mapped
# lamps stand closer. The avenues' unlit stretches get a lamp every MAIN_SPACING a side wherever
# none stands within MAIN_GAP (Warsaw's avenue poles are about 25-30 m apart a side).
MAIN_KINDS = {"primary", "secondary"}
MAIN_SPACING = 26.0
MAIN_GAP = 16.0
# ...and the royal route is lit from both pavements (Nowy Świat's lanterns stand on both sides; a
# residential street is otherwise lit from one side).
BOTH_SIDES = {"Nowy Świat", "Krakowskie Przedmieście"}
BOTH_GAP = 12.0        # ...a narrow street: the gap keeps the lamp across it (8 m over, 13 m along) free
KERB_REACH = 8         # ...and a kerb point on asphalt steps out up to 8 x 0.5 m to the pavement


def street_lamps(roads, lamps, blocked, taken, decks, trams, kerb_of, spacing=STREET_SPACING, min_len=STREET_SPACING, gap=LAMP_GAP,
                 main=(MAIN_SPACING, MAIN_GAP)):
    """Map round 2 (2026-10-29, L3/D7): the main streets read dark at night wherever OpenStreetMap
    maps no street lamps along them (Al. Jerozolimskie east of Rondo Dmowskiego: none within 40 m
    of (-615, 394); Nowy Świat at (-331, 18); Most Poniatowskiego's abutments between the towers).
    Along every ground primary, secondary or tertiary street a lamp goes every STREET_SPACING at
    the kerb (0.6 m out; a one-way carriageway on its right, the outer side of a dual
    carriageway; a two-way street on both sides, staggered) wherever no lamp stands within
    LAMP_GAP, the spot is not in a building, on a carriageway, a tram track or under or on a
    deck. `main` (spacing, gap) replaces them on the primary and secondary avenues (None: no
    change). (x, z, arm angle) with the arm over the road."""
    out = []
    near = {}

    def add_near(x, z):
        near.setdefault((int(x // 32), int(z // 32)), []).append((x, z))

    def has_near(x, z, r):
        ci, cj = int(x // 32), int(z // 32)
        for di in (-1, 0, 1):
            for dj in (-1, 0, 1):
                for lx, lz in near.get((ci + di, cj + dj), ()):
                    if (lx - x) ** 2 + (lz - z) ** 2 < r * r:
                        return True
        return False
    for i in range(0, len(lamps) - 1, 2):
        add_near(lamps[i], lamps[i + 1])
    for x, z, *_ in taken:
        add_near(x, z)
    tram_cells = {}
    for t in trams:
        p = list(zip(t["p"][0::2], t["p"][1::2]))
        for (ax, az), (bx, bz) in zip(p, p[1:]):
            n = max(1, int(math.hypot(bx - ax, bz - az) / 2.0))
            for k in range(n + 1):
                x, z = ax + (bx - ax) * k / n, az + (bz - az) * k / n
                tram_cells.setdefault((int(x // 8), int(z // 8)), []).append((x, z))

    def on_tram(x, z):
        ci, cj = int(x // 8), int(z // 8)
        return any((tx - x) ** 2 + (tz - z) ** 2 < 2.0 ** 2 for di in (-1, 0, 1) for dj in (-1, 0, 1)
                   for tx, tz in tram_cells.get((ci + di, cj + dj), ()))
    through = {}
    for r in roads:
        if r.get("name") and r["k"] in STREET_KINDS:
            p = list(zip(r["p"][0::2], r["p"][1::2]))
            through[r["name"]] = through.get(r["name"], 0.0) + sum(math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(p, p[1:]))
    for r in roads:
        if r["k"] not in STREET_KINDS or r.get("bridge") or r.get("dk") is not None or r.get("tn") is not None:
            continue
        if r["k"] in ("residential", "unclassified") and through.get(r.get("name") or "", 0.0) < THROUGH_STREET:
            continue   # a named through street only (Nowy Świat; driveways and short side streets stay as mapped)
        pts = list(zip(r["p"][0::2], r["p"][1::2]))
        length = sum(math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts, pts[1:]))
        if length < min_len:
            continue
        shift = float(r.get("c", 0.0))
        side_off = float(r.get("w", 7.0)) * 0.5 + 0.6
        # A side street (residential, unclassified) is lit from one side, as Warsaw's are.
        sides = (1.0,) if r.get("oneway") or (r["k"] in ("residential", "unclassified") and
                                              r.get("name") not in BOTH_SIDES) else (1.0, -1.0)
        step, room = (spacing, gap) if main is None else (
            main if r["k"] in MAIN_KINDS else (MAIN_SPACING, BOTH_GAP) if r.get("name") in BOTH_SIDES else (spacing, gap))
        for side in sides:
            stagger = 0.0 if side > 0 else step * 0.5
            at = min(step * 0.5 + stagger, length * (0.35 if side > 0 else 0.65))
            while at < length:
                run = 0.0
                for (ax, az), (bx, bz) in zip(pts, pts[1:]):
                    seg = math.hypot(bx - ax, bz - az)
                    if seg > 0 and run + seg >= at:
                        t = (at - run) / seg
                        x, z = ax + (bx - ax) * t, az + (bz - az) * t
                        dx, dz = (bx - ax) / seg, (bz - az) / seg
                        # "Right" of a direction (dx, dz) is (-dz, dx) (bake_roads).
                        nx, nz = -dz * side, dx * side
                        off = side_off + shift * side
                        px, pz = x + nx * off, z + nz * off
                        # Night streets: where the asphalt is wider than the way's width (parking
                        # bays along Nowy Świat) the kerb point steps out to the pavement.
                        k = 0
                        while main is not None and k < KERB_REACH and blocked(px, pz):
                            px, pz, k = px + nx * 0.5, pz + nz * 0.5, k + 1
                        free = not has_near(px, pz, room) and not blocked(px, pz) and not on_tram(px, pz)
                        if free:
                            kerb = kerb_of(px, pz)
                            free = kerb is None or kerb[0] >= 0.3
                        if free and decks is not None:
                            free = not decks.at(px, pz) and not decks.at(x, z)
                        if free:
                            a = math.atan2(nz, -nx)   # arm towards the road (as bridge_lamps)
                            out.append((px, pz, a, r.get("name") or ""))
                            add_near(px, pz)
                        break
                    run += seg
                at += step
    return out



# F's drone photos of Stadion Narodowy at night (2026-11-21): lamp posts line every path round
# the stadium's foot and its avenues, on the plaza between the embankment and the streets.
# OpenStreetMap maps almost none there. A lamp every STADIUM_SPACING along each footway between
# STADIUM_RING (metres from the bowl's centre), beside the path, LED-white like the photos.
STADIUM_RING = (150.0, 265.0)
STADIUM_SPACING = 10.0
STADIUM_SIDE = 1.6
AVENUE_REACH = 120.0


def stadium_centre(buildings):
    """The bowl's centre: the middle of the 72 inner masts (50 m, from the ground, under 2.5 m
    across), as landmarks/praga.gd finds them. None if they are not mapped."""
    pts = []
    for b in buildings:
        q = b["p"]
        xs, zs = q[0::2], q[1::2]
        if len(xs) < 3 or abs(float(b["h"]) - 50.0) >= 0.5 or float(b["mh"]) >= 0.5:
            continue
        cx, cz = sum(xs) / len(xs), sum(zs) / len(zs)
        if not (1250 < cx < 1700 and -820 < cz < -370):
            continue
        if math.hypot(max(xs) - min(xs), max(zs) - min(zs)) > 2.5:
            continue
        pts.append((cx, cz))
    if len(pts) < 24:
        return None
    return (sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts))


def stadium_lamps(osm, lamps, blocked, taken):
    """Lamp posts along the footways round the stadium: (x, z, arm angle), the arm over the path."""
    c = stadium_centre(osm["buildings"])
    if c is None:
        return []
    have = [(lamps[i], lamps[i + 1]) for i in range(0, len(lamps) - 1, 2)] + [(q[0], q[1]) for q in taken]
    out = []

    def free(x, z):
        return all(math.hypot(x - a, z - b) > STADIUM_SPACING * 0.6 for a, b in have + [(q[0], q[1]) for q in out])
    for p in osm["paths"]:
        if p.get("k") != "foot":
            continue
        q = list(zip(p["p"][0::2], p["p"][1::2]))
        half = float(p.get("w", 2.2)) * 0.5 + STADIUM_SIDE
        t = STADIUM_SPACING * 0.5
        side = 1.0
        for (ax, az), (bx, bz) in zip(q, q[1:]):
            seg = math.hypot(bx - ax, bz - az)
            if seg < 0.01:
                continue
            ux, uz = (bx - ax) / seg, (bz - az) / seg
            while t < seg:
                mx, mz = ax + ux * t, az + uz * t
                r = math.hypot(mx - c[0], mz - c[1])
                if STADIUM_RING[0] <= r <= STADIUM_RING[1]:
                    nx, nz = -uz * side, ux * side
                    px, pz = mx + nx * half, mz + nz * half
                    if not blocked(px, pz) and free(px, pz):
                        out.append((px, pz, math.atan2(nz, -nx)))
                    side = -side
                t += STADIUM_SPACING
            t -= seg
    # The avenue to a broad flight (Stadion's east gate, F's photos): two rows of lamps along
    # the service way that ends at the flight's foot, the flight's width apart.
    for st in osm.get("steps", []):
        w = float(st.get("w", 0.0))
        sp = st["p"]
        if w < 20.0 or math.hypot(sp[-2] - sp[0], sp[-1] - sp[1]) < 10.0:
            continue
        ends = [(sp[0], sp[1]), (sp[-2], sp[-1])]
        for rd in osm["roads"]:
            if rd.get("k") != "service" or rd.get("bridge"):
                continue
            q = list(zip(rd["p"][0::2], rd["p"][1::2]))
            if not any(math.hypot(q[0][0] - ex, q[0][1] - ez) < 15.0 for ex, ez in ends):
                if any(math.hypot(q[-1][0] - ex, q[-1][1] - ez) < 15.0 for ex, ez in ends):
                    q.reverse()
                else:
                    continue
            walked = 0.0
            t = STADIUM_SPACING * 0.5
            for (ax, az), (bx, bz) in zip(q, q[1:]):
                seg = math.hypot(bx - ax, bz - az)
                if seg < 0.01:
                    continue
                ux, uz = (bx - ax) / seg, (bz - az) / seg
                while t < seg and walked + t < AVENUE_REACH:
                    mx, mz = ax + ux * t, az + uz * t
                    for side in (-1.0, 1.0):
                        nx, nz = -uz * side, ux * side
                        px, pz = mx + nx * w * 0.5, mz + nz * w * 0.5
                        if not blocked(px, pz) and free(px, pz):
                            out.append((px, pz, math.atan2(nz, -nx)))
                    t += STADIUM_SPACING
                t -= seg
                walked += seg
    return out


def paint_shop_spill(warm, w, h, x0, z0, blocked):
    """Feather the shop bands across the footway in the existing warm channel."""
    source = Path(__file__).resolve().parents[1] / "game/data/mdm_shop_lights.json"
    fronts = json.loads(source.read_text(encoding="utf-8"))
    start = perf_counter()
    reach = 7.0
    for ax, az, bx, bz, recess in fronts.values():
        length = math.hypot(bx - ax, bz - az)
        ux, uz = (bx - ax) / length, (bz - az) / length
        pad = reach + 1.0
        i0 = max(0, math.floor((min(ax, bx) - pad - x0) / PX))
        i1 = min(w, math.ceil((max(ax, bx) + pad - x0) / PX))
        j0 = max(0, math.floor((min(az, bz) - pad - z0) / PX))
        j1 = min(h, math.ceil((max(az, bz) + pad - z0) / PX))
        for j in range(j0, j1):
            z = z0 + (j + 0.5) * PX
            for i in range(i0, i1):
                x = x0 + (i + 0.5) * PX
                along = (x - ax) * ux + (z - az) * uz
                across = (z - az) * ux - (x - ax) * uz
                if not (0.0 < along < length and -recess - 0.25 < across < reach):
                    continue
                # Mapped footprints include the arcade roofs. Their open floors are within
                # the surveyed recess; ordinary shop spill stays outside mapped solid walls.
                if across >= 0.0 and blocked(x, z):
                    continue
                end = min(1.0, along / 2.5, (length - along) / 2.5)
                falloff = 1.0 - (max(0.0, across) / reach) ** 2
                # The facade shader samples 1.2 m from the wall. Keep the stronger
                # street-side wash beyond that sample so it stays at pavement level.
                pavement = min(1.0, (max(0.0, across) / 2.9) ** 2)
                edge = 0.82 if across < 0.0 and recess > 0.0 else 0.18 + 0.82 * pavement
                at = j * w + i
                spill = 0.77 * end * edge * falloff * falloff
                warm[at] = max(warm[at], spill)
    print(f"shop spill: {len(fronts)} MDM frontages in {perf_counter() - start:.3f} s")


def paint_garden_lights(warm, w, h, x0, z0, blocked):
    """The small lights of a place's gardens (bulb strings, pendants, table lamps), too low and too many
    to be street lamps: soft warm pools from game/data/garden_lights.json, {place: [[x, z, radius, peak]]}.
    They stop at walls, lighting the wall's foot, and overlap with max(), so a row of them reads as one
    even glow and never adds up on top of a street lamp (Fabryka Norblina's lane, F 2026-12-22)."""
    source = Path(__file__).resolve().parents[1] / "game/data/garden_lights.json"
    places = json.loads(source.read_text(encoding="utf-8"))
    for cx, cz, radius, peak in (light for lights in places.values() for light in lights):
        for j in range(max(0, math.floor((cz - radius - z0) / PX)), min(h, math.ceil((cz + radius - z0) / PX))):
            z = z0 + (j + 0.5) * PX
            for i in range(max(0, math.floor((cx - radius - x0) / PX)), min(w, math.ceil((cx + radius - x0) / PX))):
                x = x0 + (i + 0.5) * PX
                r = math.hypot(x - cx, z - cz)
                if r >= radius:
                    continue
                clear = max(0.0, r - SINK)
                steps = int(clear / STEP)
                if any(blocked(cx + (x - cx) * k * STEP / r, cz + (z - cz) * k * STEP / r) for k in range(1, steps + 1)):
                    continue
                q = 1.0 - (r / radius) ** 2
                at = j * w + i
                warm[at] = max(warm[at], peak * (0.55 * q + 0.45 * q * q))
    print(f"garden lights: {sum(len(v) for v in places.values())} in {len(places)} places")


# Lit shop fronts (night-drive reel, F 2026-12-07): at night the high streets' ground floors read
# by the light of their shop windows on the pavement, not only by the lamps. Along the named
# streets below, the bake finds the building line on the street's outer side (a one-way
# carriageway's right, both sides of a two-way street), splits it into SHOP_UNIT-metre shop units,
# lights a share of them (a hash of the unit, so the same shops every bake), and adds a soft warm
# spill in front of each lit unit to the warm channel. The building shader's lamp wash samples the
# map 1.2 m out from a wall (building.gdshader), so the same spill lights the ground floor itself.
# No lamp, no node, no draw call: one more pattern in the texture the ground already reads.
# street -> share of shop units lit (Aleje Ujazdowskie is mostly villas and embassies: fewer).
SHOP_STREETS = {"Marszałkowska": 0.8, "Aleje Jerozolimskie": 0.75, "Aleje Ujazdowskie": 0.4, "Nowy Świat": 0.7}
SHOP_UNIT = 6.5       # metres of frontage a shop unit
SHOP_WIDE = 4.6       # ...of which the lit window (the rest is pier, doorway, a dark unit's edge)
SHOP_REACH = 24.0     # the building line is looked for up to this far past the kerb (wide pavements)
SHOP_DEPTH = 3.4      # the spill's fall-off from the wall, metres (exp(-(d / depth)^2))
SHOP_PEAK = 2.0       # its brightness at the wall foot (1 = a street lamp's core)
SHOP_STEP = 0.5


def shop_hash(a, b):
    """A stable hash in [0, 1) of a unit (street index, unit index): the same shops lit every bake."""
    v = math.sin(a * 127.1 + b * 311.7) * 43758.5453
    return v - math.floor(v)


def shop_fronts(roads, blocked, decks):
    """The lit shop windows' wall feet: a list of (x, z, nx, nz) every metre of a lit unit's window,
    (nx, nz) pointing from the wall out to the street."""
    out = []
    for ri, r in enumerate(roads):
        share = SHOP_STREETS.get(r.get("name") or "")
        if share is None or r.get("bridge") or r.get("dk") is not None or r.get("tn") is not None:
            continue
        pts = list(zip(r["p"][0::2], r["p"][1::2]))
        shift = float(r.get("c", 0.0))
        kerb = float(r.get("w", 7.0)) * 0.5
        sides = (1.0,) if r.get("oneway") else (1.0, -1.0)
        for side in sides:
            run = 0.0
            for (ax, az), (bx, bz) in zip(pts, pts[1:]):
                seg = math.hypot(bx - ax, bz - az)
                if seg < 0.01:
                    continue
                dx, dz = (bx - ax) / seg, (bz - az) / seg
                nx, nz = -dz * side, dx * side
                t = (1.0 - math.fmod(run, 1.0)) % 1.0
                while t < seg:
                    s = run + t
                    unit = math.floor(s / SHOP_UNIT)
                    within = s - unit * SHOP_UNIT
                    if abs(within - SHOP_UNIT * 0.5) <= SHOP_WIDE * 0.5 and shop_hash(ri * 2 + (side > 0), unit) < share:
                        x, z = ax + dx * t, az + dz * t
                        d = kerb + shift * side
                        foot = None
                        while d < kerb + SHOP_REACH:
                            px, pz = x + nx * d, z + nz * d
                            if blocked(px, pz):
                                foot = (px - nx * SHOP_STEP, pz - nz * SHOP_STEP)
                                break
                            d += SHOP_STEP
                        if foot is not None and not decks.at(*foot):
                            out.append((foot[0], foot[1], -nx, -nz))
                    t += 1.0
                run += seg
    return out


# Lamps under the viaducts (night-drive reel, F 2026-12-07: Kruczkowskiego under the Al.
# Jerozolimskie viaduct read as a black hole). The light map is flat: the deck's own lamps fill its
# pixels, so the ground shader gives the ground under a deck none of them (ground.gdshader
# under_deck). The street under a deck gets its own lamps instead, hung under the slab: a pool every
# UNDER_SPACING along each street stretch with more than UNDER_AIR of air over it. They are not in
# this map: bake_water.py writes them into the surface map's G byte on dry ground under a deck (G is
# the river's flow, read only on the river), and the ground shader reads them only under a deck.
UNDER_KINDS = STREET_KINDS | {"service", "living_street"}
UNDER_AIR = 4.0       # metres of air between the street and the deck's road over it
UNDER_SPACING = 12.0  # metres between the lamps along the street
UNDER_MIN = 6.0       # a stretch under a deck shorter than this gets none (a footbridge's shade)
UNDER_RADIUS = 10.0
UNDER_PEAK = 0.9


def under_deck_lamps(roads, decks, terrain):
    """(x, z) of the lamps under the viaducts: along every ground street (UNDER_KINDS; no bridge,
    deck or tunnel way) the stretches whose centre line has a deck's road more than UNDER_AIR
    over it, a lamp every UNDER_SPACING, the first half a spacing in (one in the middle of a
    short stretch)."""
    def covered(x, z):
        g = terrain.terrain(x, z)
        return any(hd > g + UNDER_AIR for hd, _, _ in decks.at(x, z))
    out = []
    for r in roads:
        if r["k"] not in UNDER_KINDS or r.get("bridge") or r.get("dk") is not None or r.get("tn") is not None:
            continue
        pts = list(zip(r["p"][0::2], r["p"][1::2]))
        run = []   # the current stretch under a deck, points a metre apart

        def close(run):
            n = len(run)
            if n < UNDER_MIN:
                return
            k = max(1, int(n // UNDER_SPACING))
            first = (n - (k - 1) * UNDER_SPACING) * 0.5
            for m in range(k):
                out.append(run[min(n - 1, int(first + m * UNDER_SPACING))])
        for (ax, az), (bx, bz) in zip(pts, pts[1:]):
            seg = math.hypot(bx - ax, bz - az)
            t = 0.0
            while t < seg:
                x, z = ax + (bx - ax) * t / seg, az + (bz - az) * t / seg
                if covered(x, z):
                    run.append((x, z))
                elif run:
                    close(run)
                    run = []
                t += 1.0
        if run:
            close(run)
    return out


def under_deck_light(map_dir, x0, z0, w, h, px):
    """The lamps under the viaducts at the surface map's grid (w x h texels of px metres from
    x0, z0): one byte a texel, 160 = one lamp's full brightness as in lights.bin; 0 off the
    ground under a deck. Returns (bytes, number of lamps)."""
    osm = json.load(open(os.path.join(map_dir, "centrum.json"), encoding="utf-8"))
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import check_roads
    terrain = check_roads.Map(map_dir)
    decks = terrain.decks
    lamps = under_deck_lamps(osm["roads"], decks, terrain)
    val = {}
    for (lx, lz) in lamps:
        i0 = max(0, int((lx - UNDER_RADIUS - x0) / px))
        i1 = min(w - 1, int((lx + UNDER_RADIUS - x0) / px) + 1)
        j0 = max(0, int((lz - UNDER_RADIUS - z0) / px))
        j1 = min(h - 1, int((lz + UNDER_RADIUS - z0) / px) + 1)
        for j in range(j0, j1 + 1):
            zc = z0 + (j + 0.5) * px
            for i in range(i0, i1 + 1):
                xc = x0 + (i + 0.5) * px
                r = math.hypot(xc - lx, zc - lz)
                if r >= UNDER_RADIUS:
                    continue
                q = 1.0 - (r / UNDER_RADIUS) ** 2
                k = j * w + i
                val[k] = val.get(k, 0.0) + UNDER_PEAK * (0.7 * q * q + 0.3 * math.exp(-(r / 3.2) ** 2))
    out = bytearray(w * h)
    for k, v in val.items():
        i, j = k % w, k // w
        xc, zc = x0 + (i + 0.5) * px, z0 + (j + 0.5) * px
        g = terrain.terrain(xc, zc)
        # Only the ground with a deck over it: the pool stops at the slab's edge, as its shade does.
        if any(hd > g + UNDER_AIR for hd, _, _ in decks.at(xc, zc)):
            out[k] = min(255, int(v * SCALE + 0.5))
    return out, len(lamps)


def main(map_dir):
    directory = Path(map_dir)
    osm = json.loads((directory / "centrum.json").read_text(encoding="utf-8"))
    lod2 = json.loads((directory / "lod2.json").read_text(encoding="utf-8"))
    resolved = bake_furniture.validate_records(osm)
    frame = bake_furniture.pilot_frame() if resolved else None
    lamps_rows = osm.get("furniture", [])
    heads = osm.get("furniture_heads", [])
    suppressed = osm.get("furniture_suppressed", [])
    replaced_mapped = set(zip(suppressed[::2], suppressed[1::2]))
    x0, z0, x1, z1 = osm["bounds"]
    w = int(math.ceil((x1 - x0) / PX))
    h = int(math.ceil((z1 - z0) / PX))

    solid = bytearray(w * h)

    def ring(flat):
        return list(zip(flat[0::2], flat[1::2]))

    for f in lod2.get("footprints", []):
        fill_polygon(solid, w, h, x0, z0, ring(f))
    keep = lod2.get("keep_osm")
    buildings = osm["buildings"]
    for k in (keep if keep is not None else range(len(buildings))):
        b = buildings[k]
        if b["mh"] < 0.5:
            fill_polygon(solid, w, h, x0, z0, ring(b["p"]))

    def blocked(x, z):
        i = int((x - x0) / PX)
        j = int((z - z0) / PX)
        if i < 0 or j < 0 or i >= w or j >= h:
            return True
        return solid[j * w + i] != 0

    roads = RoadIndex(osm["roads"])
    # Map round 2b: a street that carries on from a bridge (a ground road sharing an end with a
    # bridge road: Al. Poniatowskiego past the towers) is lit like its bridge, sodium; its name's
    # hash made it LED, and the colour changed at the towers.
    bridge_ends = [q for r in osm["roads"] if r.get("bridge")
                   for q in ((r["p"][0], r["p"][1]), (r["p"][-2], r["p"][-1]))]
    from_bridge = set()
    for r in osm["roads"]:
        if r.get("bridge") or not r.get("name"):
            continue
        for q in ((r["p"][0], r["p"][1]), (r["p"][-2], r["p"][-1])):
            if any(abs(q[0] - b[0]) < 2.0 and abs(q[1] - b[1]) < 2.0 for b in bridge_ends):
                from_bridge.add(r["name"])

    def street_is_led(name):
        return bool(name) and name not in from_bridge and name in NEUTRAL_STREETS
    warm = [0.0] * (w * h)
    cold = [0.0] * (w * h)
    lamps = osm.get("lamps", [])
    fixtures = osm.get("lamp_fixtures", [])
    styled = {(float(x), float(z)): (float(a), kind)
              for x, z, a, kind in zip(fixtures[::4], fixtures[1::4], fixtures[2::4], fixtures[3::4])}
    # (x, z, arm angle, kind or None, bridge profile or None): mapped lamps turn their arm
    # by position (as map_builder.gd does); bridge lamps lean over the carriageway, all sodium.
    todo = []
    for n in range(0, len(lamps) - 1, 2):
        px, pz = float(lamps[n]), float(lamps[n + 1])
        if (px, pz) in styled:
            a, kind = styled[(px, pz)]
            todo.append((px, pz, a, "sodium", None))
            if kind == "double_pendant":
                todo.append((px, pz, a + math.pi, "sodium", None))
            continue
        a = math.fmod(px * 0.37 + pz * 0.11, math.tau)
        todo.append((px, pz, a + math.tau if a < 0 else a, None, None))
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import check_roads
    terrain = check_roads.Map(map_dir)
    decks = terrain.decks
    # Map round 2: a bridge lamp stands on its deck. Where the deck's corridor was narrowed beside
    # a lane under it (bake_structures narrow_decks), the edge lamp stood just off the deck, on the
    # road under the viaduct (the Jana Pawła II viaduct): it moves in along its arm onto the deck.
    added = []
    for (px, pz, a, profile) in bridge_lamps(osm["roads"]):
        ux, uz = math.cos(a), -math.sin(a)   # along the arm, towards the road's middle
        for k in range(9):
            qx, qz = px + ux * 0.2 * k, pz + uz * 0.2 * k
            if decks.at(qx, qz):
                added.append((qx, qz, a))
                todo.append((qx, qz, a, "sodium", profile))
                break
    # Map round 2: the main streets' unlit stretches (street_lamps); sodium or LED by the street
    # as the mapped lamps are (map_builder reads the kind back from this map at the lamp's head).
    carriage = CarriageIndex(osm.get("carriage", []))
    # Loop 3d-1: never on the ground's asphalt as check_streets S1 sees it (the carriageway areas
    # and the roads' drawn strips; an island or a median is fine, a deck is a deck lamp's): the
    # strips catch the streets with no mapped carriageway area (5 lamps stood in lanes).
    import check_streets
    on_asphalt, raised = check_streets.pole_tests(osm)

    def lamp_blocked(x, z):
        return blocked(x, z) or (on_asphalt(x, z) and not raised(x, z) and not decks.at(x, z))
    streets = street_lamps(osm["roads"], lamps, lamp_blocked, added, decks, osm.get("trams", []),
                           lambda x, z: (-1.0,) if carriage.hit(x, z) else roads.nearest(x, z))
    # Map round 2 (D7): a structure's approaches on the ground (road `fills` that meet a deck's end:
    # Most Poniatowskiego's abutments between its towers) are lit like the deck, every
    # APPROACH_SPACING both sides, sodium.
    ends = [q for pc in osm.get("decks", {}).get("pieces", []) if pc.get("k", "road") == "road"
            for q in ((pc["p"][0], pc["p"][1]), (pc["p"][-2], pc["p"][-1]))]
    approaches = []
    for f in osm.get("fills", []):
        if f.get("k") != "road" or f.get("s"):
            continue   # loop 3e: a ground profile ("s") is a street on the 1 m ground, not an approach
        fp = list(zip(f["p"][0::2], f["p"][1::2]))
        if any(math.hypot(ex - q[0], ez - q[1]) < 3.0 for ex, ez in ends for q in (fp[0], fp[-1])):
            approaches.append({"p": f["p"], "w": float(f["l"]) + float(f["r"]), "c": (float(f["r"]) - float(f["l"])) * 0.5,
                               "k": "secondary", "name": "", "oneway": False})
    abut = street_lamps(approaches, lamps, lamp_blocked, added + streets, decks, osm.get("trams", []),
                        lambda x, z: (-1.0,) if carriage.hit(x, z) else None, APPROACH_SPACING, 12.0, 12.0, None)
    # The street's own kind (as its mapped lamps: NEUTRAL_STREETS by its name), not the nearest
    # road's at the lamp (an unnamed ramp beside it made every other lamp LED).
    # Legacy generation still runs against the original anchors and earlier fills.
    # Remove pilot transforms only after all the legacy placement decisions.
    replaced_extras = [q[:3] for q in streets if frame is not None and q[3] == bake_furniture.STREET and frame.inside(q[:2])]
    replaced_extra_set = set(replaced_extras)
    for (px, pz, a, name) in streets:
        todo.append((px, pz, a, "led" if street_is_led(name) else "sodium", None))
    for (px, pz, a, name) in abut:
        todo.append((px, pz, a, "sodium", None))
    streets = [q[:3] for q in streets + abut]
    stadium = stadium_lamps(osm, lamps, lamp_blocked, added + streets)
    for (px, pz, a) in stadium:
        todo.append((px, pz, a, "led", None))
    n_bridge = len(added)
    added = added + [q for q in streets if q not in replaced_extra_set] + stadium
    # The affected legacy pools are used solely for the boundary transition.
    # Keep their accumulation order, so every pixel outside the frame is identical.
    pools = [(*lamp, None, lamp[:2] in replaced_mapped or lamp[:3] in replaced_extra_set) for lamp in todo]
    for i in range(0, len(heads), 6):
        hx, hz, _, channel, fixture, _ = heads[i:i + 6]
        px, pz, yaw = lamps_rows[fixture * 7:fixture * 7 + 3]
        pools.append((px, pz, yaw, "sodium" if channel == bake_furniture.WARM else "led", None, (hx, hz), False))
    # The car park by Młotek: two lanterns share one lamp's light, or white cars under them burn out.
    dimmed = {(l["x"], l["z"]): mlotek_carpark.HEAD_POWER for l in mlotek_carpark.lamps()}
    counts = {"sodium": 0, "led": 0}
    for (px, pz, a, fixed, profile, head, fading_legacy) in pools:
        # Retain the old pool offset for every other fixture: the head hangs out along the arm,
        # Basis(UP, a) turns +X to (cos a, -sin a).
        cx, cz = head if head is not None else (px + ARM * math.cos(a), pz - ARM * math.sin(a))
        near = roads.nearest(px, pz)
        if fixed:
            kind = fixed
        elif near is None or near[0] > 14.0:
            kind = "led"
        else:
            # Map round 2b: the kind of the named street the lamp lights (an unnamed ramp or
            # service way nearer to it doesn't decide), sodium on a street that carries a bridge.
            named = near if near[1] else roads.nearest(px, pz, named=True)
            kind = "led" if street_is_led(named[1] if named is not None and named[0] <= 14.0 else "") else "sodium"
        pastoral = fixed is None and math.hypot(
            px - PLAC_TRZECH_KRZYZY[0], pz - PLAC_TRZECH_KRZYZY[1]
        ) <= PLAC_TRZECH_KRZYZY_REACH
        if pastoral:
            kind = "sodium"  # legacy channel name for the city's 3000 K LEDs
        if not fading_legacy:
            counts[kind] += 1
        radius = PASTORAL_RADIUS if pastoral else RADIUS[kind]
        peak = PASTORAL_PEAK if pastoral else PEAK[kind]
        peak *= dimmed.get((px, pz), 1.0)
        skirt, core, core_r = 0.7, 0.3, 3.2
        if profile is not None:
            tx, tz, across = profile
            radius = max(BRIDGE_POOL_ALONG, across)  # shadow-ray range
            skirt, core, core_r = BRIDGE_POOL_SKIRT, BRIDGE_POOL_CORE, BRIDGE_POOL_CORE_R
        target = warm if kind == "sodium" else cold
        # Map round 2 (D6): a lamp on a bridge deck lights its deck, not the river, the shoals
        # or the boulevard beside and under it 10-20 m down (the light map is flat: its pool fell
        # on Most Poniatowskiego's gravel shoals). Its pool keeps to the deck's own corridors.
        deck_y = None
        for hd, _, _ in decks.at(px, pz):
            if hd > terrain.terrain(px, pz) + DECK_LAMP_AIR and (deck_y is None or hd > deck_y):
                deck_y = hd

        # How far each ray gets before a wall (plus SINK, so the wall itself is lit).
        start_inside = blocked(cx, cz)
        reach = []
        for r_i in range(RAYS):
            ang = math.tau * r_i / RAYS
            dx, dz = math.cos(ang), math.sin(ang)
            d = STEP
            free = radius
            while d < radius:
                if blocked(cx + dx * d, cz + dz * d):
                    # A lamp mapped a little inside a footprint still lights the street.
                    if not (start_inside and d < 3.0):
                        free = d + SINK
                        break
                d += STEP
            reach.append(free)

        i0 = max(0, int((cx - radius - x0) / PX))
        i1 = min(w - 1, int((cx + radius - x0) / PX) + 1)
        j0 = max(0, int((cz - radius - z0) / PX))
        j1 = min(h - 1, int((cz + radius - z0) / PX) + 1)
        for j in range(j0, j1 + 1):
            zc = z0 + (j + 0.5) * PX - cz
            row = j * w
            for i in range(i0, i1 + 1):
                xc = x0 + (i + 0.5) * PX - cx
                r = math.hypot(xc, zc)
                if r >= radius:
                    continue
                if profile is None:
                    e = (r / radius) ** 2
                else:
                    e = ((xc * tx + zc * tz) / BRIDGE_POOL_ALONG) ** 2 + ((zc * tx - xc * tz) / across) ** 2
                    if e >= 1.0:
                        continue
                ang = math.atan2(zc, xc)
                bin_ = int(round(ang / math.tau * RAYS)) % RAYS
                if r > reach[bin_]:
                    continue
                if deck_y is not None and not any(abs(hd - deck_y) < 3.0 for hd, _, _ in
                                                  decks.at(cx + xc, cz + zc)):
                    continue
                q = 1.0 - e
                # A bright core under the head and a soft skirt that overlaps the next station.
                v = peak * (skirt * q * q + core * math.exp(-(r / core_r) ** 2))
                if fading_legacy or head is not None:
                    blend = frame.pool_blend((cx + xc, cz + zc))
                    v *= 1. - blend if fading_legacy else blend
                target[row + i] += v

    # The lit shop fronts' spill (SHOP_STREETS): a strip of soft gaussians a metre apart along each
    # lit window, falling off out into the street, kept off the buildings themselves.
    fronts = shop_fronts(osm["roads"], blocked, decks)
    far = SHOP_DEPTH * 2.2
    side_w = 0.7
    norm = 1.0 / (math.sqrt(math.pi) * side_w)   # the strip's sum of unit-spaced gaussians is ~1
    for (fx, fz, nx, nz) in fronts:
        i0 = max(0, int((fx - far - x0) / PX))
        i1 = min(w - 1, int((fx + far - x0) / PX) + 1)
        j0 = max(0, int((fz - far - z0) / PX))
        j1 = min(h - 1, int((fz + far - z0) / PX) + 1)
        for j in range(j0, j1 + 1):
            zc = z0 + (j + 0.5) * PX - fz
            row = j * w
            for i in range(i0, i1 + 1):
                if solid[row + i]:
                    continue
                xc = x0 + (i + 0.5) * PX - fx
                out_d = xc * nx + zc * nz
                if out_d < -0.6 or out_d > far:
                    continue
                lat = -xc * nz + zc * nx
                if abs(lat) > 2.5 * side_w:
                    continue
                warm[row + i] += SHOP_PEAK * norm * math.exp(-(max(out_d, 0.0) / SHOP_DEPTH) ** 2 - (lat / side_w) ** 2)

    # MDM's frontages after the high-street strip, with max(): they fill gaps, never stack past it.
    paint_shop_spill(warm, w, h, x0, z0, blocked)
    paint_garden_lights(warm, w, h, x0, z0, blocked)

    data = bytearray(w * h * 2)
    lit = 0
    for k in range(w * h):
        a = min(255, int(warm[k] * SCALE + 0.5))
        b = min(255, int(cold[k] * SCALE + 0.5))
        data[2 * k] = a
        data[2 * k + 1] = b
        if a or b:
            lit += 1
    header = struct.pack("<IIfff", w, h, x0, z0, PX)
    lights = directory / "lights.bin"
    trailer = [struct.pack("<fff", *lamp) for lamp in added]
    with NamedTemporaryFile(dir=directory, prefix="lights.", suffix=".pending", delete=False) as f:
        pending_lights = Path(f.name)
        f.write(header)
        f.write(data)
        f.write(struct.pack("<I", len(trailer)))
        f.writelines(trailer)
    pending_lights.chmod(lights.stat().st_mode if lights.exists() else 0o644)
    pending_lights.replace(lights)
    if resolved:
        print(f"pilot lights: {len(replaced_mapped)} mapped and {len(replaced_extras)} generated legacy supports "
              f"replaced by {len(heads) // 6} resolved sockets")
    print(f"lights {w}x{h} at {PX} m/px: {counts['sodium']} sodium, {counts['led']} LED lamps "
          f"({n_bridge} added on bridges, {len(added) - n_bridge - len(stadium)} on unlit main streets, {len(stadium)} round the stadium), {100.0 * lit / (w * h):.1f}% of the map lit, {len(fronts)} m of lit shop windows")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: python3 -I tools/bake_lights.py MAP_DIR")
    main(sys.argv[1])
