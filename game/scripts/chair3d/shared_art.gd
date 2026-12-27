extends RefCounted
## Circle Back's repeated pieces (desks, monitors, chairs, lamps): the packed art keeps each once as a hidden
## prototype under `protos` and lists the placements in the scene's meta "shared" (pack_chair3d_art.gd);
## `bake` builds meshes by chunk and material, with separately culled office furniture and decoration.
## Each placement is tinted by its colour when the floor loads. This keeps the
## download small: the office alone was 680,000 stored vertices.

## Where the packed art lives, and every file of it the floor draws (the lobby, the race's parts, ten
## employees, six chairs).
const Art := preload("res://scripts/threaded_art.gd")
const ART := "res://art/chair3d/"
const FILES: PackedStringArray = ["lobby", "floor", "office", "city", "dynamic", "props",
	"rider_0", "rider_1", "rider_2", "rider_3", "rider_4", "rider_5", "rider_6", "rider_7", "rider_8", "rider_9",
	"chair_0", "chair_1", "chair_2", "chair_3", "chair_4", "chair_5"]

## Every file as a path, for threaded_art.gd.
static var _paths := PackedStringArray()


## Starts loading the art in the background: the game's one loader (threaded_art.gd, a worker thread, one file
## at a time for every 3D mode together; Godot 4.7.2's Mobile renderer can deadlock while a scene loads on the
## main thread, godotengine/godot#123060, the A56 froze on floor 38 on 2026-12-18).
static func request_all() -> void:
	Art.request(_files())


## Collects the file that has finished and starts the next; returns how much of the art is in, 0..1.
static func poll() -> float:
	return Art.poll(_files())


## The floor needs every packed scene, including the garage and promotion cast.
static func ready() -> bool:
	return settled() and failed().is_empty()


static func settled() -> bool:
	return Art.ready(_files())


static func failed() -> PackedStringArray:
	return Art.failed(_files(), "PackedScene")


static func retry_failed() -> void:
	Art.retry(_files(), "PackedScene")


## The packed scene `file` ("floor", "rider_3"): the held one; before `poll` has it, a main-thread load that
## threaded_art.gd counts in `main_loads` (the deadlock above), so the floor never asks before it is ready.
static func scene(file: String) -> PackedScene:
	return Art.take(ART + file + ".scn") as PackedScene


static func _files() -> PackedStringArray:
	if _paths.is_empty():
		for f in FILES:
			_paths.append(ART + f + ".scn")
	return _paths


enum OfficeDetail { SHELL, FURNITURE, CLOSE }


