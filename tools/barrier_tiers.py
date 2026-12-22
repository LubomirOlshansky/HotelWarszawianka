"""Bake opt-in fence answers from the finished map (TD-25, F03).

    python3 -I tools/barrier_tiers.py [MAP_DIR] [--force] [--dry] [--report=FILE] [--baseline=PR3_MAP]
    python3 -I tools/barrier_tiers.py [MAP_DIR] --check
    python3 -I tools/barrier_tiers.py --selftest

MAP_DIR defaults to game/map and must contain centrum.json and terrain.json.
Only the barrier_tiers stamp and changed line answers under fv2 are written.
The report includes raw map-only evidence, the terrain comparison and changes
relative to the current shipping gate plan. --check compares with a fresh plan.
"""
import argparse
from collections import Counter
import hashlib
import json
import math
import os
from pathlib import Path
import sys
import tempfile

TOOLS = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))

import barrier_gates as gates
import object_types as objects

ROOT = TOOLS.parent
KEY = "barrier_tiers"
VERSION = 2
RULE_VERSION = 1
TIER_RESPONSE = {"LOW": "S", "LIGHT": "S", "HEAVY": "H", "HAZARD": "H", "GHOST": "G"}
STYLES = {row["id"]: row for row in objects.PALETTE["types"] if "height" in row}
PKIN_FILE = ROOT / "game/data/pkin_grounds.json"
STRUCTURAL_HEIGHTS = {ty: objects.TYPES[ty][1] for ty in objects.SOFT_LOW_KEEP_TYPES}
EVIDENCE_KEYS = ("areas", "buildings", "decks", "fills", "guards", "islands", "paths",
                 "rails", "roads", "shore", "steps", "surfaces", "trams", "walls")


def fingerprint(d, terrain, overrides, hard_lines, exceptions, pkin):
    lines = [{k: v for k, v in line.items() if k not in ("fv2", "g", "ge")} for line in d["lines"]]
    evidence = {k: d.get(k) for k in EVIDENCE_KEYS}
    # The city bake hashes visual profiles. They never affect the candidate gameplay records.
    palette = dict(objects.PALETTE, looks=[{k: v for k, v in row.items() if k != "fv2_look"}
                                          for row in objects.PALETTE["looks"]])
    placed = objects.SITE_WALLS, objects.LOW_WALLS, objects.GARDEN_RINGS
    inputs = (lines, evidence, terrain, overrides, hard_lines, exceptions, palette,
              pkin, placed, RULE_VERSION, gates.VERSION, gates.lines_in(d))
    return hashlib.sha256(json.dumps(inputs, sort_keys=True, separators=(",", ":")).encode()).hexdigest()


def positive_first(*values):
    return next((h for h in values if type(h) in (int, float) and math.isfinite(h) and h > 0), 0.0)


def source_height(line):
    default = objects.TYPES.get(line.get("ty"), (None, 0.0))[1]
    return positive_first(line.get("h"), line.get("hs"), default)


def resolve(line, *, protected="", exception=None, placed_height=None):
    """Select the tier once using source dimensions, before any drawing clamps."""
    row = objects.LOOKS.get(line.get("ty"))
    if row is None:
        raise ValueError(f"unknown barrier type {line.get('ty')!r} at {line.get('p', [])[:2]}")
    tier = row["tier"]
    if tier == "GHOST":
        return "GHOST", "G", 0.0
    height = placed_height if placed_height is not None else source_height(line)
    if protected or tier == "HAZARD":
        return "HAZARD", "H", positive_first(line.get("bh"), STRUCTURAL_HEIGHTS.get(line["ty"]), height)
    if exception is not None:
        return exception["tier"], exception["sc"], height
    if height <= 0.25:
        return "LOW", "R", height
    if row.get("hard_kind") == line["k"] or (tier == "HEAVY" and "low_max" not in row):
        return "HEAVY", "H", height
    if height <= max(0.60, row.get("low_max", 0.0)):
        return "LOW", "S", height
    tier = row.get("above_low", tier)
    return tier, TIER_RESPONSE[tier], height


