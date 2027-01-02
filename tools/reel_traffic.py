#!/usr/bin/env python3
"""Checks the vehicles of a still-shot reel against the real street: may this kind of vehicle drive here, and is it
going the right way on its own side?

    python3 -I tools/reel_traffic.py            every reel in game/data/still_reels
    python3 -I tools/reel_traffic.py karowa     one of them
    python3 -I tools/reel_traffic.py --streets=X,Z,R   what the map knows about the streets within R metres of a place: the start of its card
    python3 -I tools/reel_traffic.py --selftest a made-up street with every fault

F, 2026-12-24: buses climbed ulica Karowa in its first reel, and no line goes there. What the map knows (one-way,
width, which streets are for walking) comes from game/map/centrum.json. What it does not know is on the reel's street
card, tools/reel_streets/NAME.json, filled in from a source before the first film:
    checked, source     when, and where it was looked up
    streets             street name as in centrum.json -> {"bus": [line numbers that really use it, [] for none],
                        "only": [kinds] on a street closed to the rest, "not": [kinds] that are banned (a weight limit),
                        "contraflow": ["bike"] for who may ride against a one-way,
                        "night": [lines that run only after 23:00: a reel set by day may not use them],
                        "oneway": true where the map's road list lacks the mark (a roundabout), "note"}
    closed              an event that shuts the streets to normal traffic: {"why", "allow": [ids of its own vehicles],
                        "kinds": [kinds that are the event itself, a bike ride's bikes], "whole": true if it fills both lanes,
                        "paved": [[x, z, radius], ...]: squares and pavements the event itself drives on}
Every street a vehicle drives along must be on the card, so a new place cannot skip the look-up.
Kinds: car, taxi, van, truck, bus (a city line), coach (a hired one: no line needed), moto, bike, scooter, police, fire. Police and fire may go anywhere, the right way round.
People on foot: whoever walks or runs may be on a carriageway only on a pedestrian crossing (F, 2026-12-24: a running club
ran over the road beside one). Those who stay within 3 m of one spot are not looked at: a closed lane has its tables.
A card's "show" names a vehicle that is the reel's own joke on ground kept free for it, with the reason: its way isn't judged.
A card's "on_foot" names walkers that may stay, each with the reason.
Its "rocking" names cast vehicles that go to and fro where they are (one stuck in the snow), each with the reason: their
way is not looked at.
Prints `reel_traffic: OK` or the faults, exit 1.
"""
import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REELS = ROOT / "game/data/still_reels"
CARDS = ROOT / "tools/reel_streets"
FOOT = {"person", "walker", "runner", "dog"}
CROSSING = 1.5  # metres beside the stripes still count as on the crossing
WALK = {"pedestrian", "footway", "path", "steps"}
GRACE = 8.0  # metres of a fault that are forgiven: a turn, a car swinging out of its bay
SKY = 15.0  # metres above the street from which a vehicle flies over it
OFF = 20.0  # metres a motor vehicle may be off every street: a car park's aisle


def flying(d):
    """A car of a reel set in the future: carried over the roofs, so no street's rules reach it. One that comes down to
    the street in its keys is a car again."""
    if d.get("up", 0) > SKY:
        return True
    keys = d.get("keys", [])
    return isinstance(d.get("y"), (int, float)) and bool(keys) and all(len(k) == 6 and d["y"] + k[5] > 2 * SKY for k in keys)


def kind(d):
    """What a vehicle is, or None for people, animals and things."""
    mesh = d.get("mesh", "")  # a shovelful of snow ("throw") has none
    if d.get("on") or flying(d):
        return None
    if mesh == "bus":
        return "fire" if int(d.get("shape", 0)) == 2 else "bus"
    if mesh.startswith(("show_", "player_", "city_")):
        return "car"
    return {"car": "car", "taxi": "taxi", "van": "van", "police": "police", "moto": "moto", "bike": "bike",
            "roadie": "bike", "scooter": "scooter", "plough": "truck", "truck": "truck", "coach": "coach"}.get(mesh)


def pieces(roads):
    """Every drivable street of the map as [ax, az, bx, bz, half width, road]."""
    out = []
    for r in roads:
        p = r["p"]
        for i in range(0, len(p) - 2, 2):
            out.append((p[i], p[i + 1], p[i + 2], p[i + 3], r["w"] / 2, r))
    return out


