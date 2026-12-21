"""Audit hazard candidates from the finished map (TD-25).

    python3 -I tools/barrier_tiers.py [MAP_DIR] [--force] [--dry] [--report=FILE]
    python3 -I tools/barrier_tiers.py [MAP_DIR] --check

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
VERSION = 1
STRUCTURAL_HEIGHTS = {ty: objects.TYPES[ty][1] for ty in objects.SOFT_LOW_KEEP_TYPES}
EVIDENCE_KEYS = ("areas", "buildings", "decks", "fills", "guards", "islands", "paths",
                 "rails", "roads", "shore", "steps", "surfaces", "trams", "walls")


def fingerprint(d, terrain, overrides, hard_lines):
    lines = [{k: v for k, v in line.items() if k not in ("fv2", "g", "ge")} for line in d["lines"]]
    evidence = {k: d.get(k) for k in EVIDENCE_KEYS}
    placed = objects.SITE_WALLS, objects.LOW_WALLS, objects.GARDEN_RINGS
    inputs = (lines, evidence, terrain, overrides, hard_lines, placed, gates.VERSION, gates.lines_in(d))
    return hashlib.sha256(json.dumps(inputs, sort_keys=True, separators=(",", ":")).encode()).hexdigest()


def source_height(line):
    for h in (line.get("bh"), line.get("h"), line.get("hs"), objects.TYPES.get(line.get("ty"), (None, 0))[1]):
        if isinstance(h, (int, float)) and math.isfinite(h) and h > 0:
            return h
    return None


def site_style(line):
    """Match the builder's placed and omitted site lines by their first point."""
    if line["k"] in ("fence", "wall"):
        first = line["p"][:2]
        return next((style for pt, style in objects.SITE_WALLS if math.dist(pt, first) < 0.5), None)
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
    trial = {"sc": "H", "bt": "HAZARD", "ty": ty}
    if hz:
        trial["hz"] = hz
    if ty in STRUCTURAL_HEIGHTS and STRUCTURAL_HEIGHTS[ty] != source_height(line):
        trial["bh"] = STRUCTURAL_HEIGHTS[ty]
    return {k: v for k, v in trial.items() if line.get(k) != v}, reason


def plan(d, terrain, overrides, hard_lines, review=None):
    evidence = objects.Evidence(d, objects.Terrain(terrain))
    map_only = objects.Evidence(d) if review is not None else None
    lines = d["lines"]
    projected = list(lines)
    patches = {}
    reasons = {}
    for i, line in enumerate(lines):
        if (line.get("k") not in objects.KINDS or line.get("sc") not in ("H", "S", "R")
                or line.get("ty") not in objects.TYPES or len(line.get("p", [])) < 4):
            continue
        sid = objects.stable_id(line["k"], line["p"])
        verdict = (overrides.get(sid) or [""])[0]
        site = site_style(line)
        m = objects.measure(i, line, evidence)
        if verdict == "REMOVE" or site == "":
            projected[i] = dict(line, sc="G")
            reasons[i] = "site or street omission"
        else:
            patch, reason = hazard_patch(line, m, verdict, sid in hard_lines, site)
            if reason:
                reasons[i] = reason
            if patch:
                patches[i] = patch
                projected[i] = dict(line, **patch)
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
                reasons.setdefault(i, "paired opening replanned")
    return patches, reasons, shipping, counts


