#!/usr/bin/env python3
"""Picks the CI tier of a change from the paths it touches, and the verify steps that tier runs.

Usage:
    python3 -I tools/ci_tier.py PATH...          print the tier and its steps for these paths
    git diff --name-only A B | python3 -I tools/ci_tier.py --stdin [--github-output]
    python3 -I tools/ci_tier.py --full [--github-output]   the full set (pushes to main)
    python3 -I tools/ci_tier.py --nightly [--github-output]   the `local` group in shards (nightly.yml)
    python3 -I tools/ci_tier.py --check          tools/ci_steps.txt is sorted and lists every verify.sh step
    python3 -I tools/ci_tier.py --selftest       the path rules on known examples

Why: every pull request used to run the whole set (46-61 min), so eight new ride stories waited
for the road, ground and water checks they cannot break. The definition of done already has a
light and a full size (docs/WORKFLOW.md); this makes CI follow it. A change takes the highest
tier any of its paths asks for, and a path no rule knows is `full`, so a new folder is never
under-checked. Pushes to main always run the full set: that run is the net under the tiers.

    docs       text, the site, the wiki, agent files: the Python checks in the tier job only
    content    game data, dialogue, audio and art that the city build doesn't read: quick
    code       gameplay scripts and check scripts: quick + the prebuilt city (smoke, smokelong)
    landmarks  landmark, model, sign and prop code and their data: code + the landmark check
    full       map data, bakes, the map builder, streaming, shaders, CI itself, anything unknown

--github-output appends tier, quick, quick_steps, quick_matrix, map and matrix to $GITHUB_OUTPUT
(.github/workflows/verify.yml reads them). With --nightly it appends only matrix: the `local`
group's steps in NIGHTLY_SHARDS shards balanced by NIGHTLY_MINUTES (.github/workflows/nightly.yml).
"""
from __future__ import annotations

import fnmatch
import json
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TIERS = ["docs", "content", "code", "landmarks", "full"]

# Text and pictures under docs/ are docs; a JSON there (docs/roads/*.json feeds the road design
# bake) is not, and falls through to `full`.
DOC_SUFFIXES = (".md", ".txt", ".png", ".jpg", ".jpeg", ".webp", ".gif", ".svg")
TOP_DOCS = ["*.md", "LICENSE*", ".gitignore", ".gitattributes"]  # in the repo's root only
DOCS = [
    "site/*", "wiki/*", ".claude/*",
    # The page builders: the site and wiki workflows run them.
    "tools/site_build.py", "tools/wiki_build.py",
    "tools/status_page.py", "tools/changelog.py", "tools/pr_lists.py", "tools/shot_sheet.py",
]
# game/data files no city-building script reads (checked 2026-11-12 with grep over game/scripts).
CONTENT_DATA = [
    "bar_crawl", "boat_race", "brand_denylist", "cassettes", "dialogue", "districts", "eggs", "kadr",
    "palace_lights", "places", "police_guards", "police_traps", "race_bench", "race_cuts", "radio",
    "shisha", "syrenki", "taxi_stories", "then_cards",
]
CONTENT = ["game/dialogue/*", "game/audio/*", "game/art/*", "game/icon.png"] + [
    "game/data/%s.json" % name for name in CONTENT_DATA
]
# Objects built in code and the data they read: they change the city's meshes and colliders,
# not the roads or the ground.
LANDMARK_SCRIPTS = [
    "landmarks", "facade_kit", "models", "props", "storefronts", "neon_signs", "monuments", "small_buildings",
    "powisle_houses", "roof_dress", "tenement_trim", "osm_roofs", "old_town_roofs", "tarasy_screen",
    "spire_motion", "skwer_zlota", "plac_pieciu_rogow", "ratusz_hub", "rail_yard", "park_props_life",
    "park_props_play", "park_props_water", "patelnia", "places", "place", "first_scene", "tamka",
]
LANDMARKS = ["game/scripts/%s.gd" % name for name in LANDMARK_SCRIPTS] + [
    "game/scripts/landmarks/*.gd",  # TD-10: landmarks.gd's area files
    "game/data/courts.json", "game/data/eastern_wall_shops.json", "game/data/monuments.json",
    "game/data/photo_fronts.json", "game/data/small_buildings.json", "game/data/street_blocks/*",
]
# The map builder, the lane graph, streaming and what else shapes roads, ground or sectors.
MAP_SCRIPTS = [
    "map_builder", "lane_graph", "chunked_surface", "sector_streamer", "sector_proxies", "index_pack",
    "instance_buffers", "street_details", "park_details", "map_edge", "edge_roadworks",
    "centralny_ramp", "rail_cut", "tunnel_xray", "load_yield", "city_maps", "city_barriers",
]
FULL = ["game/scripts/%s.gd" % name for name in MAP_SCRIPTS] + [
    "game/shaders/*", "game/map/*", "game/tools/bake_city.gd", "tools/*", ".github/*",
]
CODE = [
    "game/scripts/*", "game/tools/*", "game/addons/*", "game/project.godot", "game/main.tscn",
    "game/export_presets.cfg",
]