def way(points, lo, hi, side):
    """A way every 2 m between `lo` and `hi` metres: (metres, x, z, heading x, heading z), moved to its side."""
    out, s = [], 0.0
    for (ax, az, ao), (bx, bz, bo) in zip(points, points[1:]):
        long = math.hypot(bx - ax, bz - az)
        if long < 0.01:
            continue
        ux, uz = (bx - ax) / long, (bz - az) / long
        n = max(1, round(long / 2))
        for i in range(n):
            t = i / n
            if lo <= s + t * long <= hi:
                o = ao + (bo - ao) * t + side
                out.append((s + t * long, ax + ux * t * long - uz * o, az + uz * t * long + ux * o, ux, uz))
        s += long
    return out


def street(x, z, ux, uz, near):
    """The street under a point: the one that runs most nearly the vehicle's way, so a bridge is not mixed up with the
    road below it. Returns (road, going with its line, metres right of its middle) or None."""
    best = None
    for ax, az, bx, bz, half, r in near:
        dx, dz = bx - ax, bz - az
        long = math.hypot(dx, dz)
        if long < 0.01:
            continue
        t = max(0.0, min(1.0, ((x - ax) * dx + (z - az) * dz) / long ** 2))
        off = math.hypot(x - ax - t * dx, z - az - t * dz)
        if off > half + 0.5:
            continue
        along = (ux * dx + uz * dz) / long
        score = (abs(along) < 0.7, off - abs(along))
        if best is None or score < best[0]:
            right = ((z - az) * dx - (x - ax) * dz) / long
            best = (score, r, along > 0, right if along > 0 else -right, abs(along))
    return best and best[1:]


def faults(reel, card, roads):
    all_pieces = pieces(roads)
    streets = card.get("streets", {})
    closed = card.get("closed")
    out = []
    ways = []
    for m in reel.get("movers", []):
        k = kind(m)
        if k:
            v = reel["roads"][m["road"]]["pts"]
            pts = list(zip(v[::3], v[1::3], v[2::3]))
            if m["id"] in card.get("show", {}):
                continue
            if m.get("back"):  # reversing out of a bay: its nose points the other way, and it is short
                continue
            ways.append((m, k, way(pts, m.get("from", 0), m.get("to", 1e9), m.get("side", 0.0))))
    for c in reel.get("cast", []):
        k = kind(c)
        if k and len(c.get("keys", [])) > 1 and c["id"] not in card.get("rocking", {}):
            ways.append((c, k, way([(q[1], q[2], 0.0) for q in c["keys"]], 0, 1e9, 0.0)))
    for m, k, steps in ways:
        its_own = closed and (m["id"] in closed.get("allow", []) or k in closed.get("kinds", []))
        if closed and not its_own and k not in ("police", "fire"):
            out.append("%s (%s) drives while the street is closed: %s" % (m["id"], k, closed.get("why", "")))
        bad = {}
        if not steps:
            continue
        round_it = beside(all_pieces, steps)
        for s, x, z, ux, uz in steps:
            near = [p for p in round_it if min(p[0], p[2]) - 12 < x < max(p[0], p[2]) + 12 and min(p[1], p[3]) - 12 < z < max(p[1], p[3]) + 12]
            hit = street(x, z, ux, uz, near)
            if hit is None:
                paved = its_own and any(math.hypot(x - q[0], z - q[1]) <= q[2] for q in closed.get("paved", []))
                if k not in ("bike", "scooter") and not paved:
                    bad.setdefault("is off every street", []).append((s, x, z))
                continue
            road, along, right, straight = hit
            if straight < 0.7:
                continue  # turning across it
            name = road["name"]
            rule = streets.get(name)
            if name and rule is None:
                bad.setdefault("is on %s, which is not on the street card" % name, []).append((s, x, z))
                rule = {}
            rule = rule or {}
            if k not in ("police", "fire"):
                if k == "bus" and name and not rule.get("bus"):
                    what = "is a bus on %s, where only night lines run" if rule.get("night") else "is a bus on %s, where no line runs"
                    bad.setdefault(what % name, []).append((s, x, z))
                if k in rule.get("not", []) or ("only" in rule and k not in rule["only"]) or (road["k"] in WALK and "only" not in rule and k != "bike"):
                    bad.setdefault("is a %s on %s, where it may not drive" % (k, name or "a path"), []).append((s, x, z))
            if road["oneway"] or rule.get("oneway"):
                if not along and k not in rule.get("contraflow", []):
                    bad.setdefault("goes against the one-way on %s" % (name or "a lane"), []).append((s, x, z))
            elif road["w"] >= 5.0 and right < -0.3 and not (its_own and closed.get("whole")):
                bad.setdefault("drives in the oncoming lane on %s" % (name or "a lane"), []).append((s, x, z))
        for what, at in bad.items():
            metres = 2.0 * len(at)
            if metres > (OFF if "off every" in what else GRACE):
                out.append("%s %s: %.0f m, from (%.0f, %.0f) to (%.0f, %.0f)" % (m["id"], what, metres, *at[0][1:], *at[-1][1:]))
    return out


