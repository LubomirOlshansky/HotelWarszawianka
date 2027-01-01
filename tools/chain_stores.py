#!/usr/bin/env python3
"""The chain store table (chain-shops plan v2, 2026-12-20): every real store of the chains whose
fronts are built into the city, one row each, keyed by its OSM id, in game/data/chain_stores.json.
The city builder (map_builder.gd `_build_chain_fronts`, both city paths) only reads the rows; all
the fitting happens here, so the study, the city and the checks use one answer.

    python3 -I tools/chain_stores.py slots [--out=build/fronts/stores]
        every store of FRONT_CHAINS in game/map/centrum.json's pois: its host building (the map
        outline under or next to it), the host's wall that faces the street towards the shop's door,
        and the stretch of it the front takes -> DIR/slots.json (front_walls.gd's input) + DIR/plan.json
    godot --headless --path game --script res://tools/front_walls.gd -- --slots=DIR/slots.json
        measures where the PREBUILT city draws each wall (needs tools/bake_sectors.py + bake_city.gd)
    python3 -I tools/chain_stores.py resolve [--out=build/fronts/stores]
        joins plan.json and walls.json by store id, applies the fit rules (the BIEDRONIX pilot's:
        an arcade carries the sign on its outer face, a host with its own shop glass is dressed and
        the sign hangs at its glass top, a store with no drawn wall is skipped) and the photo cards
        (game/data/chain_cards/<chain>.json), and writes game/data/chain_stores.json
    python3 -I tools/chain_stores.py check [--walls=build/fronts/stores/walls.json]
        the table's invariants (verify step `chainstores`): every store of FRONT_CHAINS in the map has
        exactly one row (placed or skipped with a reason), ids unique and typed, rows sorted, placed
        rows have a wall of sensible length and a unit normal, the front stays within its host's
        outline +- 0.6 m, no two placed fronts overlap, the chain is in the catalogue; with --walls,
        no placed front's drawn wall moved more than DRAWN_TOL (a re-bake changed the city: re-run).

Standard library only. The photos and the cards: .claude/skills/chain-fronts and
tools/front_chain_cards.py --photos.
"""
import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import bake_street_pois as P  # noqa: E402

MAP = ROOT / "game" / "map" / "centrum.json"
TABLE = ROOT / "game" / "data" / "chain_stores.json"
CARDS = ROOT / "game" / "data" / "chain_cards"
CHAINS = ROOT / "game" / "data" / "chains.json"
STANDS = ROOT / "game" / "data" / "kebab_stands.json"
## The chains whose stores are built into the city from this table (the plan's order: BIEDRONIX,
## then FROGS, MIDL, ROSOMAK, HEJ BEJBE). A chain joins when its cards and look are accepted.
## `kebab` (F 2026-12-22) is not a chain: the map's kebab stands, built into their real houses. Last, so
## the stores keep the walls they have.
FRONT_CHAINS = ("biedronix", "frogs", "midl", "rosomak", "hej_bejbe", "kebab")
SECTOR = 512.0
SKIP_ROADS = ("service", "track", "bridleway", "steps", "cycleway")   # a square or footway in front counts as the street
CHAIN_REACH = {"kebab": 9.0}   # m, the added stands are addresses' door points on the pavement
ZAG_ROW, ZAG_ROW_R = (52.243002, 20.993171), 50.0   # zaglebie.gd ROW, ROW_R: the row's own pavilions stand for these pois
HOST_REACH = 6.0     # m, a node just outside its building still finds it (shops are often mapped at the door)
ROAD_REACH = 30.0    # m, a wall further from any street is not a shop front
LOT_REACH = 80.0     # m, a store with its own building may stand back behind its car park
MIN_WALL = 4.0       # m, shorter outline edges are piers and kinks
BUILT_IN_W = 12.0    # m, the widest front built into a ground floor
SIGN_OUT_MIN, SIGN_OUT_MAX = 0.3, 2.5   # an upper floor this far proud of the shop's wall hides a sign on that wall (m)
CHAIN_W = {"frogs": 7.0, "kebab": 6.0}   # m, a narrower built-in front (a FROGS is one or two bays, cards 20 Dec)
CORNER_LEN = 2.4     # m, the sign's return on the side street's wall at a corner shop
PAVILION_W = 30.0    # m, the widest front of a store with its own building
DRAWN_TOL = 0.15     # m, how far the drawn wall may move before the table is stale
OUTLINE_TOL = 0.6    # m, a placed front's ends lie this near its host's outline


