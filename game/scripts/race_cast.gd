extends RefCounted
## The drivers of the closed races (F 2026-12-24: smarter rivals, more interesting cars, "a series of races"):
## who they are, how they race and what they drive, in game/data/race_cast.json. A course names its field by
## these ids (closed_courses.json `field`), so a new race is a course and a list of names.
##
## A driver of the cast: `club`, the night club's racer whose skill and name it has (ladder.gd CLUB; the words
## night_meet `rival_N`); `skill`, shares of that skill (ladder.gd's keys, times); `craft`, its character among
## other cars (race_craft.gd PLAIN); `car`, its car (show_cars.gd) and `coat`, its paint, brighter than the reels'
## one so that it reads in a shaded street; `dot`, its colour on the map.

const Models := preload("res://scripts/models.gd")
const ShowCars := preload("res://scripts/show_cars.gd")
const Ladder := preload("res://scripts/ladder.gd")
const RaceCraft := preload("res://scripts/race_craft.gd")

const DATA := "res://data/race_cast.json"

static var _table := {}


static func table() -> Dictionary:
	if _table.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
		if parsed is Dictionary:
			_table = parsed["drivers"]
	return _table


## `many` drivers for a course: its own field first, then the rest of the cast.
static func field(of_course: Array, many: int) -> Array[String]:
	var out: Array[String] = []
	for id: String in of_course + table().keys():
		if out.size() < many and table().has(id) and not id in out:
			out.append(id)
	return out


## The racer stats of driver `id` (ladder.gd's keys) at the player's choice of rivals.
static func skill(id: String, level := Ladder.NORMAL) -> Dictionary:
	var row: Dictionary = table()[id]
	var out := Ladder.club(int(row["club"]))
	var by: Dictionary = row.get("skill", {})
	for key: String in by:
		out[key] = float(out[key]) * float(by[key])
	return Ladder.at_level(out, level)


static func craft(id: String) -> Dictionary:
	return table()[id]["craft"]


static func paint(id: String) -> Color:
	return Color(str(table()[id]["dot"]))


static func _mesh(id: String) -> ArrayMesh:
	return ShowCars.mesh(str(table()[id]["car"]), str(table()[id].get("coat", "")))


## The size of the driver's car (m): wide, high, long.
static func size(id: String) -> Vector3:
	var box := _mesh(id).get_aabb()
	return Vector3(box.size.x, box.size.y, box.size.z)


## The driver's car, with its beams on the road at night.
static func car(id: String) -> Node3D:
	var node := Node3D.new()
	node.name = "Racer_%s" % id
	var body := MeshInstance3D.new()
	body.name = "body"
	body.mesh = _mesh(id)
	body.material_override = Models.material()
	node.add_child(body)
	var beams := MeshInstance3D.new()
	beams.name = "beams"
	beams.mesh = Models.headlight_pools(size(id).z * 0.5, 0.6, 13.0, true, 0.42, null, true)
	beams.material_override = Models.glow_material()
	beams.set_instance_shader_parameter(&"soft_fan", true)
	beams.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beams.visible = false
	beams.add_to_group("night_lights")
	node.add_child(beams)
	return node
