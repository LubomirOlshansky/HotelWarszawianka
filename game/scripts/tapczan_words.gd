extends RefCounted
## THE TAPCZAN's words (tapczan.json), for its door (tapczan.gd) and the drive after it (tipsy.gd). Apart from the
## room (tapczan_room.gd, which reads them from here too), so the game starts without compiling the room and its
## beer pong (tools/check_load_memory.gd).

const Lang := preload("res://scripts/lang.gd")
const DATA := "res://data/tapczan.json"

static var _data: Dictionary = {}


## The data file, read once.
static func data() -> Dictionary:
	if _data.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
		_data = d if d is Dictionary else {}
	return _data


## One UI pair [pl, en] by key ("ui" group).
static func pair(key: String) -> Array:
	return (data().get("ui", {}) as Dictionary).get(key, [key, key])


## One UI line in the player's language, `args` formatted in.
static func say(key: String, args: Array = []) -> String:
	var p := pair(key)
	var s := Lang.pick(str(p[0]), str(p[1]))
	return s % args if not args.is_empty() else s