def load(p):
    with open(p, encoding="utf-8") as f:
        return json.load(f)


def ring(b):
    return [(b["p"][i], b["p"][i + 1]) for i in range(0, len(b["p"]) - 1, 2)]


def seg_dist(p, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    t = max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / (dx * dx + dz * dz or 1e-9)))
    return math.hypot(p[0] - a[0] - dx * t, p[1] - a[1] - dz * t)


def _seg_cross(p1, p2, q1, q2):
    """Whether segments p1-p2 and q1-q2 properly cross."""
    def orient(a, b, c):
        return (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
    d1, d2 = orient(q1, q2, p1), orient(q1, q2, p2)
    d3, d4 = orient(p1, p2, q1), orient(p1, p2, q2)
    return d1 * d2 < 0 and d3 * d4 < 0


def area(r):
    return abs(sum(r[i][0] * r[(i + 1) % len(r)][1] - r[(i + 1) % len(r)][0] * r[i][1] for i in range(len(r)))) / 2


class Grid:
    """Items by 32 m cell, for nearest queries."""
    def __init__(self, cell=32.0):
        self.cell = cell
        self.cells = {}

    def add(self, x0, z0, x1, z1, item):
        c = self.cell
        for i in range(math.floor(x0 / c), math.floor(x1 / c) + 1):
            for j in range(math.floor(z0 / c), math.floor(z1 / c) + 1):
                self.cells.setdefault((i, j), []).append(item)

    def near(self, x, z, r):
        c = self.cell
        seen = set()
        for i in range(math.floor((x - r) / c), math.floor((x + r) / c) + 1):
            for j in range(math.floor((z - r) / c), math.floor((z + r) / c) + 1):
                for it in self.cells.get((i, j), ()):
                    if id(it) not in seen:
                        seen.add(id(it))
                        yield it


def kebab_stands(data):
    """The kebab stands jobs.gd places, less the Zagłębie row's: the map's kebab pois ("k<x>_<z>", rounded
    metres: they carry no OSM id) and kebab_stands.json's added ones ("k_<id>"): [(id, "kebab", x, z, door)]."""
    lat0, lon0 = data.get("origin", (52.234, 21.024))

    def project(lat, lon):   # notebook.gd project
        return (lon - lon0) * 111320.0 * math.cos(math.radians(lat0)), -(lat - lat0) * 110574.0
    zag = project(*ZAG_ROW)
    out = []
    for p in data["pois"]:
        if p["k"] == "kebab" and math.dist((p["x"], p["z"]), zag) > ZAG_ROW_R:
            x, z = float(p["x"]), float(p["z"])
            out.append((f"k{round(x)}_{round(z)}", "kebab", x, z, p.get("door")))
    for n in load(STANDS)["new"]:
        x, z = project(*n["ll"])
        out.append((f"k_{n['id']}", "kebab", x, z, None))
    return out


def inventory(data, chains=FRONT_CHAINS):
    """The stores of `chains` in the map's pois, sorted by id: [(id, chain, x, z, door)]."""
    out = kebab_stands(data) if "kebab" in chains else []
    for p in data["pois"]:
        c = p.get("c")
        if c in chains and p["k"] in ("shop", "convenience") and p.get("id"):
            out.append((p["id"], c, float(p["x"]), float(p["z"]), p.get("door")))
    return sorted(out)


def card_notes(chain):
    """A chain's photo cards by store id (a bare number is a node: the pilot's file)."""
    p = CARDS / f"{chain}.json"
    if not p.exists():
        return {}
    notes = {}
    for k, v in load(p)["stores"].items():
        notes[k if k[:1] in "nwrk" else "n" + k] = v
    return notes


def slots(out_dir):
    """Host, street wall and front stretch for every store -> slots.json + plan.json."""
    data = load(MAP)
    bgrid = Grid()
    for i, b in enumerate(data["buildings"]):
        r = ring(b)
        xs, zs = [q[0] for q in r], [q[1] for q in r]
        bgrid.add(min(xs), min(zs), max(xs), max(zs), (i, r))
    big = {i for i, b in enumerate(data["buildings"]) if area(ring(b)) > 300.0}   # whole houses and blocks
    rgrid = Grid()
    for r in data["roads"]:
        if r.get("k", "") in SKIP_ROADS:
            continue
        pts = list(zip(r["p"][0::2], r["p"][1::2]))
        for a, b in zip(pts, pts[1:]):
            rgrid.add(min(a[0], b[0]), min(a[1], b[1]), max(a[0], b[0]), max(a[1], b[1]), (a, b))

    def seen_road(m, n, reach):
        # the nearest street point in front of the wall (within 70 deg of its normal) that the wall
        # SEES: no whole house or block between (a wall facing a courtyard sees its street only
        # THROUGH the block, and a front there would be hidden); its distance or None
        p = (m[0] + n[0] * 0.3, m[1] + n[1] * 0.3)
        cands = []
        for a, b in rgrid.near(m[0], m[1], reach + 32):
            dx, dz = b[0] - a[0], b[1] - a[1]
            t = max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / (dx * dx + dz * dz or 1e-9)))
            q = (a[0] + dx * t, a[1] + dz * t)
            d = math.dist(p, q)
            if 0.5 < d <= reach and ((q[0] - p[0]) * n[0] + (q[1] - p[1]) * n[1]) > 0.34 * d:
                cands.append((d, q))
        for d, q in sorted(cands):
            if not crosses(p, q):
                return d
        return None

    def crosses(p, q):
        # does the street view from a wall (p, just out of it) to its street point q cross a building?
        # (a wall facing a courtyard finds a street THROUGH the block: the front would be hidden)
        for i, r in bgrid.near((p[0] + q[0]) / 2, (p[1] + q[1]) / 2, math.dist(p, q) / 2 + 2):
            if i not in big:
                continue   # a kiosk, a shelter or a bin store between the shop and its street hides nothing
            for k in range(len(r)):
                if _seg_cross(p, q, r[k], r[(k + 1) % len(r)]):
                    return True
        return False

    plan, spots = [], []
    notes = {c: card_notes(c) for c in FRONT_CHAINS}
    taken = {}
    for sid, chain, x, z, door in sorted(inventory(data), key=lambda r: (FRONT_CHAINS.index(r[1]), r[0])):
        note = notes[chain].get(sid, {})
        row = {"id": sid, "chain": chain, "x": round(x, 1), "z": round(z, 1)}
        if chain == "kebab":
            row["poi"] = [round(x, 1), round(z, 1)]
        if note.get("fit", {}).get("skip"):
            # the card keeps this store off its wall (another sign owns it: OP21-F2, a kebab stand's neon)
            plan.append(dict(row, state="skipped", why="card_skip"))
            continue
        if note.get("fit", {}).get("at"):
            # the card names the house (the poi stands in a yard, a passage or the open): the wall by `at`
            (x, z), door = note["fit"]["at"], None
        # the host: the building the node stands in, else the nearest outline within HOST_REACH
        host = None
        h_reach = CHAIN_REACH.get(chain, HOST_REACH)
        for i, r in bgrid.near(x, z, h_reach):
            if data["buildings"][i].get("kind") == "roof":
                continue   # a canopy or a station roof over the shop, never its walls
            if P.point_in_poly(x, z, r):
                host = (0.0, i, r)
                break
            d = min(seg_dist((x, z), r[k], r[(k + 1) % len(r)]) for k in range(len(r)))
            if d < h_reach and (host is None or d < host[0]):
                host = (d, i, r)
        if host is None:
            plan.append(dict(row, state="skipped", why="no_host"))
            continue
        _, hi, r = host
        b = data["buildings"][hi]
        standalone = b.get("h", 99) <= 8.0 and area(r) <= 4500 and b.get("kind") in ("yes", "commercial", "retail", "supermarket")
        fit = dict(note.get("fit", {}))
        standalone = bool(fit.get("pavilion", standalone))
        toward = None
        if door:
            dx, dz = door[0] - x, door[1] - z
            L = math.hypot(dx, dz)
            toward = (dx / L, dz / L) if L > 0.5 else None
        face = fit.get("face")   # a card's photos may pin the street wall by its outward direction
        reach = LOT_REACH if standalone or (chain == "kebab" and b.get("h", 99) <= 8.0) else ROAD_REACH
        best = None
        for k in range(len(r)):
            a, bb = r[k], r[(k + 1) % len(r)]
            L = math.dist(a, bb)
            if L < MIN_WALL:
                continue
            mx, mz = (a[0] + bb[0]) / 2, (a[1] + bb[1]) / 2
            nx, nz = (bb[1] - a[1]) / L, -(bb[0] - a[0]) / L
            if P.point_in_poly(mx + nx * 0.5, mz + nz * 0.5, r):
                nx, nz = -nx, -nz
            rd = seen_road((mx, mz), (nx, nz), reach)
            if rd is None and face and nx * face[0] + nz * face[1] > 0.95:
                rd = 0.0   # the photos show the front on this wall (a square, a yard the map has no street in)
            if rd is None:
                continue
            # near the shop's node, facing its door's street, close to a street; a pavilion prefers its long side
            facing = 0.0 if toward is None else (1.0 - (nx * toward[0] + nz * toward[1])) * 6.0
            score = seg_dist((x, z), a, bb) + facing + rd * 0.3 - (min(L, 20) * 0.3 if standalone else 0)
            if face:
                score += (1.0 - (nx * face[0] + nz * face[1])) * 100.0
            if best is None or score < best[0]:
                best = (score, a, bb, (nx, nz), L, rd, k)
        if best is None:
            plan.append(dict(row, state="skipped", why="no_street_wall"))
            continue
        _, a, bb, n, L, rd, _k = best
        ux, uz = (bb[0] - a[0]) / L, (bb[1] - a[1]) / L
        w = min(L - 0.6, PAVILION_W if standalone else CHAIN_W.get(chain, BUILT_IN_W))
        s = L / 2 if standalone else (x - a[0]) * ux + (z - a[1]) * uz
        corner = {}
        if fit.get("corner") and not standalone:
            # a corner shop (its card says so): the front runs to the wall's end where the next wall
            # also sees a street, and the sign turns that corner
            k = best[6]
            for end, j, pivot in ((-1.0, (k - 1) % len(r), a), (1.0, (k + 1) % len(r), bb)):
                p0, p1 = r[j], r[(j + 1) % len(r)]
                L2 = math.dist(p0, p1)
                if L2 < CORNER_LEN + 0.5:
                    continue
                n2 = ((p1[1] - p0[1]) / L2, -(p1[0] - p0[0]) / L2)
                m2 = ((p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2)
                if P.point_in_poly(m2[0] + n2[0] * 0.5, m2[1] + n2[1] * 0.5, r):
                    n2 = (-n2[0], -n2[1])
                if seen_road(m2, n2, ROAD_REACH) is None:
                    continue
                turn = math.atan2(n[0] * n2[1] - n[1] * n2[0], n[0] * n2[0] + n[1] * n2[1])
                if not 0.6 < abs(turn) < 2.2:
                    continue   # not a real corner (a kink in the wall, or a sharp wedge)
                cand = (math.dist((x, z), pivot), end, turn)
                if not corner or cand[0] < corner["d"]:
                    corner = {"d": cand[0], "end": end, "pivot": pivot, "corner_turn": round(abs(turn), 3)}
            if corner:
                s = w / 2 + 0.15 if corner["end"] < 0 else L - w / 2 - 0.15
                # the end in the front's own frame (front_kit's +x is UP x n, (n.z, -n.x) on the map)
                side = (corner["pivot"][0] - (a[0] + bb[0]) / 2) * n[1] - (corner["pivot"][1] - (a[1] + bb[1]) / 2) * n[0]
                corner["corner_end"] = 1.0 if side > 0 else -1.0
        s = max(w / 2 + 0.15, min(L - w / 2 - 0.15, s)) if corner else max(w / 2 + 0.3, min(L - w / 2 - 0.3, s))
        # two stores on one wall (a BIEDRONIX and a FROGS in one block): each keeps its own stretch
        taken_here = taken.setdefault((hi, _k), [])
        free = _free_spot(taken_here, s, w, L)
        if free is None:
            plan.append(dict(row, state="skipped", why="wall_taken"))
            continue
        s, w = free
        taken_here.append((s - w / 2 - 0.2, s + w / 2 + 0.2))
        pa = [round(a[0] + ux * (s - w / 2), 2), round(a[1] + uz * (s - w / 2), 2)]
        pb = [round(a[0] + ux * (s + w / 2), 2), round(a[1] + uz * (s + w / 2), 2)]
        base = {"pavilion": standalone, "h": b.get("h"), "room": 2.0, "parking": round(rd + 3, 1)}
        base.update({k: v for k, v in fit.items() if k not in ("face", "corner", "at")})
        if chain == "kebab" and b.get("h"):
            # a low pavilion: the 1.25 m sign box still ends under its roof edge
            base["top"] = round(max(2.3, min(3.0, b["h"] - 1.4)), 2)
        if corner:
            base.update(corner_end=corner["corner_end"], corner_turn=corner["corner_turn"], corner_len=CORNER_LEN)
        plan.append(dict(row, state="slot", host=hi, a=pa, b=pb, n=[round(n[0], 3), round(n[1], 3)], fit=base,
                         card=note.get("real", "")))
        spots.append({"b": len(spots), "id": sid, "at": [round((pa[0] + pb[0]) / 2, 2), round((pa[1] + pb[1]) / 2, 2)],
                      "n": [round(n[0], 3), round(n[1], 3)], "len": round(w, 2), "depth": 6.0, "host": sid, "situation": chain})
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "slots.json").write_text(json.dumps({"street": "chain_stores", "spots": spots}, indent=1))
    (out_dir / "plan.json").write_text(json.dumps(plan, ensure_ascii=False, indent=1))
    skipped = [p for p in plan if p["state"] == "skipped"]
    print(f"chain_stores: {len(plan)} stores, {len(spots)} slots, {len(skipped)} skipped -> {out_dir}")
    for p in skipped:
        print(f"  skip {p['chain']} {p['id']} at {p['x']:.0f},{p['z']:.0f}: {p['why']}")
    return 0


