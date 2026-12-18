extends RefCounted
## Circle Back's repeated pieces (desks, monitors, chairs, lamps): the packed art keeps each once as a hidden
## prototype under `protos` and lists the placements in the scene's meta "shared" (pack_chair3d_art.gd);
## `bake` builds the same per-chunk meshes the export used to store (one mesh per chunk and material, so the
## draw calls are unchanged), each placement tinted by its colour, when the floor loads. This keeps the
## download small: the office alone was 680,000 stored vertices.

## Where the packed art lives, and every file of it the floor draws (the lobby, the race's parts, ten
## employees, six chairs).
const ART := "res://art/chair3d/"
const FILES: PackedStringArray = ["lobby", "floor", "office", "city", "dynamic", "props",
	"rider_0", "rider_1", "rider_2", "rider_3", "rider_4", "rider_5", "rider_6", "rider_7", "rider_8", "rider_9",
	"chair_0", "chair_1", "chair_2", "chair_3", "chair_4", "chair_5"]

## The files loaded so far, held for the rest of the game (about 8 MB of meshes; loading them again
## would compile their shaders again).
static var _held := {}
## The file loading now on a worker thread ("" when none).
static var _asked := ""
## Loads that ran on the main thread (`scene` before `poll` finished): check_chair3d_flow wants none.
static var main_loads := 0


## Starts loading the art on a worker thread, one file at a time. Godot 4.7.2's Mobile renderer can deadlock
## while a scene loads (godotengine/godot#123060, fixed in 4.8 by #123312; the A56 froze on floor 38 on
## 2026-12-18): building a mesh's pipelines holds the renderer's shader lock while it waits for a new shader
## to compile, and when the worker pool is full of pipeline compiles, which wait on that same lock, the
## shader compile never gets a thread. A load on the main thread queues every mesh's pipelines and moves on,
## so the pool fills; a load on a worker thread waits for each mesh's pipelines before the next mesh, so the
## pool is empty again when the next shader compiles. One file at a time, without sub-threads: parallel
## loads would fill the pool again (the first fix's try, the same freeze).
# WORKAROUND(arch): the worker-thread loader exists for Godot 4.7.2's deadlock; at Godot 4.8 the art can load
# on the main thread again (tech-debt TD-50).
static func request_all() -> void:
	if _asked != "":
		return
	for f in FILES:
		var path := ART + f + ".scn"
		if _held.has(path):
			continue
		if not ResourceLoader.exists(path):
			_held[path] = null  # a missing file is counted in, so the loading bar never waits on it
			continue
		if ResourceLoader.load_threaded_request(path, "PackedScene", false) == OK:
			_asked = path
		else:
			_held[path] = null
		return


## Collects the file that has finished and starts the next; returns how much of the art is in, 0..1.
static func poll() -> float:
	request_all()
	var part := 0.0
	if _asked != "":
		var progress := []
		var status := ResourceLoader.load_threaded_get_status(_asked, progress)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			part = float(progress[0]) if not progress.is_empty() else 0.0
		else:
			_held[_asked] = ResourceLoader.load_threaded_get(_asked) if status == ResourceLoader.THREAD_LOAD_LOADED else null
			_asked = ""
			request_all()
	return 1.0 if ready() else (float(_held.size()) + part) / float(FILES.size())


## True once every file is held (`poll` collects them).
static func ready() -> bool:
	return _asked == "" and _held.size() >= FILES.size()


## The packed scene `file` ("floor", "rider_3"): the held one; before `poll` has it, a main-thread load
## that is counted in `main_loads` (the deadlock above), so the floor never asks before it is ready.
static func scene(file: String) -> PackedScene:
	var path := ART + file + ".scn"
	if _held.has(path):
		return _held[path]
	if not ResourceLoader.exists(path):
		return null
	main_loads += 1
	push_warning("chair3d: %s loaded on the main thread before the floor was ready" % file)
	_held[path] = load(path)
	return _held[path]


