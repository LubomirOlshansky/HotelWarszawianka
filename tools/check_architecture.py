"""Check that docs/architecture names every game script, and hold the code's boundaries and ratchets.

Usage: python3 -I tools/check_architecture.py [--root=DIR | --selftest]

1. Every .gd file under game/scripts/ (path relative to it, e.g. `police/guards.gd`, or for a
   top-level script its bare name, e.g. `traffic.gd`) must appear in backticks in
   docs/architecture/systems.md or docs/architecture/city-ai.md, and a page's link to a file in
   docs/architecture/ must exist.
2. Boundaries at zero (docs/architecture/tech-debt.md, "What is clean today"): what one owner
   alone does stays with it (BOUNDARIES; comments and strings do not count). The tree's pause
   (step `pause`), the command line (step `devflags`) and the checks' private fakes (step
   `fakes`) have their own steps.
3. Worker-unsafe calls (WORKER_CALL): a sector's build runs on the streamer's worker thread
   (sector_streamer.gd `_thread`) while the main thread may wait for it (`_join_worker`); `load(`,
   `ResourceLoader.load`, `surface_get_arrays`, `get_image()` and `get_faces()` wait for the main
   thread there, and the two wait for each other for ever (the Palace hang, #1100 -> #1165). In
   the sector build scripts (WORKER_SCRIPTS) such a call is allowed only inside a function named
   in game/tools/worker_main_thread.json, which runs on the main thread at setup and fills a cache
   the worker then reads. An entry whose function is gone fails too, so the list stays true.
   Entries with a `site` are the sites check_worker_build.gd builds on a worker (its SITES).
5. Script chains (2026-12-06, the Android crash at launch): Godot compiles a script together with
   every script it extends, holding all their parse trees at once (~5 KB a source line), so no
   `extends` chain under game/scripts/ is deeper than MAX_EXTENDS_DEPTH scripts or longer than
   MAX_CHAIN_LINES lines (the landmarks were one 38-deep chain of ~170k lines: past 4 GB on
   Android). The landmark parts (every game/scripts/landmarks/*.gd but LANDMARK_BASES) each extend
   landmarks/shared.gd, are listed in landmarks.gd's PARTS (it loads them one at a time and calls
   into them with `_run`), define no function another part defines, and are never preloaded by
   any script under game/scripts/ (it would be compiled with main.tscn at the start; since 2026-12-26
   not only landmarks.gd, the bases and the parts are held to it). And the start reaches none of the
   side scenes of OPENED_LATER: no chain of `preload`s and `extends` leads from main.gd or a landmark
   part to one (since 2026-12-27 the whole chain is followed, so a scene may preload its own pieces).
   Neither is a race street's kit preloaded outside its own users (RACE_ONLY).
   game/tools/check_load_memory.gd measures the result.
6. Android ids (2026-12-21, Play updates failing on the Nothing phone): the Android preset keeps the
   Play package id, and `tools/export_android.sh --apk` (debug key, for adb) builds under its own
   DEV_PACKAGE, never the Play id (a debug-signed install blocks Play's updates).
4. Ratchets (RATCHETS): a count that may go down, not up. An exact one fails above its number
   and warns below it, so the pull request that lowers it writes the new number here (the warning
   does not hold up another lane's change). A band (main.gd's size) has room above the measured
   count for the feature changes that land meanwhile; only a structural change lowers its number.

Prints `check_architecture counts: ...`, then a `check_architecture: WARN ...` line for each exact
ratchet to lower, then `check_architecture: OK` and exits 0, or lists the problems and exits 1.
--root=DIR checks another copy of the repo. --selftest breaks each rule once on a copy in a
temporary folder (and tries comments, strings and the allowed scripts beside them) and prints
`check_architecture selftest: OK`; verify step `architecture` and CI run both.
"""
import functools
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
from safe_rm import safe_rmtree  # noqa: E402  every folder clear goes through it (CLAUDE.md)
PAGES = ["systems.md", "city-ai.md"]

# Polish letters: a string literal with one is on-screen text (TD-19).
POLISH = re.compile("[ąćęłńóśźżĄĆĘŁŃÓŚŹŻ]")
# Scripts whose Polish words are the city's own (signs, shop fronts, place and street names, the
# font's glyphs), not lines of play: TD-19 counts the rest. A place script (`extends place.gd`)
# and anything under landmarks/ count as signs too.
SIGN_SCRIPTS = {"landmarks.gd", "storefronts.gd", "neon_signs.gd", "map_builder.gd", "map_icons.gd", "pixel_font.gd",
        # The 3D padel clubs' painted boards (WTS DESKA, PALETY PADEL · BŁONIA): signs on walls, not words said.
        "padel3d/venue.gd", "padel3d/venue_deska.gd", "padel3d/venue_palety.gd",
        # Lettering built into the quay plaque and the starter's pontoon.
        "river/river_bank.gd", "river/river_model_fleet.gd"}

# Boundaries at zero: (name, regex, whether the regex reads the strings, the scripts allowed). The
# regex reads the code with comments and strings blanked, or with comments only blanked when the
# third field is true. Measured on main 2026-11-15 (f0cdc155): every one at zero.
BOUNDARIES = [
    ("ConfigFile.new() outside the save and the settings", r"\bConfigFile\.new\s*\(", False,
        {"wallet.gd", "settings.gd"}),
    ("an AudioServer bus change outside sfx.gd",
        r"\bAudioServer\.(?:set_\w+|add_bus\w*|remove_bus\w*|move_bus|swap_bus_effects)\s*\(", False, {"sfx.gd"}),
    ("Input.vibrate_handheld outside haptics.gd", r"\bInput\.vibrate_handheld\s*\(", False, {"haptics.gd"}),
    ("an absolute node path", r"(?:\b(?:get_node|get_node_or_null|has_node|NodePath)\s*\(\s*[&^]?\"/|\$\"?/)", True,
        set()),
    # Each reader parsed the half-megabyte file again at its first word, in the frame a card came up (2027-01-02).
    ("dialogue.json read outside lines_file.gd", r"res://data/dialogue\.json", True, {"lines_file.gd"}),
    # activities.gd `abort` (2026-11-15): the ✕ goes through the director to one activity; the kit's base
    # hears it itself only before it joins.
    ("hud.abort_pressed heard outside the kit", r"\babort_pressed\.connect\s*\(", False,
        {"activity.gd", "missions.gd", "activities.gd"}),
]

