extends SceneTree
## What the prebuilt city holds, one line per saved file, so that two bakes (the Mac's and a Linux
## runner's) can be compared by content: their bytes differ by float rounding even when the city is
## the same. tools/city_compare.py reads two of these.
##   godot --path game --resolution 320x180 --script res://tools/city_digest.gd -- --nosave --out=/abs/city.txt
## Needs a renderer (--headless holds no MultiMesh data) and the prebuilt city (bake_city.gd). A line:
##   path <tab> kind <tab> counts, comma separated <tab> measures, comma separated
## Counts are whole numbers (vertices, indices, instances, nodes, pixels) and must match; measures are
## the mean and the root mean square of each component (positions, normals, colours, transforms) and
## may differ by rounding.

const ROOTS := ["res://map/sectors", "res://map/shared"]
const SINGLES := ["res://map/index.res", "res://map/proxies.scn"]


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	var paths: Array[String] = []
	paths.assign(SINGLES)
	for r: String in ROOTS:
		_walk(r, paths)
	paths.sort()
	var f := FileAccess.open(out, FileAccess.WRITE)
	if f == null or paths.size() < 10:
		push_error("city_digest: no --out= file or no prebuilt city")
		quit(1)
		return
	var bad := 0
	for p in paths:
		var res := ResourceLoader.load(p, "", ResourceLoader.CACHE_MODE_IGNORE)
		if res == null:
			push_error("city_digest: can't load %s" % p)
			bad += 1
			continue
		var counts: Array[int] = []
		var measures: Array[float] = []
		_describe(res, counts, measures)
		var shown: Array[String] = []
		for m in measures:
			shown.append("%.6f" % m)
		f.store_line("%s\t%s\t%s\t%s" % [p.trim_prefix("res://map/"), res.get_class(), ",".join(counts), ",".join(shown)])
	f.close()
	print("city_digest: %d files, %d unreadable" % [paths.size(), bad])
	quit(0 if bad == 0 else 1)


func _walk(dir: String, into: Array[String]) -> void:
	for n in DirAccess.get_files_at(dir):
		if n.ends_with(".res") or n.ends_with(".scn"):
			into.append(dir.path_join(n))
	for d in DirAccess.get_directories_at(dir):
		_walk(dir.path_join(d), into)


func _describe(res: Resource, counts: Array[int], measures: Array[float]) -> void:
	if res is ArrayMesh:
		var mesh := res as ArrayMesh
		counts.append(mesh.get_surface_count())
		for s in mesh.get_surface_count():
			for part: Variant in mesh.surface_get_arrays(s):
				_numbers(part, counts, measures)
	elif res is MultiMesh:
		var mm := res as MultiMesh
		counts.append(mm.instance_count)
		_spread(mm.buffer, 0 if mm.instance_count == 0 else mm.buffer.size() / mm.instance_count, measures)
	elif res is ConcavePolygonShape3D:
		_numbers((res as ConcavePolygonShape3D).get_faces(), counts, measures)
	elif res is ConvexPolygonShape3D:
		_numbers((res as ConvexPolygonShape3D).points, counts, measures)
	elif res is Texture2D:
		var tex := res as Texture2D
		counts.append_array([tex.get_width(), tex.get_height()])
		var img := tex.get_image()
		if img != null:
			_numbers(img.get_data(), counts, measures)
	elif res is PackedScene:
		var state := (res as PackedScene).get_state()
		var at := PackedVector3Array()
		var props := 0
		for i in state.get_node_count():
			props += state.get_node_property_count(i)
			for j in state.get_node_property_count(i):
				var v: Variant = state.get_node_property_value(i, j)
				if v is Transform3D:
					at.append((v as Transform3D).origin)
		counts.append_array([state.get_node_count(), props])
		_numbers(at, counts, measures)


## One packed array: its length into `counts`, its components' spread into `measures`.
func _numbers(part: Variant, counts: Array[int], measures: Array[float]) -> void:
	var flat := PackedFloat32Array()
	var width := 1
	match typeof(part):
		TYPE_PACKED_VECTOR3_ARRAY:
			width = 3
			flat = (part as PackedVector3Array).to_byte_array().to_float32_array()
		TYPE_PACKED_VECTOR2_ARRAY:
			width = 2
			flat = (part as PackedVector2Array).to_byte_array().to_float32_array()
		TYPE_PACKED_COLOR_ARRAY:
			width = 4
			flat = (part as PackedColorArray).to_byte_array().to_float32_array()
		TYPE_PACKED_FLOAT32_ARRAY:
			flat = part
		TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_BYTE_ARRAY:
			for n: int in part:
				flat.append(n)
		_:
			counts.append(0)
			return
	counts.append(flat.size() / width)
	_spread(flat, width, measures)


func _spread(flat: PackedFloat32Array, width: int, measures: Array[float]) -> void:
	if width == 0:
		return
	var n := flat.size() / width
	for c in width:
		var sum := 0.0
		var squares := 0.0
		for i in range(c, flat.size(), width):
			var v := flat[i]
			sum += v
			squares += v * v
		measures.append(sum / maxi(n, 1))
		measures.append(sqrt(squares / maxi(n, 1)))
