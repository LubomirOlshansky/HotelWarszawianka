extends SceneTree
## The chain stores' fronts in the real city (chain-shops plan v2, PR 1, 2026-12-20): every placed row
## of game/data/chain_stores.json is built on BOTH city paths. The prebuilt sectors (the phone's path,
## bake_city.gd) each hold one `ChainFronts` mesh, without sun shadow, on the shared chain_front.res
## material, whose bounds reach every placed front of the sector (within REACH m of its middle, at
## its wall); the runtime path (MapBuilder.build_sector, here for the SAMPLE sectors with the most
## stores) builds the same triangles. A front costs at most TRIS_FRONT triangles (a modelled store
## TRIS_MODEL). tools/chain_stores.py check holds the table itself (ids, hosts, overlaps).
## Needs the sector split and the prebuilt city (tools/setup_map.sh, bake_city.gd). Prints
## `check_chain_stores: OK`, else the problems and exit 1.
##   godot --headless --path game --script res://tools/check_chain_stores.gd

const MapBuilder := preload("res://scripts/map_builder.gd")
const TABLE := "res://data/chain_stores.json"
const INDEX_JSON := "res://map/index.json"
const REACH := 1.5
## The front kit's budget per store (Astra's plan review: ~1,000 for a marked, dressed BIEDRONIX).
const TRIS_FRONT := 1600
const TRIS_MODEL := 4000
## How many of the densest sectors the runtime path builds (each ~10-20 s).
const SAMPLE := 2

var problems: Array[String] = []


func _initialize() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(TABLE))
	if not parsed is Dictionary:
		print("check_chain_stores: %s missing or broken" % TABLE)
		quit(1)
		return
	var by_sector := {}
	for r: Dictionary in parsed["stores"]:
		if str(r["state"]) != "placed":
			continue
		var k := Vector2i(int(r["sector"][0]), int(r["sector"][1]))
		if not by_sector.has(k):
			by_sector[k] = []
		(by_sector[k] as Array).append(r)
	if by_sector.is_empty():
		print("check_chain_stores: no placed store")
		quit(1)
		return
	var prebuilt := {}
	for k: Vector2i in by_sector:
		prebuilt[k] = _prebuilt_tris(k, by_sector[k])
	# the runtime path: the densest sectors built as the streamer builds them, same triangles
	if not FileAccess.file_exists(INDEX_JSON):
		problems.append("no map/index.json: run tools/setup_map.sh")
	else:
		var map: Node3D = MapBuilder.new()
		root.add_child(map)
		map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string(INDEX_JSON)), ShaderMaterial.new(), ShaderMaterial.new())
		var keys: Array = by_sector.keys()
		keys.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
			var na: int = (by_sector[a] as Array).size()
			var nb: int = (by_sector[b] as Array).size()
			return na > nb or (na == nb and (a.x < b.x or (a.x == b.x and a.y < b.y))))
		for k: Vector2i in keys.slice(0, SAMPLE):
			var sector: Node3D = map.build_sector(k)
			var fronts := _fronts(sector)
			var tris := 0
			for mi in fronts:
				tris += _tris(mi.mesh)
			if fronts.size() != 1:
				problems.append("runtime %s: %d ChainFronts meshes, 1 wanted" % [k, fronts.size()])
			if tris != int(prebuilt.get(k, -1)):
				problems.append("runtime %s: %d triangles, the prebuilt sector %d (re-run bake_city.gd)" % [k, tris, int(prebuilt.get(k, -1))])
			else:
				print("check_chain_stores: %s runtime = prebuilt, %d triangles, %d stores" % [k, tris, (by_sector[k] as Array).size()])
			sector.free()
		map.free()
	for p in problems:
		print("  " + p)
	var n := 0
	for k: Vector2i in by_sector:
		n += (by_sector[k] as Array).size()
	print("check_chain_stores: %d stores in %d sectors" % [n, by_sector.size()])
	print("check_chain_stores: " + ("OK" if problems.is_empty() else "%d problems" % problems.size()))
	quit(0 if problems.is_empty() else 1)


## The prebuilt sector's chain fronts: one mesh, no shadow, the shared material, reaching every front.
func _prebuilt_tris(k: Vector2i, rows: Array) -> int:
	var path := "res://map/sectors/%s.scn" % MapBuilder.sector_name(k)
	if not ResourceLoader.exists(path):
		problems.append("%s: no prebuilt sector (run bake_city.gd)" % path)
		return -1
	var sector: Node = (load(path) as PackedScene).instantiate()
	var fronts := _fronts(sector)
	var tris := 0
	if fronts.size() != 1:
		problems.append("prebuilt %s: %d ChainFronts meshes, 1 wanted (stale city: re-run bake_city.gd)" % [k, fronts.size()])
	for mi in fronts:
		tris += _tris(mi.mesh)
		if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			problems.append("prebuilt %s: the chain fronts cast a sun shadow" % k)
		if mi.material_override == null or mi.material_override.resource_path.get_file() != "chain_front.res":
			problems.append("prebuilt %s: the chain fronts are not on shared/chain_front.res" % k)
		var box := mi.global_transform * mi.mesh.get_aabb() if mi.is_inside_tree() else mi.transform * mi.mesh.get_aabb()
		for r: Dictionary in rows:
			var mid := (Vector2(r["a"][0], r["a"][1]) + Vector2(r["b"][0], r["b"][1])) * 0.5 \
					+ Vector2(r["n"][0], r["n"][1]) * float(r["proud"])
			if mid.x < box.position.x - REACH or mid.x > box.end.x + REACH or mid.y < box.position.z - REACH or mid.y > box.end.z + REACH:
				problems.append("prebuilt %s: store %s's front (%.0f, %.0f) is outside its sector's chain fronts" % [k, r["id"], mid.x, mid.y])
	var cap := 0
	for r: Dictionary in rows:
		cap += TRIS_MODEL if str((r["fit"] as Dictionary).get("model", "")) != "" or bool((r["fit"] as Dictionary).get("pavilion", false)) else TRIS_FRONT
	if tris > cap:
		problems.append("prebuilt %s: %d triangles for %d stores (cap %d: simplify the kit)" % [k, tris, rows.size(), cap])
	sector.free()
	return tris


func _fronts(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for c in n.find_children("ChainFronts*", "MeshInstance3D", true, false):
		out.append(c as MeshInstance3D)
	return out


func _tris(m: Mesh) -> int:
	var t := 0
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		var idx: Variant = a[Mesh.ARRAY_INDEX]
		t += (idx.size() if idx != null and idx.size() > 0 else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return t