# The scripts whose code a sector's build runs on the streamer's worker, and the calls that wait for
# the main thread there (comments and strings blanked; `preload` is compile time and passes).
WORKER_SCRIPTS = {"landmarks.gd", "facade_kit.gd", "city_barriers.gd", "house_types.gd", "map_builder.gd", "road_posts.gd", "tree_room.gd", "front_kit.gd",
                  "chain_catalogue.gd", "furniture_models.gd", "fence_answers.gd"}
WORKER_CALL = re.compile(r"(?<![\w.])load\s*\(|\bResourceLoader\.load\s*\(|\b(?:surface_get_arrays|get_image|get_faces)\s*\(")
WORKER_LIST = "game/tools/worker_main_thread.json"
# 5. Script chains (2026-12-06): how deep and how long one `extends` chain may be.
MAX_EXTENDS_DEPTH = 4
MAX_CHAIN_LINES = 30000
LANDMARK_BASES = {"landmarks/common.gd", "landmarks/shared.gd", "landmarks/jarmark_kit.gd"}
# Side scenes `load()`ed when the player first opens them, so the start never compiles them.
OPENED_LATER = ("padel_match.gd", "dawn_match.gd", "palm_tasting_ui.gd", "kemal_window_ui.gd", "lounge.gd",
        # 2026-12-27 (TD-55): the chair race, the drift stadium, the beer pong and THE TAPCZAN's room.
        "chair_match.gd", "chair_lobby.gd", "chair_art.gd", "chair_sim.gd",
        "drift_venue.gd", "drift_dress.gd", "drift_paddock.gd", "drift_yard.gd", "drift_drive.gd", "drift_ui.gd",
        "drift_picker.gd", "drift_pad.gd", "drift_tandem.gd", "drift_points.gd", "drift_body.gd", "drift_pilot.gd",
        "tapczan_room.gd", "tapczan_ui.gd", "pong_match.gd", "pong_sim.gd")
# The race streets' house kit (2,400 lines, 23 MB of the start's peak) loads with a race: only these may preload it.
# A place took it for one tree crown (2026-12-27); what the city shares goes to props.gd or place_kit.gd.
# The film streets take it too: promo_mode.gd loads them for a reel take only, and no store build has them.
RACE_ONLY = {"street_parts.gd": {"street_level.gd", "film_street.gd", "film_street_parts.gd", "film_street_rondo.gd"}}
# TD-31 (docs/design/heights.md 4.2): the height readers only read. Every store they use is made at
# setup (`_freeze_heights`) and saved in the prebuilt index, so a read on the streamer's worker and one
# on the main thread never race (the NaN car, #880) and the phone reads what the bake made (#824).
# A reader that assigns to a member, changes one in place, or calls a builder fails, but for the
# guarded fallbacks named here with why.
HEIGHT_READERS = {
    "terrain_height", "_fill_height", "_fill_height_base", "_set_hit_at", "_fill_base", "_grid_height",
    "ground_height", "drive_height", "_drive_level", "raise_at", "kerb_feel", "tunnel_floor",
    "tunnel_floor_under", "in_tunnel", "_decks_at", "deck_height", "_deck_centre", "_deck_hit", "sunk_floor", "sunk_raised",
    "_in_sunk_grown", "sunk_level", "footway_lift", "tunnel_height", "top_height", "roof_height",
    "_drawn_height", "_drawn_corner", "_drawn_corner_raw", "_near_apron", "_by_cut_deck", "_landing_blend",
    "_over_tunnel", "_surface_height", "platform_top", "_seam_at", "_tri_height", "_seam_level", "_seam_neighbour", "_seam_near",
    "_lane_piece", "lid_height", "street_height", "lid_boxes",
}
HEIGHT_FALLBACKS = {
    # (reader, the name it writes or calls): why it may.
    ("_decks_at", "_index_decks"): "a stub map that never ran _freeze_heights; empty-guarded",
    ("_decks_at", "_index_deck_feet"): "a stub map that never ran _freeze_heights; empty-guarded",
    ("_deck_centre", "_index_decks"): "a stub map that never ran _freeze_heights; empty-guarded",
    ("deck_height", "_index_decks"): "a stub map that never ran _freeze_heights; empty-guarded",
    ("_drawn_height", "_fine_index"): "ready-flag guarded, the flag set only after the tables are full",
    ("platform_top", "_index_platforms"): "ready-flag guarded, the flag set only after the index is full",
    ("footway_lift", "_library_lookup"): "a stub map that never ran _freeze_heights; flag-guarded",
    ("_drawn_corner", "_corner_cache"): "a cache of a pure function that only the sector builder reads, on one thread at a time",
}
HEIGHT_BUILDERS = {"_make_seams", "_make_lids", "_add_seam", "_seam_from", "_freeze_heights", "_index_platforms", "_hydrate_rail", "hydrate_heights", "_index_decks", "_index_deck_feet", "_fine_index", "_library_lookup", "_load_sunken",
    "_load_cut", "_index_cut_decks", "_index_raised", "_load_decks", "_load_fills", "_load_aprons", "_load_tunnels"}
MEMBER_WRITE = (r"(?<![\w.])(?:self\.)?({names})(?:\s*\[[^\]\n]*\])*\s*(?:(?:[-+*/%|&^]|<<|>>)?=(?!=)|\.(?:"
        r"erase|clear|merge|append|append_array|push_back|push_front|pop_back|pop_front|pop_at|insert|remove_at|"
        r"sort|sort_custom|shuffle|fill|resize|assign|set)\s*\()")


def height_reader_writes(code: str) -> list[str]:
    """map_builder.gd's height readers' writes to members and calls to the height builders (TD-31),
    less HEIGHT_FALLBACKS: "reader(): name, line N" each."""
    members = sorted(set(re.findall(r"^(?:@\w+\s+)*(?:static\s+)?var\s+([A-Za-z_]\w*)", code, re.M)), key=len, reverse=True)
    write = re.compile(MEMBER_WRITE.format(names="|".join(map(re.escape, members)))) if members else None
    call = re.compile(r"(?<![\w.])(?:self\.)?(" + "|".join(sorted(HEIGHT_BUILDERS)) + r")\s*\(")
    found = []
    funcs = functions_at(code) + [(len(code), "")]
    for (start, name), (end, _) in zip(funcs, funcs[1:]):
        if name not in HEIGHT_READERS:
            continue
        body = code[start:end]
        top = re.search(r"\n(?=[^\s])", body)  # the body ends at the next line at column 0 (a var, a const)
        if top:
            body = body[:top.start()]
        hits = [(m.start(), m.group(1)) for m in call.finditer(body)]
        if write is not None:
            hits += [(m.start(), m.group(1)) for m in write.finditer(body)]
        for at, what in sorted(hits):
            if (name, what) in HEIGHT_FALLBACKS:
                continue
            found.append(f"{name}(): {what}, line {code.count(chr(10), 0, start + at) + 1}")
    return found


