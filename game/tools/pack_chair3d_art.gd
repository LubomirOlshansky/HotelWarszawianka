extends SceneTree
## Packs the glb files tools/chair3d/export_art.mjs wrote (Circle Back's own art, outside the repo) into
## compressed Godot scenes under res://art/chair3d/: vertex attributes compressed (16-bit positions,
## octahedral normals), vertex colours used as albedo (the reference colours every instance by vertex),
## each file zstd-compressed. Only these .scn files are committed and shipped.
##   godot --headless --path game --script res://tools/pack_chair3d_art.gd -- --nosave --from=DIR [--only=a,b]
## --repack-props applies the same pack step to the shipped props scene without the source GLB.
## A rider file keeps only its employee (the seat's occupant joints and the distant stand-in): the chair
## comes from chair_M.scn at load (rider_rig.gd `compose`), so the stock chair is not stored ten times.
## Prints `pack_chair3d_art: OK` and exits 0, or the files it could not pack and exits 1.

const SharedArt := preload("res://scripts/chair3d/shared_art.gd")
const RiderRig := preload("res://scripts/chair3d/rider_rig.gd")


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	for arg in args:
		if arg != "--repack-props" and not arg.begins_with("--repack-props="):
			continue
		var path := SharedArt.ART + "props.scn"
		var input := path if arg == "--repack-props" else arg.trim_prefix("--repack-props=")
		var scene := load(input) as PackedScene
		if scene == null:
			quit(1)
			return
		var root := scene.instantiate()
		_pack_props(root)
		var packed := PackedScene.new()
		var error := packed.pack(root)
		if error == OK:
			error = ResourceSaver.save(packed, path, ResourceSaver.FLAG_COMPRESS)
		root.free()
		print("pack_chair3d_art: repack props returned ", error)
		quit(0 if error == OK else 1)
		return
	var from := ""
	var only := PackedStringArray()
	for a in args:
		if a.begins_with("--from="):
			from = a.trim_prefix("--from=")
		elif a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
	if from == "":
		print("pack_chair3d_art: FAIL --from=DIR missing")
		quit(1)
		return
	var bad := 0
	for f in DirAccess.get_files_at(from):
		if not f.ends_with(".glb") or (not only.is_empty() and not f.get_basename() in only):
			continue
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(from.path_join(f), st) != OK:
			print("pack_chair3d_art: FAIL cannot read ", f)
			bad += 1
			continue
		var root: Node = doc.generate_scene(st)
		root.name = f.get_basename()
		if f.begins_with("rider_"):
			root = _occupant_only(root)
		for n: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
			n.mesh = _compressed(n.mesh as ArrayMesh)
		var inst := from.path_join(f.get_basename() + "_inst.json")
		if FileAccess.file_exists(inst):
			_keep_placements(root, inst)
			if f == "office.glb":
				_move_start_desk(root)
		_webp_textures(root)
		if f.get_basename() == "props":
			_pack_props(root)
		if f.get_basename() == "city":
			fogless(root)
		for n in root.find_children("*", "", true, false):
			n.owner = root
		var tris := 0
		for n: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
			if n.mesh == null:
				continue
			for i in n.mesh.get_surface_count():
				var indices := (n.mesh as ArrayMesh).surface_get_array_index_len(i)
				tris += (indices if indices > 0 else (n.mesh as ArrayMesh).surface_get_array_len(i)) / 3
		var packed := PackedScene.new()
		packed.pack(root)
		var out := "res://art/chair3d/%s.scn" % f.get_basename()
		var err := ResourceSaver.save(packed, out, ResourceSaver.FLAG_COMPRESS)
		print("pack_chair3d_art: %s %d triangles -> %s %d KB (err %d)" % [f, tris, out, FileAccess.get_file_as_bytes(out).size() / 1024, err])
		root.free()
		if err != OK:
			bad += 1
	print("pack_chair3d_art: OK" if bad == 0 else "pack_chair3d_art: FAIL %d" % bad)
	quit(0 if bad == 0 else 1)