## The stage's part `root` with its placements baked into the chunk groups; returns the placements baked.
## Works on CPU arrays read once per prototype and colour: SurfaceTool.append_from reads its mesh back from the
## GPU on every call, and with 20,000 placements that held the A56's main thread for 69 s (2026-12-18).
static func bake(root: Node, office := false, cache: Dictionary = {}, visit: Dictionary = {}) -> int:
	textures(root, visit)
	if not root.has_meta("shared"):
		return 0
	var data: Dictionary = root.get_meta("shared")
	var protos_node := root.find_child("protos", true, false)
	if protos_node == null:
		return 0
	var parts := protos_node.get_parent()  # the bins are the prototypes' siblings
	if cache.has("chunks"):
		for entry: Array in cache.chunks:
			_chunk_mesh(parts, entry[0], entry[1], entry[2]).mesh = entry[3]
		protos_node.free()
		return cache.count
	var chunks: Array = []
	var names: PackedStringArray = data["protos"]
	var bins: PackedStringArray = data["bins"]
	var mats: PackedStringArray = data["mats"]
	var which: PackedInt32Array = data["which"]
	var xf: PackedFloat32Array = data["xform"]
	var tint: PackedByteArray = data["tint"]
	var proto_mesh: Array[Mesh] = []
	var proto_material: Array[Material] = []
	for name in names:
		var mi := protos_node.find_child(name, true, false) as MeshInstance3D
		proto_mesh.append(mi.mesh if mi != null else null)
		proto_material.append(mi.get_active_material(0) if mi != null and mi.mesh != null else null)
	# The placements grouped by (bin, material), in list order.
	var groups := {}
	var count := which.size() / 3
	for i in count:
		var o := i * 12
		var mat := which[i * 3 + 2]
		var detail := OfficeDetail.SHELL
		if office and mats[mat].begins_with("lit_") and not "_alpha_" in mats[mat] and not "_tex_" in mats[mat]:
			detail = _office_detail(proto_mesh[which[i * 3]], xf, o)
		var key := Vector3i(which[i * 3 + 1], mat, detail)
		if not groups.has(key):
			groups[key] = []  # an Array: a packed array in a Dictionary is copied on append
		(groups[key] as Array).append(i)
	var plain := {}  # prototype -> its arrays, read from the GPU once
	var tinted := {}  # (prototype, colour) -> its arrays with the colour multiplied in
	var baked := 0
	for key: Vector3i in groups:
		var bin_name := bins[key.x]
		var mat_name := mats[key.y]
		var target := _chunk_mesh(parts, bin_name, mat_name, key.z)
		var out := Merge.new()
		var material: Material = null
		if target != null and target.mesh != null and target.mesh.get_surface_count() > 0:
			out.add(target.mesh.surface_get_arrays(0), Transform3D.IDENTITY)
			material = target.get_active_material(0)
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
				material = proto_material[p]
			var o := i * 12
			var t := Transform3D(Basis(Vector3(xf[o], xf[o + 1], xf[o + 2]), Vector3(xf[o + 3], xf[o + 4], xf[o + 5]),
				Vector3(xf[o + 6], xf[o + 7], xf[o + 8])), Vector3(xf[o + 9], xf[o + 10], xf[o + 11]))
			out.add(tinted[tk], t)
			baked += 1
		var mesh := ArrayMesh.new()
		if out.vertices.size() > 0:
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out.arrays(), [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			mesh.surface_set_material(0, material)
		target.mesh = mesh
		chunks.append([bin_name, mat_name, key.z, mesh])
	cache["chunks"] = chunks
	cache["count"] = baked
	protos_node.free()
	return baked


## Legacy exports flattened away object names. Keep printed signs, glass, contacts and large structural
## shapes in the shell. The repeated lit prototypes still identify plant and furniture geometry by scale.
static func _office_detail(mesh: Mesh, xf: PackedFloat32Array, o: int) -> int:
	if mesh == null:
		return OfficeDetail.SHELL
	var x := Vector3(xf[o], xf[o + 1], xf[o + 2]).length()
	var y := Vector3(xf[o + 3], xf[o + 4], xf[o + 5]).length()
	var z := Vector3(xf[o + 6], xf[o + 7], xf[o + 8]).length()
	var width := maxf(x, z)
	var height := xf[o + 10]
	if (absf(height) > .12 and maxf(width, y) < .24) or (height > 2.25 and minf(minf(x, z), y) < .075 and width < 2.5):
		return OfficeDetail.CLOSE
	# The 12-triangle box prototype carries the walls, track edging and furniture tops.
	# Keep those boxes unless their proportions and height identify a raised desk/cabinet.
	if width < 2.2 and height > .25 and height < 1.65 and y < 1.25:
		if mesh.surface_get_array_index_len(0) > 36 or (minf(x, z) > .25 and y < .18):
			return OfficeDetail.FURNITURE
	return OfficeDetail.SHELL


static func _chunk_mesh(parts: Node, bin_name: String, mat_name: String, detail: int) -> MeshInstance3D:
	var bin := parts.get_node_or_null(NodePath(bin_name))
	if bin == null:
		bin = Node3D.new()
		bin.name = bin_name
		parts.add_child(bin)
	var node_name := mat_name
	if detail == OfficeDetail.SHELL:
		for child in bin.get_children():
			if child is MeshInstance3D and not child.has_meta("office_detail") and material_key(child.name) == mat_name:
				return child
	else:
		node_name += "_detail_%d" % detail
	var target := MeshInstance3D.new()
	target.name = node_name
	if detail != OfficeDetail.SHELL:
		target.set_meta("office_detail", detail)
	bin.add_child(target)
	return target


## Soft contact under a seat, baked into vertex alpha and batched by the race.
static func seat_contact(cache: Dictionary) -> ArrayMesh:
	if cache.has("seat_contact"):
		return cache.seat_contact
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 16:
		surface.set_color(Color(.055, .045, .04, .28))
		surface.add_vertex(Vector3.ZERO)
		for edge in [i, i + 1]:
			var angle := TAU * float(edge) / 16.0
			surface.set_color(Color(.055, .045, .04, 0.0))
			surface.add_vertex(Vector3(cos(angle) * .52, 0.0, sin(angle) * .56))
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	surface.set_material(mat)
	var mesh := surface.commit()
	cache["seat_contact"] = mesh
	return mesh


## Take the first native simplification if it stays within the permitted geometric error in metres.
## Positions and original bounds stay in the vertex array, so mesh and body frames are unchanged.
static func simplify_indices(arrays: Array, error: float, preserve_extents := false) -> void:
	var source := ImporterMesh.new()
	source.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays)
	source.generate_lods(60.0, 60.0, [])
	if source.get_surface_lod_count(0) == 0 or source.get_surface_lod_size(0, 0) > error:
		return
	var simplified := source.get_surface_lod_indices(0, 0)
	if preserve_extents:
		_keep_extents(arrays, simplified)
	arrays[Mesh.ARRAY_INDEX] = simplified