# The shards of the full set: (name, groups from tools/ci_steps.txt). Each pays the map setup
# (6-12 min on a cache miss, seconds on a hit). Measured on the first run (2026-11-12, #665):
# smoke 11 min, roads 19, ground 26, landmarks 12, runs 22; a slow runner adds up to 45 %. Smoke
# with roads was the long shard (42 min with its setup), so smoke went with landmarks and water.
# Later that day (main, cache hit) that shard was the long one at 34 min beside roads at 15, so
# `water` (12 min) moved to the roads group; `firstlife` joined runs; `tunnelcut`,
# `roadworks-prebuilt`, `oldtowndrive` and `railsignals` (under a minute together) joined smoke:
# they read the sector split or the terrain, which the quick job doesn't have.
# 2026-11-21 (#980, the Jarmark market): every runtime-city build got slower and the roads shard's
# runtime steps grew 1.5 to 1.9 times on that run (drive 511 -> 873 s, stuckspots 292 -> 560 s,
# water 575 s -> stopped at the 900 s step limit; 41 min of checks after a 15 min setup), so
# `water` got a shard of its own and the map job's step limit went to 1500 s (verify.yml).
# 2026-11-29: the smoke and landmarks shard hit the 90 min job limit (#1211: a 15 min setup, then
# 72 min of checks: smoke 55.5, landmarks 15.5; #1213 was killed). Smoke's three long steps
# (`finite` 15 min, `lanedrive` 9, `drift-quest` 7) are the group `smokelong`, and smoke, smokelong
# and landmarks are a shard each; the map setup is one job before the shards (verify.yml
# `map-setup`), so a shard is its checks plus a cache restore: about 25, 31 and 16 min.
# 2026-12-01 (thread "Speed up CI"): the full run took 44-51 min, set by two jobs that ran their
# steps one after another: `runs` (6 runtime-city runs of ~7 min, 43 min) and `quick` (174 checks,
# 28-34 min, `meshq` 8 of them). A shard now has a part count: its steps go to that many jobs,
# longest first, each to the job with the fewest seconds so far (STEP_SECONDS, measured on main's
# run 46497669304 on 2026-11-30; a step not listed counts DEFAULT_STEP_SECONDS). Each extra job
# costs about 1-2 runner minutes of setup and the checks' longest job is about 16 min.
SMOKE_SHARDS = [
    ("smoke", ["smoke"], 2),
    ("smoke long", ["smokelong"], 2),
]
FULL_SHARDS = SMOKE_SHARDS + [
    ("landmarks", ["landmarks"], 2),
    ("roads and drive", ["roads"], 2),
    ("water", ["water"], 1),
    ("drape and ground", ["ground"], 2),
    ("runs", ["runs"], 3),
]
LANDMARK_SHARDS = SMOKE_SHARDS + [("landmarks", ["landmarks"], 2)]
# The quick group's jobs.
QUICK_PARTS = 3
DEFAULT_STEP_SECONDS = 5
STEP_SECONDS: dict[str, int] = {
    # quick (15 s and over)
    "architecture": 24, "barrierlook": 51, "boatrace": 30, "callcards": 49, "chairrace": 150, "devflags": 25,
    "drift": 77, "drift-event": 22, "edge": 16, "fans": 15, "hud": 27, "jobplay": 54, "meshq": 471,
    "packs": 17, "padel": 83, "placescripts": 108, "postpasses": 19, "racebench": 88, "raceline": 24,
    "raceplanner": 18, "rivals": 25, "sites": 39, "tapczan": 15, "turntable": 15,
    # the map groups split in parts
    "finite": 929, "lanedrive": 528, "drift-quest": 436,
    "landmarks": 940, "aviation": 514,
    "drive": 750, "stuckspots": 467, "courts": 56, "lod2": 40, "roads": 19, "centralnataxis": 20,
    "chairs-run": 454, "drift-run": 426, "ram": 421, "teleport": 417, "plain": 417, "firstlife": 394,
    # smoke (split since #1257's run: 27 min on a slow runner) and the groups in one job
    "water": 668, "drape": 447, "ground": 520, "barrierpaths": 86, "colliders": 100, "drivelog": 78,
    "panelstates": 104, "softthings": 112, "solids": 160, "water-prebuilt": 74,
    "oldtowndrive": 40, "streamquit": 35, "walk": 200, "cityzfight": 110, "railnet": 75,
}


