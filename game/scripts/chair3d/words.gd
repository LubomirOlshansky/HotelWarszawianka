extends RefCounted
## Circle Back's on-screen words in Polish and English (data/chair3d_ui.json; TD-19: words live in data,
## not in code): `w(key)` in the player's language, `list(name)` for the item, room, role and chair names.

const CupRules := preload("res://scripts/chair3d/cup_rules.gd")
const Lang := preload("res://scripts/lang.gd")
const PATH := "res://data/chair3d_ui.json"

static var _data: Dictionary = {}


static func _load() -> void:
	if _data.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_data = parsed if parsed is Dictionary else {"words": {}, "lists": {}}


## The words under `key` ([Polish, English] in the file) in the player's language; the key if missing.
static func w(key: String) -> String:
	_load()
	var pair: Variant = (_data.get("words", {}) as Dictionary).get(key)
	if pair is Array and (pair as Array).size() >= 2:
		return Lang.pick(str(pair[0]), str(pair[1]))
	return key


static func cup_level(level: String) -> String:
	return w("cup_" + level)


static func cup_label(config: Dictionary) -> String:
	return cup_level(config.level) + " · " + w("two_challengers" if config.duel else "standard")


## The list `name` ([[Polish, English], ...]) in the player's language.
static func list(name: String) -> PackedStringArray:
	_load()
	var out := PackedStringArray()
	for pair: Variant in (_data.get("lists", {}) as Dictionary).get(name, []):
		out.append(Lang.pick(str(pair[0]), str(pair[1])))
	return out


## The Polish name of the English `key` in the table `name` ({English: Polish}), else the key.
static func named(name: String, key: String) -> String:
	_load()
	var table: Dictionary = (_data.get("tables", {}) as Dictionary).get(name, {})
	return Lang.pick(str(table.get(key, key)), key)


## Employee identities in stable race/portrait order. Initials accompany their colour in the UI.
static func employee(id: int) -> Dictionary:
	_load()
	var employees: Array = _data["employees"]
	return employees[clampi(id, 0, employees.size() - 1)]


## The named speaker of a recording. Reused voice clips retain their credited speaker.
static func speaker(voice: String) -> String:
	_load()
	for person: Dictionary in _data["employees"]:
		if person.get("voice", "") == voice:
			return str(person["name"])
	return voice


## Split after rounding so the displayed seconds can never reach 60.000.
static func clock(t: float) -> String:
	return clock_ms(roundi(t * 1000.0)) if is_finite(t) and t > 0.0 else "–:––.–––"


static func clock_ms(ms: int) -> String:
	return "%d:%02d.%03d" % [ms / 60000, (ms / 1000) % 60, ms % 1000]


static func signed_ms(ms: int) -> String:
	var magnitude := absi(ms)
	var sign_text := "+" if ms > 0 else ("−" if ms < 0 else "")
	return "%s%d.%03d s" % [sign_text, magnitude / 1000, magnitude % 1000]