# A write into the save outside its owner (TD-17): `wallet.<field>[...] = / += ...`, or a call that
# changes the field's dictionary or array in place. Reads, comparisons and `wallet.save()` pass.
WALLET_WRITE = re.compile(r"\bwallet\.[A-Za-z_]\w*(?:\s*\[[^\]\n]*\])*\s*(?:(?:[-+*/%|&^]|<<|>>)?=(?!=)|\.(?:"
        r"erase|clear|merge|append|append_array|push_back|push_front|pop_back|pop_front|pop_at|insert|remove_at|"
        r"sort|sort_custom|shuffle|fill|resize|assign)\s*\()")


def worker_script(rel: str) -> bool:
    """Whether a sector's build runs this script's code on the worker."""
    return rel in WORKER_SCRIPTS or rel.startswith("landmarks/")


def functions_at(code: str) -> list[tuple[int, str]]:
    """(offset, name) of each top-level `func` in the code, in order."""
    return [(m.start(), m.group(1)) for m in re.finditer(r"^(?:static )?func ([A-Za-z0-9_]+)", code, re.M)]


def function_around(code: str, at: int) -> str:
    """The top-level function whose body holds offset `at` of the code (comments and strings blanked):
    the nearest line before it that starts at column 0 is its `func` line; "" when that line is
    anything else (a `var`, a `const`: the script's own setup)."""
    i = code.rfind("\n", 0, at) + 1
    while True:
        line = code[i:code.find("\n", i) if code.find("\n", i) >= 0 else len(code)]
        if line[:1] not in ("", " ", "\t"):
            m = re.match(r"(?:static )?func ([A-Za-z0-9_]+)", line)
            return m.group(1) if m else ""
        if i == 0:
            return ""
        i = code.rfind("\n", 0, i - 1) + 1


# Ratchets: name -> (ceiling, kind). `exact`: the measured count; `band`: the measured count plus
# room. The 25 changes to main.gd from 2026-11-13 (#688) to 2026-11-15 (#810), the three structural
# ones (#733, #781, #798) aside, added 431 lines, 18 functions, 97 `_build_*` lines and 4 flag reads
# in all: the bands hold about a day of that for the lines, the functions and the wiring, and about a
# week for the flag reads. New code goes to its owner (docs/architecture/extending.md); a structural
# change makes room. Measured on main 2026-11-15 (f0cdc155), in the comments.
RATCHETS = {
    "main.gd lines": (7448, "band"),  # 7,298 + 150 after TD-4 b2; 7,372 after b6, 7,381 after b7, 7,338 after b8, 7,324 after b9, 7,306 after b10, 7,291 after b11, 7,288 after b12 (TD-4: under 6,000 by TD-1's end and TD-4 b)
    "main.gd functions": (258, "band"),  # 252 + 6
    "main.gd _build_* lines": (1613, "band"),  # 1,573 + 40 after TD-4 b12 (the wiring of the kit is out; phase 2 next)
    "main.gd flags. reads": (470, "band"),  # 460 + 10 after TD-4 b12 (activities read their own; test flags in the harness)
    "main.gd private busy tests": (3, "exact"),  # _free_block, _story_free, _world_free, _ev_free (TD-1)
    # TD-4 b (docs/design/wiring-out-of-main.md): an activity of the kit wires itself and main.gd joins
    # it with `_join` (or `_install`, then `_add`); this counts the calls still wired by hand (the two
    # tours share one). Measured on b1's head (2026-11-15): 12; on b2's: 11; on b3's: 10; on b4's: 9; on b5's: 8; on b6's: 7; on b7's: 6; on b8's: 4 (Łuber and the deliveries, two); on b9's: 3; on b10's: 2; on b11's: 1; on b12's: 0 (the rescue line, the last). It stays at 0.
    "main.gd activities.add outside _add": (0, "exact"),
    "hud.card_pressed listeners": (2, "exact"),  # story_quests.gd, first10.gd (TD-16)
    "Polish literals outside sign scripts": (1125, "band"),  # 1,105 + 20 (TD-19: spoken lines go to dialogue.json)
    # TD-17 (architecture audit H1, 2026-11-30): 43 on 2026-11-12 (dictionaries only), 76 of that kind
    # on 38754de; with plain fields (`wallet.zl +=`, 25) and in-place calls (`.erase(`, 9): 110 on 54d0e72.
    # A section with get/set/bump (wave 3) lowers it. 104 on 2026-12-04 (Astra S1 #3: tajny_klient.gd
    # writes its run's keys in one merge). 103 on 2026-12-07 (#1434: first10 marks through one `_keep`). 102 on 2026-12-10 (the beta card's beta_pick write retired).
    # 99 on 2026-12-24 (Za deckami gone; its follower in Smoła keeps two values, not five).
    # The napkin tick, radio unlock and Tajny checkpoint now stage through wallet.gd.
    "wallet writes outside wallet.gd": (94, "exact"),
    "wallet.gd public vars": (43, "exact"),  # top-level `var` without `_` (45 with _extra and _saved_frame)
}


def blank(text: str) -> tuple[str, str, list[tuple[int, str]]]:
    """The script's text with comments blanked (`nocomment`), with strings blanked too (`code`), and its
    string literals outside comments with their line. Lines keep their numbers in both texts."""
    code, nocomment, strings = [], [], []
    i, n, line = 0, len(text), 1
    while i < n:
        c = text[i]
        if c == "#":
            j = text.find("\n", i)
            j = n if j < 0 else j
            code.append(" " * (j - i))
            nocomment.append(" " * (j - i))
            i = j
            continue
        if c in "\"'":
            q = text[i:i + 3] if text[i:i + 3] in ('"""', "'''") else c
            j = i + len(q)
            while j < n and not text.startswith(q, j):
                if text[j] == "\\":
                    j += 1
                elif text[j] == "\n" and len(q) == 1:
                    break
                j += 1
            j = min(n, j + len(q))
            body = text[i:j]
            strings.append((line, body))
            kept = re.sub(r"[^\n]", " ", body)
            closed = len(body) >= 2 * len(q) and body.endswith(q)
            code.append(q + kept[len(q):-len(q)] + q if closed else kept)
            nocomment.append(body)
            line += body.count("\n")
            i = j
            continue
        if c == "\n":
            line += 1
        code.append(c)
        nocomment.append(c)
        i += 1
    return "".join(nocomment), "".join(code), strings


