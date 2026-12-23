#!/usr/bin/env python3
"""Ratchet: the interface's colours come from the UI kit (docs/design/ui-kit.md).

    python3 -I tools/check_ui_kit.py [--list]

Every card, button, chip and text colour on screen is a constant of game/scripts/ui_kit.gd (F
2026-11-19: "one style ... no different elements"). The UI scripts below still hold their own
colour literals from before the kit (`Color("#...")` and `Color(r, g, b[, a])` written out);
BASELINE names how many each may have. The check fails when a script has more than its line
allows (use a UiKit constant, or add a token to the kit and the design doc), when it has fewer
(lower its line: the numbers only fall), when a game script makes a StyleBoxFlat and is neither
in BASELINE nor OUTSIDE, when the kit loses a token the design doc names, and when a game script
writes an English ordinal badge ("1ST", "2ND": UI-F20, races name their place with Lang.place_badge,
"1/2", the same in both languages).
Prints `check_ui_kit: OK` and `check_ui_kit counts: ...`, exits 0; or the problems, exits 1.
--list prints every script's count, for writing BASELINE.
The v2 UI font (game/fonts/ui, ui_kit.gd FONT_FILES) must be there with its OFL licence and import
file, cover every Polish and Ukrainian letter, and sit outside every export exclude_filter; no game
script loads a font from res://addons/ (addons/autopilot is left out of the phone builds).
No function draws immediate-mode text (draw_string, draw_string_outline, draw_char, draw_multiline_string)
with the v2 font, directly or through a helper that returns UiKit.font_for, unless the script calls
UiKit.warm_fonts first (IMMEDIATE_FONT, 14 Dec:
the onboarding cue drawn that way came out as solid white blocks on the A56; Plex in Labels and
Buttons is fine). Lift the rule only with a phone check that shows Plex draw_string on Android.
--measure (design system v2, phase 0): every script that styles controls (a theme override), in or
out of BASELINE, with its colour literals and theme overrides: the real size of the move to the kit.
"""
import fnmatch
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SCRIPTS = ROOT / "game" / "scripts"
KIT = SCRIPTS / "ui_kit.gd"
DOC = ROOT / "docs" / "design" / "ui-kit.md"

LITERAL = re.compile(r'Color\("#[0-9a-fA-F]{6,8}"\)|Color\(\s*[0-9.]+\s*,\s*[0-9.]+\s*,\s*[0-9.]+\s*(?:,\s*[0-9.]+\s*)?\)')
STYLEBOX = re.compile(r"StyleBoxFlat\.new\(\)")
ORDINAL = re.compile(r'"[1-9](?:ST|ND|RD|TH)"')
OVERRIDE = re.compile(r"add_theme_(?:color|font_size|font|stylebox|constant)_override\(")

# script (relative to game/scripts): colour literals it may still hold. Falls as screens move onto
# the kit (steps 1 to 4 of the design doc); a 3D scene's own light colours count too until they
# move to a named palette of that scene.
CHAIR_UI = ("hud", "menu", "garage", "board_sheet", "appeal_sheet")

BASELINE = {
    **{f"chair3d/{name}.gd": 0 for name in CHAIR_UI},
    "hud.gd": 34,
    "full_map.gd": 7,
    "quests_screen.gd": 1,
    "settings_panel.gd": 0,
    "garage_card.gd": 0,
    "notebook_page.gd": 0,
    "fotka.gd": 0,
    "bubbles.gd": 0,
    "title.gd": 4,
    "club.gd": 110,
    "police/police_balloon.gd": 25,
    "first10.gd": 3,
    "gamepad.gd": 1,
}

# scripts that make a StyleBoxFlat but are not interface: why.
OUTSIDE = {
    "ui_kit.gd": "the kit itself",
    # F's spec (2026-12-17): the 3D match looks like his own padel game and never like the city's HUD.
    "padel3d/match_hud.gd": "the 3D padel's own look",
    "padel3d/menus.gd": "the 3D padel's own look",
    "padel3d/menu_icons.gd": "the 3D padel's own look",
}

# tokens the design doc names; the kit must keep them.
TOKENS = ("CARD", "RAISED", "GLASS", "EDGE", "EDGE_STRONG", "INK", "SUB", "FAINT", "GOLD",
          "GOLD_TINT", "ON_GOLD", "ALERT", "GO", "POLICE", "HEAT", "NEON_PINK", "NEON_CYAN",
          "T_BANNER", "T_CLOCK", "T_TITLE", "T_BODY", "T_SUB", "T_LABEL", "R_SMALL", "R_CARD",
          # design system v2 (13 Dec): docs/design/ui-kit.md section 6
          "ALERT_TEXT", "POLICE_TEXT", "ON_ALERT", "RAIL", "CUT", "NAV_TIP", "NAV_CAR", "T_META", "T_NAME", "T_HINT", "T_SCREEN", "T_SPEED", "HIT_MIN", "BUTTON_H", "PRIMARY_H")
