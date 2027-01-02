"""Resolve the Marszałkowska pilot from the finished map.

Usage: python3 -I tools/bake_furniture.py [MAP_DIR]
Updates centrum.json with the resolved supports, heads and signs, and prints an offline report.
"""
from collections import Counter
from dataclasses import asdict, dataclass
import json
import math
from pathlib import Path
import re
import sys
from tempfile import NamedTemporaryFile

sys.path.insert(0, str(Path(__file__).resolve().parent))
from check_streets import Caps, Polys, pairs, pip, pole_tests, segd

ROOT = Path(__file__).resolve().parents[1]
CATALOGUE = ROOT / "game/data/street_furniture.json"
FIRST_SCENE = ROOT / "game/scripts/first_scene.gd"
EVIDENCE = ROOT / "game/data/furniture_pilot.json"
STREET_DETAILS = ROOT / "game/data/street_details.json"
STREET = "Marszałkowska"
SLIDES = (0, .5, -.5, 1, -1, 2, -2, 3, -3)
SINGLE = "lamp.led.single"
SIGN = "sign.d6"
KINDS = (SINGLE, SIGN)
PAYLOADS = [{"code": "D-6"}]
FIELDS = ("furniture_kinds", "furniture", "furniture_heads", "furniture_suppressed",
          "furniture_signs", "furniture_payloads")
WARM = 0  # RG8 red, and NightLook.WARM_GLOW
POLE_STEP = 36.0  # MapBuilder.TRAM_POLE_STEP
FOOT = math.hypot(.15, .15)  # full square LED plinth, conservatively circumscribed
SIGN_FOOT = .38  # scaled sign face and post in plan
MIN_SUPPORT = 2.0


def add(a, b, scale=1.0):
    return a[0] + b[0] * scale, a[1] + b[1] * scale


def sub(a, b):
    return a[0] - b[0], a[1] - b[1]


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1]


def unit(a):
    return add((0, 0), a, 1 / math.hypot(*a))


def right(a):
    return -a[1], a[0]


def arm_yaw(direction):
    """Godot's Y rotation sends the lamp's local +X toward this road band."""
    return math.atan2(-direction[1], direction[0])


def sign_yaw(front):
    return math.atan2(-front[0], -front[1])


def ground(feature):
    return feature.get("dk", -1) < 0 and "tn" not in feature and not feature.get("bridge")


def gd_array(source, name):
    """Read a literal authored list so the bake reserves the actual First Scene items."""
    match = re.search(rf"^const {name} := (\[.*?\])(?=\n\w|\n##)", source, re.M | re.S)
    literal = re.sub(r"(?m)^\s*#.*$", "", match[1])
    return json.loads(re.sub(r",\s*]", "]", literal))


class Frame:
    def __init__(self, scene, limits):
        self.o, self.s, self.t = [
            tuple(map(float, re.search(rf"const FRAME_{axis} := Vector2\(([^)]+)\)", scene)[1].split(",")))
            for axis in "OST"
        ]
        self.s0, self.s1, self.t0, self.t1 = limits

    def at(self, s, t):
        return add(add(self.o, self.s, s), self.t, t)

    def project(self, p):
        q = sub(p, self.o)
        return dot(q, self.s), dot(q, self.t)

    def inside(self, p, pad=0.0):
        s, t = self.project(p)
        return self.s0 + pad <= s <= self.s1 - pad and self.t0 + pad <= t <= self.t1 - pad

    def pool_blend(self, p):
        """Fade the pilot into the legacy map over the inner 3 m of its boundary."""
        s, t = self.project(p)
        return max(0., min(1., min(s - self.s0, self.s1 - s, t - self.t0, self.t1 - t) / 3.))

    def near(self, points, pad=16.0):
        if not points:
            return False
        ss, ts = zip(*(self.project(p) for p in points))
        return (min(ss) <= self.s1 + pad and max(ss) >= self.s0 - pad
                and min(ts) <= self.t1 + pad and max(ts) >= self.t0 - pad)