def joins_by_hand(code: str) -> int:
    """`activities.add(` in main.gd outside its function `_add`: the activities still wired by hand."""
    n, inside = 0, False
    for line in code.split("\n"):
        if m := re.match(r"^(?:static )?func ([A-Za-z0-9_]+)", line):
            inside = m.group(1) == "_add"
        if not inside:
            n += len(re.findall(r"\bactivities\.add\s*\(", line))
    return n


def build_lines(code: str) -> int:
    """Lines of main.gd's `_build_*` functions, each from its `func` line to the next function, less the
    blank and doc-comment lines that end it (the next function's doc)."""
    lines = code.split("\n")
    starts = [(i, m.group(1)) for i, l in enumerate(lines) if (m := re.match(r"^(?:static )?func ([A-Za-z0-9_]+)", l))]
    starts.append((len(lines), ""))
    total = 0
    for (i, name), (j, _) in zip(starts, starts[1:]):
        if name.startswith("_build_"):
            k = j
            while k > i and lines[k - 1].strip() == "":
                k -= 1
            total += k - i
    return total


@functools.lru_cache(maxsize=None)  # the selftest checks the same scripts 40 times
def script_facts(rel: str, text: str, main_thread: frozenset = frozenset()) -> tuple[tuple[str, ...], tuple[tuple[str, int], ...]]:
    """One script's boundary problems, and what it adds to the ratchets' counts. `main_thread` holds
    the (script, function) pairs allowed a worker-unsafe call."""
    nocomment, code, strings = blank(text)
    found = []
    if worker_script(rel):
        for m in WORKER_CALL.finditer(code):
            inside = function_around(code, m.start())
            if (rel, inside) not in main_thread:
                line = code.count("\n", 0, m.start()) + 1
                where = f"in {inside}()" if inside else "outside any function"
                found.append(f"a worker-unsafe call ({m.group(0).strip(' (')}) in sector build code {where}, "
                        f"not in {WORKER_LIST}: game/scripts/{rel}:{line}")
    if rel == "map_builder.gd":
        for w in height_reader_writes(code):
            found.append(f"a height reader writes (TD-31, HEIGHT_FALLBACKS): game/scripts/map_builder.gd {w}")
    for name, pattern, on_strings, allowed in BOUNDARIES:
        if rel in allowed:
            continue
        for m in re.finditer(pattern, nocomment if on_strings else code):
            line = (nocomment if on_strings else code).count("\n", 0, m.start()) + 1
            found.append(f"{name}: game/scripts/{rel}:{line}")
    own = {"hud.card_pressed listeners": len(re.findall(r"\bcard_pressed\.connect\s*\(", code))}
    sign = rel in SIGN_SCRIPTS or rel.startswith("landmarks/") or re.search(
            r'^extends\s+"res://scripts/place\.gd"', text, re.M) is not None
    if rel == "wallet.gd":
        own["wallet.gd public vars"] = len(re.findall(r"^(?:static )?var [A-Za-z]", code, re.M))
    else:
        own["wallet writes outside wallet.gd"] = len(WALLET_WRITE.findall(code))
    if not sign:
        own["Polish literals outside sign scripts"] = sum(1 for _, s in strings if POLISH.search(s))
    if rel == "main.gd":
        own["main.gd lines"] = text.count("\n")
        own["main.gd functions"] = len(re.findall(r"^(?:static )?func ", code, re.M))
        own["main.gd _build_* lines"] = build_lines(code)
        own["main.gd activities.add outside _add"] = joins_by_hand(code)
        own["main.gd flags. reads"] = len(re.findall(r"\bflags\.[a-z_]+", code))
        own["main.gd private busy tests"] = len(re.findall(
                r"^(?:static )?func _(?:[a-z_]+_free|free_block)\s*\(", code, re.M))
    return tuple(found), tuple(own.items())


def chain_problems(scripts_dir: pathlib.Path, scripts: list[str]) -> list[str]:
    """Rule 5: the depth and length of every script's `extends` chain, and the landmark parts' pattern."""
    problems = []
    texts = {rel: (scripts_dir / rel).read_text(encoding="utf-8") for rel in scripts}
    classes = {}
    for rel, text in texts.items():
        m = re.search(r"^class_name\s+(\w+)", text, re.M)
        if m:
            classes[m.group(1)] = rel

    def parent(rel: str) -> str | None:
        m = re.search(r'^extends\s+"res://scripts/([^"]+)"', texts[rel], re.M)
        if m:
            return m.group(1) if m.group(1) in texts else None
        m = re.search(r"^extends\s+(\w+)\s*$", texts[rel], re.M)
        return classes.get(m.group(1)) if m else None

    for rel in scripts:
        chain = [rel]
        up = parent(rel)
        while up and up not in chain:
            chain.append(up)
            up = parent(up)
        lines = sum(texts[c].count("\n") + 1 for c in chain)
        if len(chain) > MAX_EXTENDS_DEPTH:
            problems.append(f"game/scripts/{rel} extends a chain {len(chain)} scripts deep, over {MAX_EXTENDS_DEPTH} "
                    f"({' -> '.join(chain[:6])}{' ...' if len(chain) > 6 else ''}): a new landmark part extends "
                    "landmarks/shared.gd (rule 5)")
        elif lines > MAX_CHAIN_LINES:
            problems.append(f"game/scripts/{rel}'s extends chain is {lines:,} lines, over {MAX_CHAIN_LINES:,}: "
                    "split it into its own part (rule 5)")
    host = texts.get("landmarks.gd", "")
    m = re.search(r"^const PARTS: Array\[String\] = \[(.*?)^\]", host, re.M | re.S)
    listed = re.findall(r'"([a-z0-9_]+)"', m.group(1)) if m else []
    if not m:
        problems.append("game/scripts/landmarks.gd has no `const PARTS: Array[String] = [...]` (rule 5)")
    parts = [rel for rel in scripts if rel.startswith("landmarks/") and rel not in LANDMARK_BASES]
    owner: dict[str, str] = {}
    for rel in parts:
        name = rel[len("landmarks/"):-3]
        if not re.search(r'^extends\s+"res://scripts/landmarks/shared\.gd"', texts[rel], re.M):
            problems.append(f"game/scripts/{rel} must extend \"res://scripts/landmarks/shared.gd\" (rule 5)")
        if name not in listed:
            problems.append(f"game/scripts/{rel} is not in landmarks.gd's PARTS (rule 5)")
        for _, fn in functions_at(texts[rel]):  # top-level `func` lines: no need to blank 150k lines
            if fn in owner:
                problems.append(f"func {fn} is in both game/scripts/{owner[fn]} and game/scripts/{rel}: one part, "
                        "or landmarks/shared.gd (rule 5)")
            owner.setdefault(fn, rel)
    for name in listed:
        if f"landmarks/{name}.gd" not in texts:
            problems.append(f"landmarks.gd's PARTS names {name}, and there is no game/scripts/landmarks/{name}.gd (rule 5)")
    # Every script of the game, not only the landmarks' own (2026-12-26): seven small ones preloaded a part
    # for a constant or two, and each part was compiled with main.tscn at the start.
    for rel in sorted(texts):
        # A preload line outside a comment (the code lines only: blanking every part is slow).
        code = "\n".join(ln.split("#", 1)[0] for ln in texts[rel].split("\n") if "preload" in ln)
        for part in parts:
            if re.search(r'\bpreload\s*\(\s*"res://scripts/' + re.escape(part) + '"', code):
                problems.append(f"game/scripts/{rel} preloads the part {part}: landmarks.gd loads the parts one at a "
                        "time (part_scripts), and what two parts or the game share goes to landmarks/shared.gd (rule 5)")
        for kit, users in RACE_ONLY.items():
            if rel not in users and f'"res://scripts/{kit}"' in code:
                problems.append(f"game/scripts/{rel} preloads {kit}, a race street's kit that loads with the race: "
                        "what a place shares with it goes to props.gd or place_kit.gd (rule 5, RACE_ONLY)")
    came = {rel: "" for rel in ["main.gd", *parts] if rel in texts}  # each script the start compiles: who brought it
    todo = list(came)
    while todo:
        rel = todo.pop()
        lines = "\n".join(ln.split("#", 1)[0] for ln in texts[rel].split("\n") if "preload" in ln or ln.startswith("extends"))
        for got in re.findall(r'\b(?:preload\s*\(\s*|extends\s+)"res://scripts/([^"]+\.gd)"', lines):
            if got in texts and got not in came:
                came[got] = rel
                todo.append(got)
    for late in OPENED_LATER:
        if late in came:
            chain = [late]
            while came[chain[-1]]:
                chain.append(came[chain[-1]])
            problems.append(f"game/scripts/{chain[1]} preloads {late}, and the start loads it ({' -> '.join(chain[::-1])}): "
                    "it loads when the player first opens it (rule 5, OPENED_LATER)")
        elif late not in texts:
            problems.append(f"OPENED_LATER names {late}, and there is no game/scripts/{late} (rule 5)")
    return problems