def _free_spot(taken, s, w, L):
    """(centre, width) for a front w wide near s on a wall L long that misses the `taken` stretches,
    narrowed down to MIN_WALL when it must; None when no stretch is left."""
    def clear(c, ww):
        return ww / 2 + 0.15 <= c <= L - ww / 2 - 0.15 and all(c + ww / 2 <= t0 or c - ww / 2 >= t1 for t0, t1 in taken)
    ww = w
    while ww >= min(w, MIN_WALL):
        cands = [s] + [t1 + ww / 2 for _, t1 in taken] + [t0 - ww / 2 for t0, _ in taken]
        ok = [c for c in cands if clear(c, ww)]
        if ok:
            return min(ok, key=lambda c: abs(c - s)), ww
        ww -= 1.0
    return None


def resolve(out_dir):
    """plan.json + walls.json (same spot order, joined by id) -> game/data/chain_stores.json."""
    plan = load(out_dir / "plan.json")
    walls = load(out_dir / "walls.json")["spots"]
    slots_ = load(out_dir / "slots.json")["spots"]
    if len(walls) != len(slots_):
        sys.exit(f"chain_stores: walls.json has {len(walls)} rows, slots.json {len(slots_)}: re-run front_walls.gd")
    drawn_of = {s["id"]: w for s, w in zip(slots_, walls)}
    rows = []
    kebab_cards = card_notes("kebab")
    for p in plan:
        if p["state"] == "skipped":
            rows.append({"id": p["id"], "chain": p["chain"], "state": "skipped", "why": p["why"], "x": p["x"], "z": p["z"]})
            if p["chain"] == "kebab":   # jobs.gd's booth: its name and look
                card = kebab_cards.get(p["id"], {}).get("fit", {})
                rows[-1]["fit"] = {k: card[k] for k in ("look", "name") if k in card}
            continue
        w = drawn_of.get(p["id"])
        fit = dict(p["fit"])
        drawn = {"kind": w["kind"], "walk": w["walk"], "upper": w["upper"], "glass_top": w.get("glass_top")} if w else {}
        if not w or w["walk"] is None or w["kind"] == "none":
            rows.append({"id": p["id"], "chain": p["chain"], "state": "skipped", "why": "no_drawn_wall", "x": p["x"], "z": p["z"]})
            continue
        proud = float(w["walk"])
        if fit.get("unit") and w["upper"] is not None:
            proud = float(w["upper"])   # the unit's own front stands at the overhang's face, with walls of its own
        if w["kind"] == "arcade" and w["upper"] is not None and not fit.get("unit"):
            # under an arcade the sign goes on its outer face, over the openings, seen from the street
            proud = float(w["upper"])
            fit.update(dress=True, pavilion=False, top=3.2)
            if p["chain"] == "kebab":
                fit["arcade"] = True   # no serving window hanging between the columns
        elif fit.get("unit"):
            # a shop unit under the house's overhang: its own front, where the card puts it
            proud = float(fit.pop("proud", proud))
        elif w.get("glass_top") is not None and not fit.get("pavilion", False):
            # a host with its own shop glass is dressed: the sign hangs at the top of its glass
            fit.update(dress=True, top=max(float(w["glass_top"]), 2.6))   # a low glass line: the sign still clears a door
        if p["chain"] == "kebab" and w["kind"] == "wall" and not fit.get("unit") and w["upper"] is not None \
                and SIGN_OUT_MIN < float(w["upper"]) - proud < SIGN_OUT_MAX:
            fit["sign_out"] = round(float(w["upper"]) - proud, 2)   # the floor above juts out: the sign goes on its face
        a, b, n = p["a"], p["b"], p["n"]
        mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        door = [round(mid[0] + n[0] * (proud + 1.0), 1), round(mid[1] + n[1] * (proud + 1.0), 1)]
        rows.append({"id": p["id"], "chain": p["chain"], "state": "placed", "a": a, "b": b, "n": n,
                     "proud": round(proud, 2), "sector": [math.floor(mid[0] / SECTOR), math.floor(mid[1] / SECTOR)],
                     "door": door, "fit": dict(sorted(fit.items())), "drawn": drawn, "host": p["host"], "card": p.get("card", "")})
        if p["chain"] == "kebab":
            rows[-1]["poi"] = p["poi"]   # jobs.gd finds a stand's front by its poi's place
    rows.sort(key=lambda r: (r["chain"], r["id"]))
    out = {"_about": "Generated by tools/chain_stores.py (slots, front_walls.gd, resolve): every store of the chains "
                     "built into the city, keyed by OSM id. Edit the cards (game/data/chain_cards/) and re-run, never this file.",
           "chains": list(FRONT_CHAINS), "stores": rows}
    TABLE.write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n")
    placed = [r for r in rows if r["state"] == "placed"]
    print(f"chain_stores: {len(placed)} placed, {len(rows) - len(placed)} skipped -> {TABLE.relative_to(ROOT)}")
    for r in rows:
        if r["state"] != "placed":
            print(f"  skip {r['chain']} {r['id']}: {r['why']}")
    return 0


