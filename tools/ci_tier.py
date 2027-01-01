#!/usr/bin/env python3
"""Picks the CI tier of a change from the paths it touches, and the verify steps that tier runs.

Usage:
    python3 -I tools/ci_tier.py PATH...          print the tier and its steps for these paths
    git diff --name-only A B | python3 -I tools/ci_tier.py --stdin [--github-output]
    python3 -I tools/ci_tier.py --full [--github-output]   the full set (pushes to main)
    python3 -I tools/ci_tier.py --nightly [--github-output]   the `local` group in shards (nightly.yml)
    python3 -I tools/ci_tier.py --check          check the step registry, split coverage and quick time budget
    python3 -I tools/ci_tier.py --fix            sort tools/ci_steps.txt by step name (the header stays on top)
    git diff --name-only BASE HEAD | python3 -I tools/ci_tier.py --stdin --base=BASE
                                                 as --stdin; a change that only registers new checks
                                                 (new ci_steps.txt lines, new verify.sh case arms) keeps
                                                 the tier of its other paths and runs the new map steps
    python3 -I tools/ci_tier.py --selftest       check the tier rules, workflows and step plans

Why: every pull request used to run the whole set (46-61 min), so eight new ride stories waited
for the road, ground and water checks they cannot break. The definition of done already has a
light and a full size (docs/WORKFLOW.md); this makes CI follow it. A change takes the highest
tier any of its paths asks for, and a path no rule knows is `full`, so a new folder is never
under-checked. Pushes to main always run the full set: that run is the net under the tiers.

    docs       text, the site, the wiki, agent files: the Python checks in the tier job only
    content    game data, dialogue, audio and art that the city build doesn't read, and the helper
               tools no map step uses: quick, plus opening-drive for game content and opening-play for dialogue
    code       gameplay scripts, their rules data and check scripts: quick + the prebuilt city
               (smoke, smokelong)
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
import subprocess
import sys
from textwrap import dedent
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
    # The tier job's own checks and their lists: that job runs them, so nothing else has to.
    "tools/check_architecture.py", "tools/check_decisions.py", "tools/check_spec.py", "tools/spec_*_legacy.txt",
]
# Helper scripts and lists under tools/ that only the quick checks run, or no check at all (the Mac's
# benches, Codex, photo and sheet helpers). Workflow audit, 2026-12-22: `tools/*` was `full`, so a new
# line in check_ui_kit.py cost ~300 runner minutes. A bake, the runner and a new file stay `full`;
# the selftest fails when a map step or the map setup reaches one of these.
QUICK_TOOLS = ["tools/%s" % name for name in [
    "add_sfx.py", "area_pass.py", "autopilot/*", "beta_shots.py", "block_eaves.py", "chain_stores.py",
    "chair3d/*", "chair_art_sheets.py", "check_alignment.py", "check_codex_review.py", "check_facade_kit.py",
    "check_fixed_fps.py", "check_monuments.py", "check_phone_bench.py", "check_ui_kit.py",
    "ci_health.py", "city_inventory.py", "clip.sh", "closeups.sh", "codex_auth.py", "codex_review.py",
    "codex_run.py", "dawn_art_sheets.py", "dead_code.py", "dead_code_keep.txt", "device_run.sh",
    "facade_budget.py", "fixtures/chair3d/*",
    "front_chain_cards.py", "front_needs.py", "front_set.py", "front_slots.py", "house_zones.py",
    "make_*.py", "model_tracker.py", "night_readability.py", "overlay_landmarks.py", "phone_bench.json",
    "phones_status.sh", "place_exposure.py", "prepush.py", "promo_shot.py", "race_ai.sh", "race_bench.sh", "race_cuts.py",
    "race_traffic.*", "reel/*", "reel_streets/*", "reel_traffic.py", "refs_compare.py", "shots.sh", "site_parity.py", "street_sample.sh",
    "turntable.sh",
]]
# game/data files no city-building script reads (checked 2026-11-12 with grep over game/scripts).
CONTENT_DATA = [
    "bar_crawl", "boat_race", "brand_denylist", "cassettes", "dialogue", "districts", "eggs", "kadr",
    "palace_lights", "places", "police_guards", "police_traps", "race_bench", "race_cuts", "radio",
    "shisha", "syrenki", "taxi_stories", "then_cards",
    # 2026-12-22: read by gameplay and interface scripts only; the selftest holds them against the
    # bake's own input list (bake_city.gd CITY_INPUTS).
    "chair3d_garage", "chair3d_lines", "chair3d_ui", "chair_art", "dawn_art", "feedback", "lang_uk",
    "napkin", "site_retired", "tips",
]
# Rules and numbers of the gameplay: the same size of run as the script that reads them.
CODE_DATA = [
    "chair_race", "dawn", "drift_tracks", "kebab_stand", "kebab_stands", "pacing",
    "padel3d_motion", "parking_moves", "pixel_scenes", "story_arc", "tapczan", "turn_gaps",
]
CONTENT = ["game/dialogue/*", "game/audio/*", "game/art/*", "game/icon.png"] + [
    "game/data/%s.json" % name for name in CONTENT_DATA
] + ["game/data/site_keys.txt", "game/data/chain_cards/*"] + QUICK_TOOLS
# Objects built in code and the data they read: they change the city's meshes and colliders,
# not the roads or the ground.
LANDMARK_SCRIPTS = [
    "landmarks", "facade_kit", "models", "props", "storefronts", "neon_signs", "monuments", "small_buildings",
    "powisle_houses", "roof_dress", "tenement_trim", "osm_roofs", "old_town_roofs", "tarasy_screen",
    "spire_motion", "skwer_zlota", "plac_pieciu_rogow", "ratusz_hub", "rail_yard", "park_props_life",
    "park_props_play", "park_props_water", "patelnia", "places", "place", "first_scene", "tamka",
    # Not city objects, but the landmark check runs them: it flies the helicopter at every site and
    # picks rescue spots on them. #1825 changed heli.gd as `code`, so its own run left the check out
    # and main went red (2026-12-21). `group_script_gaps` keeps this list honest.
    "heli", "rescue_places",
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
    "game/export_presets.cfg", "game/fonts/*",
] + ["game/data/%s.json" % name for name in CODE_DATA]

# Map setup is shared before the shards. The quick and smoke groups each have three jobs.
# split() gives the longest remaining step to the lightest job using STEP_SECONDS.
# A map job runs two steps at once, and a quick job three (tools/ci_lanes.py).
SMOKE_SHARDS = [
    ("smoke", ["smoke", "smokelong"], 3),
]
FULL_SHARDS = SMOKE_SHARDS + [
    ("landmarks and water", ["landmarks", "water"], 1),
    ("roads and drive", ["roads"], 1),
    ("drape and ground", ["ground"], 1),
    ("runs", ["runs"], 1),
    ("drawn walls", ["through"], 1),
]
# 2026-12-25: `through` (drawn walls a car drives through, the whole map in four steps) was nightly only,
# and `colliders` looks at 16 of the 120 sectors: nine new places merged green in two days and the
# night went red. It joins every landmark change, about 15 min in one job.
LANDMARK_SHARDS = SMOKE_SHARDS + [("landmarks", ["landmarks"], 1), ("drawn walls", ["through"], 1)]
# The quick group's jobs.
QUICK_PARTS = 3
DEFAULT_STEP_SECONDS = 5
# Keep quick steps within two thirds of verify.sh's local 900 s limit, with room for slower
# runners and growth. The quick workflow allows 1500 s per step while three lanes share a runner.
STEP_LIMIT = 900
STEP_BUDGET_SHARE = 2 / 3
STEP_SECONDS: dict[str, int] = {
    # New part estimates from the Dec 31 parent medians, rounded up for repeated setup.
    # Fronts: 1343 s split three ways, with extra weight for part 2 from the headless runs.
    # Mesh: 688, 856, 788 s split into paired parts (1+4, 2+5, 3+6),
    # with extra weight for Jarmark in part 2 and the era builds in part 6. Night kit: 746 s,
    # with half the reel sites in each part and all non-reel checks in part 1.
    "fronts1": 480, "fronts2": 530, "fronts3": 480,
    "meshq1": 370, "meshq2": 520, "meshq3": 410, "meshq4": 370, "meshq5": 380, "meshq6": 430,
    "nightkit1": 420, "nightkit2": 380,
    # Dec 31 CI medians where measured and prior estimates for steps absent from those logs.
    # Quick
    "activity": 37, "architecture": 128, "barrierlook": 112, "blockeaves": 90, "boatrace": 131, "callcards": 113,
    "chair3dclock": 42, "chair3dflow": 79, "chair3dpack": 175, "chair3dpackv2": 410, "chairrace": 273,
    "closedrace": 259, "delivery": 124, "devflags": 42, "drift": 20, "drift-event": 143, "drift-tracks-a": 149,
    "drift-tracks-b": 220, "edge": 40, "fans": 8, "filmstreet": 10, "fuelstations": 75, "housetypes": 104,
    "hud": 76, "jobplay": 114, "kebabulorace": 155, "loadmemory": 52, "meet": 39, "metropol": 84,
    "monumentmesh": 70, "packs": 15, "padel": 90, "padel3dsim": 458, "placescripts": 223, "postpasses": 253,
    "racebench": 238, "raceline": 41, "raceplanner": 83, "rally": 30, "realcarbench": 108, "rivals": 46,
    "sites": 209, "tapczan": 20, "tracker": 60, "trafficbodies": 94, "turntable": 93, "wedding": 60,
    # Smoke
    "barrierpaths": 188, "centralnataxis": 8, "chainbuild": 134, "chairs-door": 66, "cityzfight": 192,
    "colliders": 501, "drift-quest": 268, "drive-prebuilt": 32, "drivelog": 117, "finite": 155, "frontbodies": 159,
    "heightthreads": 68, "lanedrive": 689, "lots": 68, "offerpairs-moments": 188, "offerpairs-runs": 367,
    "oldtowndrive": 170, "opening-drive": 40, "opening-play": 223, "panelstates": 242, "quaywalls": 50, "railnet": 349,
    "railsignals": 54, "siteground": 68, "floorlevel": 200, "softthings": 252, "solids": 439, "streamquit": 123, "trafficlevels": 66,
    "walk": 266,  # 158 s plus the 108 s walk-selftest in the same verify.sh arm.
    "water-prebuilt": 103, "workerbuild": 60,
    # Roads and drive
    "courts": 61, "drive": 1374, "lod2": 45, "roads": 18, "stuckspots": 924,
    # Landmarks and water
    "aviation": 553, "landmarks": 944, "water": 985,
    # Drape and ground
    "drape": 1030, "ground": 1144,
    # Runs (CI run 52999566886: the chair runs, ram and teleport on the prebuilt city)
    "chairs-invite": 30, "chairs-night": 60, "chairs-run": 50, "firstlife": 523, "plain": 542, "ram": 23,
    "teleport": 19,
    # Drawn walls
    "through-1": 358, "through-2": 482, "through-3": 455, "through-4": 358,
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
    path = path.strip()
    # removeprefix, not lstrip("./"): lstrip took the dot of ".claude/..." and sent it to `full`.
    while path.startswith("./"):
        path = path[2:]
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


# Registering a check (2026-12-10, workflow critique): every fix adds a guard, and the two files that
# register it (tools/ci_steps.txt, tools/verify.sh) are under tools/, so every fix PR ran the full
# tier (~54 min). When a change to them only ADDS steps (new lines, new `case` arms, nothing else in
# verify.sh changed), they ask for `code` and the plan adds a shard of exactly the new map steps;
# anything else in them (a removed or moved step, the runner itself) stays `full`. Pushes to main run
# the full set either way.
REGISTRY = ("tools/ci_steps.txt", "tools/verify.sh")


def _git_show(base: str, rel: str) -> str | None:
    r = subprocess.run(["git", "show", "%s:%s" % (base, rel)], cwd=ROOT, capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else None


def _without_cases(text: str) -> tuple[str, dict[str, str]]:
    """verify.sh without its `case $s in` arms, and the arms by step name; comment lines don't count."""
    text = "\n".join(l for l in text.splitlines() if not l.lstrip().startswith("#"))
    start = text.index("\tcase $s in\n")
    end = text.index("\n\tesac", start)
    block = text[start:end]
    arms: dict[str, str] = {}
    for m in re.finditer(r"^\t\t([a-z0-9][a-z0-9-]*)\)(.*?)(?=^\t\t[a-z0-9][a-z0-9-]*\)|\Z)", block, re.M | re.S):
        arms[m.group(1)] = m.group(2).strip()
    return text[:start] + text[end:], arms


