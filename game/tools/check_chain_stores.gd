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
const FrontKit := preload("res://scripts/front_kit.gd")
const INDEX_JSON := "res://map/index.json"
const REACH := 1.5
## The front kit's budget per store (Astra's plan review: ~1,000 for a marked, dressed BIEDRONIX).
const TRIS_FRONT := 1600
const TRIS_MODEL := 4000
## How many of the densest sectors the runtime path builds (each ~10-20 s).
const SAMPLE := 2

var problems: Array[String] = []


## How near a neon word may come to a store's front on the plan (m); the words hang 0.14 m off their wall.
const NEON_CLEAR := 0.5
var neon_seen := 0
## How far a front's foot may be from the pavement in front of it (m): one set by the ground under its wall hung
## 12 m over Solec, on the viaduct's bank (2026-12-22). Store id -> the lowest point of its front.
const FOOT_TOL := 1.3
var feet := {}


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
		for k: Vector2i in by_sector:
			for r: Dictionary in by_sector[k]:
				if feet.has(r["id"]):
					var foot := _mid(r) + Vector2(r["n"][0], r["n"][1]) * MapBuilder.CHAIN_FOOT
					var off: float = feet[r["id"]] - map.ground_height(foot.x, foot.y)
					var fit: Dictionary = r["fit"]
					# a dressed host keeps its own glass: its front may begin at the sign
					var top := maxf(float(fit.get("top", 3.0)), 3.0) if bool(fit.get("dress", false)) else 0.0
					if off < -FOOT_TOL or off > top + FOOT_TOL:
						problems.append("%s: store %s's front stands %.1f m off the pavement" % [k, r["id"], off])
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
				# OP21-F1: the fronts are on the material main.gd's ghost feeds, a shader the ghost cuts
				if mi.material_override != map.get("chain_front_material") or not _ghosted(mi.material_override):
					problems.append("runtime %s: the chain fronts are not on map.chain_front_material with the occlusion ghost" % k)
			if fronts.size() != 1:
				problems.append("runtime %s: %d ChainFronts meshes, 1 wanted" % [k, fronts.size()])
			if tris != int(prebuilt.get(k, -1)):
				problems.append("runtime %s: %d triangles, the prebuilt sector %d (re-run bake_city.gd)" % [k, tris, int(prebuilt.get(k, -1))])
			else:
				print("check_chain_stores: %s runtime = prebuilt, %d triangles, %d stores" % [k, tris, (by_sector[k] as Array).size()])
			sector.free()
		map.free()
	_index_material()
	_signs()
	if neon_seen == 0:
		problems.append("no neon word read from any prebuilt sector: the neon check sees nothing")
	for p in problems:
		print("  " + p)
	var n := 0
	for k: Vector2i in by_sector:
		n += (by_sector[k] as Array).size()
	print("check_chain_stores: %d stores in %d sectors, %d neon words clear of them or named above" % [n, by_sector.size(), neon_seen])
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
	_neon_clear(sector, rows, "prebuilt %s" % k)
	for mi in fronts:
		tris += _tris(mi.mesh)
		if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			problems.append("prebuilt %s: the chain fronts cast a sun shadow" % k)
		if mi.material_override == null or mi.material_override.resource_path.get_file() != "chain_front.res":
			problems.append("prebuilt %s: the chain fronts are not on shared/chain_front.res" % k)
		elif not _ghosted(mi.material_override):
			problems.append("prebuilt %s: the chain fronts' shader has no occlusion ghost (OP21-F1)" % k)
		var box := mi.global_transform * mi.mesh.get_aabb() if mi.is_inside_tree() else mi.transform * mi.mesh.get_aabb()
		for r: Dictionary in rows:
			var mid := _mid(r)
			if mid.x < box.position.x - REACH or mid.x > box.end.x + REACH or mid.y < box.position.z - REACH or mid.y > box.end.z + REACH:
				problems.append("prebuilt %s: store %s's front (%.0f, %.0f) is outside its sector's chain fronts" % [k, r["id"], mid.x, mid.y])
		var verts: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for r: Dictionary in rows:
			var mid := _mid(r)
			var low := INF
			for v in verts:
				if absf(v.x - mid.x) < 2.0 and absf(v.z - mid.y) < 2.0:
					low = minf(low, v.y)
			if low < INF:
				feet[r["id"]] = low
	var cap := 0
	for r: Dictionary in rows:
		cap += TRIS_MODEL if str((r["fit"] as Dictionary).get("model", "")) != "" or bool((r["fit"] as Dictionary).get("pavilion", false)) else TRIS_FRONT
	if tris > cap:
		problems.append("prebuilt %s: %d triangles for %d stores (cap %d: simplify the kit)" % [k, tris, rows.size(), cap])
	sector.free()
	return tris


