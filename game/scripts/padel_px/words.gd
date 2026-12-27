## Every word of the pixel padel, from dialogue.json: its own group first, then the words it shares with the
## 3D match (the cup, the pay, the PETARDA) and the five pairs' lines. Loaded once.
extends RefCounted

const Lang := preload("res://scripts/lang.gd")
const PATH := "res://data/dialogue.json"
const OWN := "padel_match"
const SHARED := "padel3d"
const PAIRS := "padel_pairs"

static var _groups := {}


## The [pl, en] lines of `key` in `group`, in order.
static func lines(key: String, group := OWN) -> Array:
	if _groups.is_empty():
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		for name: String in [OWN, SHARED, PAIRS]:
			_groups[name] = {}
			for l: Variant in (data as Dictionary).get(name, []) if data is Dictionary else []:
				if l is Array and (l as Array).size() >= 3 and l[2] is Dictionary:
					var only := str((l[2] as Dictionary).get("only", ""))
					if not _groups[name].has(only):
						_groups[name][only] = []
					(_groups[name][only] as Array).append([str(l[0]), str(l[1])])
	return (_groups.get(group, {}) as Dictionary).get(key, [])


static func one(key: String, i := 0, group := OWN) -> String:
	var rows := lines(key, group)
	return key if rows.is_empty() else Lang.pick(str(rows[i % rows.size()][0]), str(rows[i % rows.size()][1]))


static func shared(key: String, fill := {}) -> String:
	return one(key, 0, SHARED).format(fill)


## What a pair is like (`d`), or says after you beat them (`won`) or lost to them (`lost`).
static func pair(id: String, what: String) -> String:
	return one("%s_%s" % [id, what], 0, PAIRS)