GAME = ROOT / "game"
PRESETS = GAME / "export_presets.cfg"
FONT_LOAD = re.compile(r'(?:load|preload)\(\s*"res://addons/[^"]*\.(?:ttf|otf|woff2?)"')
# every letter the game's three languages need beyond ASCII (Polish, Ukrainian)
POLISH = "ąćęłńóśźżĄĆĘŁŃÓŚŹŻ"
LETTERS = POLISH + "абвгґдеєжзиіїйклмнопрстуфхцчшщьюяАБВГҐДЕЄЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЬЮЯ'"


def cmap(path: pathlib.Path) -> set:
    """The code points a TrueType font maps (cmap formats 4 and 12)."""
    import struct
    d = path.read_bytes()
    n = struct.unpack(">H", d[4:6])[0]
    tables = {d[12 + 16 * i:16 + 16 * i].decode("latin-1"): struct.unpack(">II", d[20 + 16 * i:28 + 16 * i])
              for i in range(n)}
    if "cmap" not in tables:
        return set()
    off = tables["cmap"][0]
    cps = set()
    for i in range(struct.unpack(">H", d[off + 2:off + 4])[0]):
        sub = off + struct.unpack(">I", d[off + 8 + 8 * i:off + 12 + 8 * i])[0]
        fmt = struct.unpack(">H", d[sub:sub + 2])[0]
        if fmt == 4:
            seg2 = struct.unpack(">H", d[sub + 6:sub + 8])[0]
            ends = struct.unpack(">%dH" % (seg2 // 2), d[sub + 14:sub + 14 + seg2])
            starts = struct.unpack(">%dH" % (seg2 // 2), d[sub + 16 + seg2:sub + 16 + 2 * seg2])
            for a, b in zip(starts, ends):
                cps.update(range(a, b + 1))
        elif fmt == 12:
            for g in range(struct.unpack(">I", d[sub + 12:sub + 16])[0]):
                a, b, _ = struct.unpack(">III", d[sub + 16 + 12 * g:sub + 28 + 12 * g])
                cps.update(range(a, b + 1))
    return cps


def font_problems(kit: str) -> list:
    out = []
    m = re.search(r'^const FONT_DIR := "res://([^"]+)"', kit, re.M)
    files = re.findall(r'\d+: "([^"]+\.ttf)"', (re.search(r"^const FONT_FILES := \{[^}]*\}", kit, re.M) or [""])[0])
    if not m or not files:
        return ["ui_kit.gd lost FONT_DIR or FONT_FILES (the v2 UI font)"]
    folder = GAME / m.group(1)
    serif = "IBMPlexSerif-Bold.ttf"
    serif_license = "OFL.txt"
    if f'const WORDMARK_FONT := "{serif}"' not in kit:
        out.append("ui_kit.gd must register IBM Plex Serif Bold for the wordmark")
    ofl = folder / serif_license
    if not ofl.is_file() or "SIL OPEN FONT LICENSE" not in ofl.read_text(encoding="utf-8"):
        out.append("IBM Plex Serif Bold is missing its SIL Open Font License")
    files.append(serif)
    if not (folder / "OFL.txt").exists():
        out.append("%s has no OFL.txt: the font's licence ships with it" % folder.relative_to(ROOT))
    for name in files:
        f = folder / name
        if not f.exists():
            out.append("the UI font %s is missing" % f.relative_to(ROOT))
            continue
        if not (folder / (name + ".import")).exists():
            out.append("%s has no .import file: open the project once (godot --headless --import)" % f.relative_to(ROOT))
        codepoints = cmap(f)
        letters = POLISH if name == serif else LETTERS
        lacks = [ch for ch in letters if ord(ch) not in codepoints]
        if lacks:
            out.append("the UI font %s lacks %s" % (name, "".join(lacks)))
    rel = m.group(1)
    font_paths = [rel + name for name in files + [serif_license]]
    if not PRESETS.is_file():
        out.append("export presets missing")
        return out
    for line in PRESETS.read_text(encoding="utf-8").splitlines():
        if line.startswith("export_filter=") and line != 'export_filter="all_resources"':
            out.append("verify UI font inclusion for the selective export preset")
        if line.startswith("exclude_filter="):
            patterns = line.split("=", 1)[1].strip('"').split(",")
            for path in font_paths:
                if any(fnmatch.fnmatchcase(path, pat.strip()) for pat in patterns):
                    out.append(f"export exclude_filter drops {path}")
    for name in CHAIR_UI:
        code = (SCRIPTS / f"chair3d/{name}.gd").read_text(encoding="utf-8")
        warm = re.search(r"UiKit\.warm_fonts\(self, \[500, 600\](.*)\)", code)
        if not warm or (name == "menu" and "wordmark" not in warm[1]):
            out.append(f"chair3d/{name}.gd must warm the Plex faces it draws")
        if re.search(r'SystemFont|(?:load|preload)\([^\n]*\.ttf', code):
            out.append(f"chair3d/{name}.gd must take its font through UiKit")
        if IMMEDIATE.search(code):
            out.append(f"chair3d/{name}.gd must draw text through the measured layout")
    return out


IMMEDIATE = re.compile(r"\bdraw_(?:string|string_outline|char|char_outline|multiline_string)\(")
PLEX = re.compile(r"\b(?:font_for|title_font|caps_font)\(")
FUNC = re.compile(r"^(?:static\s+)?func\s+(\w+)", re.M)


def immediate_font_problems() -> list:
    """Functions that draw immediate text with UiKit.font_for, or with a helper returning it."""
    problems = []
    for path in sorted(SCRIPTS.rglob("*.gd")):
        text = path.read_text(encoding="utf-8")
        code = "\n".join(l.split("#", 1)[0] for l in text.splitlines())
        starts = [(m.start(), m.group(1)) for m in FUNC.finditer(code)]
        bodies = {}
        for k, (at, name) in enumerate(starts):
            end = starts[k + 1][0] if k + 1 < len(starts) else len(code)
            bodies[name] = code[at:end]
        # A script that warms the font in Labels first may paint it (UiKit.warm_fonts, phone check
        # 22zzpadelfont1); lift this when that check passes on the phones.
        if "UiKit.warm_fonts(" in code:
            continue
        helpers = {n for n, b in bodies.items() if PLEX.search(b) and "-> Font" in b.split("\n", 1)[0]}
        uses = [PLEX] + [re.compile(r"\b%s\(" % re.escape(h)) for h in helpers]
        for name, body in bodies.items():
            if name in helpers or not IMMEDIATE.search(body):
                continue
            if any(u.search(body) for u in uses):
                problems.append("%s %s() draws immediate text with the v2 font (UiKit.font_for): on the A56 "
                                "that drew solid white blocks (14 Dec); use ThemeDB.fallback_font or a Label"
                                % (path.relative_to(SCRIPTS).as_posix(), name))
    return problems


def drive_lesson_problems() -> list:
    problems = []
    hud = (SCRIPTS / "hud.gd").read_text(encoding="utf-8")
    for name in ("_draw_coach_ticket", "_draw_lesson", "_draw_lesson_arrows", "_draw_lesson_swipe",
                 "_draw_lesson_check"):
        body = re.search(rf"^func {name}\([^\n]*\n((?:\t[^\n]*\n|\n)*)", hud, re.M)
        if body is None or IMMEDIATE.search(body[1]):
            problems.append(f"hud.gd {name} must draw lesson geometry only and keep type in Labels")
    hints = json.loads((GAME / "data/tips.json").read_text(encoding="utf-8"))["hints"]
    if re.search(r'\b(?:preload|load)\("res://scripts/first10\.gd"\)', hud):
        problems.append("hud.gd must use the shared lesson steps without loading first10.gd")
    fields = {"lesson_done_word": 1, "lesson_steer_arrows": 5}
    for step in ("gas", "steer", "brake", "left", "right"):
        if step in ("left", "right"):  # STEER before a turn on the first delivery
            fields[f"lesson_{step}_arrows"] = 5
        else:
            fields[f"lesson_{step}_title"] = 2
        fields.update({f"lesson_{step}_{mode}": 5 for mode in
                       ("gas", "point", "key", "key_point", "pad", "pad_point")})
    for key, limit in fields.items():
        for lang in ("pl", "en"):
            if not 0 < len(hints.get(key, {}).get(lang, "").split()) <= limit:
                problems.append(f"tips.json {key}.{lang} must have 1–{limit} words")
    # STEER counts the wheel input alone (no GAS needed, F 2026-12-19): the Arrows cue names its buttons.
    for lang, arrows in (("pl", "strzałki"), ("en", "arrows")):
        arrow_words = hints.get("lesson_steer_arrows", {}).get(lang, "")
        if arrows not in arrow_words:
            problems.append(f"tips.json the STEER Arrows cue must name its buttons ({lang})")
    for key in ("lesson_steer_gas", "lesson_steer_arrows", "lesson_steer_key", "lesson_steer_pad", "lesson_steer_point"):
        for lang in ("pl", "en"):
            words = hints.get(key, {}).get(lang, "")
            if any(x in words for x in ("GAZ", "GAS", "Hold", "Trzymaj", "{rt}")):
                problems.append(f"tips.json {key}.{lang} must not demand GAS: STEER counts the wheel alone")
    return problems


def count(path: pathlib.Path) -> int:
    n = 0
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.lstrip().startswith("#"):
            continue
        n += len(LITERAL.findall(line))
    return n


def main() -> int:
    problems = []
    found = {}
    for path in sorted(SCRIPTS.rglob("*.gd")):
        rel = path.relative_to(SCRIPTS).as_posix()
        text = path.read_text(encoding="utf-8")
        if rel in BASELINE or STYLEBOX.search(text):
            found[rel] = count(path)
    if "--measure" in sys.argv:
        rows = []
        for path in sorted(SCRIPTS.rglob("*.gd")):
            lines = [l for l in path.read_text(encoding="utf-8").splitlines() if not l.lstrip().startswith("#")]
            ov = sum(len(OVERRIDE.findall(l)) for l in lines)
            if ov:
                rel = path.relative_to(SCRIPTS).as_posix()
                rows.append((count(path), ov, rel, "kit-tracked" if rel in BASELINE else "untracked"))
        rows.sort(reverse=True)
        print("literals  overrides  script")
        for n, ov, rel, tag in rows:
            print("%8d  %9d  %s (%s)" % (n, ov, rel, tag))
        print("total: %d scripts, %d colour literals, %d theme overrides" % (
            len(rows), sum(r[0] for r in rows), sum(r[1] for r in rows)))
        return 0
    if "--list" in sys.argv:
        for rel, n in sorted(found.items(), key=lambda kv: -kv[1]):
            print("%5d  %s" % (n, rel))
        return 0
    for rel, n in sorted(found.items()):
        if rel in OUTSIDE:
            continue
        if rel not in BASELINE:
            problems.append("%s makes a StyleBoxFlat but is not in BASELINE: dress it with ui_kit.gd "
                            "(or name it in OUTSIDE with the reason)" % rel)
            continue
        allowed = BASELINE[rel]
        if n > allowed:
            problems.append("%s has %d colour literals, %d allowed: use a UiKit constant" % (rel, n, allowed))
        elif n < allowed:
            problems.append("%s has %d colour literals: lower its BASELINE line from %d to %d" % (rel, n, allowed, n))
    for path in sorted(SCRIPTS.rglob("*.gd")):
        for i, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            if not line.lstrip().startswith("#") and ORDINAL.search(line.split("#", 1)[0]):
                problems.append("%s:%d writes an English ordinal badge: use Lang.place_badge(place, field)"
                                % (path.relative_to(SCRIPTS).as_posix(), i))
    for path in sorted(SCRIPTS.rglob("*.gd")):
        if FONT_LOAD.search(path.read_text(encoding="utf-8")):
            problems.append("%s loads a font from res://addons/, which the exports leave out: use UiKit.font_for()"
                            % path.relative_to(SCRIPTS).as_posix())
    for rel in BASELINE:
        if not (SCRIPTS / rel).exists():
            problems.append("BASELINE names %s, which is gone: delete its line" % rel)
    kit = KIT.read_text(encoding="utf-8") if KIT.exists() else ""
    doc = DOC.read_text(encoding="utf-8") if DOC.exists() else ""
    for token in TOKENS:
        if not re.search(r"^const %s := " % token, kit, re.M):
            problems.append("ui_kit.gd lost the token %s" % token)
        if "`%s`" % token not in doc:
            problems.append("docs/design/ui-kit.md does not name the token `%s`" % token)
    # Fixed v3 dimensions. check_hud measures the corresponding controls after layout.
    dimensions = {"GAP": "8.0", "TOUCH": "44.0", "INSET": "4.0", "ICON": "24.0",
                  "RADIO_W": "156.0", "RADIO_LARGE_W": "180.0", "STATUS": "Vector2(240, 60)",
                  "STATUS_LARGE": "Vector2(288, 72)", "WELCOME": "[Vector2(320, 116), Vector2(352, 132)]"}
    for token, value in dimensions.items():
        if f"const {token} := {value}" not in kit.splitlines():
            problems.append(f"ui_kit.gd should define {token} as {value}")
    art = GAME / "art/ui/heli.png"
    source = ROOT / "build/polish/mockups/heli.png"
    if not art.is_file() or (source.is_file() and art.read_bytes() != source.read_bytes()):
        problems.append("art/ui/heli.png must match the supplied helicopter")
    if not (GAME / "art/ui/car.png").is_file():
        problems.append("art/ui/car.png (the vehicle button's car while flying) is missing")
    problems += font_problems(kit)
    problems += immediate_font_problems()
    problems += drive_lesson_problems()
    total = sum(found.get(rel, 0) for rel in BASELINE)
    print("check_ui_kit counts: %d UI scripts, %d colour literals left, %d tokens" % (len(BASELINE), total, len(TOKENS)))
    for p in problems:
        print("check_ui_kit: " + p)
    if problems:
        return 1
    print("check_ui_kit: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