static func _keep_extents(arrays: Array, simplified: PackedInt32Array) -> void:
	var original: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bounds := AABB(vertices[simplified[0]], Vector3.ZERO)
	for i in simplified:
		bounds = bounds.expand(vertices[i])
	var extremes := PackedInt32Array([-1, -1, -1, -1, -1, -1])
	var low := bounds.position
	var high := bounds.end
	for i in original.size():
		var v := vertices[original[i]]
		for axis in 3:
			if v[axis] < low[axis]:
				low[axis] = v[axis]
				extremes[axis] = i / 3 * 3
			if v[axis] > high[axis]:
				high[axis] = v[axis]
				extremes[axis + 3] = i / 3 * 3
	var added := {}
	for face in extremes:
		if face >= 0 and not added.has(face):
			simplified.append_array(original.slice(face, face + 3))
			added[face] = true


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
		var flipped := t.basis.determinant() < 0.0
		if idx is PackedInt32Array and not (idx as PackedInt32Array).is_empty():
			var list: PackedInt32Array = idx
			indices.resize(at + list.size())
			for k in list.size():
				indices[at + k] = list[k] + base
		else:
			indices.resize(at + n)
			for k in n:
				indices[at + k] = base + k
		if flipped:
			for k in range(at, indices.size() - 2, 3):
				var b := indices[k + 1]
				indices[k + 1] = indices[k + 2]
				indices[k + 2] = b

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


## Decode WebP textures into visit-owned overrides. The held scenes keep their packed materials.
static func textures(root: Node, visit: Dictionary = {}) -> void:
	if not root.has_meta("webp"):
		return
	var list: Array = root.get_meta("webp")
	var materials: Dictionary = visit.get_or_add("textured_materials", {})
	var images: Dictionary = {}
	if not root.scene_file_path.is_empty():
		var by_scene: Dictionary = visit.get_or_add("decoded_textures", {})
		images = by_scene.get_or_add(root.scene_file_path, {})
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
			if not materials.has(mat):
				if not images.has(key):
					var img := Image.new()
					if img.load_webp_from_buffer(list[key]) != OK:
						continue
					images[key] = ImageTexture.create_from_image(img)
				var textured := mat.duplicate() as BaseMaterial3D
				textured.albedo_texture = images[key]
				materials[mat] = textured
			m.set_surface_override_material(i, materials[mat])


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
