extends SceneTree
## A sector is the same whatever was built before it (docs/DEMO.md 2.4; the streamer builds them in
## whatever order the car drives, bake_city.gd in index order).
##
## Builds every sector from its file three times: in index order, in reverse order, and with the builder
## put back to its state before the first sector each time (`clean`), and compares each sector's meshes, MultiMeshes and collider faces (the same hashes as
## check_streaming.gd's identity part, but per sector, so a difference names the sector that
## changed). A difference means `build_sector` reads state an earlier sector left behind.
## The clean build is there because the two orders alone agree on whatever the first sector spoils for all
## the others: only a corner of the map was ever built by a fresh builder, so the houses of Dobra, Tamka and
## Nowy Świat stood without their fronts in both orders, and in the baked city, and this said OK (2026-12-26).
## The reverse and the clean builds are made by two more copies of this script beside the first
## (`--reverse-to=FILE`, `--clean-to=FILE`, started here): one after the other two orders took 24 to 40 min on a CI runner and grew with every new place
## (2026-12-25, stopped at the nightly's 2400 s limit).
## `--dump=FILE` also writes every sector's hashes (index order) as JSON, to diff two builds of the code.
## Needs a renderer and the sector split (tools/bake_sectors.py): a window opens.
##   godot --path game --resolution 320x180 --script res://tools/check_sector_order.gd [-- --verbose]
## A mesh whose vertices are the same set in another order is counted apart (`order only`), not a failure.
## Prints `check_sector_order: OK` (exit 0) or the sectors that differ (exit 1).

