extends RefCounted
## Reversible answers for map barriers. Sector workers only read the table loaded at startup.

const PATH := "res://data/fence_answers.json"
const FLAG := "--fence-answers="
const STAMP_KEY := "fence_answers"

static var _data: Dictionary = _read()
static var _override := ""


static func _read() -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not data is Dictionary:
		return {}
	var kerb: Dictionary = data["kerb"]
	var style := [str(kerb["colour"]), float(kerb["thickness"]), float(kerb["height"])]
	style.make_read_only()
	var hard: Dictionary = data["hard"]
	var remove: Dictionary = data["remove"]
	hard.make_read_only()
	remove.make_read_only()
	var answers := {"on": data["on"], "kerb": style, "hard": hard, "remove": remove}
	answers.make_read_only()
	return answers


## A development override is set on the main thread before any sector build.
static func set_override(value: String) -> void:
	if value in ["on", "off"]:
		_override = value


static func enabled() -> bool:
	return _override == "on" or (_override == "" and bool(_data.get("on", false)))


static func kept_hard(id: String) -> bool:
	return (_data.get("hard", {}) as Dictionary).has(id)


static func removed(id: String) -> bool:
	return (_data.get("remove", {}) as Dictionary).has(id)


## The placed Palace edge or a low barrier the bake classed as ride-over.
static func is_kerb(line: Dictionary, placed: StringName, long_palace_rail: bool, height: float) -> bool:
	return (line["k"] == "wall" and (placed == &"pkin_wall" or long_palace_rail)) \
			or (line.get("sc") == "R" and line.get("ty") != "basin_rim" and height <= 0.6)


static func kerb_style() -> Array:
	return _data["kerb"]
