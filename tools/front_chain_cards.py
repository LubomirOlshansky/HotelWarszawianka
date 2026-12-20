"""Chain front cards: one card per store of one parody chain (living-city phase 2; the BIEDRONIX
pilot, F 2026-12-12/13; workflow in .claude/skills/chain-fronts).

Steps (repo root):
    python3 -I tools/front_chain_cards.py --chain=biedronix --photos
        finds every store of the chain in the commerce cut (tools/chain_aliases.json names it) inside
        the map, and downloads up to 4 Mapillary photos per store that FACE it (needs env
        MAPILLARY_TOKEN) into refs/shops/<chain>/<osm id>_m<image id>.jpg (gitignored, reference
        only). Look at them and write what each shows into game/data/chain_cards/<chain>.json.
    python3 -I tools/front_chain_cards.py --chain=biedronix [--merge]
        writes build/fronts/<chain>_cards.json: for each store its host map building, the host's
        wall facing a street (a, b on the outline, outward n), standalone or built-in, the fit and
        the card. --merge also puts the rows into game/data/front_study.json (variant = chain id),
        replacing the chain's old rows.

game/data/chain_cards/<chain>.json: {"stores": {"<osm id>": {"real": "what the photos show",
"fit": {overrides, e.g. "pavilion": false, "foil": true, "model": "podium_canopy"}}}}.
Then: tools/front_slots.py --study-slots, game/tools/front_walls.gd, tools/front_slots.py --drawn,
shots with --front-study=<chain>.
"""
import json
import math
import os
import sys
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import bake_osm  # noqa: E402
import bake_street_pois as P  # noqa: E402

BOX = (-3300, 1700, -2700, 1700)  # map x0, x1, z0, z1 of the centre map
SKIP_ROADS = ("footway", "path", "service", "cycleway", "steps", "pedestrian")


def stores(chain):
    """The chain's stores in the map: [(osm id, element, x, z)] by its aliases' brand names."""
    aliases = json.load(open(ROOT / "tools" / "chain_aliases.json"))["chains"]
    match = [m for r in aliases if r["chain"] == chain for m in r["match"]]
    if not match:
        sys.exit(f"front_chain_cards: no aliases for chain {chain}")
    out = []
    for e in json.load(open(ROOT / "data" / "work" / "commerce" / "commerce.json"))["elements"]:
        t = e.get("tags", {})
        name = (t.get("brand") or t.get("name") or "").lower()
        if "lat" not in e or not any(m in name for m in match):
            continue
        x, z = bake_osm.project(e["lat"], e["lon"])
        if BOX[0] < x < BOX[1] and BOX[2] < z < BOX[3]:
            out.append((str(e["id"]), e, x, z))
    return out


def fetch_photos(chain, found):
    """Up to 4 Mapillary photos per store, newest first, taken 8-70 m away facing it (<35 deg)."""
    tok = os.environ.get("MAPILLARY_TOKEN")
    if not tok:
        sys.exit("front_chain_cards: MAPILLARY_TOKEN not set")
    d = ROOT / "refs" / "shops" / chain
    d.mkdir(parents=True, exist_ok=True)
    for k, e, _x, _z in found:
        lat, lon = e["lat"], e["lon"]
        q = urllib.parse.urlencode({"access_token": tok, "limit": 400,
            "fields": "id,computed_geometry,compass_angle,captured_at,thumb_2048_url",
            "bbox": f"{lon - 0.00135},{lat - 0.0009},{lon + 0.00135},{lat + 0.0009}"})
        try:
            ims = json.load(urllib.request.urlopen("https://graph.mapillary.com/images?" + q, timeout=60)).get("data", [])
        except Exception as ex:  # one store failing must not stop the rest
            print(k, "mapillary failed:", ex)
            continue
        good = []
        for im in ims:
            g = (im.get("computed_geometry") or {}).get("coordinates")
            if not g:
                continue
            dx = (lon - g[0]) * math.cos(math.radians(lat)) * 111320
            dz = (lat - g[1]) * 111320
            dist = math.hypot(dx, dz)
            off = abs((math.degrees(math.atan2(dx, dz)) - im.get("compass_angle", 0) + 180) % 360 - 180)
            if 8 < dist < 70 and off < 35:
                good.append((im["captured_at"], im))
        good.sort(key=lambda g: -g[0])
        for _t, im in good[:4]:
            urllib.request.urlretrieve(im["thumb_2048_url"], d / f"{k}_m{im['id']}.jpg")
        print(k, f"{len(good)} facing photos, kept {min(4, len(good))}")