def pilot_frame():
    return Frame(FIRST_SCENE.read_text(encoding="utf-8"),
                 json.loads(EVIDENCE.read_text(encoding="utf-8"))["frame_limits_st"])


@dataclass(frozen=True)
class Band:
    source: int
    a: tuple
    b: tuple
    wa: float
    wb: float
    ca: float
    cb: float
    direction: tuple
    s0: float
    s1: float

    def section(self, f):
        n = right(self.direction)
        centre = add(add(self.a, sub(self.b, self.a), f), n, self.ca + (self.cb - self.ca) * f)
        return centre, (self.wa + (self.wb - self.wa) * f) * .5

def corridors(data, frame):
    """Two directed, ground carriageway chains on the First Scene chainage axis.

    Preserve width and offset interpolation across way cuts. Hidden centrelines
    still describe direction through the finished carriageway areas. Clearance
    uses the drawn surfaces independently of those centrelines.
    """
    chains = {"north": [], "south": []}
    for index, road in enumerate(data["roads"]):
        if road.get("name") != STREET or not ground(road) or not road.get("oneway"):
            continue
        pts = pairs(road["p"])
        if not frame.near(pts):
            continue
        widths = road.get("wv", [road["w"]] * len(pts))
        centres = road.get("cv", [road.get("c", 0.)] * len(pts))
        for i, (a, b) in enumerate(zip(pts, pts[1:])):
            if math.dist(a, b) < .05 or not frame.near((a, b)):
                continue
            tangent = unit(sub(b, a))
            alignment = dot(tangent, frame.s)
            if abs(alignment) < .85:
                continue
            sa, sb = frame.project(a)[0], frame.project(b)[0]
            chains["north" if alignment > 0 else "south"].append(
                Band(index, a, b, widths[i], widths[i+1], centres[i], centres[i+1], tangent, sa, sb))
    return {key: sorted(bands, key=lambda band: min(band.s0, band.s1)) for key, bands in chains.items()}


@dataclass(frozen=True)
class Claim:
    owner: str
    p: tuple
    half: tuple
    angle: float = 0.

    def covers(self, p, radius):
        delta = sub(p, self.p)
        x = (math.cos(self.angle), -math.sin(self.angle))
        z = right(x)
        return abs(dot(delta, x)) <= self.half[0] + radius and abs(dot(delta, z)) <= self.half[1] + radius


# Oriented half-envelopes of FirstScene's Props, including boarding/door clearance.
FIRST_SIZES = {
    "planter": (.7, .7), "garden": (.85, .45), "cafe": (2., 2.), "kiosk": (2., 1.6), "stall": (1.7, 1.4),
    "column": (.8, .8), "bench": (1.3, .55), "lamp": (.35, .35), "plates": (.65, .65),
    "shelter": (2.15, 2.8), "stop": (3., 1.), "ticket": (1., 1.), "bikes": (1.5, 5.5),
    "bollards": (3.5, .4), "bollards_x": (.4, 3.5), "stone": (.8, .8),
}