def exception_matches(lines, exceptions):
    """Require a unique line for each reasoned exception, even when a street ID is shared."""
    by_id = {}
    for i, line in enumerate(lines):
        if line.get("k") in objects.KINDS and len(line.get("p", [])) >= 4:
            sid = objects.stable_id(line["k"], line["p"])
            if sid in exceptions:
                by_id.setdefault(sid, []).append(i)
    matched = {}
    for sid, records in exceptions.items():
        if not isinstance(records, list) or not records:
            raise ValueError(f"fence exceptions for {sid} must be a list of records")
        for rec in records:
            if not isinstance(rec, dict):
                raise ValueError(f"invalid fence exception for {sid}")
            tier, sc = rec.get("tier"), rec.get("sc")
            if not isinstance(tier, str) or tier not in TIER_RESPONSE or not rec.get("reason") or (
                    TIER_RESPONSE[tier] != sc and (tier, sc) != ("LOW", "R")):
                raise ValueError(f"invalid fence exception for {sid}")
            hits = [i for i in by_id.get(sid, []) if "p" not in rec or rec["p"] == lines[i]["p"]]
            if len(hits) != 1 or hits[0] in matched:
                raise ValueError(f"fence exception for {sid} needs unique geometry")
            matched[hits[0]] = rec
    return matched


def site_style(line):
    """Match the builder's placed and omitted site lines by their first point."""
    if line["k"] in ("fence", "wall"):
        first = line["p"][:2]
        return next((style for pt, style in objects.SITE_WALLS if math.dist(pt, first) < 0.5), None)
    return None


def placed_style(line, override, site, islands, pkin, steps):
    """Gameplay dimensions of authored styles already selected by the builder."""
    style = override[1] if len(override) > 1 else ""
    if STYLES.get(style, {}).get("placed"):
        return style
    if site is not None:
        return site
    if STYLES.get(line.get("st"), {}).get("placed"):
        return line["st"]
    if line["ty"] == "stadium_fence":
        return "stadium_fence"
    if line["k"] != "wall":
        return None
    pts = objects.pairs(line["p"])
    first = pts[0]
    gx, gz, gw, gd = objects.GARDEN_RINGS
    if len(pts) >= 4 and gx <= first[0] < gx + gw and gz <= first[1] < gz + gd and math.dist(first, pts[-1]) <= 0.3:
        center = tuple(sum(axis) / (len(pts) - 1) for axis in zip(*pts[:-1]))
        if all(math.dist(center, pt) <= 6.0 for pt in pts):
            return "garden_ring"
    if any(math.dist(first, point) < 0.5 for point in objects.LOW_WALLS):
        return "low_wall"
    for poly in islands:
        xs, zs = zip(*poly)
        if min(xs) <= first[0] < max(xs) and min(zs) <= first[1] < max(zs):
            if sum(objects.inside(pt, poly) for pt in pts) * 5 >= len(pts) * 4:
                return "island_edge"
    center = tuple(sum(axis) / len(pts) for axis in zip(*pts))
    if pkin and objects.inside(center, pkin):
        x, z = zip(*pts)
        nearby = (pt for pt in steps if min(x) - 2.5 <= pt[0] <= max(x) + 2.5
                  and min(z) - 2.5 <= pt[1] <= max(z) + 2.5)
        if any(objects.seg_dist(pt, a, b) < 2.5 for pt in nearby for a, b in zip(pts, pts[1:])):
            return "balustrade"
        return "pkin_wall"
    return None


def hazard_patch(line, m, verdict, listed, site):
    hz = objects.hazard_reason(line, m)
    ty = line["ty"]
    keep = objects.soft_low_keep(line)
    reason = (hz or ("structural " + ty if ty in STRUCTURAL_HEIGHTS else None)
              or ("street HARD" if verdict == "HARD" else None)
              or ("hard_lines" if listed else None)
              or ("wander trap" if keep == "wander_trap" else None)
              or ("placed site rail" if site else None)
              or ("protected tram or stair rail" if line["sc"] == "H" and (
                  ty == "rail_tram" or line.get("st", "").startswith("balustrade")) else None))
    if not reason:
        return {}, None
    if hz and ty not in STRUCTURAL_HEIGHTS and line["sc"] != "H" and not (
            site or verdict or line.get("st") or ty == "stadium_fence"):
        if line["k"] == "fence":
            ty = objects.hazard_fence_type(m, "", ty, hz)
        elif ty == "low_wall" and hz == "drop":
            ty = "parapet_concrete"
    trial = {"ty": ty}
    if hz:
        trial["hz"] = hz
    if ty in STRUCTURAL_HEIGHTS and STRUCTURAL_HEIGHTS[ty] != source_height(line):
        trial["bh"] = STRUCTURAL_HEIGHTS[ty]
    return {k: v for k, v in trial.items() if line.get(k) != v}, reason