def apply(d, map_dir, force=False, report=None):
    """Replace the candidate answers as a unit and leave the canonical lines intact.

    Without terrain.json (CI's quick shards carry only centrum.json) an already stamped map is
    left as it is: the candidates need the drop test, and dropping them would drift the map.
    An unstamped map without terrain is an error, so a bake can never skip the audit silently."""
    terrain_path = Path(map_dir) / "terrain.json"
    if not terrain_path.exists():
        stamp = d.get(KEY) or {}
        if stamp.get("v") == VERSION and not force and report is None:
            return "kept the stamped audit (%d lines; no terrain.json to re-check)" % stamp["lines"]
        raise FileNotFoundError("barrier_tiers needs %s for an unstamped map" % terrain_path)
    terrain = json.loads(terrain_path.read_text(encoding="utf-8"))
    road_objects = json.loads((ROOT / "game/data/road_objects.json").read_text(encoding="utf-8"))
    overrides, hard_lines = road_objects.get("items", {}), road_objects.get("hard_lines", {})
    stamp = d.get(KEY) or {}
    digest = fingerprint(d, terrain, overrides, hard_lines)
    if stamp.get("v") == VERSION and stamp.get("in") == digest and not force and report is None:
        return "already audited (%d lines)" % stamp["lines"]
    review = {} if report is not None else None
    patches, reasons, shipping, counts = plan(d, terrain, overrides, hard_lines, review)
    for i, line in enumerate(d["lines"]):
        if i in patches:
            line["fv2"] = patches[i]
        else:
            line.pop("fv2", None)
    d[KEY] = {"v": VERSION, "in": digest, "lines": len(patches), "gates": counts}
    if report is not None:
        write_report(Path(report), d["lines"], patches, reasons, shipping, review)
    return "%d lines with candidate changes, %s" % (len(patches), gates.summary(counts))


def write_report(path, lines, patches, reasons, shipping, review):
    raw_counts = Counter((lines[i]["k"], lines[i]["sc"]) for i, (raw, _, _, _) in review.items() if raw)
    terrain_counts = Counter((lines[i]["k"], lines[i]["sc"])
                             for i, (raw, measured, _, _) in review.items() if measured and not raw)
    out = ["# Fence hazards PR3", "",
           "Indices are zero-based in `centrum.json`. Heights and lengths are in metres.",
           "`g` lists [start, width, leaf]. `ge` lists [start post, end post]. Empty arrays clear generated gates.",
           "Existing openings between line ends remain physically open when their generated posts are removed.", "",
           "## Changed candidate lines", "",
           "| Line | Reason | Type | Class | Height | Old g / ge | Candidate g / ge | Length |",
           "|---:|---|---|---|---|---|---|---:|"]
    for i, patch in sorted(patches.items()):
        line = lines[i]
        candidate = dict(line, **patch)
        old_gates = shipping.get(i, {})
        new_gates = {k: patch.get(k, old_gates.get(k, [])) for k in ("g", "ge")}
        fields = (i, reasons[i], line["ty"], candidate["ty"], line["sc"], candidate["sc"],
                  source_height(line), source_height(candidate), old_gates.get("g", []), old_gates.get("ge", []),
                  new_gates["g"], new_gates["ge"], objects.length(objects.pairs(line["p"])))
        out.append("| %d | %s | %s → %s | %s → %s | %s → %s | %s / %s | %s / %s | %.2f |" % fields)
    out += ["", "## Evidence review", "",
            "Raw map-only candidates without a recorded hazard by kind and class", ""]
    out += ["- %s %s, %d" % (*group, count) for group, count in sorted(raw_counts.items())]
    out += ["", "Raw additions when the terrain grid is included", ""]
    out += ["- %s %s, %d" % (*group, count) for group, count in sorted(terrain_counts.items())]
    out += ["", "Shares use the existing sample distances. Large-water evidence excludes pond and fountain shores.",
            "Measured reasons are offline candidates for the access and level checks in the city.", "",
            "| Line | Type | Class | Map only | With terrain | Measured reason used | Shares (deck / railway / water / drop / large water) |",
            "|---:|---|---|---|---|---|---|"]
    for i, (raw, measured, confirmed, shares) in sorted(review.items()):
        values = [shares.get("hz_" + k, 0) for k in ("deck", "railway", "water", "drop", "water_large")]
        out.append("| %d | %s | %s | %s | %s | %s | %s |" % (
            i, lines[i]["ty"], lines[i]["sc"], raw or "–", measured or "–", confirmed or "–",
            " / ".join("%.2f" % s for s in values)))
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(out) + "\n", encoding="utf-8")


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("map_dir", type=Path, nargs="?", default=ROOT / "game/map")
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--dry", action="store_true")
    parser.add_argument("--report")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args(argv)
    path = args.map_dir / "centrum.json"
    try:
        with path.open(encoding="utf-8") as f:
            d = json.load(f)
        before = d.get(KEY), [line.get("fv2") for line in d["lines"]]
        msg = apply(d, args.map_dir, force=args.force or args.check, report=args.report)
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