def on_foot(reel, roads, zebras, known=()):
    """Walkers and runners on a carriageway away from a pedestrian crossing, but not one step over the kerb (2 m)."""
    # yards, park drives and living streets are shared and have no crossings; the Abakanowicz footbridge is one in the map
    all_pieces = [p for p in pieces(roads) if p[5]["k"] not in WALK and p[5]["k"] not in ("living_street", "service")]
    cross = [(p["p"][i], p["p"][i + 1], p["p"][i + 2], p["p"][i + 3], p["w"] / 2 + CROSSING, None) for p in zebras for i in range(0, len(p["p"]) - 2, 2)]
    ways = []
    for m in reel.get("movers", []):
        v = reel["roads"][m["road"]]["pts"]
        ways.append((m, way(list(zip(v[::3], v[1::3], v[2::3])), m.get("from", 0), m.get("to", 1e9), m.get("side", 0.0))))
    for c in reel.get("cast", []):
        keys = c.get("keys", [])
        if c.get("y", "ground") == "ground" and keys and max(math.dist(a[1:3], keys[0][1:3]) for a in keys) > 3.0:
            ways.append((c, way([(q[1], q[2], 0.0) for q in keys], 0, 1e9, 0.0)))
    out = []
    ways = [(m, steps) for m, steps in ways if steps and m["mesh"] in FOOT and not m.get("on") and m["id"] not in known]
    if not ways:
        return out
    everywhere = [q for _, steps in ways for q in steps]
    all_pieces, cross = beside(all_pieces, everywhere), beside(cross, everywhere)
    for m, steps in ways:
        close, lines = beside(all_pieces, steps), beside(cross, steps)
        if reel["roads"].get(m.get("road", ""), {}).get("y", "ground") != "top":  # they walk under a bridge
            close = [p for p in close if not p[5].get("bridge")]
        bad = [(x, z) for _, x, z, _, _ in steps if within(x, z, close, -0.5) and not within(x, z, lines, 0.0)]
        if len(bad) > 1:
            out.append("%s is on foot on the road away from a crossing: %.0f m, from (%.0f, %.0f) to (%.0f, %.0f)" % (m["id"], 2.0 * len(bad), *bad[0], *bad[-1]))
    return out


def beside(near, steps):
    """The pieces whose box comes within 12 m of the box round these steps."""
    x0, x1 = min(q[1] for q in steps) - 12, max(q[1] for q in steps) + 12
    z0, z1 = min(q[2] for q in steps) - 12, max(q[2] for q in steps) + 12
    return [p for p in near if min(p[0], p[2]) < x1 and max(p[0], p[2]) > x0 and min(p[1], p[3]) < z1 and max(p[1], p[3]) > z0]


def within(x, z, near, more):
    """Whether a point lies on one of the pieces, each `more` metres wider to both sides."""
    for ax, az, bx, bz, half, _ in near:
        dx, dz = bx - ax, bz - az
        t = max(0.0, min(1.0, ((x - ax) * dx + (z - az) * dz) / max(dx * dx + dz * dz, 0.0001)))
        if math.hypot(x - ax - t * dx, z - az - t * dz) < half + more:
            return True
    return False


def around(city, x, z, r):
    """The streets near a place, as the map has them."""
    names = {}
    for p in pieces(city["roads"]):
        mx, mz = (p[0] + p[2]) / 2, (p[1] + p[3]) / 2
        if math.hypot(mx - x, mz - z) < r:
            e = names.setdefault((p[5]["name"] or "(no name)", p[5]["k"], p[5]["oneway"]), [0.0, 99.0, 0.0])
            e[0] += math.hypot(p[2] - p[0], p[3] - p[1])
            e[1], e[2] = min(e[1], p[5]["w"]), max(e[2], p[5]["w"])
    for (name, k, one), (long, lo, hi) in sorted(names.items()):
        print("%-34s %-14s %-8s %5.0f m, %.1f to %.1f m wide%s" % (name, k, "ONE-WAY" if one else "two-way", long, lo, hi, ", FOR WALKING" if k in WALK else ""))
    print("Look up for each: bus lines that really use it, bans (weight, closed to cars), bikes against a one-way.")