def claim_sites(data, frame, scene):
    items = gd_array(scene, "ITEMS")
    east_yaw = math.atan2(frame.t[0], frame.t[1])
    claimed = [Claim("first_scene", frame.at(s, t), FIRST_SIZES[kind], east_yaw)
               for kind, s, t, _ in items]
    claimed.extend(Claim("first_scene", frame.at(s, t), (.55, .55)) for s, t in gd_array(scene, "PASAZ_MASTS"))
    for key, half in (("shelters", (2.4, 1.7)), ("signals", (.65, .65)),
                      ("benches", (1., .65)), ("bins", (.65, .65)), ("columns", (.9, .9))):
        flat = data.get(key, [])
        claimed.extend(Claim(key, (x, z), half, yaw) for x, z, yaw in zip(flat[::3], flat[1::3], flat[2::3])
                       if frame.inside((x, z), -5.))
    # The shipped tree list includes authored street rows as well as generic trees.
    for key, stride in (("trees", 4), ("trees3d", 6)):
        flat = data.get(key, [])
        claimed.extend(Claim("tree", (x, z), (.55, .55)) for x, z in zip(flat[::stride], flat[1::stride])
                       if frame.inside((x, z), -3.))
    for poi in data["pois"]:
        p = (poi["x"], poi["z"])
        if frame.inside(p, -5.) and poi["k"] == "subway_entrance":
            claimed.append(Claim("metro_access", p, (2.4, 3.0), poi.get("yaw", 0.)))
        if "door" in poi and frame.inside(poi["door"], -3.):
            claimed.append(Claim("door", tuple(poi["door"]), (2., 2.)))
    for kind, x, z, yaw, _ in json.loads(STREET_DETAILS.read_text())["items"]:
        if frame.inside((x, z), -5.):
            half = FIRST_SIZES.get(kind, (1.5, 1.5))
            claimed.append(Claim("stop_post" if kind == "post" else "street_details", (x, z), half, yaw))
    return claimed


@dataclass(frozen=True)
class Placement:
    id: str
    p: tuple
    yaw: float
    kind: str
    source: str
    evidence: str
    band: int = -1
    target: tuple = ()
    level: int = 0  # ground; 1 is a mapped platform top
    level_id: int = -1
    approach: str = ""
    setback: float = 0.
    row: str = ""


