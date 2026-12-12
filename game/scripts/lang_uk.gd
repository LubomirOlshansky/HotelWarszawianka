extends RefCounted
## The flag-only Ukrainian's words (F 2026-12-12, the Ukrainian trailer of Bitok po 200): reads
## data/lang_uk.json into lang.gd (`Lang.set_uk_table`) when a run starts with --lang=uk (main.gd).
## Its own script so lang.gd, which the city bake reaches, names no data file the bake would then
## count as a city input. Keys are the English text (or the Polish where a text has no English);
## a key with %d or %s matches a formatted text, its value takes the same fills in order.

const Lang := preload("res://scripts/lang.gd")
const DATA := "res://data/lang_uk.json"


## The table as read (empty when the file is missing or broken), for check_language.gd.
static func table() -> Dictionary:
	var f := FileAccess.open(DATA, FileAccess.READ)
	var d: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	return d if d is Dictionary else {}


## Fills lang.gd's Ukrainian from the file.
static func install() -> void:
	Lang.set_uk_table(table())


## main.gd's --lang=: true for "uk" (the table read, --lang-missing heard), false for any other.
static func from_flag(flag: String, args: PackedStringArray) -> bool:
	if flag != Lang.UK:
		return false
	install()
	Lang.log_missing = "--lang-missing" in args
	return true
