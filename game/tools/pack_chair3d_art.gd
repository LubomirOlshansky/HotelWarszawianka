extends SceneTree
## Packs the glb files tools/chair3d/export_art.mjs wrote (Circle Back's own art, outside the repo) into
## compressed Godot scenes under res://art/chair3d/: vertex attributes compressed (16-bit positions,
## octahedral normals), vertex colours used as albedo (the reference colours every instance by vertex),
## each file zstd-compressed. Only these .scn files are committed and shipped.
##   godot --headless --path game --script res://tools/pack_chair3d_art.gd -- --nosave --from=DIR [--only=a,b]
## Prints `pack_chair3d_art: OK` and exits 0, or the files it could not pack and exits 1.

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
		var tris := 0
		for n in root.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			mi.mesh = _compressed(mi.mesh as ArrayMesh)
			for i in mi.mesh.get_surface_count():
				tris += (mi.mesh as ArrayMesh).surface_get_array_index_len(i) / 3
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