def check(walls_path=None):
    """The table's invariants (see the usage); returns the number of problems."""
    data = load(MAP)
    table = load(TABLE)
    catalogue = load(CHAINS)["chains"]
    rows = table["stores"]
    probs = []
    ids = [r["id"] for r in rows]
    if len(ids) != len(set(ids)):
        probs.append("repeated store ids")
    if [(r["chain"], r["id"]) for r in rows] != sorted((r["chain"], r["id"]) for r in rows):
        probs.append("rows not sorted by chain, id (re-run resolve)")
    want = {sid for sid, *_ in inventory(data, tuple(table["chains"]))}
    have = set(ids)
    for sid in sorted(want - have):
        probs.append(f"{sid}: a store in the map with no row (re-run slots, front_walls.gd, resolve)")
    for sid in sorted(have - want):
        probs.append(f"{sid}: a row with no store in the map")
    bld = data["buildings"]
    placed = []
    for r in rows:
        sid = r["id"]
        if r["chain"] != "kebab" and not (len(sid) > 1 and sid[0] in "nwr" and sid[1:].isdigit()):
            probs.append(f"{sid}: not an OSM id")
        if r["chain"] not in catalogue:
            probs.append(f"{sid}: chain {r['chain']} not in chains.json")
        if r["state"] == "skipped":
            if not r.get("why"):
                probs.append(f"{sid}: skipped without a reason")
            continue
        if r["state"] != "placed":
            probs.append(f"{sid}: state {r['state']}")
            continue
        a, b, n = r["a"], r["b"], r["n"]
        L = math.dist(a, b)
        if not 2.0 <= L <= PAVILION_W + 0.01:
            probs.append(f"{sid}: front {L:.1f} m wide")
        if abs(math.hypot(*n) - 1.0) > 0.01:
            probs.append(f"{sid}: normal not unit")
        # the front lies along its wall: n is perpendicular to a->b
        if L > 0 and abs(((b[0] - a[0]) * n[0] + (b[1] - a[1]) * n[1]) / L) > 0.02:
            probs.append(f"{sid}: normal not perpendicular to the front")
        h = r.get("host")
        if not isinstance(h, int) or not 0 <= h < len(bld):
            probs.append(f"{sid}: host {h} not a map building")
        else:
            rr = ring(bld[h])
            for e in (a, b):
                d = min(seg_dist(e, rr[k], rr[(k + 1) % len(rr)]) for k in range(len(rr)))
                if d > OUTLINE_TOL:
                    probs.append(f"{sid}: front end {d:.2f} m off its host's outline (the map moved: re-run)")
            mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
            if P.point_in_poly(mid[0] + n[0] * 0.5, mid[1] + n[1] * 0.5, rr):
                probs.append(f"{sid}: normal points into its host")
            if r["sector"] != [math.floor(mid[0] / SECTOR), math.floor(mid[1] / SECTOR)]:
                probs.append(f"{sid}: sector {r['sector']} is not its front's")
        if r["fit"].get("top", 3.0) < 2.0:
            probs.append(f"{sid}: sign top {r['fit']['top']} m: under a door's height")
        placed.append(r)
    # no two fronts on one stretch of wall
    for i, r in enumerate(placed):
        for q in placed[i + 1:]:
            if abs(r["a"][0] - q["a"][0]) > 60 or abs(r["a"][1] - q["a"][1]) > 60:
                continue
            if _overlap(r, q):
                probs.append(f"{r['id']} and {q['id']}: fronts overlap")
    if walls_path:
        slots_ = load(Path(walls_path).parent / "slots.json")["spots"]
        fresh = {s["id"]: w for s, w in zip(slots_, load(walls_path)["spots"])}
        for r in placed:
            w = fresh.get(r["id"])
            stored = r.get("drawn", {}).get("walk")
            if w is None or w["walk"] is None or stored is None or abs(float(w["walk"]) - float(stored)) > DRAWN_TOL:
                probs.append(f"{r['id']}: the drawn wall moved ({None if w is None else w['walk']} now, {stored} stored)")
    for p in probs:
        print("  " + p)
    print(f"chain_stores: {len(rows)} stores ({len(placed)} placed) of {', '.join(table['chains'])}")
    print("chain_stores: " + ("OK" if not probs else f"{len(probs)} problems"))
    return len(probs)


