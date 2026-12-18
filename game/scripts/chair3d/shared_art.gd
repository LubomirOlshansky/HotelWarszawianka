extends RefCounted
## Circle Back's repeated pieces (desks, monitors, chairs, lamps): the packed art keeps each once as a hidden
## prototype under `protos` and lists the placements in the scene's meta "shared" (pack_chair3d_art.gd);
## `bake` builds the same per-chunk meshes the export used to store (one mesh per chunk and material, so the
## draw calls are unchanged), each placement tinted by its colour, when the floor loads. This keeps the
## download small: the office alone was 680,000 stored vertices.

## The stage's part `root` with its placements baked into the chunk groups; returns the placements baked.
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
	var tinted := {}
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
		var st := SurfaceTool.new()
		var material: Material = null
		if target != null and target.mesh != null and target.mesh.get_surface_count() > 0:
			st.append_from(target.mesh, 0, Transform3D.IDENTITY)
			material = target.mesh.surface_get_material(0)
		for i: int in groups[key]:
			var p := which[i * 3]
			var colour := Color8(tint[i * 3], tint[i * 3 + 1], tint[i * 3 + 2])
			var tk := Vector2i(p, colour.to_rgba32())
			if not tinted.has(tk):
				tinted[tk] = _tinted(proto_mesh[p], colour)
			var src: Mesh = tinted[tk]
			if src == null:
				continue
			if material == null:
				material = src.surface_get_material(0)
			var o := i * 12
			var t := Transform3D(Basis(Vector3(xf[o], xf[o + 1], xf[o + 2]), Vector3(xf[o + 3], xf[o + 4], xf[o + 5]),
				Vector3(xf[o + 6], xf[o + 7], xf[o + 8])), Vector3(xf[o + 9], xf[o + 10], xf[o + 11]))
			st.append_from(src, 0, t)
			baked += 1
		var mesh := st.commit(null, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		if mesh.get_surface_count() > 0:
			mesh.surface_set_material(0, material)
		if target == null:
			target = MeshInstance3D.new()
			target.name = mat_name
			bin.add_child(target)
		target.mesh = mesh
	protos_node.queue_free()
	return baked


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


## The prototype with every vertex colour multiplied by `colour` (the reference's instance colour).
static func _tinted(mesh: Mesh, colour: Color) -> Mesh:
	if mesh == null or mesh.get_surface_count() == 0:
		return null
	var arrays := mesh.surface_get_arrays(0)
	var cols: Variant = arrays[Mesh.ARRAY_COLOR]
	var n: int = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var out := PackedColorArray()
	out.resize(n)
	for i in n:
		var c: Color = (cols as PackedColorArray)[i] if cols is PackedColorArray else Color.WHITE
		out[i] = Color(c.r * colour.r, c.g * colour.g, c.b * colour.b, c.a)
	arrays[Mesh.ARRAY_COLOR] = out
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	m.surface_set_material(0, mesh.surface_get_material(0))
	return m