## The stage's part `root` with its placements baked into the chunk groups; returns the placements baked.
## Works on CPU arrays read once per prototype and colour: SurfaceTool.append_from reads its mesh back from the
## GPU on every call, and with 20,000 placements that held the A56's main thread for 69 s (2026-12-18).
static func bake(root: Node) -> int:
	textures(root)
	if not root.has_meta("shared"):
		return 0
	var data: Dictionary = root.get_meta("shared")
	var protos_node := root.find_child("protos", true, false)
	if protos_node == null:
		return 0
	var parts := protos_node.get_parent()  # the bins are the prototypes' siblings
	var names: PackedStringArray = data["protos"]
	var bins: PackedStringArray = data["bins"]
	var mats: PackedStringArray = data["mats"]
	var which: PackedInt32Array = data["which"]
	var xf: PackedFloat32Array = data["xform"]
	var tint: PackedByteArray = data["tint"]
	var proto_mesh: Array[Mesh] = []
	for name in names:
		var mi := protos_node.find_child(name, true, false) as MeshInstance3D
		proto_mesh.append(mi.mesh if mi != null else null)
	# The placements grouped by (bin, material), in list order.
	var groups := {}
	var count := which.size() / 3
	for i in count:
		var key := Vector2i(which[i * 3 + 1], which[i * 3 + 2])
		if not groups.has(key):
			groups[key] = []  # an Array: a packed array in a Dictionary is copied on append
		(groups[key] as Array).append(i)
	var plain := {}  # prototype -> its arrays, read from the GPU once
	var tinted := {}  # (prototype, colour) -> its arrays with the colour multiplied in
	var baked := 0
	for key: Vector2i in groups:
		var bin_name := bins[key.x]
		var mat_name := mats[key.y]
		var bin := parts.find_child(bin_name, false, false) as Node3D
		if bin == null:
			bin = Node3D.new()
			bin.name = bin_name
			parts.add_child(bin)
		var target: MeshInstance3D = null
		for c in bin.get_children():
			if c is MeshInstance3D and material_key(c.name) == mat_name:
				target = c
				break
		var out := Merge.new()
		var material: Material = null
		if target != null and target.mesh != null and target.mesh.get_surface_count() > 0:
			out.add(target.mesh.surface_get_arrays(0), Transform3D.IDENTITY)
			material = target.mesh.surface_get_material(0)
		for i: int in groups[key]:
			var p := which[i * 3]
			var mesh := proto_mesh[p]
			if mesh == null or mesh.get_surface_count() == 0:
				continue
			var colour := Color8(tint[i * 3], tint[i * 3 + 1], tint[i * 3 + 2])
			var tk := Vector2i(p, colour.to_rgba32())
			if not tinted.has(tk):
				if not plain.has(p):
					plain[p] = mesh.surface_get_arrays(0)
				tinted[tk] = _tinted(plain[p], colour)
			if material == null:
				material = mesh.surface_get_material(0)
			var o := i * 12
			var t := Transform3D(Basis(Vector3(xf[o], xf[o + 1], xf[o + 2]), Vector3(xf[o + 3], xf[o + 4], xf[o + 5]),
				Vector3(xf[o + 6], xf[o + 7], xf[o + 8])), Vector3(xf[o + 9], xf[o + 10], xf[o + 11]))
			out.add(tinted[tk], t)
			baked += 1
		var mesh := ArrayMesh.new()
		if out.vertices.size() > 0:
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out.arrays(), [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			mesh.surface_set_material(0, material)
		if target == null:
			target = MeshInstance3D.new()
			target.name = mat_name
			bin.add_child(target)
		target.mesh = mesh
	protos_node.queue_free()
	return baked


## Surfaces joined on the CPU: positions moved by a native array transform, normals by the inverse
## transpose (most placements are scaled boxes: SurfaceTool's plain basis turned about one normal in eleven
## wrong), indices offset. Tangents are left out (no Circle Back material has a normal map).
class Merge:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var _any_uv := false

	func add(a: Array, t: Transform3D) -> void:
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var base := vertices.size()
		var n := v.size()
		vertices.append_array(t * v)
		if a[Mesh.ARRAY_NORMAL] is PackedVector3Array and (a[Mesh.ARRAY_NORMAL] as PackedVector3Array).size() == n:
			var turn := Transform3D(t.basis.inverse().transposed(), Vector3.ZERO)
			normals.append_array(turn * (a[Mesh.ARRAY_NORMAL] as PackedVector3Array))
		else:
			_pad_normals(n)
		var c: Variant = a[Mesh.ARRAY_COLOR]
		if c is PackedColorArray and (c as PackedColorArray).size() == n:
			colors.append_array(c)
		else:
			var white := PackedColorArray()
			white.resize(n)
			white.fill(Color.WHITE)
			colors.append_array(white)
		var uv: Variant = a[Mesh.ARRAY_TEX_UV]
		if uv is PackedVector2Array and (uv as PackedVector2Array).size() == n:
			uvs.append_array(uv)
			_any_uv = true
		else:
			var zero := PackedVector2Array()
			zero.resize(n)
			uvs.append_array(zero)
		var idx: Variant = a[Mesh.ARRAY_INDEX]
		var at := indices.size()
		if idx is PackedInt32Array and not (idx as PackedInt32Array).is_empty():
			var list: PackedInt32Array = idx
			indices.resize(at + list.size())
			for k in list.size():
				indices[at + k] = list[k] + base
		else:
			indices.resize(at + n)
			for k in n:
				indices[at + k] = base + k

	func _pad_normals(n: int) -> void:
		var up := PackedVector3Array()
		up.resize(n)
		up.fill(Vector3.UP)
		normals.append_array(up)

	func arrays() -> Array:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = vertices
		for i in normals.size():
			normals[i] = normals[i].normalized()
		a[Mesh.ARRAY_NORMAL] = normals
		a[Mesh.ARRAY_COLOR] = colors
		if _any_uv:
			a[Mesh.ARRAY_TEX_UV] = uvs
		a[Mesh.ARRAY_INDEX] = indices
		return a


## The part's textures, kept as WebP bytes in the scene's meta "webp" and named by index in each material's
## (pack_chair3d_art.gd), decoded once each (without mipmaps, as the export stored them).
static func textures(root: Node) -> void:
	if not root.has_meta("webp"):
		return
	var list: Array = root.get_meta("webp")
	var done := {}
	for m: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null:
			continue
		for i in m.mesh.get_surface_count():
			var mat := m.mesh.surface_get_material(i) as BaseMaterial3D
			if mat == null or mat.albedo_texture != null or not mat.has_meta("webp"):
				continue
			var key: int = int(mat.get_meta("webp"))
			if key < 0 or key >= list.size():
				continue
			if not done.has(key):
				var img := Image.new()
				if img.load_webp_from_buffer(list[key]) != OK:
					continue
				done[key] = ImageTexture.create_from_image(img)
			mat.albedo_texture = done[key]


## A chunk mesh's material key: its node name without the number the importer adds to keep names unique
## ("lit_e81e432" is "lit_e81e43", export_entry.js `materialName`: kind, then six hex digits).
static func material_key(node_name: String) -> String:
	var re := RegEx.create_from_string("^((?:un)?lit(?:_alpha)?(?:_tex)?_[0-9a-f]{6})")
	var m := re.search(node_name)
	return m.get_string(1) if m != null else node_name


## The prototype's arrays with every vertex colour multiplied by `colour` (the reference's instance colour).
static func _tinted(arrays: Array, colour: Color) -> Array:
	var out_arrays := arrays.duplicate()
	var cols: Variant = arrays[Mesh.ARRAY_COLOR]
	var n: int = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var out := PackedColorArray()
	out.resize(n)
	for i in n:
		var c: Color = (cols as PackedColorArray)[i] if cols is PackedColorArray else Color.WHITE
		out[i] = Color(c.r * colour.r, c.g * colour.g, c.b * colour.b, c.a)
	out_arrays[Mesh.ARRAY_COLOR] = out
	return out_arrays
