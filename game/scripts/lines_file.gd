extends RefCounted
## dialogue.json, read once for the whole game. It is over half a megabyte, and each script that shows its words used
## to read and parse all of it again at its first word: 11 ms in the cloud and about three times that on the Nothing
## Phone, in the frame in which a card came up (the first kebab order, 2027-01-02). dialogue.gd asks first, while
## the city is built. Whoever reads keeps to reading: the arrays are shared.

const PATH := "res://data/dialogue.json"

static var _groups := {}


## Every group of the file by its name ({} when there is no such file).
static func groups() -> Dictionary:
	if _groups.is_empty() and FileAccess.file_exists(PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_groups = d if d is Dictionary else {}
	return _groups


## The lines of one group: [Polish, English, notes] each.
static func lines(group: String) -> Array:
	return groups().get(group, [])
