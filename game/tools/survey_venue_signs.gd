extends SceneTree
## Where each bar's and shop's neon name hangs, for the builder: bays, belts and balconies of the houses
## (house_relief.gd) keep clear of it. The game finds these walls with rays (storefronts.gd `_place_venue`),
## so the survey plays it: the car visits every venue and the answers go to data/venue_signs.json.
## Run after a venue, its address or a wall moved, on a prebuilt city (about two minutes):
##   godot --headless --path game --fixed-fps 60 --script res://tools/survey_venue_signs.gd -- --nosave --prebuilt --notitle --free --no-traffic
## Rows: [x, z, outward x, outward z, width, top over the sea, its words], all in metres.

const OUT := "res://data/venue_signs.json"
const WAIT := 900   ## frames a venue may take to get its wall

var _at := -1
var _frames := 0
var _rows := {}
var _missing: Array[String] = []


func _initialize() -> void:
	change_scene_to_file("res://main.tscn")


func _process(_dt: float) -> bool:
	var m := root.get_node_or_null("Main")
	if m == null or not m.get("_started") or m.get("storefronts") == null:
		return false
	var venues: Array = m.storefronts.venues
	if _at >= 0:
		_frames += 1
		if int(venues[_at]["state"]) == 0 and _frames < WAIT:
			return false
		_note(venues[_at])
	while true:
		_at += 1
		if _at >= venues.size():
			_write()
			return true
		if int(venues[_at]["state"]) != 0:
			_note(venues[_at])
			continue
		var road: Vector2 = venues[_at]["road"]
		m.car.relocate(Transform3D(Basis.IDENTITY, Vector3(road.x, m.map.street_height(road.x, road.y), road.y)))
		_frames = 0
		return false
	return false


func _note(v: Dictionary) -> void:
	var signs: Array = v.get("xfs", [])
	if int(v["state"]) != 1:
		_missing.append(str(v["id"]))
	if int(v["state"]) != 1 or signs.is_empty():
		return  # no wall, or a name that the house's own model carries
	var width := 0.0
	var top := -INF
	for s: Transform3D in signs:
		width = maxf(width, s.basis.x.length())
		top = maxf(top, s.origin.y + s.basis.y.length() * 0.5)
	var n: Vector3 = v["n"]
	var wall: Vector2 = v["wall"]
	_rows[str(v["id"])] = [snappedf(wall.x, 0.01), snappedf(wall.y, 0.01), snappedf(n.x, 0.0001), snappedf(n.z, 0.0001),
			snappedf(width, 0.01), snappedf(top, 0.01), Array(v["lines"])]


func _write() -> void:
	var ids := _rows.keys()
	ids.sort()
	var lines: PackedStringArray = []
	for id: String in ids:
		lines.append("\t%s: %s" % [JSON.stringify(id), JSON.stringify(_rows[id])])
	var f := FileAccess.open(OUT, FileAccess.WRITE)
	f.store_string("{\n" + ",\n".join(lines) + "\n}\n")
	f.close()
	print("survey_venue_signs: %d signs written, without a wall: %s" % [ids.size(), ", ".join(_missing)])