def split(names: list[str], parts: int) -> list[list[str]]:
    """`names` in `parts` lists of about equal seconds (longest first to the lightest list), each
    in the given order; an empty list is dropped."""
    secs = {n: STEP_SECONDS.get(n, DEFAULT_STEP_SECONDS) for n in names}
    bins: list[tuple[int, list[str]]] = [(0, []) for _ in range(max(1, min(parts, len(names))))]
    for n in sorted(names, key=lambda s: (-secs[s], s)):
        i = min(range(len(bins)), key=lambda k: (bins[k][0], k))
        bins[i] = (bins[i][0] + secs[n], bins[i][1] + [n])
    order = {n: i for i, n in enumerate(names)}
    return [sorted(b, key=order.get) for _t, b in bins if b]


def expand(shards: list[tuple[str, list[str], int]], groups: dict[str, list[str]]) -> list[tuple[str, list[str]]]:
    """(name, groups, parts) rows as (job name, steps) rows: "runs 1/3", "runs 2/3", ..."""
    out = []
    for name, gs, parts in shards:
        pieces = split([s for g in gs for s in groups.get(g, [])], parts)
        for i, piece in enumerate(pieces):
            out.append((name if len(pieces) == 1 else "%s %d/%d" % (name, i + 1, len(pieces)), piece))
    return out


def matches(path: str, patterns: list[str]) -> bool:
    """fnmatch, where `*` also crosses `/` (so "site/*" is everything under site/)."""
    return any(fnmatch.fnmatchcase(path, p) for p in patterns)


def tier_of(path: str) -> str:
    """The tier one changed path asks for."""
    path = path.strip().lstrip("./")
    # Godot's sidecar files follow the file they belong to.
    for suffix in (".uid", ".import"):
        if path.endswith(suffix):
            path = path[: -len(suffix)]
    if matches(path, DOCS) or ("/" not in path and matches(path, TOP_DOCS)):
        return "docs"
    if path.startswith("docs/") and path.endswith(DOC_SUFFIXES):
        return "docs"
    if matches(path, CONTENT):
        return "content"
    if matches(path, LANDMARKS):
        return "landmarks"
    if matches(path, FULL):
        return "full"
    if matches(path, CODE):
        return "code"
    return "full"


def tier_for(paths: list[str]) -> str:
    """The highest tier among the paths; no paths at all is `full` (nothing to go by)."""
    paths = [p for p in paths if p.strip()]
    if not paths:
        return "full"
    return max((tier_of(p) for p in paths), key=TIERS.index)


# A step CI never runs (the Mac's tools/verify.sh does): the long autopilot runs and the soaks.
LOCAL = "local"


def step_lines() -> list[tuple[str, str, str]]:
    """tools/ci_steps.txt as (step, group, flag) in the file's order; flag is "" or "slow"."""
    out = []
    for line in (ROOT / "tools" / "ci_steps.txt").read_text(encoding="utf-8").splitlines():
        if not line.strip() or line.startswith("#"):
            continue
        parts = line.split()
        if len(parts) not in (2, 3) or (len(parts) == 3 and parts[2] != "slow"):
            raise ValueError("not 'step group' or 'step group slow': %r" % line)
        out.append((parts[0], parts[1], parts[2] if len(parts) == 3 else ""))
    return out


def steps() -> dict[str, list[str]]:
    """The steps CI runs: group -> its steps, in the file's order (the `local` group left out)."""
    groups: dict[str, list[str]] = {}
    for name, group, _flag in step_lines():
        if group != LOCAL:
            groups.setdefault(group, []).append(name)
    return groups


def verify_cases() -> list[str]:
    """The steps tools/verify.sh has a case for (its `case $s in` block), without `ios`."""
    text = (ROOT / "tools" / "verify.sh").read_text(encoding="utf-8")
    block = text[text.index("\tcase $s in\n"):]
    return [n for n in re.findall(r"^\t\t([a-z0-9][a-z0-9-]*)\)", block, re.M) if n != "ios"]