def registry_only(base_steps: str, head_steps: str, base_sh: str, head_sh: str) -> list[tuple[str, str]] | None:
    """The (step, group) pairs a change adds, if adding steps is all it does to the two files; else None."""
    def lines(t: str) -> dict[str, str]:
        out = {}
        for line in t.splitlines():
            if line.strip() and not line.startswith("#"):
                parts = line.split()
                out[parts[0]] = " ".join(parts[1:])
        return out
    old, new = lines(base_steps), lines(head_steps)
    if any(n not in new or new[n] != g for n, g in old.items()):
        return None
    try:
        old_rest, old_arms = _without_cases(base_sh)
        new_rest, new_arms = _without_cases(head_sh)
    except ValueError:
        return None
    if old_rest != new_rest or any(new_arms.get(n) != a for n, a in old_arms.items()):
        return None
    return [(n, new[n].split()[0]) for n in new if n not in old]


def registry_plan(paths: list[str], base: str) -> tuple[str, list[str]]:
    """The tier and the added map steps for a change that may register checks (see REGISTRY)."""
    paths = [p.strip() for p in paths if p.strip()]
    reg = [p for p in paths if p in REGISTRY]
    if not reg:
        return tier_for(paths), []
    old_steps = _git_show(base, REGISTRY[0])
    old_sh = _git_show(base, REGISTRY[1])
    if old_steps is None or old_sh is None:
        return "full", []
    added = registry_only(old_steps, (ROOT / REGISTRY[0]).read_text(encoding="utf-8"),
                          old_sh, (ROOT / REGISTRY[1]).read_text(encoding="utf-8"))
    if added is None:
        return "full", []
    rest = [p for p in paths if p not in REGISTRY]
    tier = max([tier_for(rest) if rest else "docs", "code"], key=TIERS.index)
    covered = {g for _n, gs, _p in {"code": SMOKE_SHARDS, "landmarks": LANDMARK_SHARDS, "full": FULL_SHARDS}.get(tier, []) for g in gs}
    extra = [n for n, g in added if g not in ("quick", LOCAL) and g not in covered]
    return tier, extra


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


