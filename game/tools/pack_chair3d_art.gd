extends SceneTree
## Packs the glb files tools/chair3d/export_art.mjs wrote (Circle Back's own art, outside the repo) into
## compressed Godot scenes under res://art/chair3d/: vertex attributes compressed (16-bit positions,
## octahedral normals), vertex colours used as albedo (the reference colours every instance by vertex),
## each file zstd-compressed. Only these .scn files are committed and shipped.
##   godot --headless --path game --script res://tools/pack_chair3d_art.gd -- --nosave --from=DIR [--only=a,b]
## A rider file keeps only its employee (the seat's occupant joints and the distant stand-in): the chair
## comes from chair_M.scn at load (rider_rig.gd `compose`), so the stock chair is not stored ten times.
## Prints `pack_chair3d_art: OK` and exits 0, or the files it could not pack and exits 1.

const RiderRig := preload("res://scripts/chair3d/rider_rig.gd")


func _init() -> void:
	var from := ""
	var only := PackedStringArray()
	for a in OS.get_cmdline_user_args():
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
		var tris := 0
		for n in root.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			mi.mesh = _compressed(mi.mesh as ArrayMesh)
			for i in mi.mesh.get_surface_count():
				tris += (mi.mesh as ArrayMesh).surface_get_array_index_len(i) / 3
		var inst := from.path_join(f.get_basename() + "_inst.json")
		if FileAccess.file_exists(inst):
			_keep_placements(root, inst)
		_webp_textures(root)
		if f.get_basename() == "city":
			fogless(root)
		for n in root.find_children("*", "", true, false):
			n.owner = root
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