def _overlap(r, q):
    """Two fronts on (nearly) one wall line whose stretches overlap by more than 0.3 m."""
    if r["n"][0] * q["n"][0] + r["n"][1] * q["n"][1] < 0.9:
        return False
    a, b, n = r["a"], r["b"], r["n"]
    off = abs((q["a"][0] - a[0]) * n[0] + (q["a"][1] - a[1]) * n[1])
    if off > 1.0:
        return False
    L = math.dist(a, b)
    u = ((b[0] - a[0]) / L, (b[1] - a[1]) / L)
    s0 = sorted(((q["a"][0] - a[0]) * u[0] + (q["a"][1] - a[1]) * u[1], (q["b"][0] - a[0]) * u[0] + (q["b"][1] - a[1]) * u[1]))
    return min(L, s0[1]) - max(0.0, s0[0]) > 0.3


def main(argv):
    opts = dict(a.split("=", 1) if "=" in a else (a, "1") for a in argv[1:])
    cmd = argv[0] if argv else ""
    out_dir = Path(opts.get("--out", str(ROOT / "build" / "fronts" / "stores")))
    if cmd == "slots":
        return slots(out_dir)
    if cmd == "resolve":
        return resolve(out_dir)
    if cmd == "check":
        return 1 if check(opts.get("--walls")) else 0
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