def plan(d, terrain, overrides, hard_lines, exceptions, pkin, review=None):
    evidence = objects.Evidence(d, objects.Terrain(terrain))
    map_only = objects.Evidence(d) if review is not None else None
    lines = d["lines"]
    projected = list(lines)
    matched = exception_matches(lines, exceptions)
    islands = [objects.pairs(row["p"]) for row in d.get("islands", []) if row.get("p")]
    steps = [pt for row in d.get("steps", []) for pt in objects.pairs(row["p"])]
    zone = objects.pairs(pkin.get("zone", []))
    patches = {}
    answers = {}
    for i, line in enumerate(lines):
        if line.get("k") not in objects.KINDS or len(line.get("p", [])) < 4:
            continue
        sid = objects.stable_id(line["k"], line["p"])
        override = overrides.get(sid) or [""]
        verdict = override[0]
        site = site_style(line)
        style = placed_style(line, override, site, islands, zone, steps)
        style_height = STYLES.get(style, {}).get("height")
        m = objects.measure(i, line, evidence)
        if verdict == "REMOVE" or site == "":
            patch, reason = {}, "site or street omission"
            tier, sc, height = "GHOST", "G", 0.0
        else:
            if line.get("ty") not in objects.LOOKS:
                raise ValueError(f"line {i}: unknown barrier type {line.get('ty')!r}")
            patch, reason = hazard_patch(line, m, verdict, sid in hard_lines, site)
            exception = matched.get(i)
            candidate = dict(line, **patch)
            # Placed geometry chooses its own construction and dimension. The output is
            # still encoded against the drawing row the runtime actually reads.
            style_type = objects.STYLE_TYPE.get(style)
            if style_type is not None and not reason:
                candidate["ty"] = style_type
            tier, sc, height = resolve(candidate, protected=reason, exception=exception, placed_height=style_height)
            reason = reason or (exception["reason"] if exception else "palette and source height")
            if style_height is not None and style_height != source_height(line):
                reason += f", placed {style} at {style_height:g} m"
        ty = patch.get("ty", line["ty"])
        row = objects.LOOKS[ty]
        for field, value, default in (("bt", tier, row["tier"]), ("sc", sc, row["sc"])):
            if value != default:
                patch[field] = value
        if patch:
            patches[i] = patch
        answers[i] = (tier, sc, height, reason)
        projected[i] = dict(line, **dict(patch, bt=tier, sc=sc))
        if map_only is not None and not line.get("hz"):
            raw = objects.hazard(objects.measure(i, line, map_only))
            measured = objects.hazard(m)
            if raw or measured:
                review[i] = (raw, measured, objects.hazard_reason(line, m), m["share"])

    shipping, _, _ = gates.plan(d)
    trial, counts, _ = gates.plan(dict(d, lines=projected))
    for i in sorted(shipping.keys() | trial.keys()):
        for key in ("g", "ge"):
            before = shipping.get(i, {}).get(key, [])
            after = trial.get(i, {}).get(key, [])
            if before != after:
                patches.setdefault(i, {})[key] = after
    return patches, answers, shipping, counts


def apply(d, map_dir, force=False, report=None, baseline=None):
    """Replace the candidate answers as a unit and leave the canonical lines intact.

    Without terrain.json (CI's quick shards carry only centrum.json) an already stamped map is
    left as it is: the candidates need the drop test, and dropping them would drift the map.
    An unstamped map without terrain is an error, so a bake can never skip the audit silently."""
    terrain_path = Path(map_dir) / "terrain.json"
    if not terrain_path.exists():
        stamp = d.get(KEY) or {}
        if (stamp.get("v") == VERSION and stamp.get("rules") == RULE_VERSION
                and not force and report is None):
            return "kept the stamped audit (%d lines; no terrain.json to re-check)" % stamp["lines"]
        raise FileNotFoundError("barrier_tiers needs %s for an unstamped map" % terrain_path)
    terrain = json.loads(terrain_path.read_text(encoding="utf-8"))
    road_objects = json.loads((ROOT / "game/data/road_objects.json").read_text(encoding="utf-8"))
    overrides, hard_lines = road_objects.get("items", {}), road_objects.get("hard_lines", {})
    exceptions = road_objects.get("fence_v2", {})
    stamp = d.get(KEY) or {}
    pkin = json.loads(PKIN_FILE.read_text(encoding="utf-8"))
    digest = fingerprint(d, terrain, overrides, hard_lines, exceptions, pkin)
    if (stamp.get("v") == VERSION and stamp.get("rules") == RULE_VERSION and stamp.get("in") == digest
            and not force and report is None):
        return "already audited (%d lines)" % stamp["lines"]
    review = {} if report is not None else None
    patches, answers, shipping, counts = plan(d, terrain, overrides, hard_lines, exceptions, pkin, review)
    if report is not None:
        write_report(Path(report), d["lines"], patches, answers, shipping, review, baseline)
    for i, line in enumerate(d["lines"]):
        if i in patches:
            line["fv2"] = patches[i]
        else:
            line.pop("fv2", None)
    d[KEY] = {"v": VERSION, "rules": RULE_VERSION, "in": digest, "lines": len(patches), "gates": counts}
    return "%d lines with candidate changes, %s" % (len(patches), gates.summary(counts))