def plan(tier: str) -> dict:
    """What the verify workflow runs for a tier."""
    groups = steps()
    shards: list[tuple[str, list[str]]] = []
    if tier == "code":
        shards = expand(SMOKE_SHARDS, groups)
    elif tier == "landmarks":
        shards = expand(LANDMARK_SHARDS, groups)
    elif tier == "full":
        shards = expand(FULL_SHARDS, groups)
    quick = tier != "docs"
    quick_rows = expand([("quick", ["quick"], QUICK_PARTS)], groups) if quick else []
    return {
        "tier": tier,
        "quick": quick,
        "quick_steps": ",".join(groups["quick"]) if quick else "",
        # Never empty: an empty matrix is an error even on a skipped job.
        "quick_matrix": {"include": [{"part": n, "steps": ",".join(s)} for n, s in quick_rows] or [{"part": "none", "steps": ""}]},
        "map": bool(shards),
        "matrix": {"include": [{"part": n, "steps": ",".join(s)} for n, s in shards] or [{"part": "none", "steps": ""}]},
    }


# The nightly run (.github/workflows/nightly.yml, audit PR-G, 2026-11-30): the `local` group on a
# Linux runner every night, so a long autopilot run or soak that breaks is seen the next morning and
# not at the next build gate on the Mac. The steps go to NIGHTLY_SHARDS jobs, longest first, each to
# the shard with the fewest minutes so far (a new local step with no measured time counts
# NIGHTLY_DEFAULT_MINUTES). The minutes are one step's wall time on a CI runner, map setup excluded;
# re-measure from a nightly summary when a shard nears nightly.yml's job limit.
NIGHTLY_SHARDS = 4
NIGHTLY_DEFAULT_MINUTES = 15
# Measured on the first nightly (PR #1246's proof run, 2026-11-30, ubuntu-latest, one step's row time).
NIGHTLY_MINUTES: dict[str, float] = {
    "beach": 9, "calls-soak": 12, "classic": 5, "coffee": 8, "crawl-run": 7, "decks-run": 6, "first10-run": 13,
    "heli": 9, "kebab": 7, "lanedrive-grounded": 6, "life-soak": 7, "police-runs": 8, "police-soak": 10,
    "race": 9, "rain": 5, "ride": 8, "ride-police": 1, "sectororder": 17, "shisha-run": 14, "splash": 9,
    "tajny-run": 7, "tapczan-run": 6, "tour-run": 8, "trzy-mosty": 7,
}
# Rows of the nightly known to be red on main, each with the fix thread that owns it: the summary
# marks them "known red" and they still fail the night. Remove the line with the fix.
NIGHTLY_KNOWN_RED: dict[str, str] = {
    "run: first10-run": "the first race never starts (\"race could not be made in 15 tries\"); fix thread "
                        "\"Fix the first race starting too late\" (cmsg_01Wpeh8EWgTuMb2pLZqwgbx2GdubHVmuveckS5ifmywav9)",
    "sectororder": "sectors 0_-3, 0_-2, 3_-2 differ by build order; fix thread "
                   "\"Make sector builds order-independent\" (cmsg_01Wpeh8EWgTuMb2pLZqwgbx2CqBCBK4hVX1SHUSx8WG4d8)",
}
# Local steps the nightly leaves to the Mac, each with its reason (the summary lists them).
NIGHTLY_SKIP: dict[str, str] = {
    # The proof run stopped it at the 60 min step limit: its pixels at the phone's 2868 x 1320 and
    # its soak and passes, judged on frame times, run on Mesa's software Vulkan there, where the
    # times say nothing about the phone.
    "streaming": "frame-time budgets and phone-size pixels; over 60 min on a runner's software Vulkan",
}

# What no Linux runner can do: the Mac's tools/verify.sh and its hands. The nightly summary lists
# these by name so nobody reads a green nightly as the build gate (docs/WORKFLOW.md, the build train).
MAC_ONLY = [
    "tools/verify.sh --ios (export_ios.sh and the unsigned xcodebuild)",
    "the bench on both city paths (game --bench), against the last build's numbers",
    "tools/race_bench.sh, the racer bench against game/data/race_bench.json",
    "tools/shots.sh, tools/turntable.sh and tools/closeups.sh, and looking at them",
    "Autopilot playtests in the Godot editor (docs/PLAYTEST.md)",
    "the 60 s release-template run, unless the release smoke covers it (audit PR-H)",
    "device runs on the phones (docs/PHONE-CHECK.md)",
] + ["tools/verify.sh --only=%s (%s)" % (n, why) for n, why in NIGHTLY_SKIP.items()]