class Pilot:
    def __init__(self, data, lod2):
        self.data = data
        self.spec = json.loads(EVIDENCE.read_text())
        scene = FIRST_SCENE.read_text()
        self.frame = Frame(scene, self.spec["frame_limits_st"])
        self.pasaz = gd_array(scene, "PASAZ")
        self.first_stops = [self.frame.at(s, t) for kind, s, t, _ in gd_array(scene, "ITEMS") if kind == "stop"]
        self.chains = corridors(data, self.frame)
        self.claims = claim_sites(data, self.frame, scene)
        self.on_asphalt, self.raised = pole_tests(data)
        footprints = [pairs(p) for p in lod2.get("footprints", [])]
        keep = lod2.get("keep_osm", range(len(data["buildings"])))
        footprints.extend(pairs(data["buildings"][i]["p"]) for i in keep if 0 <= i < len(data["buildings"]) and data["buildings"][i]["mh"] < .5)
        self.buildings = Polys([p for p in footprints if self.frame.near(p)])
        self.platforms = [(i, pairs(p["p"])) for i, p in enumerate(data["platforms"])
                          if ground(p) and self.frame.near(pairs(p["p"]))]
        self.paths = Caps()
        self.zebras = []
        for i, feature in enumerate(data["paths"]):
            kind = feature["k"]
            if kind not in ("zebra", "cyclecross", "cycle") or not ground(feature):
                continue
            pts = pairs(feature["p"])
            if not self.frame.near(pts):
                continue
            half = max(3.6, feature["w"] - .4) * .5 if kind == "zebra" else feature.get("w", 2.) * .5
            if kind == "zebra" and any(math.dist(a, b) > 1.0 for a, b in zip(pts, pts[1:])):
                self.zebras.append((i, pts, half))
            for a, b in zip(pts, pts[1:]):
                self.paths.add(a, b, half + .5, kind)
        self.barriers = Caps()
        for key, half in (("lines", .45), ("guards", .5), ("walls", .5), ("steps", 1.5)):
            for feature in data.get(key, []):
                pts = pairs(feature["p"])
                if ground(feature) and self.frame.near(pts):
                    for a, b in zip(pts, pts[1:]):
                        self.barriers.add(a, b, half, "steps_or_barrier")
        self.tracks = Caps()
        for feature in data["trams"]:
            pts = pairs(feature["p"])
            if ground(feature) and self.frame.near(pts):
                for a, b in zip(pts, pts[1:]):
                    self.tracks.add(a, b, 2.0, "tram_envelope")
        # Retain mapped styles and nearby out-of-pilot support locations as occupied.
        self.styled = set(zip(data.get("lamp_fixtures", [])[::4], data.get("lamp_fixtures", [])[1::4]))
        self.mapped = pairs(data["lamps"])
        self.replaced = set()
        self.rejections = []

    def reject(self, source, reason, p=None):
        self.rejections.append({"id": source, "reason": reason, "p": p})

    def band_at(self, chain, s):
        for band in self.chains[chain]:
            if min(band.s0, band.s1) <= s <= max(band.s0, band.s1):
                return band, band.section((s - band.s0) / (band.s1 - band.s0))
        return None

    def associate(self, p):
        """Find the closest plausible kerb, including the inside of each one-way band."""
        s, _ = self.frame.project(p)
        options = []
        for chain in self.chains:
            section = self.band_at(chain, s)
            if section is None:
                continue
            band, (centre, half) = section
            n = right(band.direction)
            offset = dot(sub(p, centre), n)
            gap = abs(offset) - half
            if -1.0 <= gap <= 5.25:
                options.append((abs(gap - 1.), chain, band, centre, 1 if offset > 0 else -1))
        return min(options, key=lambda rec: rec[:2])[1:] if options else None

    def place_reason(self, p, radius, platform=-1):
        s, t = self.frame.project(p)
        s0, s1, t0, t1 = self.pasaz
        if not self.frame.inside(p, radius):
            return "outside_frame"
        if s0 - radius < s < s1 + radius and t0 - radius < t < t1 + radius:
            return "first_scene"
        for a, b, c, d in self.spec["plac_centralny_reservations_st"]:
            if a - radius < s < b + radius and c - radius < t < d + radius:
                return "plac_centralny"
        for claim in self.claims:
            if claim.covers(p, radius):
                return claim.owner
        if self.paths.hit(*p, radius):
            return "crossing_cycle_or_steps"
        if self.barriers.hit(*p, radius):
            return "steps_or_barrier"
        if self.tracks.hit(*p, radius):
            return "tram_envelope"
        if platform < 0:
            # Grid rows may carry separate tram poles. Keep the lighting supports
            # clear of each row even where the pole has to step past an outer track.
            if abs(math.remainder(p[1], POLE_STEP)) < 1.35 and 3.5 < t < 15.0:
                return "tram_mast_row"
        samples = [add(p, (math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)), radius) for i in range(8)]
        for q in [p, *samples]:
            if self.buildings.hit(*q) >= 0:
                return "building"
            if self.on_asphalt(*q) and not self.raised(*q):
                return "carriageway"
            for index, outline in self.platforms:
                inside = pip(*q, outline)
                if inside and index != platform:
                    return "platform"
                if index == platform and not inside:
                    return "platform_edge"
        return ""

    def kerb(self, centre, half, out, clearance):
        """Seek the finished pavement outside the road width, including widened areas."""
        for step in range(13):
            distance = half + clearance + step * .25
            p = add(centre, out, distance)
            near = add(p, out, -clearance)
            if not self.on_asphalt(*near) or self.raised(*near):
                return p
        return None


def row_id(chain, side):
    return chain + (":kerb" if side > 0 else ":median")


def fit_gap(anchors, pitch):
    """Uniform residual spacing, anchored across way/sector cuts."""
    for a, b in zip(anchors, anchors[1:]):
        if b - a > 1.5 * pitch:
            steps = max(2, round((b - a) / pitch))
            for i in range(1, steps):
                yield a + (b - a) * i / steps


def lamp_id(p):
    # The shipped flat lamp list retains coordinates, but discards OSM node IDs.
    return f"mapped:lamp:{p[0]:.2f},{p[1]:.2f}"


