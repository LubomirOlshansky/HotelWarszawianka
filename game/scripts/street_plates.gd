extends "res://scripts/place.gd"
## Warsaw's street name plates at the main junctions (the first drive's first), to be read from the
## camera behind the car: two poles a junction, one for each way the main street is driven, at the
## spots tools/pick_street_plates.py picked from the whole map (data/street_plates.json). Built at
## runtime on both city paths, one mesh a map cell (places.gd). Powiśle's side-street corners are
## tamka.gd's (plate_spots).

const Props := preload("res://scripts/props.gd")
const MapBuilderRef := preload("res://scripts/map_builder.gd")
const Tiers := preload("res://scripts/tiers.gd")
const PATH := "res://data/street_plates.json"


## [{"at": [x, z], "dir": [x, z] the main street's, "along", "across"}].
static func rows() -> Array:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return (d as Dictionary).get("plates", []) if d is Dictionary else []


func build() -> void:
	var cells := {}  # map cell -> [SurfaceTool, a spot in it]
	for r: Dictionary in rows():
		var at := Vector2(float(r["at"][0]), float(r["at"][1]))
		var key := Vector2i((at / float(MapBuilderRef.INSTANCE_CELL)).floor())
		if not cells.has(key):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			cells[key] = [st, at]
		var d := Vector3(float(r["dir"][0]), 0.0, float(r["dir"][1])).normalized()
		var xf := Transform3D(Basis(d, Vector3.UP, d.cross(Vector3.UP)), Vector3(at.x, map.ground_height(at.x, at.y), at.y))
		Props.add_street_plates(cells[key][0], xf, str(r["along"]), str(r["across"]), Tiers.level > Tiers.LOW)
		count += 1
	for c: Array in cells.values():
		pour(c[0], true, "StreetPlates", c[1])