PLAY_PACKAGE = "com.olshanskysoft.nocnawarszawa"


def android_package_problems(root: pathlib.Path) -> list[str]:
    """Rule 6: the debug APK never shares the Play package id (the Nothing phone's failing updates).

    A test phone that holds a debug-signed build under the Play package id cannot take a Google Play
    update (INSTALL_FAILED_UPDATE_INCOMPATIBLE: the signatures differ) until the app is uninstalled.
    So the committed Android preset keeps the Play id, and tools/export_android.sh --apk sets a
    different DEV_PACKAGE (not the Play id, not empty) in its temporary copy of the preset."""
    problems = []
    presets, script = root / "game" / "export_presets.cfg", root / "tools" / "export_android.sh"
    try:
        cfg, sh = presets.read_text(encoding="utf-8"), script.read_text(encoding="utf-8")
    except OSError:
        return problems  # a --root copy without them (the selftest's) has nothing to check
    m = re.search(r'name="Android".*?package/unique_name="([^"]*)"', cfg, re.S)
    if not m or m.group(1) != PLAY_PACKAGE:
        problems.append(f"game/export_presets.cfg: the Android preset's package/unique_name must be {PLAY_PACKAGE} (Play has it) (rule 6)")
    dev = re.search(r"^DEV_PACKAGE=(\S+)", sh, re.M)
    if not dev or dev.group(1) == PLAY_PACKAGE or not dev.group(1).startswith(PLAY_PACKAGE + "."):
        problems.append(f"tools/export_android.sh needs DEV_PACKAGE={PLAY_PACKAGE}.<suffix> for --apk: a debug build under "
                        "the Play id blocks every Play update on that phone (rule 6)")
    if "package/unique_name=" not in sh or "$DEV_PACKAGE" not in sh.split("if (( apk ))", 1)[-1].split("else", 1)[0]:
        problems.append("tools/export_android.sh --apk does not set the preset's package id to $DEV_PACKAGE (rule 6)")
    return problems


def front_matter_problems(root: pathlib.Path) -> list[str]:
    """Every skill and agent file starts with `---`, has `name:` and `description:`, and an unquoted
    description has no `: ` and no leading quote (strict YAML rejects both)."""
    out = []
    base = root / ".claude"
    for path in sorted(base.glob("skills/*/SKILL.md")) + sorted(base.glob("agents/*.md")):
        lines = path.read_text(encoding="utf-8").split("\n")
        head = lines[1:lines.index("---", 1)] if lines[0] == "---" and "---" in lines[1:] else None
        rel = path.relative_to(root).as_posix()
        if head is None:
            out.append(f"{rel} has no `---` front matter")
            continue
        desc = [l[12:].strip() for l in head if l.startswith("description:")]
        if not any(l.startswith("name:") for l in head) or not desc:
            out.append(f"{rel} needs `name:` and `description:` in its front matter")
        elif desc[0][:1] in ("'", '"') and desc[0][-1:] != desc[0][:1] or (desc[0][:1] not in ("'", '"', ">", "|") and ": " in desc[0]):
            out.append(f"{rel}: quote the description (a `: ` or a stray quote breaks YAML)")
    return out