def group_script_gaps(group: str) -> list[str]:
    """Game scripts a CI group's check scripts load by path whose own change wouldn't run that group."""
    _rest, arms = _without_cases((ROOT / "tools" / "verify.sh").read_text(encoding="utf-8"))
    gaps = set()
    for step in steps()[group]:
        for tool in re.findall(r"res://(tools/check_\w+\.gd)", arms[step]):
            text = (ROOT / "game" / tool).read_text(encoding="utf-8")
            for script in re.findall(r"load\(\"res://(scripts/[\w/]+\.gd)\"\)", text):
                path = "game/" + script
                if TIERS.index(tier_of(path)) < TIERS.index(group):
                    gaps.add("%s loads %s (tier %s)" % (tool, path, tier_of(path)))
    return sorted(gaps)


def bake_input_gaps() -> list[str]:
    """Files the city bake reads (bake_city.gd CITY_INPUTS, CITY_INPUT_DIRS) that a tier below
    `code` covers: such a change would never see the city it changes."""
    text = (ROOT / "game" / "tools" / "bake_city.gd").read_text(encoding="utf-8")
    out = []
    for name in ("CITY_INPUTS", "CITY_INPUT_DIRS"):
        block = re.search(r"^const %s := \[(.*?)\]" % name, text, re.M | re.S)
        listed = re.findall(r'"([\w/.]+)"', re.sub(r"#.*", "", block.group(1))) if block else []
        if not listed:
            return ["bake_city.gd's %s could not be read" % name]
        out += ["game/" + p + ("/x.json" if name == "CITY_INPUT_DIRS" else "") for p in listed]
    return sorted(p for p in out if TIERS.index(tier_of(p)) < TIERS.index("code"))