def resolve_lamps(pilot, signs):
    accepted = []
    kept = []
    anchors = {row_id(chain, side): [] for chain in pilot.chains for side in (-1, 1)}
    for p in pilot.mapped:
        match = pilot.associate(p) if pilot.frame.inside(p) else None
        if match is None or p in pilot.styled:
            kept.append(p)
            if pilot.frame.inside(p):
                pilot.reject(lamp_id(p), "authored_style" if p in pilot.styled else "outside_served_band", p)
            continue
        chain, band, centre, side = match
        ident = lamp_id(p)
        row = row_id(chain, side)
        reason = pilot.place_reason(p, FOOT)
        if not reason and any(math.dist(p, q.p) < MIN_SUPPORT for q in [*signs, *accepted]):
            reason = "support_spacing"
        pilot.replaced.add(p)
        if reason:
            pilot.reject(ident, reason, p)
            continue
        accepted.append(Placement(ident, p, arm_yaw(sub(centre, p)), SINGLE, "mapped", "pilot-C/F",
                                  band.source, centre, row=row))
        anchors[row].append(pilot.frame.project(p)[0])

    for chain in pilot.chains:
        for side in (1, -1):
            row = row_id(chain, side)
            s0, s1 = (pilot.frame.s0, pilot.frame.s1) if side > 0 else pilot.spec["median_span_s"]
            span = sorted(s for s in anchors[row] if s0 <= s <= s1)
            pitch = 28. if side > 0 else 30.
            # Opposite median single rows have different end anchors.
            shift = 9. if chain == "south" and side < 0 else 0.
            for at in fit_gap([s0 - pitch * .5 + shift, *span, s1 + pitch * .5 + shift], pitch):
                ident = f"gap:{row}:{at:.2f}"
                reasons = []
                # Exhaust the longitudinal search before moving outward from the kerb.
                for lateral, slide in ((offset, step) for offset in (0., .25, .50, .75) for step in SLIDES):
                    s = at + slide
                    section = pilot.band_at(chain, s) if s0 <= s <= s1 else None
                    if section is None:
                        reasons.append("no_compatible_road")
                        continue
                    band, (centre, half) = section
                    out = add((0, 0), right(band.direction), side)
                    p = pilot.kerb(centre, half, out, .8)
                    if p is None:
                        reasons.append("no_kerb")
                        continue
                    p = add(p, out, lateral)
                    reason = pilot.place_reason(p, FOOT)
                    if not reason and side < 0 and not 3.5 < pilot.frame.project(p)[1] < 15.0:
                        reason = "no_safe_median"
                    if not reason and (any(math.dist(p, q.p) < MIN_SUPPORT for q in signs)
                                       or any(math.dist(p, q.p) < (pitch * .55 if q.row == row else MIN_SUPPORT)
                                              for q in accepted)
                                       or any(math.dist(p, q) < MIN_SUPPORT for q in kept)):
                        reason = "support_spacing"
                    if reason:
                        reasons.append(reason)
                        continue
                    accepted.append(Placement(ident, p, arm_yaw(sub(centre, p)), SINGLE, "gap", "pilot-C/F",
                                              band.source, centre, row=row))
                    break
                else:
                    pilot.reject(ident, Counter(reasons).most_common(1)[0][0], pilot.frame.at(at, 0))
    return accepted


def crossing_hits(pilot):
    for index, pts, half in pilot.zebras:
        middle = add(pts[0], sub(pts[-1], pts[0]), .5)
        if not pilot.frame.inside(middle):
            continue
        s, _ = pilot.frame.project(middle)
        for chain in pilot.chains:
            section = pilot.band_at(chain, s)
            if section is None:
                continue
            band, (centre, _) = section
            if abs(dot(unit(sub(pts[-1], pts[0])), band.direction)) > .45:
                continue
            if min(segd(*centre, a, b) for a, b in zip(pts, pts[1:])) <= 1.5:
                yield index, chain, s, half, centre