def run(root: pathlib.Path) -> tuple[list[str], list[str], dict, int]:
    """The problems, the warnings, the ratchets' counts and the number of scripts for the repo at `root`."""
    scripts_dir = root / "game" / "scripts"
    arch = root / "docs" / "architecture"
    problems, warns = front_matter_problems(root), []
    named = set()
    for page in PAGES:
        path = arch / page
        if not path.exists():
            problems.append(f"missing page docs/architecture/{page}")
            continue
        text = path.read_text(encoding="utf-8")
        named.update(re.findall(r"`([A-Za-z0-9_/]+\.gd)`", text))
        # Tree diagrams list scripts without backticks.
        named.update(re.findall(r"\b([A-Za-z0-9_]+(?:/[A-Za-z0-9_]+)*\.gd)\b", text))
        # A folder named in the tree ("police/") covers the scripts in it.
        named.update(f"{d}/" for d in re.findall(r"\b([a-z_]+)/(?=\s)", text))
    scripts = sorted(p.relative_to(scripts_dir).as_posix() for p in scripts_dir.rglob("*.gd"))
    for rel in scripts:
        top = rel.split("/")[0] + "/" if "/" in rel else ""
        if rel in named or (top and top in named):
            continue
        problems.append(f"game/scripts/{rel} is not named in docs/architecture/{' or '.join(PAGES)}")
    for page in arch.glob("*.md"):
        for link in re.findall(r"\]\(([a-z0-9_-]+\.md)\)", page.read_text(encoding="utf-8")):
            if not (arch / link).exists():
                problems.append(f"docs/architecture/{page.name} links to missing {link}")

    # 3. The worker list: each entry's function must still be there.
    main_thread: set[tuple[str, str]] = set()
    listed = root / WORKER_LIST
    try:
        import json
        entries = json.loads(listed.read_text(encoding="utf-8"))["main_thread"]
    except (OSError, ValueError, KeyError, TypeError) as e:
        problems.append(f"{WORKER_LIST} unreadable: {e}")
        entries = []
    for e in entries:
        rel, fn = str(e.get("script", "")), str(e.get("func", ""))
        path = scripts_dir / rel
        if not worker_script(rel):
            problems.append(f"{WORKER_LIST}: {rel} is not a sector build script (WORKER_SCRIPTS)")
        elif not path.exists() or fn not in [n for _, n in functions_at(blank(path.read_text(encoding="utf-8"))[1])]:
            problems.append(f"{WORKER_LIST}: no func {fn} in game/scripts/{rel} (renamed or gone: fix the list)")
        elif not str(e.get("why", "")).strip():
            problems.append(f"{WORKER_LIST}: {rel} {fn} says no `why` (where it runs on the main thread)")
        main_thread.add((rel, fn))

    # 2. Boundaries, and the counts the ratchets read, in one pass over the scripts.
    counts = dict.fromkeys(RATCHETS, 0)
    for rel in scripts:
        found, own = script_facts(rel, (scripts_dir / rel).read_text(encoding="utf-8"), frozenset(main_thread))
        problems.extend(found)
        for k, v in own:
            counts[k] += v
    project = root / "game" / "project.godot"
    if project.exists():
        section = ""
        for line in project.read_text(encoding="utf-8").split("\n"):
            if line.startswith("["):
                section = line.strip()
            elif section == "[autoload]" and "=" in line:
                name, value = line.split("=", 1)
                if not value.strip().strip('"').lstrip("*").startswith("res://addons/"):
                    problems.append(f"an autoload of the game's own: game/project.godot [autoload] {name.strip()}")

    # 5. Script chains.
    problems.extend(chain_problems(scripts_dir, scripts))

    # 6. The debug APK's own package id.
    problems.extend(android_package_problems(root))

    # 4. Ratchets.
    for name, (ceiling, kind) in RATCHETS.items():
        n = counts[name]
        if n > ceiling:
            why = "a band: the new code goes to its owner (docs/architecture/extending.md), or a structural " \
                    "change makes room; never raise it" if kind == "band" else "it may go down, not up"
            problems.append(f"ratchet {name}: {n:,} over {ceiling:,} ({why})")
        elif n < ceiling and kind == "exact":
            warns.append(f"ratchet {name} is {n:,}, under {ceiling:,}: write {n} in RATCHETS (tools/check_architecture.py)")

    return problems, warns, counts, len(scripts)


