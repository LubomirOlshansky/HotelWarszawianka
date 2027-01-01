extends SceneTree
## The runtime half of tools/rail_covers.py --check. Sample the actual terrain and
## vehicle heights after the railway banks, bridge feet and seams have been loaded.

const MapBuilder := preload("res://scripts/map_builder.gd")
const STREET_TOLERANCE := 0.35


func _initialize() -> void:
	var folder := "res://map"
	var slab: Dictionary = {}
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--map="):
			folder = arg.trim_prefix("--map=")
		elif arg.begins_with("--slab="):
			slab = JSON.parse_string(arg.trim_prefix("--slab="))
	var terrain := folder.path_join("terrain.json")
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("centrum.json")))
	if slab.is_empty() or not data is Dictionary or not FileAccess.file_exists(terrain):
		push_error("rail_covers: the guard needs a slab and the baked map with terrain.json")
		quit(1)
		return

	var map := MapBuilder.new()
	map._setup(data, ShaderMaterial.new(), ShaderMaterial.new(), terrain)
	map._freeze_heights()
	map._index_raised()
	var road_spans: Array[Vector4] = []
	var road_levels: Array[Vector2] = []
	for d: Dictionary in map._decks:
		if d["g"] != int(slab["group"]) or d["k"] != "road":
			continue
		var pts: PackedVector2Array = d["pts"]
		var levels: PackedFloat32Array = d["h"]
		for i in pts.size() - 1:
			var a := pts[i]
			var b := pts[i + 1]
			if a.distance_squared_to(b) > 0.000001:
				road_spans.append(Vector4(a.x, a.y, b.x, b.y))
				road_levels.append(Vector2(levels[i], levels[i + 1]))

	var ring := PackedVector2Array()
	for q: Array in slab["ring"]:
		ring.append(Vector2(q[0], q[1]))
	var bounds: Rect2 = map._poly_box(ring)
	var samples := 0
	var bad := 0
	var worst := 0.0
	var where := Vector2.ZERO
	for z in range(ceili(bounds.position.y), floori(bounds.end.y) + 1):
		for x in range(ceili(bounds.position.x), floori(bounds.end.x) + 1):
			var p := Vector2(x, z)
			if not Geometry2D.is_point_in_polygon(p, ring):
				continue
			var nearest := INF
			var target := NAN
			for i in road_spans.size():
				var s := road_spans[i]
				var a := Vector2(s.x, s.y)
				var ab := Vector2(s.z, s.w) - a
				var u := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
				var d2 := p.distance_squared_to(a + u * ab)
				if d2 < nearest:
					nearest = d2
					target = lerpf(road_levels[i].x, road_levels[i].y, u)
			var ground := map.terrain_height(x, z)
			var driving := map.drive_height(x, z, target)
			var delta := maxf(absf(ground - target), absf(driving - target))
			samples += 1
			if is_nan(delta) or delta > STREET_TOLERANCE:
				bad += 1
			if delta > worst:
				worst = delta
				where = p
	map.free()
	print("rail_covers: %s: %d street samples at 1 m, %d outside %.2f m (worst %.3f m at %s)"
			% [slab["id"], samples, bad, STREET_TOLERANCE, worst, where])
	var ok := samples > 0 and not road_spans.is_empty() and bad == 0
	print("rail_covers: street height %s" % ("OK" if ok else "FAIL"))
	quit(0 if ok else 1)
