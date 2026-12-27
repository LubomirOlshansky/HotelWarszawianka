extends SceneTree
## Every place of data/film_street (film_street.gd, reel takes only) builds: each kind it names exists, each wall has a
## length and a street side, and no place is heavier than a take can carry.
##
##   godot --headless --path game --script res://tools/check_film_street.gd [-- NAME]      also prints each place's triangles

const FilmStreet := preload("res://scripts/film_street.gd")
const MOST := 900_000


func _initialize() -> void:
	var bad := 0
	var only := OS.get_cmdline_user_args()
	for file in DirAccess.get_files_at(FilmStreet.DIR):
		var id := file.trim_suffix(".json")
		if not file.ends_with(".json") or (not only.is_empty() and id not in only):
			continue
		var data := FilmStreet.read(id)
		for key: String in ["houses", "fronts", "glows"]:
			for row: Dictionary in data[key]:
				var a := Vector2(row["from"][0], row["from"][1])
				var b := Vector2(row["to"][0], row["to"][1])
				if a.distance_to(b) < 0.5:
					bad += 1
					printerr("%s: %s without a length at %s" % [id, key, row["from"]])
		var root := Node3D.new()
		var unknown := FilmStreet.build(root, data, func(_x: float, _z: float) -> float: return 0.0)
		bad += unknown
		var sum := 0
		for node: Node in root.get_children():
			var mi := node as MeshInstance3D
			if mi != null and mi.mesh.get_surface_count() > 0:
				sum += (mi.mesh as ArrayMesh).surface_get_array_len(0) / 3
		if sum > MOST:
			bad += 1
			printerr("%s: %d triangles, more than %d" % [id, sum, MOST])
		print("%s: %d triangles, %d houses, %d fronts, %d things, %d glows" % [id, sum, (data["houses"] as Array).size(), (data["fronts"] as Array).size(), (data["things"] as Array).size(), (data["glows"] as Array).size()])
		root.free()
	if bad > 0:
		printerr("check_film_street: %d problems" % bad)
	else:
		print("check_film_street: OK")
	quit(1 if bad > 0 else 0)
