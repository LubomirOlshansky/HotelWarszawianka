"""Chain store photos (living-city phase 2; the BIEDRONIX pilot, F 2026-12-12/13; workflow in
.claude/skills/chain-fronts).

    python3 -I tools/front_chain_cards.py --chain=frogs --photos [--cut=COMMERCE_CUT.json]
        every store of the chain in the map (game/map/centrum.json's pois with that chain id, the
        same inventory as tools/chain_stores.py; their OSM elements from the commerce cut) gets up
        to 4 Mapillary photos that FACE it (env MAPILLARY_TOKEN) in refs/shops/<chain>/<osm number>_m<image id>.jpg
        (gitignored, reference only). Look at them and write what each shows, and the fit it asks
        for, into game/data/chain_cards/<chain>.json: {"stores": {"<osm number or id>": {"real": "...",
        "fit": {"pavilion": false, "foil": true, "model": "podium_canopy", "face": [nx, nz]}}}}.

Then tools/chain_stores.py (slots, front_walls.gd, resolve, check) builds the store table the city reads.
"""
import json
import math
import os
import sys
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CUT = ROOT / "data" / "work" / "commerce" / "commerce.json"   # tools/osm_commerce_cut.py's output; --cut=PATH for another


def stores(chain, cut=CUT):
    """The chain's stores in the map (game/map/centrum.json's pois with this chain id, the same
    inventory as tools/chain_stores.py), with their OSM element from the commerce cut for the
    photo search: [(osm id without its type letter, element, x, z)]. A way without a point of its
    own gets its first node's."""
    data = json.load(open(ROOT / "game" / "map" / "centrum.json"))
    want = {p["id"]: p for p in data["pois"] if p.get("c") == chain and p.get("id")}
    els = json.load(open(cut))["elements"]
    nodes = {e["id"]: e for e in els if e["type"] == "node"}
    out = []
    for e in els:
        sid = e["type"][0] + str(e["id"])
        if sid not in want:
            continue
        if "lat" not in e:
            first = nodes.get((e.get("nodes") or [None])[0])
            if first is None:
                continue
            e = dict(e, lat=first["lat"], lon=first["lon"])
        out.append((str(e["id"]), e, want[sid]["x"], want[sid]["z"]))
    return sorted(out)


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


def main():
    opts = dict(a.split("=", 1) if "=" in a else (a, "1") for a in sys.argv[1:])
    chain = opts.get("--chain", "biedronix")
    found = stores(chain, Path(opts.get("--cut", str(CUT))))
    print(f"front_chain_cards: {len(found)} {chain} stores in the map")
    if "--photos" in opts:
        fetch_photos(chain, found)
        return
    print("front_chain_cards: --photos fetches the photos; the fit is tools/chain_stores.py's")


if __name__ == "__main__":
    main()