def selftest():
    roads = [{"p": [0, 0, 100, 0], "w": 7.0, "k": "residential", "oneway": False, "name": "Two"},
             {"p": [0, 50, 100, 50], "w": 5.0, "k": "residential", "oneway": True, "name": "One"},
             {"p": [0, 90, 100, 90], "w": 6.0, "k": "pedestrian", "oneway": False, "name": "Walk"}]
    card = {"streets": {"Two": {"bus": ["118"]}, "One": {"bus": [], "contraflow": ["bike"]}, "Walk": {}}}

    def one(mesh, pts, use=card, **more):
        return faults({"roads": {"r": {"pts": pts}}, "movers": [{"id": "it", "mesh": mesh, "road": "r", **more}]}, use, roads)
    right, left = [0, 0, 1.7, 100, 0, 1.7], [0, 0, -1.7, 100, 0, -1.7]
    with_it, against = [0, 50, 0, 100, 50, 0], [100, 50, 0, 0, 50, 0]
    walk = [0, 90, 0.5, 100, 90, 0.5]
    for want, got in [
            (None, one("car", right)), ("oncoming", one("car", left)), (None, one("bus", right)),
            (None, one("car", with_it)), ("against", one("car", against)), (None, one("roadie", against)),
            ("no line runs", one("bus", with_it)), (None, one("bus", with_it, shape=2)), ("may not drive", one("van", walk)),
            ("off every", one("car", [0, 25, 0, 100, 25, 0])), ("not on the street card", one("car", right, {"streets": {}})),
            ("night lines", one("bus", right, {"streets": {"Two": {"bus": [], "night": ["N1"]}}})), ("against", one("car", [100, 0, 1.7, 0, 0, 1.7], {"streets": {"Two": {"oneway": True}}})),
            ("closed", one("car", right, {**card, "closed": {"why": "a rally", "allow": ["rally1"]}})),
            (None, one("car", left, {**card, "show": {"it": "draws in the snow"}})),
            (None, one("bike", left, {**card, "closed": {"why": "a ride", "kinds": ["bike"], "whole": True}})),
            ("oncoming", one("bike", left, {**card, "closed": {"why": "a ride", "kinds": ["bike"]}})), (None, one("runner", left))]:
        if (want is None) != (not got) or (want and want not in got[0]):
            print("reel_traffic: selftest: wanted %s, got %s" % (want, got))
            return 1
    zebra = [{"p": [50, -4, 50, 4], "w": 4.0}]
    over = [dict(r, bridge=True) for r in roads]  # the same road on a bridge: under it is fine, along its deck is not
    for want, x, y, streets in ((False, 50, "ground", roads), (True, 20, "ground", roads), (False, 20, "ground", over), (True, 20, "top", over)):
        got = on_foot({"roads": {"r": {"y": y, "pts": [x, -8, 0, x, 8, 0]}}, "movers": [{"id": "it", "mesh": "runner", "road": "r"}]}, streets, zebra)
        if bool(got) != want:
            print("reel_traffic: selftest: a runner over the road at %d: %s" % (x, got))
            return 1
    print("reel_traffic: selftest OK")
    return 0


def main(argv):
    if "--selftest" in argv:
        return selftest()
    at = next((a[10:] for a in argv if a.startswith("--streets=")), None)
    if at:
        around(json.loads((ROOT / "game/map/centrum.json").read_text()), *(float(v) for v in at.split(",")))
        return 0
    names = argv or sorted(p.stem for p in REELS.glob("*.json"))
    city = json.loads((ROOT / "game/map/centrum.json").read_text())
    # where people on foot may be over a road: its crossings and the footbridges
    roads, zebras = city["roads"], [p for p in city["paths"] if p["k"] == "zebra" or "dk" in p]
    bad = 0
    for name in names:
        reel = json.loads((REELS / (name + ".json")).read_text())
        path = CARDS / (reel.get("streets", name) + ".json")
        if not path.exists():
            print("%s: no street card %s: look up which vehicles may use its streets first" % (name, path.relative_to(ROOT)))
            bad += 1
            continue
        card = json.loads(path.read_text())
        for f in faults(reel, card, roads) + on_foot(reel, roads, zebras, card.get("on_foot", {})):
            print("%s: %s" % (name, f))
            bad += 1
    print("reel_traffic: %s" % ("OK" if not bad else "%d faults" % bad))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