def nightly_plan(shards: int = NIGHTLY_SHARDS) -> dict:
    """The `local` group's steps in shards of about equal minutes, for nightly.yml's matrix."""
    local = [n for n, g, _f in step_lines() if g == LOCAL and n not in NIGHTLY_SKIP]
    mins = {n: NIGHTLY_MINUTES.get(n, NIGHTLY_DEFAULT_MINUTES) for n in local}
    bins: list[tuple[float, list[str]]] = [(0.0, []) for _ in range(min(shards, len(local)) or 1)]
    for n in sorted(local, key=lambda s: (-mins[s], s)):
        i = min(range(len(bins)), key=lambda k: (bins[k][0], k))
        bins[i] = (bins[i][0] + mins[n], bins[i][1] + [n])
    order = {n: i for i, n in enumerate(local)}
    rows = []
    for i, (total, names) in enumerate(bins):
        names.sort(key=order.get)
        rows.append({"part": "local %d" % (i + 1), "steps": ",".join(names), "minutes": round(total)})
    return {"matrix": {"include": rows}}


def check() -> int:
    """ci_steps.txt is sorted, has no step twice, and lists exactly the steps tools/verify.sh has."""
    try:
        lines = step_lines()
    except ValueError as e:
        print("ci_tier: FAIL: %s" % e)
        return 1
    names = [n for n, _g, _f in lines]
    known_groups = {"quick", LOCAL} | {g for _, gs, _p in FULL_SHARDS for g in gs}
    bad = sorted({g for _n, g, _f in lines} - known_groups)
    if bad:
        print("ci_tier: FAIL: unknown group(s) %s (known: %s)" % (", ".join(bad), ", ".join(sorted(known_groups))))
        return 1
    if names != sorted(names):
        print("ci_tier: FAIL: tools/ci_steps.txt is not sorted by step name")
        return 1
    twice = sorted({n for n in names if names.count(n) > 1})
    if twice:
        print("ci_tier: FAIL: listed twice: " + ", ".join(twice))
        return 1
    cases = verify_cases()
    no_case = [n for n in names if n not in cases]
    if no_case:
        print("ci_tier: FAIL: no case in tools/verify.sh for: " + ", ".join(no_case))
        return 1
    # 2026-11-12: 42 steps had a case and no CI line, so CI never ran them (24 of them short).
    no_line = [n for n in cases if n not in names]
    if no_line:
        print("ci_tier: FAIL: tools/verify.sh has a case and tools/ci_steps.txt no line for: %s "
              "(add 'name group'; group `local` keeps a step out of CI)" % ", ".join(no_line))
        return 1
    in_ci = sum(len(v) for v in steps().values())
    print("ci_tier: OK (%d steps, %d in CI in %d groups, %d local)" % (len(names), in_ci, len(steps()), len(names) - in_ci))
    return 0