def write_report(path, lines, patches, answers, shipping, review, baseline):
    totals = Counter()
    metres = Counter()
    transitions = Counter()
    class_transitions = Counter()
    details = []
    for i, (tier, sc, height, reason) in answers.items():
        line = lines[i]
        patch = patches.get(i, {})
        previous = (baseline[i] if baseline is not None else line).get("fv2", {})
        old_tier = previous.get("bt", objects.LOOKS[previous.get("ty", line["ty"])]["tier"])
        transitions[old_tier, tier] += 1
        class_transitions[line["sc"], sc] += 1
        totals[tier, sc] += 1
        old_gates = shipping.get(i, {})
        new_gates = {k: patch.get(k, old_gates.get(k, [])) for k in ("g", "ge")}
        length = objects.length(objects.pairs(line["p"]))
        effective = max(0.0, length - sum(gap[1] for gap in new_gates["g"])) if sc != "G" else 0.0
        metres[tier, sc] += effective
        if patch != previous or sc != line["sc"] or "placed " in reason:
            fields = (i, reason, line["ty"], patch.get("ty", line["ty"]), old_tier, tier,
                      line["sc"], sc, source_height(line), height, old_gates.get("g", []),
                      old_gates.get("ge", []), new_gates["g"], new_gates["ge"], effective)
            details.append("| %d | %s | %s → %s | %s → %s | %s → %s | %.2f → %.2f | %s / %s | %s / %s | %.2f |" % fields)
    baseline_label = "PR3" if baseline is not None else "the input map"
    out = ["# Fence tiers PR4", "",
           f"The tier baseline uses the explicit hazard candidates in {baseline_label} and the palette tier of each other source row. "
           "The class baseline is shipping PR3. Metres are source lengths after generated gap widths and baked "
           "omissions. The builder applies landmark rings, placed geometry, stair cuts and sector clipping.", "",
           "## Effective candidate metres", "",
           "| Tier | Class | Lines | Metres |", "|---|---|---:|---:|"]
    out += ["| %s | %s | %d | %.2f |" % (*key, totals[key], metres[key]) for key in sorted(totals)]
    for title, changes in (("Tier", transitions), ("Class", class_transitions)):
        out += ["", f"## {title} transitions", "", "| Before | After | Lines |", "|---|---|---:|"]
        out += ["| %s | %s | %d |" % (*key, count) for key, count in sorted(changes.items())]
    out += ["", "## Changed lines and placed heights", "",
            "Indices are zero-based. An empty gap or end array clears the corresponding generated openings.", "",
            "| Line | Reason | Type | Tier | Class | Height (m) | Old g / ge | Candidate g / ge | Metres |",
            "|---:|---|---|---|---|---|---|---|---:|", *details]
    raw = sum(bool(entry[0]) for entry in review.values())
    extra = sum(bool(entry[1]) and not entry[0] for entry in review.values())
    out += ["", "## Evidence", "",
            f"{raw} raw map-only matches and {extra} additional matches with the terrain grid, among lines "
            "without a recorded hazard. Raw water includes smaller shores. Gameplay protection uses the "
            "large-water share and preserves recorded reasons."]
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(out) + "\n", encoding="utf-8")