# A road, lane or street tool, by its name: a step that runs one can be broken by a road rule.
ROAD_TOOL = re.compile(r"tools/(?:(?:check_)?(?:road|lane|street)s?(?:_\w+)?|\w+_road)\.py")


def road_set_gaps(verify: str) -> list[str]:
    """What is wrong with `verify.sh --roads` (STEPS_ROADS): a step that runs a road or lane tool and is not
    in it, or a name no step has (the runner drops such a name without a word)."""
    block = re.search(r"^STEPS_ROADS=\((.*?)\)", verify, re.M | re.S)
    if not block:
        return ["STEPS_ROADS could not be read"]
    listed = block.group(1).split()
    _rest, arms = _without_cases(verify)
    out = ["%s runs %s" % (step, tool.group(0)) for step, arm in arms.items()
           if step not in listed for tool in [ROAD_TOOL.search(arm)] if tool]
    return sorted(out + ["%s is no step" % s for s in listed if s not in arms])


def gate_faults(workflow: str) -> list[str]:
    """What is wrong with verify.yml's `gate` job, the one check main requires."""
    jobs = dict(re.findall(r"^  ([\w-]+):\n((?:(?:    .*)?\n)+)", workflow.split("\njobs:\n", 1)[-1] + "\n", re.M))
    gate = jobs.pop("gate", "")
    cond = re.search(r"^    if: (.*)$", gate, re.M)
    needs = re.search(r"^    needs: \[(.*)\]$", gate, re.M)
    faults = []
    if not cond or cond.group(1) != "${{ !cancelled() }}":
        faults.append("its `if` must be exactly !cancelled(): GitHub counts a skipped gate as passed, so no other condition may skip it (a draft, #2290), and always() holds a newer push's run back")
    for must in ('github.event.pull_request.draft }}" = "true"', "needs.tier.result != 'success'"):
        if must not in gate:
            faults.append("it does not fail on %s" % ("a draft" if "draft" in must else "a tier job that did not run"))
    missing = set(jobs) - {n.strip() for n in needs.group(1).split(",")} if needs else set(jobs)
    if missing:
        faults.append("it does not wait for %s" % ", ".join(sorted(missing)))
    return faults


