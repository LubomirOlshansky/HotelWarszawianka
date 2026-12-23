#!/usr/bin/env python3
"""The ground of the helicopter reel's two places (F, 2026-12-23): the garden lane between
Wybrzeże Kościuszkowskie 45 and Leszczyńska 4, and the bank by the splash fountain on the
Vistula boulevards ("here it's some junk").

    python3 -I tools/heli_reel_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/heli_reel_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

What this does, on the finished map data (bake_osm.py calls `apply(out)`; also a command line
tool for a baked map). Every added surface is tagged `hr`, so a second run first takes out its own:
- SPLASH: OpenStreetMap maps the fountain's floor as a playground, which the game paints as
  coloured rubber tiles. Photos show wet dark granite: the same outline becomes toned `granite`,
  its long tail along the promenade pale granite;
- BEACH: the play sand is mapped twice (`sand` and a playground over it): the playground goes;
- BASIN: the eight-cornered stone basin in the middle of the splash floor is not there: it goes;
- PLAZA: pale slabs round the pavilion, brick-red paving under the gardens east of it;
- PROMENADE: the service lane along the wall is the boulevard's red cycle and foot strip: `tone`;
- LANE: the lane between the two houses is laid in granite setts: `tone`;
- WALKS: the two footways along the river slope run on the concrete steps' two walkways
  (bulwar_plac.gd `BP_STEPS`), near each one's land-side edge, where its top meets the ground;
- benches and a bin that stood where the pavilion stands go;
- trees: two young ones that grew through the lane's new garden go, two planes join the row there.
The parked cars on Leszczyńska are game/data/road_objects.json `leszczynska`. The modelled
pieces are game/scripts/landmarks/bulwar_plac.gd and leszczynska.gd.
Standard library only, deterministic. Then run bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "heli_reel_ground"
VERSION = 1
TAG = "hr"
NEAR = 0.6
WET = "#66798a"      # the splash floor's wet granite
PALE = "#c6c3bb"     # the boulevard's slabs
BRICK = "#b08370"    # the gardens' paving
RED = "#96605a"      # the boulevard's red strip
SETTS = "#a29c92"    # the lane's granite setts
# The bank's own frame: u downstream to upstream along the quay from the beach's corner, v inland.
ORIGIN = (77.7, -1197.7)
AXIS = (0.7668, 0.6419)
SPLASH_AT = (60.7, -1178.7)      # first points of the mapped outlines
BEACH_AT = (98.7, -1166.7)
BASIN_AT = (53.3, -1192.7)
SPLASH_UV = [(-0.7, 16.6), (-0.8, 25.5), (-10.4, 25.6), (-18.9, 25.1), (-21.2, 24.5), (-27.2, 22.1), (-32.0, 21.2), (-37.0, 20.2),
             (-35.0, 17.8), (-25.0, 16.6)]
TAIL_UV = [(-37.0, 20.2), (-88.1, 19.5), (-87.9, 17.0), (-25.0, 16.4), (-25.0, 16.6), (-35.0, 17.8)]
PLAZA_UV = [(-0.7, 10.6), (37.5, 10.6), (37.5, 27.2), (-0.7, 27.2)]
GARDEN_UV = [(37.5, 16.0), (97.0, 16.0), (97.0, 27.4), (37.5, 27.4)]
QUAY_UV = [(36.0, 0.1), (97.0, 0.1), (97.0, 10.9), (36.0, 10.9)]
PROMENADE = [((1.7, 30.1), (107.1, 32.6)), ((-20.5, 29.1), (-83.5, 30.1))]   # each lane passes both (u, v)
LANES = [(220.4, -805.0), (227.1, -795.1)]                                   # first points
GONE = {"benches": [(18.2, 24.0), (23.4, 20.6), (14.2, 20.4)], "bins": [(8.0, 17.8)]}   # (u, v)
WALKS = [((-1.8, 3.2), (-89.1, 4.0), [(-6.0, 4.7), (-86.0, 4.7)]),           # first and last point, the points between (u, v)
         ((-103.5, -1.9), (-1.9, -2.1), [(-96.0, -0.6), (-6.0, -0.6)])]
TREES_GONE = [(225.1, -811.6), (210.2, -812.9)]
TREES_NEW = [[215.6, -825.6, 11.8, 3.4, 3.6, 0], [208.6, -835.6, 11.2, 3.3, 3.4, 0]]


def world(u, v):
    return (round(ORIGIN[0] + AXIS[0] * u - AXIS[1] * v, 2), round(ORIGIN[1] + AXIS[1] * u + AXIS[0] * v, 2))


def flat(ring):
    return [c for u, v in ring for c in world(u, v)]


def _first(item):
    return (item["p"][0], item["p"][1])


def _passes(item, at, near=1.5):
    p = item["p"]
    return any(math.dist((p[i], p[i + 1]), at) < near for i in range(0, len(p) - 1, 2))


def _promenade(out):
    ends = [(world(*a), world(*b)) for a, b in PROMENADE]
    return [r for r in out.get("roads", []) if r.get("k") == "living_street" and any(_passes(r, a) and _passes(r, b) for a, b in ends)]


def _lanes(out):
    return [r for r in out.get("roads", []) if r.get("k") == "living_street" and any(math.dist(_first(r), at) < NEAR for at in LANES)]


def _walks(out):
    """Each of WALKS with the footway that runs between its two ends."""
    found = []
    for first, last, between in WALKS:
        ends = (world(*first), world(*last))
        found += [(p, between) for p in out.get("paths", []) if math.dist(_first(p), ends[0]) < NEAR and math.dist(p["p"][-2:], ends[1]) < NEAR]
    return found


def _drop(flat_list, stride, spots, near=NEAR):
    """The flat list without the items at `spots`; returns it with the indexes that went."""
    keep, gone = [], []
    for i in range(0, len(flat_list), stride):
        if any(math.dist((flat_list[i], flat_list[i + 1]), at) < near for at in spots):
            gone.append(i // stride)
        else:
            keep.extend(flat_list[i:i + stride])
    return keep, gone


def _drop_trees(trees, crowns, spots):
    """The trees without those at `spots`, with their crown scales (changed in place) and the indexes that went."""
    kept, gone = _drop(trees, 6, spots)
    if crowns:
        crowns[:] = [c for i, c in enumerate(crowns) if i not in set(gone)]
    return kept, gone


def _is_place(surface, kinds, at):
    return surface.get("k") in kinds and math.dist(_first(surface), at) < NEAR


def apply(out):
    """Puts this pass's ground in (its old items out first); returns a one-line summary. A map
    without the place (a test fixture, a scratch bake of another corner) is left as it is."""
    promenade, lanes = _promenade(out), _lanes(out)
    if not promenade and not lanes:
        return "heli_reel_ground: the place is not in this map, nothing done"
    if len(promenade) != len(PROMENADE) or len(lanes) != len(LANES):
        raise ValueError(f"heli_reel_ground: {len(promenade)} of {len(PROMENADE)} promenade lanes and {len(lanes)} of {len(LANES)} garden lanes found")
    surfaces = out.setdefault("surfaces", [])
    at = next((i for i, s in enumerate(surfaces) if s.get(TAG)), len(surfaces))
    kept = [s for s in surfaces if not s.get(TAG) and not _is_place(s, ("playground",), SPLASH_AT)
            and not _is_place(s, ("playground",), BEACH_AT) and not _is_place(s, ("fountain",), BASIN_AT)]
    at = min(at, len(kept))
    own = [("paving", PLAZA_UV, PALE), ("paving", GARDEN_UV, BRICK), ("paving", QUAY_UV, BRICK), ("granite", TAIL_UV, PALE), ("granite", SPLASH_UV, WET)]
    surfaces[:] = kept[:at] + [{"k": k, "p": flat(ring), "tone": tone, TAG: 1} for k, ring, tone in own] + kept[at:]
    for r in promenade:
        r["tone"] = RED
    for r in lanes:
        r["tone"] = SETTS
    walks = _walks(out)
    if len(walks) != len(WALKS):
        raise ValueError(f"heli_reel_ground: {len(walks)} of {len(WALKS)} river walkways found")
    for path, between in walks:
        path["p"] = path["p"][:2] + flat(between) + path["p"][-2:]
    gone = 0
    for key, spots in GONE.items():
        out[key], went = _drop(out.get(key, []), 3, [world(*s) for s in spots])
        gone += len(went)
    trees, crowns = out.get("trees3d", []), out.get("trees3d_crown", [])
    new = [(t[0], t[1]) for t in TREES_NEW]
    trees, _ = _drop_trees(trees, crowns, TREES_GONE)
    # Its own trees go back to where they stood in the list: deska_ground also puts its trees last, and
    # two passes that each append can never both be a fixed point (tools/check_post_passes.py).
    trees, went = _drop_trees(trees, crowns, new)
    at = went[0] if went else len(trees) // 6
    trees[at * 6:at * 6] = [v for t in TREES_NEW for v in t]
    if crowns:
        crowns[at:at] = [100] * len(TREES_NEW)
    out["trees3d"], out["trees3d_crown"] = trees, crowns
    out[STAMP] = VERSION
    return f"{len(own)} surfaces, {len(promenade)} promenade lanes red, {len(lanes)} lanes in setts, {len(walks)} walkways on the steps, {gone} benches and bins out, {len(TREES_NEW)} trees in"


def check(out):
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    surfaces = out.get("surfaces", [])
    if sum(1 for s in surfaces if s.get(TAG)) != 5:
        return "one of the bank's five surfaces is missing or doubled"
    if any(_is_place(s, ("playground", "fountain"), at) for s in surfaces for at in (SPLASH_AT, BEACH_AT, BASIN_AT)):
        return "the coloured playground tiles or the stone basin are back on the bank"
    if any(r.get("tone") != RED for r in _promenade(out)) or any(r.get("tone") != SETTS for r in _lanes(out)):
        return "the promenade or the garden lane lost its paving's tone"
    if [p["p"][2:-2] for p, _ in _walks(out)] != [flat(between) for _, _, between in WALKS]:
        return "a footway of the river steps left its walkway"
    trees = out.get("trees3d", [])
    spots = {(round(trees[i], 1), round(trees[i + 1], 1)) for i in range(0, len(trees) - 5, 6)}
    if any((t[0], t[1]) not in spots for t in TREES_NEW):
        return "a tree of the garden row is missing"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("heli_reel_ground: " + (err or "OK"))
        return 1 if err else 0
    print("heli_reel_ground: " + apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
