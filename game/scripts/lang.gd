extends RefCounted
## The game's language (2026-11-02, F: "Polish or English, not two simultaneously"). The game
## used to show every text in Polish with its English under it or beside it; now the player
## picks ONE language, on the title screen or in Settings → OGÓLNE → JĘZYK · Language, and every
## screen shows only that one. Text is still written as a pair (Polish, English): the HUD's
## entry points (hud.gd `toast`, `show_card`, `ticker`, ...) and the other text widgets call
## `pair` / `pick`, so the secondary label is simply never filled. A text with no English
## (a street, a place, a parody name, a song) shows as it is in both languages.
##   code      "pl" or "en": settings.gd keeps the choice (`lang`, "" until the player makes one;
##             until then the phone's language: Polish on a Polish phone, English on any other).
##   pair      (pl, en) -> [shown, ""]: the second slot is always empty, so a caller that fills a
##             "gloss" label with it hides that label.
##   pick      (pl, en) -> the shown one, for a single label.
##   split     "POLSKI · ENGLISH" or "Polski\nEnglish" (older inline pairs) -> the shown half.
##   uk        Ukrainian (F 2026-12-12, the Ukrainian trailer of Bitok po 200): a small flag-only
##             language (`--lang=uk`, never saved, not on the title screen or in Settings). Its
##             words come from lang_uk.gd (`set_uk_table`, keyed by the English text, or the Polish
##             one where a text has no English); a key with %d or %s matches a formatted text. A
##             text with no Ukrainian falls back to English. The table's file is named in lang_uk.gd,
##             not here: this script is a city input (the bake reaches it), the table is not.
##             `--lang-missing` prints each untranslated text once (to grow the table).

const PL := "pl"
const EN := "en"
const CODES := [PL, EN]
## What the language buttons say: each language in its own tongue.
const NAMES := {"pl": "POLSKI", "en": "ENGLISH"}

const UK := "uk"

static var code := PL
## --lang-missing: print every text Ukrainian has no words for, once.
static var log_missing := false
static var _uk: Dictionary = {}      ## English (or Polish) text -> Ukrainian
static var _uk_pats: Array = []      ## [RegEx, Ukrainian template] for keys with %d / %s
static var _uk_seen: Dictionary = {} ## text -> shown (the pattern results and the misses)


## English, and Ukrainian (whose missing words fall back to English): number formats, the
## English halves of pairs.
static func is_en() -> bool:
	return code == EN or code == UK


## The language of a player who has not chosen yet (F, 2026-12-07, replacing "English on every
## phone" of 2026-11-08): the phone's own language when it is Polish, English on any other.
## `locale` is OS.get_locale_language() ("pl", "en", "uk", ...); the check passes its own.
static func device_code(locale := OS.get_locale_language()) -> String:
	return PL if locale.to_lower().begins_with(PL) else EN


## The phone's language for `resolve` on a launch: OS.get_locale_language(), except that a test
## run (--nosave) stays English so shots and checks read the same on any machine, and
## `--locale=xx` (after `--`) stands in for the phone's language (the check of this rule).
static func launch_locale(args: PackedStringArray) -> String:
	for a: String in args:
		if a.begins_with("--locale="):
			return a.trim_prefix("--locale=")
	return EN if "--nosave" in args else OS.get_locale_language()


## "" (never chosen) follows the device; a saved choice (a known code) always wins.
static func resolve(saved: String, locale := OS.get_locale_language()) -> String:
	return saved if saved in CODES else device_code(locale)


## A saved or chosen language; Ukrainian only from the `--lang=uk` flag (main.gd).
static func set_code(c: String) -> void:
	code = c if c in CODES or c == UK else PL


## The text to show, from a Polish and an English one. No English: the Polish stands (names).
static func pick(pl: String, en: String) -> String:
	if code == UK:
		return uk(en if en != "" else pl)
	return en if code == EN and en != "" else pl