def city_setup_faults(verify: str, city: str) -> list[str]:
    """The cache warmer and map-setup must prepare the city the same way."""
    def setup(workflow: str, job: str) -> list[str]:
        source = "\n".join(line.rstrip() for line in workflow.splitlines()
                           if line.strip() and not line.lstrip().startswith("#"))
        header = re.search(r"^  %s:\n((?:^    .+\n?)*)" % job, source, re.M)
        if not header or "\n    steps:\n" not in header[1]:
            return []
        return re.split(r"\n(?=      - )", header[1].split("\n    steps:\n", 1)[1].strip("\n"))

    verify_steps = setup(verify, "map-setup")
    city_steps = setup(city, "bake")
    faults = []
    if not verify_steps or not city_steps:
        faults.append("could not read both jobs' setup steps")
    elif verify_steps != city_steps:
        changed = set(verify_steps).symmetric_difference(city_steps)
        names = sorted({step.splitlines()[0].strip().removeprefix("- ").removeprefix("name: ")
                        for step in changed})
        faults.append("setup steps differ: " + (", ".join(names) if names else "step order"))
    for job, setup_steps in (("map-setup", verify_steps), ("bake", city_steps)):
        fetch = next((step for step in setup_steps if "tools/map_pack.py fetch" in step), "")
        _, marker, script = fetch.partition("run: |\n")
        if not marker:
            faults.append(f"{job}: map pack fetch command is missing")
            continue
        check = subprocess.run(["bash", "-e", "-c", "python3() { return 3; }\n" + dedent(script)],
                               env={**os.environ, "GITHUB_OUTPUT": os.devnull}, capture_output=True, text=True)
        if check.returncode != 3:
            faults.append(f"{job}: missing map pack returned {check.returncode}, expected fetch status 3")
    verify_version = re.search(r"^  GODOT_VERSION: (.+)$", verify, re.M)
    city_version = re.search(r"^  GODOT_VERSION: (.+)$", city, re.M)
    if not verify_version or not city_version or verify_version[1] != city_version[1]:
        faults.append("Godot versions differ or could not be read")
    return faults


def split_check_faults(verify: str) -> list[str]:
    """Every check with a --part flag must run each part of the same partition once."""
    _rest, arms = _without_cases(verify)
    partitions: dict[str, list[tuple[int, int]]] = {}
    faults = []
    for name, arm in arms.items():
        if "--part=" not in arm:
            continue
        script = re.search(r"--script res://(tools/check_\w+\.gd)\b", arm)
        parts = re.findall(r"--part=(\d+)/(\d+)(?=\s|$)", arm)
        if not script or len(parts) != 1 or arm.count("--part=") != 1:
            faults.append("%s has an unreadable --part flag or check script" % name)
            continue
        part, total = map(int, parts[0])
        partitions.setdefault(script[1], []).append((part, total))
    for script, parts in partitions.items():
        total = parts[0][1]
        if total != len(parts) or sorted(parts) != [(i, total) for i in range(1, total + 1)]:
            faults.append("%s must run each --part=I/N once with a common N (found %s)" %
                          (script, ", ".join("%d/%d" % p for p in sorted(parts))))
    return faults