const MapBuilder := preload("res://scripts/map_builder.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var verbose := "--verbose" in OS.get_cmdline_user_args()
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	var keys: Array = index["sectors"]["keys"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sectors="):
			var want := a.trim_prefix("--sectors=").split(",")
			keys = keys.filter(func(k: Array) -> bool: return ("%d_%d" % [int(k[0]), int(k[1])]) in want)
	var rev_keys := keys.duplicate()
	rev_keys.reverse()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--reverse-to="):
			_save(a.trim_prefix("--reverse-to="), _build_all(index, rev_keys))
			quit(0)
			return
		if a.begins_with("--clean-to="):
			_save(a.trim_prefix("--clean-to="), _build_all(index, keys, true))
			quit(0)
			return
	var rev_twin := _start_twin("reverse")
	var clean_twin := _start_twin("clean")
	var fwd := _build_all(index, keys)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dump="):
			# Every sector's hashes in index order, for comparing two builds of the code (before/after a change).
			var f := FileAccess.open(a.trim_prefix("--dump="), FileAccess.WRITE)
			f.store_string(JSON.stringify(fwd, "", true))
			f.close()
	var rev := _finish_twin(rev_twin)
	var clean := _finish_twin(clean_twin)
	if keys.is_empty() or fwd.size() != keys.size() or rev.size() != keys.size() or clean.size() != keys.size():
		print("check_sector_order: FAIL (built %d, %d and %d of %d sectors)" % [fwd.size(), rev.size(), clean.size(), keys.size()])
		quit(1)
		return
	var bad := {}
	var order_only := _compare(fwd, rev, "in reverse order", verbose, bad)
	order_only += _compare(fwd, clean, "by a clean builder", verbose, bad)
	if bad.is_empty():
		print("check_sector_order: OK (%d sectors, index order, reverse order and a clean builder give the same geometry; %d meshes differ in triangle order only)" % [keys.size(), order_only])
		quit(0)
	else:
		print("check_sector_order: FAIL (%d of %d sectors depend on what was built before them)" % [bad.size(), keys.size()])
		quit(1)


## Compares two builds' hashes, prints the sectors that differ and adds them to `bad`; the number of meshes
## that differ in triangle order only.
func _compare(fwd: Dictionary, other: Dictionary, how: String, verbose: bool, bad: Dictionary) -> int:
	var order_only := 0
	for k in fwd:
		var a: Dictionary = fwd[k]
		var b: Dictionary = other.get(k, {})
		var diff := 0
		for item: String in a:
			if b.has(item) and a[item] == b[item]:
				continue
			# A mesh or MultiMesh whose vertices and instances are the same set in another order (its
			# "as a set" entry matches) differs in triangle order only: drawn the same, counted apart.
			if not item.ends_with(" (vertices as a set)") and not item.ends_with(" (instances as a set)") and \
					(a.has(item + " (vertices as a set)") or a.has(item + " (instances as a set)")):
				var twin := item + (" (vertices as a set)" if a.has(item + " (vertices as a set)") else " (instances as a set)")
				if b.has(twin) and a[twin] == b[twin]:
					order_only += 1
					if verbose:
						print("  sector %s: %s: triangle or instance order only" % [k, item])
					continue
			diff += 1
			if verbose:
				print("  sector %s: %s differs: %s vs %s %s" % [k, item, a[item], b.get(item), how])
		for item in b:
			if not a.has(item):
				diff += 1
		if diff > 0:
			bad[k] = true
			print("  sector %s: %d meshes, MultiMeshes or collider sets differ when built %s" % [k, diff, how])
	return order_only


## Starts a copy of this script that makes the build `kind` ("reverse" or "clean"): [pid, its file].
func _start_twin(kind: String) -> Array:
	var file := OS.get_user_data_dir().path_join("sector_order_%s_%d.bin" % [kind, OS.get_process_id()])
	var args := PackedStringArray(["--path", ProjectSettings.globalize_path("res://"), "--resolution", "320x180", "--audio-driver", "Dummy",
			"--script", "res://tools/check_sector_order.gd", "--", "--%s-to=%s" % [kind, file]])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sectors="):
			args.append(a)
	return [OS.create_process(OS.get_executable_path(), args), file]


## Waits for a copy and reads what it built.
func _finish_twin(twin: Array) -> Dictionary:
	while int(twin[0]) > 0 and OS.is_process_running(twin[0]):
		OS.delay_msec(200)
	return _load(twin[1])


## Written whole and renamed, so a copy that died half way leaves no file and the check fails.
func _save(path: String, built: Dictionary) -> void:
	var f := FileAccess.open(path + ".part", FileAccess.WRITE)
	f.store_var(built)
	f.close()
	DirAccess.rename_absolute(path + ".part", path)


## What a copy saved, empty when it saved nothing.
func _load(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	var built: Dictionary = f.get_var()
	f.close()
	DirAccess.remove_absolute(path)
	return built


## sector key -> {item: [count, hash]}; a fresh builder, the sectors built in `order`. With `clean` the
## builder is put back to its state before the first sector ahead of each one (a fresh builder per sector
## would cost its whole set-up, over ten seconds, 120 times).
func _build_all(index: Dictionary, order: Array, clean := false) -> Dictionary:
	var parts: Node3D = MapBuilder.new()
	root.add_child(parts)
	parts.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
	var state: Array = _snapshot(parts) if clean else []
	var out := {}
	for k: Array in order:
		_restore(state)
		var sector: Node3D = parts.build_sector(Vector2i(int(k[0]), int(k[1])))
		parts.add_child(sector)
		out["%d_%d" % [int(k[0]), int(k[1])]] = _collect(sector, parts)
		sector.free()  # three copies of the whole city at once ran a 16 GB machine out of memory
	parts.free()
	return out


## The script variables of the builder and of the scripted helpers it holds, as they are now:
## [[object, name, value, hash]]. An object a variable points to is not copied, its own variables are.
## Static variables are not in it; the reverse order covers those.
func _snapshot(builder: Object) -> Array:
	var state := []
	var seen := {}
	var queue: Array[Object] = [builder]
	while not queue.is_empty():
		var o: Object = queue.pop_back()
		if seen.has(o.get_instance_id()):
			continue
		seen[o.get_instance_id()] = true
		for p in o.get_property_list():
			if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE == 0:
				continue
			var v: Variant = o.get(p["name"])
			if v is RefCounted and not v is Resource and (v as RefCounted).get_script() != null:
				queue.append(v)
			var copy: Variant = v
			if v is Array or v is Dictionary:
				copy = v.duplicate(true)
			state.append([o, p["name"], copy, hash(v)])
	return state


## Puts back every variable that is no longer what `_snapshot` saw.
func _restore(state: Array) -> void:
	for s: Array in state:
		var o: Object = s[0]
		if hash(o.get(s[1])) == s[3]:
			continue
		var v: Variant = s[2]
		o.set(s[1], v.duplicate(true) if v is Array or v is Dictionary else v)


func _collect(node: Node, builder: Node3D) -> Dictionary:
	var out := {}
	var faces := {}
	for n in node.find_children("*", "", true, false):
		var mi := n as MeshInstance3D
		if mi != null and mi.mesh is ArrayMesh:
			var arrays := (mi.mesh as ArrayMesh).surface_get_arrays(0)
			var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			# The meshes share their corners (chunked_surface.gd `index_arrays`): the first triangle by its indices.
			var ix: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array([0, 1, 2])
			var c := (v[ix[0]] + v[ix[1]] + v[ix[2]]) / 3.0
			var key := "mesh %s tile %d,%d" % [_kind(mi.material_override, builder), floori(c.x / Chunked.TILE), floori(c.z / Chunked.TILE)]
			out[key] = [v.size(), hash(arrays)]
			var sum := 0
			for i in v.size():
				sum += hash(v[i])
			out[key + " (vertices as a set)"] = [v.size(), sum]
			continue
		var mmi := n as MultiMeshInstance3D
		if mmi != null and mmi.multimesh.instance_count > 0:
			var mm := mmi.multimesh
			var o := mm.get_instance_transform(0).origin
			var key := "multimesh %s %s tile %d,%d" % [_kind(mmi.material_override, builder),
					n.get_parent().name if n.get_parent().name in ["LampHalos", "Neon"] else "", floori(o.x / MapBuilder.INSTANCE_CELL), floori(o.z / MapBuilder.INSTANCE_CELL)]
			# Node names are numbered in build order; sibling MultiMeshes of one kind are told apart by their place in the sector.
			var base_key := key
			var dup := 1
			while out.has(key):
				dup += 1
				key = "%s #%d" % [base_key, dup]
			out[key] = [mm.instance_count, hash(mm.buffer)]
			var isum := 0
			for i in mm.instance_count:
				isum += hash(mm.get_instance_transform(i))
			out[key + " (instances as a set)"] = [mm.instance_count, isum]
			continue
		var cs := n as CollisionShape3D
		if cs != null and cs.shape is ConcavePolygonShape3D:
			var f := (cs.shape as ConcavePolygonShape3D).get_faces()
			for i in range(0, f.size() - 2, 3):
				var h := hash([f[i], f[i + 1], f[i + 2]])
				faces[h] = int(faces.get(h, 0)) + 1
		elif cs != null and cs.shape is BoxShape3D:
			var h := hash([cs.position, (cs.shape as BoxShape3D).size])
			faces[h] = int(faces.get(h, 0)) + 1
	var fsum := 0
	for h in faces:
		fsum += int(h) * 31 + int(faces[h])
	out["colliders"] = [faces.size(), fsum]
	return out


func _kind(m: Material, builder: Node3D) -> String:
	if m == builder.flat_material:
		return "ground"
	if m == builder.building_material:
		return "buildings"
	if m == builder.leaf_material:
		return "leaves"
	if m is ShaderMaterial and (m as ShaderMaterial).shader != null:
		return (m as ShaderMaterial).shader.resource_path.get_file().get_basename()
	return m.get_class() if m != null else "none"