def resolve_pilot_signs(pilot):
    signs = []
    crossings = []
    all_hits = sorted(crossing_hits(pilot), key=lambda item: (item[1], item[2], item[0]))
    for index, chain, s, half, crossing in all_hits:
        ident = f"zebra:{crossing[0]:.2f},{crossing[1]:.2f}:{chain}"
        evidence = f"paths[{index}]"
        if any(chain == old_chain and abs(s - old_s) <= 4. for old_chain, old_s in crossings):
            pilot.reject(evidence, "duplicate_approach", crossing)
            continue
        crossings.append((chain, s))
        reason = "no_compatible_road"
        for setback in (2., 1.5, 2.5, 1., 3.):
            travel = 1 if chain == "north" else -1
            section = pilot.band_at(chain, s - travel * (half + setback))
            if section is None:
                continue
            band, (centre, width) = section
            out = right(band.direction)
            kerb = pilot.kerb(centre, width, out, .75)
            if kerb is None:
                reason = "no_kerb"
                continue
            for lateral in (0., .35, .7, 1.05, 1.4, 1.8, 2.2):
                p = add(kerb, out, lateral)
                reason = pilot.place_reason(p, SIGN_FOOT)
                if not reason and any(math.dist(p, q.p) < MIN_SUPPORT for q in signs):
                    reason = "competing_approach"
                if not reason:
                    break
            else:
                continue
            signs.append(Placement(ident, p, sign_yaw(sub((0, 0), band.direction)), "sign.d6",
                                   "mapped", evidence, band.source, crossing, approach=chain, setback=setback))
            break
        else:
            pilot.reject(evidence, reason, crossing)

    used = {index for index, *_ in all_hits}
    for index, pts, _ in pilot.zebras:
        if index not in used and any(pilot.frame.inside(p) for p in pts):
            pilot.reject(f"paths[{index}]", "crossing_of_other_road", pts[0])

    for assembly, owners in boarding_owners(pilot).items():
        for owner in owners:
            pilot.reject(assembly, owner)
    return signs


def boarding_owners(pilot):
    """A tram platform or bus boarding marking owns its signs through its existing shelter."""
    owners = {}
    for index, outline in pilot.platforms:
        if not pilot.data["platforms"][index].get("tram"):
            continue
        key = f"platforms[{index}]"
        if any(pip(*stop, outline) for stop in pilot.first_stops):
            owners.setdefault(key, []).append("first_scene_stop")
        for claim in pilot.claims:
            if claim.owner == "shelters" and pip(*claim.p, outline):
                owners.setdefault(key, []).append("embedded_shelter_flag")
    paint = [(i, pairs(m["p"])) for i, m in enumerate(pilot.data["markings"])
             if m["k"] in ("stopkerb", "stopzz") and ground(m) and pilot.frame.near(pairs(m["p"]))]
    for claim in pilot.claims:
        if claim.owner not in ("shelters", "stop_post") or not pilot.frame.inside(claim.p):
            continue
        if any(pip(*claim.p, outline) for _, outline in pilot.platforms):
            continue
        distance, index = min(((segd(*claim.p, a, b), i) for i, pts in paint
                               for a, b in zip(pts, pts[1:])), default=(math.inf, -1))
        if distance <= 5.:
            owner = "embedded_shelter_flag" if claim.owner == "shelters" else claim.owner
            owners.setdefault(f"markings[{index}]", []).append(owner)
    return owners


def resolve_heads(lamps):
    """XZ is world position, Y is above the support's ground level."""
    catalogue = json.loads(CATALOGUE.read_text())
    sockets = next(row["heads"] for row in catalogue["kinds"] if row["id"] == SINGLE)
    heads = []
    for index, lamp in enumerate(lamps):
        c, s = math.cos(lamp.yaw), math.sin(lamp.yaw)
        for socket, record in enumerate(sockets):
            x, y, z = record["local_m"]
            p = add(lamp.p, (c * x + s * z, -s * x + c * z))
            heads.append([*p, y, WARM, index, socket])
    return heads