## Repack the existing owned scene or a new export. Each body keeps its own frame and material groups.
## Contact prints, display decals and tinted glass share the unshaded alpha overlay atlas.
static func _pack_props(root: Node) -> void:
	if root.has_meta("merged_props"):
		return
	var images: Array = root.get_meta("webp", [])
	var rects: Array[Rect2i] = [Rect2i(1, 1, 2, 2)]  # White sample for untextured tinted glass.
	var decoded: Array[Image] = []
	var atlas_size := Vector2i(4, 4)
	for bytes: PackedByteArray in images:
		var image := Image.new()
		if image.load_webp_from_buffer(bytes) != OK:
			push_error("pack_chair3d_art: invalid prop overlay texture")
			return
		image.convert(Image.FORMAT_RGBA8)
		decoded.append(image)
		rects.append(Rect2i(Vector2i(1, atlas_size.y + 1), image.get_size()))
		atlas_size.x = maxi(atlas_size.x, image.get_width() + 2)
		atlas_size.y += image.get_height() + 2
	var atlas := Image.create(atlas_size.x, atlas_size.y, false, Image.FORMAT_RGBA8)
	atlas.fill_rect(Rect2i(0, 0, 4, 4), Color.WHITE)
	for i in decoded.size():
		var image := decoded[i]
		var dest := rects[i + 1].position
		var size := image.get_size()
		atlas.blit_rect(image, Rect2i(Vector2i.ZERO, size), dest)
		# Pad the outer texels so bilinear sampling at UV 0 or 1 stays inside its image.
		for y in [-1, size.y]:
			atlas.blit_rect(image, Rect2i(0, clampi(y, 0, size.y - 1), size.x, 1), dest + Vector2i(0, y))
		for x in [-1, size.x]:
			atlas.blit_rect(atlas, Rect2i(dest.x + clampi(x, 0, size.x - 1), dest.y - 1, 1, size.y + 2), dest + Vector2i(x, -1))
	var overlay := StandardMaterial3D.new()
	overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	overlay.cull_mode = BaseMaterial3D.CULL_DISABLED
	overlay.vertex_color_use_as_albedo = true
	overlay.set_meta("webp", images.size())
	for i in 24:
		var body := root.find_child("prop_%d" % i, true, false) as Node3D
		if body != null:
			_pack_body(body, overlay, rects, Vector2(atlas_size))
	images.append(atlas.save_webp_to_buffer(false))
	root.set_meta("webp", images)
	root.set_meta("merged_props", true)


static func _pack_body(body: Node3D, overlay: Material, rects: Array[Rect2i], size: Vector2) -> void:
	var groups := {}
	for child: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		var pose := child.transform
		var parent := child.get_parent() as Node3D
		while parent != body:
			pose = parent.transform * pose
			parent = parent.get_parent() as Node3D
		for i in child.mesh.get_surface_count():
			var mat := child.get_active_material(i) as BaseMaterial3D
			var arrays := child.mesh.surface_get_arrays(i)
			var uses_overlay := mat != null and (mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED
				or mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED)
			var key: Material = overlay if uses_overlay else mat
			if uses_overlay:
				var rect := rects[int(mat.get_meta("webp", -1)) + 1]
				var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
				var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
				uv.resize(colors.size())
				for j in colors.size():
					uv[j] = (Vector2(rect.position) + uv[j] * Vector2(rect.size)) / size
					colors[j] *= mat.albedo_color
				arrays[Mesh.ARRAY_TEX_UV] = uv
				arrays[Mesh.ARRAY_COLOR] = colors
			if not groups.has(key):
				groups[key] = SharedArt.Merge.new()
			groups[key].add(arrays, pose)
	# Meshes live under the body's rigid pivot. Keep any intervening authored nodes and their transforms.
	for child in body.find_children("*", "MeshInstance3D", true, false):
		child.mesh = null
		if child.get_child_count() == 0:
			child.free()
	var merged := ArrayMesh.new()
	for mat: Material in groups:
		var arrays: Array = groups[mat].arrays()
		if mat != overlay and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() > 9000:
			SharedArt.simplify_indices(arrays, .03, true)
		merged.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		merged.surface_set_material(merged.get_surface_count() - 1, mat)
	var instance := MeshInstance3D.new()
	instance.name = "Surfaces"
	instance.mesh = merged
	body.add_child(instance)
	instance.owner = body.owner


## The skyline's materials with fog off, packed so (the reference's city ignores the office fog): switched
## at run time, each would make a new shader on the main thread, where Godot 4.7.2 can deadlock
## (shared_art.gd `request_all`).
static func fogless(root: Node) -> void:
	for m: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var mat := m.mesh.surface_get_material(i) as BaseMaterial3D
			if mat != null:
				mat.disable_fog = true