def map_tool_gaps() -> list[str]:
    """Tools the map setup or a map step runs or imports whose own change would run no map step."""
    def code(path: Path) -> str:
        return "\n".join(l for l in path.read_text(encoding="utf-8").splitlines() if not l.lstrip().startswith("#"))
    tools = ROOT / "tools"
    rest, arms = _without_cases((tools / "verify.sh").read_text(encoding="utf-8"))
    funcs = dict(re.findall(r"^(\w+)\(\) \{\n(.*?)^\}", rest, re.M | re.S))
    text = code(tools / "setup_map.sh")
    for group, names in steps().items():
        if group != "quick":
            text += "\n".join(arms[n] for n in names)
    used: set[str] = set()
    while True:  # the helper functions those arms call, and the ones these call
        more = {f for f in funcs if f not in used and re.search(r"\b%s\b" % f, text)}
        if not more:
            break
        used |= more
        text += "\n".join(funcs[f] for f in sorted(more))
    seen: set[str] = set()
    todo = re.findall(r"tools/([\w/]+\.(?:py|sh))", text)
    while todo:
        rel = todo.pop()
        path = tools / rel
        if rel in seen or not path.is_file():
            continue
        seen.add(rel)
        body = code(path)
        todo += ["%s.py" % m for m in re.findall(r"^\s*(?:import|from)\s+(\w+)", body, re.M)]
        todo += re.findall(r"tools/([\w/]+\.(?:py|sh))", body) if rel.endswith(".sh") else []
    return sorted("tools/" + r for r in seen if TIERS.index(tier_of("tools/" + r)) < TIERS.index("code"))


def drives_opening(paths: list[str]) -> bool:
    """False when a content change touches only helper tools (QUICK_TOOLS): they cannot change the opening."""
    import fnmatch
    changed = [p.strip().removeprefix("./") for p in paths if p.strip()]
    return not changed or any(not any(fnmatch.fnmatch(p, g) for g in QUICK_TOOLS) for p in changed)


