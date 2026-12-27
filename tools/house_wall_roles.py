"""Bake compact wall roles for HouseTypes from centrum.json and courts.json."""

import math

from bake_street_pois import pairs, point_in_poly

DISTRICTS = {
    # Street centrelines at the four intersections, on the west side of Marszałkowska.
    "hoza_poznanska": ([-844.8, 920, -696.4, 868.1, -636.1, 1032.2, -792.5, 1086.3],
                       {"Hoża", "Poznańska", "Wilcza", "Marszałkowska"}),
}
# One digit per outline edge, including short edges. Keep in sync with HouseTypes.WallRole.
FRONT, COURT, REAR, PARTY, CORNER = range(1, 6)
# The carriageway width omits the boulevard's sidewalks and setback. The photo frontage at
# Marszałkowska 83 is 19.31 m from its centreline.
BOULEVARD_REACH = {"Marszałkowska": 24}


def edges(ring):
    return zip(ring, ring[1:] + ring[:1])


def centre(ring):
    x, z = zip(*ring)
    return (min(x) + max(x)) / 2, (min(z) + max(z)) / 2


def footprint_key(ring):
    # The map has no OSM IDs. The splitter preserves source vertex order and precision.
    # Hash all vertices so an edited outline cannot inherit stale edge roles.
    key = 2166136261
    for point in ring:
        for v in point:
            key = ((key ^ round(v * 10)) * 16777619) & 0xffffffff
    return str(key)


def bounds(ring, pad=0):
    x, z = zip(*ring)
    return min(x) - pad, min(z) - pad, max(x) + pad, max(z) + pad


def closest(p, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    length2 = dx * dx + dz * dz
    t = max(0, min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / length2)) if length2 else 0
    return a[0] + dx * t, a[1] + dz * t


def classify_wall(a, b, neighbours, courts, roads, winding):
    length = math.dist(a, b)
    if length < 0.05:
        return REAR, ""
    nx, nz = winding * (b[1] - a[1]) / length, winding * (a[0] - b[0]) / length
    samples = [(a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f)
               for f in (0.2, 0.5, 0.8)]
    # Try two near-wall clearances to catch touching outlines and mapping seams. A majority of
    # the segment must adjoin a neighbour. An overlapping parent footprint is filtered out.
    if sum(any(point_in_poly(x + nx * d, z + nz * d, ring)
               for ring in neighbours for d in (0.35, 0.8)) for x, z in samples) >= 2:
        return PARTY, ""
    if sum(any(point_in_poly(x + nx * d, z + nz * d, ring)
               for ring in courts for d in (0.9, 1.8, 3.0)) for x, z in samples) >= 2:
        return COURT, ""
    x, z = samples[1]
    best = (math.inf, "")
    for name, limit, p, q in roads:
        rx, rz = closest((x, z), p, q)
        d = math.hypot(rx - x, rz - z)
        if d <= limit and (rx - x) * nx + (rz - z) * nz > 0.68 * d:
            best = min(best, (d, name))
    return (FRONT, best[1]) if best[1] else (REAR, "")


def bake_district(data, court_rings, polygon, streets):
    district = pairs(polygon)
    x0, z0, x1, z1 = bounds(district, 38)
    nearby = []
    for bld in data["buildings"]:
        ring = pairs(bld["p"])
        if len(ring) < 3:
            continue
        bx, bz, ex, ez = bounds(ring)
        if bx <= x1 and bz <= z1 and ex >= x0 and ez >= z0:
            nearby.append((bld, ring, (bx, bz, ex, ez)))
    courts = [ring for ring in court_rings if point_in_poly(*centre(ring), district)]
    roads = [(road["name"], BOULEVARD_REACH.get(road["name"], min(24, road["w"] / 2 + 10)), a, b)
             for road in data["roads"] if road.get("name") in streets and not road.get("bridge")
             for a, b in zip(pairs(road["p"]), pairs(road["p"])[1:])
             if max(a[0], b[0]) >= x0 and min(a[0], b[0]) <= x1
             and max(a[1], b[1]) >= z0 and min(a[1], b[1]) <= z1]
    houses = {}
    for bld, ring, _ in nearby:
        mid = centre(ring)
        if not point_in_poly(*mid, district):
            continue
        ax, az, bx, bz = bounds(ring, 1)
        neighbours = [other for obj, other, (cx, cz, dx, dz) in nearby
                      if obj is not bld and obj["h"] > 2 and obj["mh"] < 1
                      and obj.get("u") not in ("part", "none")
                      and cx < bx and cz < bz and dx > ax and dz > az
                      and not all(point_in_poly(*p, other) for p in ring)]
        winding = math.copysign(1, sum(a[0] * b[1] - b[0] * a[1] for a, b in edges(ring)))
        classified = [classify_wall(a, b, neighbours, courts, roads, winding) for a, b in edges(ring)]
        roles = []
        for i, (role, street) in enumerate(classified):
            # Mark the first part of the return onto another street. The frontage stays street-facing.
            if role == FRONT and any(r == FRONT and s != street
                                    for r, s in (classified[i - 1], classified[(i + 1) % len(ring)])):
                role = CORNER
            roles.append(str(role))
        key = footprint_key(ring)
        if key in houses:
            raise ValueError(f"ambiguous district footprint {key}")
        # OSM commonly covers the whole roof shell. Keep this evidence for wing classification
        # without mislabelling its party walls as LoD2 courtyard walls.
        court_host = any(point_in_poly(*centre(court), ring) for court in courts)
        houses[key] = ["".join(roles), int(court_host)]
    return {"p": polygon, "walls": houses, "courts": [[v for pt in ring for v in pt] for ring in courts]}


def check_photo_fronts(district):
    """The Marszałkowska 83 photos show both the setback frontage and its return onto Hoża.

    The evidence is recorded here: the house has its own model now, so photo_fronts.json dropped it."""
    ring = pairs([-723.6, 887.0, -712.8, 883.0, -711.6, 883.0, -689.4, 943.5, -702.1, 948.0, -709.2, 928.5,
                  -707.5, 927.9, -710.3, 919.8, -711.9, 920.4, -714.7, 913.5, -714.8, 913.3, -718.9, 901.1])
    roles, _ = district["walls"].get(footprint_key(ring), ("", 0))
    roles_by_edge = {frozenset(edge): int(role) for edge, role in zip(edges(ring), roles)}
    for a, b in (((-689.4, 943.5), (-711.6, 883.0)), ((-712.8, 883.0), (-723.6, 887.0))):
        if roles_by_edge.get(frozenset((a, b))) not in (FRONT, CORNER):
            raise ValueError(f"Marszałkowska 83: photo frontage {a} to {b} has no street role")


def bake(data, courts):
    rings = [pairs(c) for c in courts["courts"]]
    districts = {key: bake_district(data, rings, polygon, streets)
                 for key, (polygon, streets) in DISTRICTS.items()}
    check_photo_fronts(districts["hoza_poznanska"])
    return districts