## The employee alone: a `seat` holding the occupant joints (with their local frames) and the stand-in.
static func _occupant_only(root: Node) -> Node:
	for n in root.find_children("*", "", true, false):
		n.owner = null  # the glTF scene's owner; the packed scene sets its own
	var out := Node3D.new()
	out.name = root.name
	var seat_to := Node3D.new()
	seat_to.name = "seat"
	out.add_child(seat_to)
	var seat := root.find_child("seat", true, false)
	if seat != null:
		for what: String in RiderRig.OCCUPANT:
			var n := seat.find_child(what, false, false)
			if n != null:
				seat.remove_child(n)
				seat_to.add_child(n)
	var proxy := root.find_child("proxy", true, false) as Node3D
	if proxy != null:
		var at := proxy.transform
		proxy.get_parent().remove_child(proxy)
		out.add_child(proxy)
		proxy.transform = at
	root.free()
	return out


## The part's shared pieces (export_entry.js `flatten` with `shared`): the placements list goes into the
## scene's meta "shared" as packed arrays (shared_art.gd bakes the chunk meshes from them at load); the
## prototypes stay under `protos`, hidden.
static func _keep_placements(root: Node, path: String) -> void:
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(path))
	var names := PackedStringArray()
	var bins := PackedStringArray()
	var mats := PackedStringArray()
	var which := PackedInt32Array()
	var xf := PackedFloat32Array()
	var tint := PackedByteArray()
	var index := func(arr: PackedStringArray, v: String) -> int:
		var i := arr.find(v)
		if i < 0:
			arr.append(v)
			i = arr.size() - 1
		return i
	for p: Array in list:
		which.append(index.call(names, str(p[0])))
		which.append(index.call(bins, str(p[1])))
		which.append(index.call(mats, str(p[2])))
		var m: Array = p[3]
		for k in [0, 1, 2, 4, 5, 6, 8, 9, 10, 12, 13, 14]:
			xf.append(float(m[k]))
		for c: float in p[4]:
			tint.append(clampi(roundi(c * 255.0), 0, 255))
	root.set_meta("shared", {"protos": names, "bins": bins, "mats": mats, "which": which, "xform": xf, "tint": tint})
	var protos := root.find_child("protos", true, false) as Node3D
	if protos != null:
		protos.visible = false
	print("pack_chair3d_art: %s placements of %d prototypes" % [list.size(), names.size()])


## The left workstation in the opening straight intersects the end of the adjoining wall.
## Move the whole station down the straight, including its occupant, screens and floor contacts.
static func _move_start_desk(root: Node) -> void:
	var shared: Dictionary = root.get_meta("shared", {})
	if shared.is_empty():
		return
	var xf: PackedFloat32Array = shared["xform"]
	var station := Rect2(-8.0, -6.4, 3.0, 3.2)
	for i in range(9, xf.size(), 12):
		if station.has_point(Vector2(xf[i], xf[i + 2])):
			xf[i + 2] -= 1.55
	shared["xform"] = xf
	root.set_meta("shared", shared)


## Textures kept as lossy WebP bytes, once each in the scene's meta "webp" (an Array), the material naming
## its index in its own meta "webp" (the floor's printed marble, screens and
## signs were stored losslessly, most of the part's size); shared_art.gd `textures` decodes them at load.
## (PortableCompressedTexture2D came back empty after a save and load on 4.7, so the bytes are kept plainly.)
static func _webp_textures(root: Node) -> void:
	var done := {}
	var list: Array[PackedByteArray] = []
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mesh := (n as MeshInstance3D).mesh
		for i in mesh.get_surface_count():
			var mat := mesh.surface_get_material(i) as BaseMaterial3D
			if mat == null or mat.albedo_texture == null:
				continue
			var tex: Texture2D = mat.albedo_texture
			if not done.has(tex):
				var img := tex.get_image()
				if img.is_compressed():
					img.decompress()
				img.clear_mipmaps()
				list.append(img.save_webp_to_buffer(true, .82))
				done[tex] = list.size() - 1
			mat.set_meta("webp", done[tex])
			mat.albedo_texture = null
	if not list.is_empty():
		root.set_meta("webp", list)


## The same surfaces with compressed attributes and materials that take the vertex colour as albedo.
static func _compressed(m: ArrayMesh) -> ArrayMesh:
	var out := ArrayMesh.new()
	for i in m.get_surface_count():
		var arrays := m.surface_get_arrays(i)
		var mat := m.surface_get_material(i)
		if mat is StandardMaterial3D and arrays[Mesh.ARRAY_COLOR] != null:
			(mat as StandardMaterial3D).vertex_color_use_as_albedo = true
		out.add_surface_from_arrays(m.surface_get_primitive_type(i), arrays, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		out.surface_set_material(i, mat)
		out.surface_set_name(i, m.surface_get_name(i))
	return out