def selftest() -> int:
    cases = [
        (["docs/BACKLOG.md"], "docs"),
        (["docs/changes/2026-11-12-ride-stories.md", "CLAUDE.md"], "docs"),
        (["site/src/index.html", "tools/site_build.py"], "docs"),
        (["docs/roads/marszalkowska.json"], "full"),
        (["game/data/taxi_stories.json", "docs/changes/x.md"], "content"),
        (["game/audio/nocna_fm/track1.ogg"], "content"),
        (["game/data/street_details.json"], "full"),
        (["game/scripts/hud.gd", "game/data/dialogue.json"], "code"),
        (["game/scripts/police/police_talk.gd"], "code"),
        (["game/tools/check_hud.gd", "game/tools/check_hud.gd.uid"], "code"),
        (["game/scripts/landmarks.gd", "game/scripts/hud.gd"], "landmarks"),
        (["game/scripts/landmarks/churches.gd"], "landmarks"),
        (["game/scripts/landmarks/skyline.gd.uid"], "landmarks"),
        (["game/data/courts.json"], "landmarks"),
        (["game/scripts/map_builder.gd"], "full"),
        (["game/scripts/map_builder.gd.uid"], "full"),
        (["game/scripts/city_barriers.gd"], "full"),
        (["game/shaders/building.gdshader"], "full"),
        (["game/map/centrum.json"], "full"),
        (["tools/verify.sh"], "full"),
        ([".github/workflows/verify.yml"], "full"),
        (["some/new/folder/file.bin"], "full"),
        ([], "full"),
    ]
    failed = 0
    for paths, want in cases:
        got = tier_for(paths)
        if got != want:
            print("ci_tier selftest: FAIL: %s -> %s, expected %s" % (paths, got, want))
            failed += 1
    for tier in TIERS:
        p = plan(tier)
        if p["map"] != (tier in ("code", "landmarks", "full")) or p["quick"] != (tier != "docs"):
            print("ci_tier selftest: FAIL: plan(%s) = %s" % (tier, p))
            failed += 1
    full = [s for row in plan("full")["matrix"]["include"] for s in row["steps"].split(",")]
    listed = [s for g, names in steps().items() if g != "quick" for s in names]
    if sorted(full) != sorted(listed):
        print("ci_tier selftest: FAIL: the full set's shards don't cover every map step once")
        failed += 1
    for tier in ("code", "landmarks", "full"):
        rows = plan(tier)["quick_matrix"]["include"]
        got = [s for row in rows for s in row["steps"].split(",")]
        if sorted(got) != sorted(steps()["quick"]) or len(rows) != QUICK_PARTS:
            print("ci_tier selftest: FAIL: the quick jobs of %s don't cover every quick step once" % tier)
            failed += 1
    if plan("docs")["quick_matrix"]["include"] != [{"part": "none", "steps": ""}]:
        print("ci_tier selftest: FAIL: a docs change gets quick jobs")
        failed += 1
    if split(["a", "b", "c"], 5) != [["a"], ["b"], ["c"]] or split([], 3) != []:
        print("ci_tier selftest: FAIL: split() of fewer steps than parts")
        failed += 1
    unknown_secs = sorted(set(STEP_SECONDS) - {n for n, g, _f in step_lines() if g != LOCAL})
    if unknown_secs:
        print("ci_tier selftest: FAIL: STEP_SECONDS names steps CI doesn't run: " + ", ".join(unknown_secs))
        failed += 1
    night = [s for row in nightly_plan()["matrix"]["include"] for s in row["steps"].split(",") if s]
    local = [n for n, g, _f in step_lines() if g == LOCAL]
    if sorted(night + list(NIGHTLY_SKIP)) != sorted(local):
        print("ci_tier selftest: FAIL: the nightly shards don't cover every local step once")
        failed += 1
    unknown = sorted((set(NIGHTLY_MINUTES) | set(NIGHTLY_SKIP)) - set(local))
    if unknown:
        print("ci_tier selftest: FAIL: NIGHTLY_MINUTES names steps not in the local group: " + ", ".join(unknown))
        failed += 1
    print("ci_tier selftest: %s (%d cases)" % ("FAIL" if failed else "OK", len(cases)))
    return 1 if failed else 0


def main() -> int:
    args = sys.argv[1:]
    if "--check" in args:
        return check()
    if "--selftest" in args:
        return selftest()
    if "--nightly" in args:
        night = nightly_plan()
        for row in night["matrix"]["include"]:
            print("%s (~%d min): %s" % (row["part"], row["minutes"], row["steps"]))
        if "--github-output" in args:
            with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as out:
                out.write("matrix=%s\n" % json.dumps(night["matrix"]))
        return 0
    paths = [a for a in args if not a.startswith("--")]
    if "--stdin" in args:
        paths += sys.stdin.read().splitlines()
    result = plan("full" if "--full" in args else tier_for(paths))
    print("tier: %s" % result["tier"])
    print("quick: %s" % ("yes" if result["quick"] else "no"))
    for row in result["quick_matrix"]["include"]:
        if row["steps"]:
            print("%s (~%d min): %s" % (row["part"], sum(STEP_SECONDS.get(n, DEFAULT_STEP_SECONDS) for n in row["steps"].split(",")) / 60, row["steps"]))
    for row in result["matrix"]["include"]:
        if row["steps"]:
            print("map (%s, ~%d min): %s" % (row["part"], sum(STEP_SECONDS.get(n, DEFAULT_STEP_SECONDS) for n in row["steps"].split(",")) / 60, row["steps"]))
    if "--github-output" in args:
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as out:
            out.write("tier=%s\n" % result["tier"])
            out.write("quick=%s\n" % str(result["quick"]).lower())
            out.write("quick_steps=%s\n" % result["quick_steps"])
            out.write("quick_matrix=%s\n" % json.dumps(result["quick_matrix"]))
            out.write("map=%s\n" % str(result["map"]).lower())
            out.write("matrix=%s\n" % json.dumps(result["matrix"]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