def serialize(pilot, lamps, signs, heads):
    return {
        "furniture_kinds": {"version": 1, "ids": list(KINDS)},
        "furniture": [v for i, p in enumerate(lamps) for v in (*p.p, p.yaw, 0, p.level, p.level_id, i)],
        "furniture_heads": [v for head in heads for v in head],
        "furniture_suppressed": [v for p in sorted(pilot.replaced) for v in p],
        "furniture_signs": [v for p in signs for v in (*p.p, p.yaw, KINDS.index(p.kind), p.level,
                                                     p.level_id, 0)],
        "furniture_payloads": PAYLOADS,
    }


def validate_records(data):
    if not any(key in data for key in FIELDS):
        return False
    if data.get("furniture_kinds") != {"version": 1, "ids": list(KINDS)}:
        raise ValueError("invalid furniture kind table")
    if data.get("furniture_payloads") != PAYLOADS:
        raise ValueError("invalid furniture sign payloads")
    for key, stride in (("furniture", 7), ("furniture_heads", 6),
                        ("furniture_suppressed", 2), ("furniture_signs", 7)):
        flat = data.get(key)
        if (not isinstance(flat, list) or len(flat) % stride
                or not all(type(v) in (int, float) and math.isfinite(v) for v in flat)):
            raise ValueError(f"invalid {key} records")
    supports = data["furniture"]
    heads = data["furniture_heads"]
    if len(supports) // 7 != len(heads) // 6:
        raise ValueError("expected one head per support")
    for owner, i in enumerate(range(0, len(supports), 7)):
        support_fields = supports[i + 3:i + 7]
        head_fields = heads[6 * owner + 3:6 * owner + 6]
        if (any(type(field) is not int for field in support_fields + head_fields)
                or support_fields != [0, 0, -1, owner] or head_fields != [WARM, owner, 0]):
            raise ValueError("invalid furniture support or head owner")
    signs = data["furniture_signs"]
    if any(signs[i + 3:i + 7] != [1, 0, -1, 0] for i in range(0, len(signs), 7)):
        raise ValueError("invalid furniture sign kind, level or payload")
    return True


def resolve(data, lod2):
    pilot = Pilot(data, lod2)
    signs = resolve_pilot_signs(pilot)
    lamps = resolve_lamps(pilot, signs)
    heads = resolve_heads(lamps)
    return pilot, lamps, signs, heads


def report(pilot, lamps, signs, heads):
    return {
        "evidence": pilot.spec["evidence"],
        "lamps": [asdict(p) for p in lamps],
        "signs": [asdict(p) for p in signs],
        "heads": heads,
        "suppressed_mapped": sorted(pilot.replaced),
        "rejections": pilot.rejections,
        "rejection_counts": dict(sorted(Counter(r["reason"] for r in pilot.rejections).items())),
    }


def apply(data, map_dir, lod2=None):
    if lod2 is None:
        path = Path(map_dir) / "lod2.json"
        # The first OSM pass can precede LoD2. OSM footprints still reserve buildings.
        lod2 = json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}
    result = resolve(data, lod2)
    layer = serialize(*result)
    validate_records(layer)
    data.update(layer)
    return result


def write_map(path, data):
    with NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent, prefix="centrum.",
                            suffix=".pending", delete=False) as output:
        json.dump(data, output, ensure_ascii=False, separators=(",", ":"))
    pending = Path(output.name)
    pending.chmod(path.stat().st_mode)
    pending.replace(path)


if __name__ == "__main__":
    directory = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "game/map"
    path = directory / "centrum.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    previous = {key: data.get(key) for key in FIELDS}
    result = apply(data, directory)
    if any(data[key] != previous[key] for key in FIELDS):
        write_map(path, data)
    print(json.dumps(report(*result), ensure_ascii=False, indent=2))