def selftest() -> int:
    """Each rule catches its break, and comments, strings and the allowed scripts pass: on a copy of the
    repo's scripts, their pages and project.godot in a temporary folder, one break at a time."""
    import shutil
    import tempfile
    tmp = pathlib.Path(tempfile.mkdtemp(prefix="check_architecture_"))
    try:
        (tmp / ".claude" / "agents").mkdir(parents=True)
        bad = tmp / ".claude" / "agents" / "x.md"
        bad.write_text("---\nname: x\ndescription: Use for X: Y\n---\n", encoding="utf-8")
        wrong = [] if front_matter_problems(tmp) else ["front matter: `Use for X: Y` was not caught"]
        bad.write_text('---\nname: x\ndescription: "Use for X: Y"\n---\n', encoding="utf-8")
        wrong += front_matter_problems(tmp)
        shutil.copytree(ROOT / "game" / "scripts", tmp / "game" / "scripts", ignore=shutil.ignore_patterns("*.uid"))
        shutil.copytree(ROOT / "docs" / "architecture", tmp / "docs" / "architecture")
        shutil.copy(ROOT / "game" / "project.godot", tmp / "game" / "project.godot")
        (tmp / WORKER_LIST).parent.mkdir(parents=True)
        shutil.copy(ROOT / WORKER_LIST, tmp / WORKER_LIST)
        problems, base_warns, base, _ = run(tmp)
        failed = wrong + [f"the copy itself: {p}" for p in problems]
        scripts = tmp / "game" / "scripts"
        landmark = sorted(p.relative_to(scripts).as_posix() for p in (scripts / "landmarks").glob("*.gd"))[0]
        place = sorted(p.relative_to(scripts).as_posix() for p in scripts.glob("*.gd")
                if re.search(r'^extends\s+"res://scripts/place\.gd"', p.read_text(encoding="utf-8"), re.M))[0]

        def over(name: str) -> int:
            """How many more of a ratchet's things put it one over its number."""
            return RATCHETS[name][0] - base[name] + 1

        lines = "\n".join(f"# filler {i}" for i in range(over("main.gd lines")))
        funcs = "\n".join(f"func _selftest_{i}() -> void:\n\tpass" for i in range(over("main.gd functions")))
        build = "func _build_selftest() -> void:\n" + "\n".join("\tpass" for _ in range(over("main.gd _build_* lines")))
        reads = "func _selftest_reads() -> void:\n" + "\n".join(
                f"\tprint(flags.f{i})" for i in range(over("main.gd flags. reads")))
        busy = "\n".join(f"func _selftest_{chr(97 + i % 26) * (1 + i // 26)}_free() -> bool:\n\treturn true"
                for i in range(over("main.gd private busy tests")))
        cards = "func _selftest_cards() -> void:\n" + "\n".join(
                "\tcard_pressed.connect(_selftest_cards)" for _ in range(over("hud.card_pressed listeners")))
        polish = "func _selftest_words() -> void:\n" + "\n".join(
                f'\tprint("Zażółć {i}")' for i in range(over("Polish literals outside sign scripts")))
        few_polish = "func _selftest_words() -> void:\n" + "\n".join(f'\tprint("Zażółć {i}")' for i in range(40))
        # (file, text added at its end, what must be printed: the start of the one new problem, "WARN" for one new
        # warning, "" for nothing new, or "same <ratchet>" for a count that must not move). hud.gd stands for any script that is not an owner and not a sign script.
        cases = [
            ("hud.gd", "\nfunc _selftest() -> void:\n\tvar c := ConfigFile.new()\n", "ConfigFile.new() outside"),
            ("hud.gd", "\nconst W := \"res://data/dialogue.json\"\n", "dialogue.json read outside"),
            ("hud.gd", "\n# ConfigFile.new() in a comment\nconst T := \"ConfigFile.new()\"\n", ""),
            ("hud.gd", "\nfunc _selftest() -> void:\n\tAudioServer.set_bus_volume_db(0, 0.0)\n", "an AudioServer bus change"),
            ("hud.gd", "\nfunc _selftest() -> float:\n\treturn AudioServer.get_time_since_last_mix()\n", ""),
            ("sfx.gd", "\nfunc _selftest() -> void:\n\tAudioServer.set_bus_volume_db(0, 0.0)\n", ""),
            ("hud.gd", "\nfunc _selftest() -> void:\n\tInput.vibrate_handheld(40)\n", "Input.vibrate_handheld outside"),
            ("hud.gd", "\nfunc _selftest() -> Node:\n\treturn get_node(\"/root/Main\")\n", "an absolute node path"),
            ("hud.gd", "\nfunc _selftest() -> Node:\n\treturn $\"/root/Main\"\n", "an absolute node path"),
            ("hud.gd", "\nfunc _selftest() -> Node:\n\treturn get_node(\"Main/Car\")\n", ""),
            ("hud.gd", "\nfunc _selftest(h) -> void:\n\th.abort_pressed.connect(_selftest)\n", "hud.abort_pressed heard"),
            ("main.gd", "\n" + lines + "\n", "ratchet main.gd lines"),
            ("main.gd", "\n" + funcs + "\n", "ratchet main.gd functions"),
            ("main.gd", "\n" + build + "\n", "ratchet main.gd _build_* lines"),
            ("main.gd", "\n" + reads + "\n", "ratchet main.gd flags. reads"),
            ("main.gd", "\n" + busy + "\n", "ratchet main.gd private busy tests"),
            ("main.gd", "\nfunc _free_selftest_spot() -> bool:\n\treturn true\n", "same main.gd private busy tests"),
            ("main.gd", "\nfunc _selftest_join(a) -> void:\n\tactivities.add(a)\n", "ratchet main.gd activities.add outside _add"),
            ("main.gd", "\nfunc _selftest_join(a) -> void:\n\t# activities.add(a)\n\tprint(\"activities.add(a)\")\n",
                "same main.gd activities.add outside _add"),
            ("hud.gd", "\n" + cards + "\n", "ratchet hud.card_pressed listeners"),
            ("hud.gd", "\n" + polish + "\n", "ratchet Polish literals"),
            (landmark, "\n" + few_polish + "\n", ""),
            (place, "\n" + few_polish + "\n", ""),
            ("hud.gd", "\n# Zażółć\nfunc _selftest() -> void:\n\tpass # gęślą jaźń\n", ""),
            ("selftest_new.gd", "extends Node\n", "game/scripts/selftest_new.gd is not named"),
            ("../project.godot", "\n[autoload]\n\nGame=\"*res://scripts/main.gd\"\n", "an autoload of the game's own"),
            ("../project.godot", "\n[autoload]\n\nTool=\"*res://addons/selftest/tool.gd\"\n", ""),
            ("", "under", "WARN"),  # an exact ratchet whose number is above the count
            # The worker rule: each call in a build script outside the list, then what passes.
            ("facade_kit.gd", "\nfunc _selftest() -> void:\n\tvar m = load(\"res://x.tres\")\n", "a worker-unsafe call (load)"),
            (landmark, "\nfunc _selftest() -> void:\n\tvar m = ResourceLoader.load(\"res://x.tres\")\n",
                "a worker-unsafe call (ResourceLoader.load)"),
            ("map_builder.gd", "\nfunc _selftest(m: ArrayMesh) -> Array:\n\treturn m.surface_get_arrays(0)\n",
                "a worker-unsafe call (surface_get_arrays)"),
            ("city_barriers.gd", "\nfunc _selftest(t: Texture2D) -> Image:\n\treturn t.get_image()\n", "a worker-unsafe call (get_image)"),
            ("house_types.gd", "\nfunc _selftest(m: Mesh) -> PackedVector3Array:\n\treturn m.get_faces()\n", "a worker-unsafe call (get_faces)"),
            ("landmarks.gd", "\nvar _selftest_res = load(\"res://x.tres\")\n", "a worker-unsafe call (load) in sector build code outside"),
            ("facade_kit.gd", "\n# load(\"res://x.tres\") in a comment\nconst _SELFTEST := preload(\"res://scripts/gpu_quirks.gd\")\n"
                "func _selftest(r) -> void:\n\tr.load(\"x\")\n\tprint(\"surface_get_arrays(0)\")\n", ""),
            ("map_builder.gd", "\nfunc set_tree_detail_selftest() -> void:\n\tpass\n", ""),
            # TD-31: a height reader that writes a member, or calls a builder, fails; a local passes.
            ("map_builder.gd", "\nfunc terrain_height_selftest() -> void:\n\tpass\n", ""),
            ("map_builder.gd", "\nvar _selftest_memo := {}\nfunc _over_tunnel(x: float, z: float) -> bool:\n\t_selftest_memo[x] = z\n\treturn false\n",
                "a height reader writes (TD-31, HEIGHT_FALLBACKS): game/scripts/map_builder.gd _over_tunnel(): _selftest_memo"),
            ("map_builder.gd", "\nfunc sunk_level(sk: Dictionary, p: Vector2) -> float:\n\t_load_sunken()\n\treturn 0.0\n",
                "a height reader writes (TD-31, HEIGHT_FALLBACKS): game/scripts/map_builder.gd sunk_level(): _load_sunken"),
            ("hud.gd", "\nfunc _selftest(m: ArrayMesh) -> Array:\n\treturn m.surface_get_arrays(0)\n", ""),
            ("../tools/worker_main_thread.json", "a gone func", "game/tools/worker_main_thread.json: no func _selftest_gone"),
            ("../tools/worker_main_thread.json", "no why", "game/tools/worker_main_thread.json: map_builder.gd _make_shared says no `why`"),
            # The wallet ratchets: one write of each kind over the number, and what passes.
            ("hud.gd", "\nfunc _selftest(wallet) -> void:\n\twallet.jobs[\"x\"] = 1\n", "ratchet wallet writes outside"),
            ("hud.gd", "\nfunc _selftest(wallet) -> void:\n\twallet.zl += 5\n", "ratchet wallet writes outside"),
            ("hud.gd", "\nfunc _selftest(main) -> void:\n\tmain.wallet.best[\"a\"][\"b\"] = 1\n", "ratchet wallet writes outside"),
            ("hud.gd", "\nfunc _selftest(wallet) -> void:\n\twallet.eggs.erase(\"x\")\n", "ratchet wallet writes outside"),
            ("hud.gd", "\nfunc _selftest(wallet) -> bool:\n\tvar a = wallet.zl >= 5 and wallet.jobs[\"x\"] == 1 and wallet.zl != 2\n"
                "\twallet.save()\n\t# wallet.zl = 0\n\tself._wallet.size = Vector2.ZERO\n\treturn a\n", "same wallet writes outside wallet.gd"),
            ("wallet.gd", "\nfunc _selftest() -> void:\n\tjobs[\"x\"] = 1\n", "same wallet writes outside wallet.gd"),
            ("wallet.gd", "\nvar selftest_field := 0\n", "ratchet wallet.gd public vars"),
            ("wallet.gd", "\nvar _selftest_field := 0\n", "same wallet.gd public vars"),
            # Rule 5, script chains: a part back on the old chain, a function in two parts, a part preloaded.
            ("landmarks/row_237.gd", "rechain", "any:game/scripts/landmarks/row_237.gd extends a chain 5 scripts deep"),
            ("landmarks/row_237.gd", "\nfunc _build_kemal(_s: Dictionary) -> void:\n\tpass\n", "func _build_kemal is in both"),
            ("landmarks/row_237.gd", "\nconst _SELFTEST_PART := preload(\"res://scripts/landmarks/centre.gd\")\n",
                "game/scripts/landmarks/row_237.gd preloads the part landmarks/centre.gd"),
            ("eggs.gd", "\nconst _SELFTEST_PART := preload(\"res://scripts/landmarks/river.gd\")\n",
                "game/scripts/eggs.gd preloads the part landmarks/river.gd"),
            ("main.gd", "\nconst _SELFTEST_LATE := preload(\"res://scripts/lounge.gd\")\n", "any:game/scripts/main.gd preloads lounge.gd"),
            ("lang.gd", "\nconst _SELFTEST_LATE := preload(\"res://scripts/chair_match.gd\")\n",
                "any:game/scripts/lang.gd preloads chair_match.gd, and the start loads it ("),
            ("chair_match.gd", "\nconst _SELFTEST_LATE := preload(\"res://scripts/pong_match.gd\")\n", ""),
            ("main.gd", "\nconst _SELFTEST_RACE := preload(\"res://scripts/street_parts.gd\")\n", "any:game/scripts/main.gd preloads street_parts.gd"),
            ("landmarks/row_237.gd", "\n# preload(\"res://scripts/landmarks/centre.gd\") in a comment\n", ""),
        ]
        for rel, change, want in cases:
            if change == "under":
                name = "hud.card_pressed listeners"
                kept = RATCHETS[name]
                RATCHETS[name] = (base[name] + 1, "exact")
                problems, warns, counts, _ = run(tmp)
                RATCHETS[name] = kept
            else:
                path = scripts / rel
                old = path.read_text(encoding="utf-8") if path.exists() else None
                if change == "a gone func":
                    new = old.replace('"main_thread": [', '"main_thread": [\n\t\t{"script": "map_builder.gd", '
                            '"func": "_selftest_gone", "why": "a renamed function"},')
                elif change == "rechain":
                    new = old.replace('extends "res://scripts/landmarks/shared.gd"', 'extends "res://scripts/landmarks/row_236.gd"', 1)
                elif change == "no why":
                    new = re.sub(r'("func": "_make_shared",\s*"why": )"[^"]*"', r'\1""', old)
                else:
                    new = (old or "") + change
                assert new != old, f"selftest case {rel} {change[:30]!r} changed nothing"
                path.write_text(new, encoding="utf-8")
                problems, warns, counts, _ = run(tmp)
                if old is None:
                    path.unlink()
                else:
                    path.write_text(old, encoding="utf-8")
            new_warns = [w for w in warns if w not in base_warns]
            if want == "WARN":
                said = f"ratchet {name} is {base[name]:,}, under {base[name] + 1:,}:"
                ok = not problems and any(w.startswith(said) for w in warns)
            elif want.startswith("any:"):
                ok = any(p.startswith(want[4:]) for p in problems)
            elif want.startswith("same "):
                ok = counts[want[5:]] == base[want[5:]]
            elif want.startswith("ratchet "):
                # Text added to main.gd may also fill a band beside the one the case is about.
                ok = any(p.startswith(want) for p in problems) and all(p.startswith("ratchet ") for p in problems)
            elif want:
                ok = len(problems) == 1 and problems[0].startswith(want) and not new_warns
            else:
                ok = not problems and not new_warns
            if not ok:
                failed.append(f"{rel or 'RATCHETS'} (wanted {want or 'nothing'}): problems {problems}, new warnings {new_warns}")
        for f in failed:
            print(f"check_architecture selftest: {f}")
        print(f"check_architecture selftest: {'FAIL' if failed else 'OK'} ({len(cases)} cases)")
        return 1 if failed else 0
    finally:
        safe_rmtree(tmp, tempfile.gettempdir(), ignore_errors=True)


def main() -> int:
    root = ROOT
    for a in sys.argv[1:]:
        if a == "--selftest":
            return selftest()
        if a.startswith("--root="):
            root = pathlib.Path(a.split("=", 1)[1]).resolve()
    problems, warns, counts, nscripts = run(root)
    shown = ", ".join(f"{k} {counts[k]:,}/{RATCHETS[k][0]:,}" for k in RATCHETS)
    print(f"check_architecture counts: {nscripts} scripts, {len(PAGES)} pages, "
            f"{len(BOUNDARIES) + 2} boundaries at zero, ratchets {shown}")
    if problems:
        for p in problems:
            print(f"check_architecture: {p}")
        print(f"check_architecture: FAIL ({len(problems)})")
        return 1
    for w in warns:
        print(f"check_architecture: WARN {w}")
    print("check_architecture: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