def cards(chain, found):
    d = json.load(open(ROOT / "game" / "map" / "centrum.json"))
    notes_path = ROOT / "game" / "data" / "chain_cards" / f"{chain}.json"
    notes = json.load(open(notes_path))["stores"] if notes_path.exists() else {}
    refs = ROOT / "refs" / "shops" / chain
    pics = sorted(os.listdir(refs)) if refs.exists() else []
    rings = [([(b["p"][i], b["p"][i + 1]) for i in range(0, len(b["p"]), 2)], n) for n, b in enumerate(d["buildings"])]
    segs = []
    for r in d["roads"]:
        if r.get("k", "") in SKIP_ROADS:
            continue
        pts = list(zip(r["p"][0::2], r["p"][1::2]))
        segs += [(a, b, r.get("name", "")) for a, b in zip(pts, pts[1:])]

    def sd(p, a, b):
        dx, dz = b[0] - a[0], b[1] - a[1]
        t = max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / (dx * dx + dz * dz or 1e-9)))
        return math.hypot(p[0] - a[0] - dx * t, p[1] - a[1] - dz * t)

    def road_near(p):
        best = (1e9, "")
        for a, b, nm in segs:
            if abs(a[0] - p[0]) < 80 and abs(a[1] - p[1]) < 80:
                best = min(best, (sd(p, a, b), nm))
        return best

    def area(r):
        return abs(sum(r[i][0] * r[(i + 1) % len(r)][1] - r[(i + 1) % len(r)][0] * r[i][1] for i in range(len(r)))) / 2

    out = []
    for k, e, x, z in found:
        t = e["tags"]
        note = notes.get(k, {})
        host = next(((r, i) for r, i in rings if abs(r[0][0] - x) < 300 and abs(r[0][1] - z) < 300 and P.point_in_poly(x, z, r)), None)
        if host is None:
            out.append({"osm": k, "skip": "no map building under the node"})
            continue
        r, i = host
        b = d["buildings"][i]
        ar = area(r)
        standalone = b["h"] <= 8.0 and ar <= 4500 and b["kind"] in ("yes", "commercial", "retail", "supermarket")
        standalone = bool(note.get("fit", {}).get("pavilion", standalone))
        best = None
        for j in range(len(r)):
            a, bb = r[j], r[(j + 1) % len(r)]
            L = math.dist(a, bb)
            if L < 4:
                continue
            mx, mz = (a[0] + bb[0]) / 2, (a[1] + bb[1]) / 2
            nx, nz = (bb[1] - a[1]) / L, -(bb[0] - a[0]) / L
            if P.point_in_poly(mx + nx * 0.5, mz + nz * 0.5, r):
                nx, nz = -nx, -nz
            rd, rn = road_near((mx + nx * 6, mz + nz * 6))
            if rd > 30:
                continue
            same = t.get("addr:street") and t["addr:street"] in rn
            score = sd((x, z), a, bb) + (0 if same else 8) + rd * 0.3 - (min(L, 20) * 0.3 if standalone else 0)
            if best is None or score < best[0]:
                best = (score, a, bb, (nx, nz), L, rn, rd)
        if best is None:
            out.append({"osm": k, "skip": "no wall of its building faces a road within 30 m"})
            continue
        _, a, bb, n, L, rn, rd = best
        ux, uz = (bb[0] - a[0]) / L, (bb[1] - a[1]) / L
        w = min(L - 0.6, 30.0) if standalone else min(L - 0.6, 12.0)
        s = L / 2 if standalone else (x - a[0]) * ux + (z - a[1]) * uz
        s = max(w / 2 + 0.3, min(L - w / 2 - 0.3, s))
        fit = {"chain": chain, "pavilion": standalone, "h": b["h"], "room": 2.0, "parking": round(rd + 3, 1)}
        fit.update(note.get("fit", {}))
        mine = [p for p in pics if p.startswith(k + "_")]
        real = note.get("real") or ("no usable street photo: standard front" if not mine else "photos not read yet")
        out.append({"spot": f"{chain.upper()[:2]}_{k}", "style": chain,
            "a": [round(a[0] + ux * (s - w / 2), 2), round(a[1] + uz * (s - w / 2), 2)],
            "b": [round(a[0] + ux * (s + w / 2), 2), round(a[1] + uz * (s + w / 2), 2)],
            "n": [round(n[0], 3), round(n[1], 3)], "fit": fit, "v": [chain],
            "card": {"osm": "node/" + k, "address": f"{t.get('addr:street', '?')} {t.get('addr:housenumber', '')}".strip(),
                "host": f"map building {i} ({b['kind']}, {b['h']} m, {round(ar)} m2)", "faces": f"{rn} ({round(rd)} m)",
                "type": "standalone (own low building)" if standalone else "built into a ground floor",
                "photos": [p.split("_", 1)[1] for p in mine], "real": real}})
    return out


def main():
    opts = dict(a.split("=", 1) if "=" in a else (a, "1") for a in sys.argv[1:])
    chain = opts.get("--chain", "biedronix")
    found = stores(chain)
    print(f"front_chain_cards: {len(found)} {chain} stores in the map")
    if "--photos" in opts:
        fetch_photos(chain, found)
        return
    out = cards(chain, found)
    (ROOT / "build" / "fronts").mkdir(parents=True, exist_ok=True)
    dest = ROOT / "build" / "fronts" / f"{chain}_cards.json"
    json.dump(out, open(dest, "w"), ensure_ascii=False, indent=1)
    rows = [o for o in out if "spot" in o]
    print(f"front_chain_cards: {len(rows)} cards, {sum(1 for o in rows if o['fit']['pavilion'])} standalone, "
          f"{len(out) - len(rows)} skipped -> {dest}")
    for o in out:
        if "skip" in o:
            print("  skip", o["osm"], o["skip"])
    if "--merge" in opts:
        p = ROOT / "game" / "data" / "front_study.json"
        study = json.load(open(p))
        study["fronts"] = [f for f in study["fronts"] if chain not in f.get("v", [])] + rows
        json.dump(study, open(p, "w"), ensure_ascii=False, indent=1)
        print(f"front_chain_cards: {len(rows)} rows merged into {p.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