## The Ukrainian for an English (or Polish) text: the table's words, a %d/%s key's match, or the
## text itself when there is none.
static func uk(text: String) -> String:
	if text == "":
		return text
	if _uk.has(text):
		return _uk[text]
	if _uk_seen.has(text):
		return _uk_seen[text]
	var shown := text
	var found := false
	for pat: Array in _uk_pats:
		var m: RegExMatch = (pat[0] as RegEx).search(text)
		if m == null:
			continue
		var args: Array = []
		for i in range(1, m.get_group_count() + 1):
			args.append(m.get_string(i))
		shown = String(pat[1]) % args
		found = true
		break
	if not found and log_missing:
		print("lang uk missing: ", JSON.stringify(text))
	if _uk_seen.size() < 4096:
		_uk_seen[text] = shown
	return shown


## The Ukrainian table (lang_uk.gd reads it): exact keys, and the %d/%s keys as patterns.
static func set_uk_table(d: Dictionary) -> void:
	_uk.clear()
	_uk_pats.clear()
	_uk_seen.clear()
	for k: String in d:
		if k.begins_with("_"):
			continue
		var v := String(d[k])
		if "%d" in k or "%s" in k:
			var re := RegEx.new()
			if re.compile("^" + _pattern(k) + "$") == OK:
				_uk_pats.append([re, v.replace("%d", "%s")])
		else:
			_uk[k] = v


## A table key as a regular expression: %d a whole number, %s any text, the rest literal.
static func _pattern(k: String) -> String:
	var out := ""
	var i := 0
	while i < k.length():
		var c := k[i]
		if c == "%" and i + 1 < k.length() and k[i + 1] in ["d", "s"]:
			out += "(-?[0-9]+)" if k[i + 1] == "d" else "(.*?)"
			i += 2
			continue
		out += ("\\" + c) if c in ".^$*+?()[]{}|\\/" else c
		i += 1
	return out


## [shown, ""]: for sinks with a main label and a gloss label under or beside it.
static func pair(pl: String, en: String) -> PackedStringArray:
	return PackedStringArray([pick(pl, en), ""])


## An inline pair "POLSKI · ENGLISH" (or split by `sep`): the half for the chosen language. A text
## without the separator is returned whole.
static func split(s: String, sep := " · ") -> String:
	if not sep in s:
		return s
	var at := s.find(sep)
	if code == PL:
		return s.substr(0, at)
	var en := s.substr(at + sep.length())
	return uk(en) if code == UK else en


## The stock words of the HUD's Polish-only mission titles ("WYŚCIG · A → B", "ODBIÓR"), for the
## status panel, which has no English title of its own. Names of jobs and services (KEBAB,
## SŁOIKI, ŁUBER, MLASK, Leżak) are the game's own words and stay.
const TITLE_WORDS := {
	"DO SZPITALA": "TO THE HOSPITAL", "NA CZASIE": "ON TREND", "TRZY MOSTY": "THREE BRIDGES",
	"ODBIÓR": "PICK-UP", "WYŚCIG": "RACE", "KOLEJKA": "QUEUE", "LIMITKA": "LIMITED DROP",
	"CZWARTY": "FOURTH PLAYER", "BAGAŻNIK": "BOOT", "LEŻAKI": "LEŻAKS", "PAKA": "BOOT", "META": "FINISH", "MOST ": "BRIDGE ",
}


## A Polish-only title in the chosen language (Polish: as it is).
static func title(s: String) -> String:
	if code == PL:
		return s
	if code == UK and _uk.has(s):
		return uk(s)
	for k: String in TITLE_WORDS:
		s = s.replace(k, TITLE_WORDS[k])
	return uk(s) if code == UK else s


## A race position badge, the same in Polish and English ("1/2"): the place, then the field.
## UI-F20 (13 Dec): races showed "1ST"/"2ND" in Polish too, and the HUD coloured the win by that
## English word; every race now names its place here (tools/check_ui_kit.py bans the ordinals).
static func place_badge(place: int, field: int) -> String:
	return "%d/%d" % [place, maxi(field, place)]


## The place a `place_badge` names, or 0 for any other badge.
static func badge_place(badge: String) -> int:
	var head := badge.get_slice("/", 0)
	return head.to_int() if badge.contains("/") and head.is_valid_int() else 0