def selftest():
    cases = [
        ("kerb", "fence_plain", {"h": 0.25}, "", ("LOW", "R", 0.25)),
        ("low fence", "fence_plain", {"h": 0.26}, "", ("LOW", "S", 0.26)),
        ("ordinary threshold", "fence_plain", {"h": 0.60}, "", ("LOW", "S", 0.60)),
        ("ordinary above threshold", "fence_plain", {"h": 0.61}, "", ("LIGHT", "S", 0.61)),
        ("low masonry", "wall_precast", {"h": 0.80}, "", ("LOW", "S", 0.80)),
        ("heavy masonry", "wall_precast", {"h": 0.81}, "", ("HEAVY", "H", 0.81)),
        ("clipped hedge", "hedge_low", {"h": 0.80}, "", ("LOW", "S", 0.80)),
        ("taller hedge", "hedge_low", {"h": 0.81}, "", ("LIGHT", "S", 0.81)),
        ("chain limit", "chain_posts", {"h": 1.0}, "", ("LOW", "S", 1.0)),
        ("above chain limit", "chain_posts", {"h": 1.01}, "", ("LIGHT", "S", 1.01)),
        ("explicit height", "low_wall", {"h": 0.26, "hs": 0.9}, "", ("LOW", "S", 0.26)),
        ("estimated height", "low_wall", {"h": 0, "hs": 0.9}, "", ("HEAVY", "H", 0.9)),
        ("tall net", "ball_net", {"h": 6.2}, "", ("LIGHT", "S", 6.2)),
        ("timber wall", "wood", {"k": "wall", "h": 0.60}, "", ("HEAVY", "H", 0.60)),
        ("fixed screen", "glass_screen", {"h": 0.60}, "", ("HEAVY", "H", 0.60)),
        ("protected hedge", "hedge_low", {"h": 0.25}, "drop", ("HAZARD", "H", 0.25)),
        ("placed height", "fence_plain", {"h": 0.25}, "", ("LIGHT", "S", 1.15)),
        ("structural height", "guard_rail", {"h": 6.2}, "deck", ("HAZARD", "H", 0.75)),
        ("omitted", "site", {}, "drop", ("GHOST", "G", 0.0)),
    ]
    for name, ty, fields, protection, expected in cases:
        line = dict({"ty": ty, "k": "fence"}, **fields)
        got = resolve(line, protected=protection, placed_height=1.15 if name == "placed height" else None)
        if got != expected:
            raise ValueError(f"{name}: {got}, expected {expected}")
    hedge = {"ty": "hedge_low", "k": "hedge", "h": 0.8}
    exception = {"tier": "LOW", "sc": "R", "reason": "test exception"}
    if resolve(hedge, exception=exception) != ("LOW", "R", 0.8):
        raise ValueError("approved exception did not take precedence")
    if resolve(hedge, protected="drop", exception=exception) != ("HAZARD", "H", 0.8):
        raise ValueError("a yielding exception overrode protection")
    try:
        resolve(dict(hedge, ty="unrecognised"))
    except ValueError:
        pass
    else:
        raise ValueError("unknown construction was accepted")
    print(f"{KEY}: OK ({len(cases) + 3} tier cases)")
    return 0


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("map_dir", type=Path, nargs="?", default=ROOT / "game/map")
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--dry", action="store_true")
    parser.add_argument("--report")
    parser.add_argument("--baseline", type=Path, help="map with the previous candidate tiers for the report")
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--selftest", action="store_true")
    args = parser.parse_args(argv)
    if args.selftest:
        return selftest()
    path = args.map_dir / "centrum.json"
    try:
        with path.open(encoding="utf-8") as f:
            d = json.load(f)
        before = d.get(KEY), [line.get("fv2") for line in d["lines"]]
        baseline = None
        if args.baseline is not None:
            baseline = json.loads(args.baseline.read_text(encoding="utf-8"))["lines"]
            if len(baseline) != len(d["lines"]) or any(
                    {k: v for k, v in old.items() if k != "fv2"} != {k: v for k, v in new.items() if k != "fv2"}
                    for old, new in zip(baseline, d["lines"])):
                raise ValueError("report baseline must contain the same canonical lines in order")
        msg = apply(d, args.map_dir, force=args.force or args.check, report=args.report, baseline=baseline)
    except (OSError, ValueError) as exc:
        parser.exit(1, f"{KEY}: {exc}\n")
    print(KEY + ": " + msg)
    changed = before != (d[KEY], [line.get("fv2") for line in d["lines"]])
    if args.check and changed:
        print(KEY + ": FAIL (stale stamp or candidate answers)")
        return 1
    if changed and not (args.dry or args.check):
        with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent, delete=False) as f:
            tmp = Path(f.name)
            try:
                json.dump(d, f, ensure_ascii=False, separators=(",", ":"))
                f.close()
                tmp.chmod(path.stat().st_mode & 0o777)
                os.replace(tmp, path)
            finally:
                tmp.unlink(missing_ok=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