## The middle of a store's front on the plan, on its drawn wall.
func _mid(r: Dictionary) -> Vector2:
	return (Vector2(r["a"][0], r["a"][1]) + Vector2(r["b"][0], r["b"][1])) * 0.5 + Vector2(r["n"][0], r["n"][1]) * float(r["proud"])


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


## OP21-F1: a front's material whose shader the occlusion ghost cuts (ghost.gdshaderinc's ghost_fade,
## as the building's), so the front thins with the wall it hangs on when the car is behind it.
func _ghosted(m: Material) -> bool:
	var sm := m as ShaderMaterial
	if sm == null or sm.shader == null:
		return false
	var code := sm.shader.code
	return code.contains("ghost.gdshaderinc") and code.contains("ghost_fade(") and code.contains("discard")


## No generic neon word (map_builder.gd _build_neon, a third of the city's street walls) hangs across a
## store's front: at night it glowed over the MIDL hall's sign (found 2026-12-21).
func _neon_clear(sector: Node, rows: Array, where: String) -> void:
	var holder := sector.find_child("Neon", true, false)
	if holder == null:
		return
	for c in holder.get_children():
		var mmi := c as MultiMeshInstance3D
		if mmi == null:
			continue
		# the saved buffer, not get_instance_transform(): without a renderer that one returns zeros and
		# the check saw nothing. A row of 4 floats an axis: basis x, y, z and the origin.
		var buf := mmi.multimesh.buffer
		var n := mmi.multimesh.instance_count
		var stride := buf.size() / maxi(1, n)
		for i in n:
			var o := i * stride
			if stride < 12:
				break
			var t := mmi.transform * Transform3D(Vector3(buf[o], buf[o + 4], buf[o + 8]), Vector3(buf[o + 1], buf[o + 5], buf[o + 9]),
					Vector3(buf[o + 2], buf[o + 6], buf[o + 10]), Vector3(buf[o + 3], buf[o + 7], buf[o + 11]))
			if t.basis.x.length() > 0.5:
				neon_seen += 1
			var half := Vector2(t.basis.x.x, t.basis.x.z) * 0.5
			var mid := Vector2(t.origin.x, t.origin.z)
			for r: Dictionary in rows:
				var pts := Geometry2D.get_closest_points_between_segments(mid - half, mid + half,
						Vector2(r["a"][0], r["a"][1]), Vector2(r["b"][0], r["b"][1]))
				if pts[0].distance_to(pts[1]) < NEON_CLEAR:
					problems.append("%s: a generic neon word hangs across store %s's front" % [where, r["id"]])


## The prebuilt index hands main.gd the very material the sectors draw with. If its chain_front_material
## were null or another instance, the ghost's values would never reach the fronts on the phone.
func _index_material() -> void:
	if not ResourceLoader.exists("res://map/index.res"):
		problems.append("no map/index.res (run bake_city.gd)")
		return
	var index := (load("res://map/index.res") as PackedScene).instantiate()
	var m: Material = index.get("chain_front_material")
	if m == null or m != load("res://map/shared/chain_front.res"):
		problems.append("map/index.res: chain_front_material is not the sectors' shared/chain_front.res, so the ghost cannot reach the fronts (stale city: re-run bake_city.gd)")
	index.free()


## Every chain's sign as the kit builds it: the face is lit at night in its own colour (it went mud
## brown on BIEDRONIX, out-V.md V-3), and the cube sign stands clear of the word (it covered the end of
## HEJ BEJBE, V-4). A 9 m front with room for a cube, the narrowest that gets one is 8 m.
func _signs() -> void:
	for chain in ["biedronix", "frogs", "midl", "rosomak", "hej_bejbe"]:
		for w: float in [8.0, 9.0, 14.0]:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var built := FrontKit.add_chain_front(st, Transform3D.IDENTITY, chain, w, {"room": 3.0, "top": 3.4})
			var a := st.commit_to_arrays()
			var at: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
			var dull := 0
			var face := 0
			var word_end := -INF
			for i in at.size():
				if absf(at[i].z - 0.255) < 0.001:   # the sign face's front
					face += 1
					dull += int(roundi(uv[i].x) != FrontKit.SIGN_FACE)
				elif absf(at[i].z - 0.275) < 0.001:   # the word's pixels
					word_end = maxf(word_end, at[i].x)
			if face == 0 or word_end == -INF or not built.has("cube sign"):
				problems.append("kit %s %.0f m: no sign face, word or cube found, so this check sees nothing" % [chain, w])
			if dull > 0:
				problems.append("kit %s %.0f m: the sign face is not lit at night (part SIGN_FACE)" % [chain, w])
			if word_end > w * 0.5 - 1.05:   # the cube is 0.9 m wide, its middle 0.6 m from the end
				problems.append("kit %s %.0f m: the cube sign covers %.2f m of the word" % [chain, w, word_end - w * 0.5 + 1.05])