def plan(tier: str, extra: list[str] | None = None, drive: bool = True, opening_play: bool = False) -> dict:
    """What the verify workflow runs for a tier (plus `extra`: new map steps, one shard of their own).

    `drive` False leaves the opening-drive shard off a content change that only touches helper tools."""
    groups = steps()
    shards: list[tuple[str, list[str]]] = []
    if tier == "content" and drive:
        shards = [("opening-drive", ["opening-drive"])]
        if opening_play:
            shards.append(("opening-play", ["opening-play"]))
    elif tier == "code":
        shards = expand(SMOKE_SHARDS, groups)
    elif tier == "landmarks":
        shards = expand(LANDMARK_SHARDS, groups)
    elif tier == "full":
        shards = expand(FULL_SHARDS, groups)
    if extra:
        shards = shards + [("new checks", list(extra))]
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
    "beach": 9, "calls-soak": 12, "classic": 5, "coffee": 8, "crawl-run": 7, "dawn-run": 6, "first10-run": 13,
    "heli": 9, "kebab": 7, "lanedrive-grounded": 6, "life-soak": 7, "padel3dbalance-quickfull": 15, "padel3dbalance-storyfull": 13, "police-runs": 8, "police-soak": 10,
    "race": 9, "rain": 5, "ride": 8, "ride-police": 1, "sectororder": 25, "shisha-run": 14, "splash": 9,
    "tajny-run": 7, "tapczan-run": 6, "tour-run": 8, "trzy-mosty": 7,
}
# Rows of the nightly known to be red on main, each with the fix thread that owns it: the summary
# marks them "known red" and they still fail the night. Remove the line with the fix.
NIGHTLY_KNOWN_RED: dict[str, str] = {
}
# The date each known red line runs out (week review, 20 Dec 2026: a known red row had named an old
# failure and a closed thread for weeks). tools/ci_health.py treats a line past its date as unowned, so
# the daily red check asks again; renew it only with the owner's new date. At most two weeks ahead.
KNOWN_RED_UNTIL: dict[str, str] = {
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
        print("ci_tier: FAIL: tools/ci_steps.txt is not sorted by step name (run: python3 -I tools/ci_tier.py --fix)")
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
    faults = split_check_faults((ROOT / "tools" / "verify.sh").read_text(encoding="utf-8"))
    if faults:
        for fault in faults:
            print("ci_tier: FAIL: " + fault)
        return 1
    # A quick step's time estimate may not exceed two thirds of the local step limit.
    quick_names = {n for n, g, _f in lines if g == "quick"}
    long_steps = sorted(n for n in quick_names if STEP_SECONDS.get(n, 0) > STEP_LIMIT * STEP_BUDGET_SHARE)
    if long_steps:
        print("ci_tier: FAIL: quick step(s) over %d s of the %d s step limit, split them with --part: %s"
              % (STEP_LIMIT * STEP_BUDGET_SHARE, STEP_LIMIT, ", ".join(long_steps)))
        return 1
    stale = sorted(n for n in STEP_SECONDS if n not in names)
    if stale:
        print("ci_tier: FAIL: STEP_SECONDS has no step for: " + ", ".join(stale))
        return 1
    in_ci = sum(len(v) for v in steps().values())
    print("ci_tier: OK (%d steps, %d in CI in %d groups, %d local)" % (len(names), in_ci, len(steps()), len(names) - in_ci))
    return 0


def fix() -> int:
    """Sort tools/ci_steps.txt by step name; comment and blank lines at the top stay where they are."""
    path = ROOT / "tools" / "ci_steps.txt"
    lines = path.read_text(encoding="utf-8").splitlines()
    head = []
    while lines and (not lines[0].strip() or lines[0].startswith("#")):
        head.append(lines.pop(0))
    body = sorted((l for l in lines if l.strip()), key=lambda l: l.split()[0])
    path.write_text("\n".join(head + body) + "\n", encoding="utf-8")
    print("ci_tier: sorted %d lines" % len(body))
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
        (["game/scripts/heli.gd", "game/tools/check_heli_handling.gd"], "landmarks"),
        (["game/scripts/map_builder.gd"], "full"),
        (["game/scripts/map_builder.gd.uid"], "full"),
        (["game/scripts/city_barriers.gd"], "full"),
        (["game/shaders/building.gdshader"], "full"),
        (["game/map/centrum.json"], "full"),
        (["tools/verify.sh"], "full"),
        (["tools/bake_roads.py"], "full"),
        (["tools/a_new_tool.py"], "full"),
        (["tools/check_ui_kit.py", "game/data/tips.json"], "content"),
        (["tools/spec_night_legacy.txt"], "docs"),
        (["game/data/pacing.json"], "code"),
        (["game/data/pixel_scenes.json", "docs/changes/x.md"], "code"),
        (["game/data/chain_stores.json"], "full"),
        ([".claude/agents/scout.md"], "docs"),
        (["./docs/BACKLOG.md"], "docs"),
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
        if p["map"] != (tier != "docs") or p["quick"] != (tier != "docs"):
            print("ci_tier selftest: FAIL: %s tier has map=%s, quick=%s" % (tier, p["map"], p["quick"]))
            failed += 1
    content = plan(tier_for(["game/data/dialogue.json"]))
    if content["matrix"]["include"] != [{"part": "opening-drive", "steps": "opening-drive"}]:
        print("ci_tier selftest: FAIL: a content change must get an opening-drive map shard")
        failed += 1
    dialogue = subprocess.check_output([sys.executable, "-I", str(Path(__file__)), "game/data/dialogue.json"],
                                       text=True)
    if not re.search(r"^map \(.+\): .*\bopening-play\b", dialogue, re.M):
        print("ci_tier selftest: FAIL: a dialogue-only change skips opening-play")
        failed += 1
    quiet = plan("content", None, drives_opening(["tools/add_sfx.py"]))
    if quiet["matrix"]["include"] != [{"part": "none", "steps": ""}] or quiet["map"] or \
            not drives_opening(["game/data/dialogue.json", "tools/add_sfx.py"]):
        print("ci_tier selftest: FAIL: helper-tool-only changes skip opening-drive, mixed ones keep it")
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
    for gap in group_script_gaps("landmarks"):
        print("ci_tier selftest: FAIL: %s: its change must run the landmark check (add it to LANDMARK_SCRIPTS)" % gap)
        failed += 1
    for gap in bake_input_gaps():
        print("ci_tier selftest: FAIL: the city bake reads %s but its change bakes no city" % gap)
        failed += 1
    verify = (ROOT / "tools" / "verify.sh").read_text(encoding="utf-8")
    for gap in road_set_gaps(verify):
        print("ci_tier selftest: FAIL: verify.sh --roads (STEPS_ROADS) misses a step: %s" % gap)
        failed += 1
    if not any(g.startswith("roadlayers ") for g in road_set_gaps(re.sub(r"\broadlayers\b(?!\))", "", verify))):
        print("ci_tier selftest: FAIL: --roads without `roadlayers` passes")
        failed += 1
    for gap in map_tool_gaps():
        print("ci_tier selftest: FAIL: a map step reaches %s but its change runs no map step (take it out of QUICK_TOOLS)" % gap)
        failed += 1
    workflow = (ROOT / ".github" / "workflows" / "verify.yml").read_text(encoding="utf-8")
    city = (ROOT / ".github" / "workflows" / "city.yml").read_text(encoding="utf-8")
    for fault in city_setup_faults(workflow, city):
        print("ci_tier selftest: FAIL: city.yml and map-setup: %s" % fault)
        failed += 1
    for label, old, new in (
        ("cache key", "map-derived-${{", "stale-map-derived-${{"),
        ("cache paths", "game/map/sectors", "game/map/other-sectors"),
        ("bake command", "tools/setup_map.sh --if-needed", "tools/setup_map.sh --full"),
    ):
        if not city_setup_faults(workflow, city.replace(old, new, 1)):
            print("ci_tier selftest: FAIL: city.yml with a different %s passes" % label)
            failed += 1
    for bad in (verify.replace("--part=2/4", "--part=1/4"),
                verify.replace(" --part=2/4", ""),
                verify.replace("--part=2/4", "--part=2/5")):
        if not split_check_faults(bad):
            print("ci_tier selftest: FAIL: missing, duplicated or inconsistent --part passes")
            failed += 1
    for fault in gate_faults(workflow):
        print("ci_tier selftest: FAIL: verify.yml's gate: %s" % fault)
        failed += 1
    cond = "if: ${{ !cancelled() }}"
    for old, new in ((cond, "if: ${{ always() }}"), (cond, "if: ${{ !cancelled() && github.event.pull_request.draft != true }}"),
                     (cond, "if: ${{ true }}"), ("needs: [tier, quick, ", "needs: [tier, "),
                     ('pull_request.draft }}" = "true"', 'pull_request.draft }}" = "never"'),
                     ("needs.tier.result != 'success'", "needs.tier.result == 'failure'")):
        if not gate_faults(workflow.replace(old, new)):
            print("ci_tier selftest: FAIL: a gate with `%s` passes" % new)
            failed += 1
    # Registering checks: adding is cheap, anything else is full.
    sh = "x\n\tcase $s in\n\t\ta)\n\t\t\trun a ;;\n\t\tb)\n\t\t\trun b ;;\n\tesac\ny\n"
    sh_new = sh.replace("\tesac", "\t\tc)\n\t\t\trun c ;;\n\tesac")
    steps_old, steps_new = "# h\na quick\nb roads\n", "# h\na quick\nb roads\nc water\n"
    if registry_only(steps_old, steps_new, sh, sh_new) != [("c", "water")]:
        print("ci_tier selftest: FAIL: adding a step is not seen as registration only")
        failed += 1
    if registry_only(steps_old, "# h\na quick\nb ground\n", sh, sh) is not None:
        print("ci_tier selftest: FAIL: moving a step to another group passes as registration")
        failed += 1
    if registry_only(steps_old, steps_new, sh, sh_new.replace("x\n", "z\n")) is not None:
        print("ci_tier selftest: FAIL: a change to the runner passes as registration")
        failed += 1
    if registry_only(steps_old, steps_new, sh, sh_new.replace("run a", "run A")) is not None:
        print("ci_tier selftest: FAIL: a changed case arm passes as registration")
        failed += 1
    if not any(r["part"] == "new checks" and r["steps"] == "c" for r in plan("code", ["c"])["matrix"]["include"]):
        print("ci_tier selftest: FAIL: new map steps get no shard")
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
    if "--fix" in args:
        return fix()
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
    base = next((a.split("=", 1)[1] for a in args if a.startswith("--base=")), "")
    opening_play = any(p.strip().removeprefix("./") == "game/data/dialogue.json" for p in paths)
    if "--full" in args:
        result = plan("full")
    elif base:
        tier, extra = registry_plan(paths, base)
        result = plan(tier, extra, drives_opening(paths), opening_play)
    else:
        result = plan(tier_for(paths), None, drives_opening(paths), opening_play)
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
