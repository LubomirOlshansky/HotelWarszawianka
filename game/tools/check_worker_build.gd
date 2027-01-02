extends SceneTree
## The runtime city's hang (2026-11-28): since the Palace's Blender model became the default
## (#1100), the streamer's worker never finished building the Palace's sector. The build read the
## glb there (`load`, `Mesh.surface_get_arrays`), synchronous calls into the RenderingServer that
## wait for the main thread, while the main thread waited for the worker (sector_streamer.gd
## `_join_worker`, on a teleport, a tow, a respawn or a quit). tajny-run stopped after 900 s at the
## race to Kemal's; firstlife's EXIT HANG (#1153) and the jump wait (#1160) were the same wait.
##
## This check builds the sectors that hold the sites read from files (the Palace's glb) on a
## second thread while the main thread only sleeps, as `_join_worker` does: each build must end
## within the deadline. The sites come from game/tools/worker_main_thread.json (the entries with a
## `site`), the same list tools/check_architecture.py holds every sector build script to.
##
## The sectors it built are also held to ADR-0053 (2026-12-22): no heavy house or ground mesh and no
## heavy batch reaches far past its culling tile, and the city's meshes share their corners. Prints
## `check_worker_build: OK`, else the sector and exit 1. From the map index alone, ~40 s.
##   godot --headless --path game --script res://tools/check_worker_build.gd [-- --seconds=S]

const Solidity := preload("res://scripts/solidity.gd")
const CityBarriers := preload("res://scripts/city_barriers.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")
const BlockCity := preload("res://scripts/block_city.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const Tiers := preload("res://scripts/tiers.gd")
const INDEX_JSON := "res://map/index.json"
## The functions allowed to read a file or a mesh in sector build code (tools/check_architecture.py's
## worker rule); an entry with a `site` names a site whose build reads what such a function cached.
const WORKER_LIST := "res://tools/worker_main_thread.json"
## How far a tile's triangles may reach past it, all told: each is filed by its centre (a roof or a
## lawn hangs over by half its length).
const OVERHANG := 128.0
## A sector builds in ~15 s on one CI core; a stuck worker never ends.
const SECONDS := 120.0

var map: Node3D
var seconds := SECONDS
## The sites whose build reads a file, from WORKER_LIST; each one's sectors are built on the worker.
var sites: Array[String] = []
## The sector the worker built last.
var _built: Node3D
## The glb's triangles in the cache after `setup_streamed`.
var _glb_tris := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	Solidity.barrier_look_from(args)
	CityBarriers.fence_v2 = "--fence-v2" in args
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seconds="):
			seconds = float(a.trim_prefix("--seconds="))
	sites = worker_sites()
	if sites.is_empty():
		print("check_worker_build: no entry with a site in %s" % WORKER_LIST)
		quit(1)
		return
	if not FileAccess.file_exists(INDEX_JSON):
		print("check_worker_build: no map/index.json: run tools/setup_map.sh once")
		quit(1)
		return
	map = MapBuilder.new()
	root.add_child(map)
	map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string(INDEX_JSON)), ShaderMaterial.new(), ShaderMaterial.new())
	# A worker that finds no glb surfaces in the cache builds the code model and ends quickly, so
	# a fast build alone would pass a silent fallback (audit, 2026-11-28): the cache must hold the
	# glb that the Palace builds from, filled on this (the main) thread by `setup_streamed`. A new
	# site in WORKER_LIST adds its own "was it cached" test here.
	if "palace" in sites:
		if Landmarks.palace_source() == "code":
			print("check_worker_build: the Palace builds from code (--palace= or AW_PALACE): nothing read from a file")
			quit(1)
			return
		var path := Landmarks.palace_glb_path()
		_glb_tris = _cached_tris(path)
		if _glb_tris <= 0:
			print("check_worker_build: setup_streamed left no surfaces of %s in the cache: every Palace sector would be the code model" % path)
			quit(1)
			return
		print("check_worker_build: %s cached on the main thread, %d triangles" % [path, _glb_tris])
	var keys: Array[Vector2i] = []
	for s: Dictionary in map._marks.sites:
		if not str(s["key"]) in sites:
			continue
		var box: Rect2 = s["box"]
		for c in [box.position, box.end, Vector2(box.position.x, box.end.y), Vector2(box.end.x, box.position.y)]:
			var k := MapBuilder.sector_of(c.x, c.y)
			if not k in keys:
				keys.append(k)
	if keys.is_empty():
		print("check_worker_build: none of %s in the map" % [sites])
		quit(1)
		return
	var campaign_batches := 0
	for key in keys:
		var ms := _build_on_worker(key)
		if ms < 0:
			print("check_worker_build: the worker's build of %s did not end in %d s (it waits for the main thread)" % [
					MapBuilder.sector_name(key), int(seconds)])
			# The stuck thread cannot be joined: leave without waiting for it.
			OS.kill(OS.get_process_id())
			return
		print("check_worker_build: %s built on the worker in %d ms" % [MapBuilder.sector_name(key), ms])
		var wide := _wide_batches(_built)
		var campaign := _built.get_node_or_null("SawaCampaign") as MeshInstance3D
		if campaign != null:
			campaign_batches += 1
			if not _sawa_campaign_ok(campaign):
				_built.free()
				print("check_worker_build: Sawa's prints and full-size fringe must share one opaque ad surface")
				quit(1)
				return
			if not _sawa_ground_ok(_built):
				_built.free()
				print("check_worker_build: Sawa's granite must be in the existing flat city batch")
				quit(1)
				return
		_built.free()
		if not wide.is_empty():
			print("check_worker_build: %s sends the graphics chip what the view doesn't show (ADR-0053):\n  %s" % [
					MapBuilder.sector_name(key), "\n  ".join(wide)])
			quit(1)
			return
	if "dtc" in sites and campaign_batches != 1:
		print("check_worker_build: Sawa's campaign is missing or built in several sectors")
		quit(1)
		return
	var ok := _blocks_join(keys[0])
	print("check_worker_build: " + ("OK" if ok else "FAIL (Blocks worker handoff)"))
	quit(0 if ok else 1)


## On the main thread, verify the worker emitted both atlas cells on the cached ad material.
func _sawa_campaign_ok(campaign: MeshInstance3D) -> bool:
	var material := campaign.material_override as ShaderMaterial
	if material == null or material != map._shared.get("sawa_campaign"):
		return false
	if campaign.mesh == null or campaign.mesh.get_surface_count() != 1 or material.shader == null:
		return false
	var atlas := material.get_shader_parameter("posters") as Texture2D
	if atlas == null or atlas.resource_path != "res://art/ads/sawa_campaign.png":
		return false
	if material.shader.resource_path != "res://shaders/street_ads.gdshader":
		return false
	var arrays := campaign.mesh.surface_get_arrays(0)
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var prints := [false, false]
	for uv in uvs:
		if uv.x >= 0.0:
			prints[int(uv.y >= 0.5)] = true
	map.show_xmas(false)
	var dark: bool = material.get_shader_parameter("fairy_lights") == false
	map.show_xmas(true)
	return prints.all(func(present: bool) -> bool: return present) and dark \
			and material.get_shader_parameter("fairy_lights") == true \
			and material.get_shader_parameter("soft_highlights") == true and _sawa_fringe_ok(arrays)


## Measure the built drops, including the set-back canopy over the link.
func _sawa_fringe_ok(arrays: Array) -> bool:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var drops := 0
	var covered := 0.0
	var setbacks := 0
	var last := Vector3.INF
	for i in range(0, vertices.size(), 6):
		if uvs[i].x >= -1.0:
			continue
		var a := vertices[i]
		var bottom_right := vertices[i + 2]
		var top_left := vertices[i + 4]
		var width := a.distance_to(bottom_right)
		var height := top_left.y - a.y
		if absf(width - 0.07) > 0.001 or height < 0.149 or height > 0.451:
			return false
		var at := (a + bottom_right) * 0.5
		if last.is_finite():
			var gap := Vector2(at.x - last.x, at.z - last.z).length()
			if gap <= 0.35:
				if gap < 0.25:
					return false
				covered += gap
			else:
				setbacks += 1
		last = at
		drops += 1
	return covered >= 119.0 and setbacks == 1 and drops * 2 <= 1500


## Probe the middle of the former grass patch in the real sector's ground mesh.
func _sawa_ground_ok(sector: Node3D) -> bool:
	var p := Vector2(-920.7, 181.6)
	var grade: float = map.terrain_height(p.x, p.y)
	var base := Vector3(p.x, grade + 0.035, p.y)
	var top := Vector3(p.x, grade + 0.14, p.y)
	for node in sector.get_children():
		var ground := node as MeshInstance3D
		if ground == null or ground.material_override != map.flat_material:
			continue
		if not ground.get_aabb().grow(0.1).has_point(base):
			continue
		var arrays := ground.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for i in range(0, indices.size(), 3):
			var a := indices[i]
			if uv[a].y == MapBuilder.L_PLAZA and Geometry3D.segment_intersects_triangle(top, base,
					vertices[a], vertices[indices[i + 1]], vertices[indices[i + 2]]) != null:
				return true
	return false


## Headless may let a worker read meshes without blocking. Require that only the main-thread
## handoff ever converts them, and that a blocking jump can join the real Blocks worker.
func _blocks_join(key: Vector2i) -> bool:
	var streamer := SectorStreamer.new()
	streamer.map = map
	streamer._sectors = Node3D.new()
	streamer.add_child(streamer._sectors)
	streamer.keys.append(key)
	map.open_maps(streamer.keys, 1)
	streamer._state[key] = {"s": SectorStreamer.WANTED}
	streamer.stuck_ms = int(seconds * 1000.0)
	streamer.worker_stuck.connect(func(_why: String, sector: String, _ms: int, recovered: bool) -> void:
		if not recovered:
			print("check_worker_build: Blocks worker did not join for %s" % sector)
			OS.kill(OS.get_process_id()))
	var before := Tiers.blocks
	Tiers.blocks = true
	streamer._poll_worker(Vector3.ZERO)
	var joined := streamer._join_worker("Blocks check", false)
	var sector := streamer._task_root
	streamer._task_root = null
	var detailed := 0
	var converted := 0
	if sector != null:
		for child in sector.get_children():
			var node := child as MeshInstance3D
			if BlockCity.is_building(node, map.building_material):
				if node.mesh.has_meta(BlockCity.BUILT):
					converted += 1
				else:
					detailed += 1
	var ok := detailed > 0 and converted == 0
	print("check_worker_build: Blocks worker joined in %d ms with %d detailed and %d converted meshes" % [joined, detailed, converted])
	if sector != null and streamer._start_adding(key, sector):
		for child: Node in streamer._state[key]["queue"]:
			var node := child as MeshInstance3D
			if BlockCity.is_building(node, map.building_material) and node.mesh.has_meta(BlockCity.BUILT):
				converted += 1
			child.free()
		streamer._state[key]["queue"].clear()
		ok = ok and converted == detailed
		print("check_worker_build: %d Blocks meshes at the main-thread handoff" % converted)
	else:
		ok = false
	Tiers.blocks = before
	streamer.free()
	return ok


## The sector's meshes and batches that break ADR-0053.
func _wide_batches(sector: Node3D) -> PackedStringArray:
	var out := PackedStringArray()
	for c in sector.get_children():
		var mi := c as MeshInstance3D
		var mmi := c as MultiMeshInstance3D
		if mi != null and mi.material_override in [map.building_material, map.flat_material]:
			var mesh := mi.mesh as ArrayMesh
			var tris := mesh.surface_get_array_index_len(0) / 3
			if tris == 0:
				out.append("%s: %d corners, none shared" % [mi.name, mesh.surface_get_array_len(0)])
			var size := mesh.get_aabb().size
			if tris > Chunked.LIGHT and maxf(size.x, size.z) > Chunked.TILE + OVERHANG:
				out.append("%s: %d triangles over %.0f x %.0f m" % [mi.name, tris, size.x, size.z])
		elif mmi != null and mmi.name != &"Panels":  # the panels: barrier_cull.gd trims them
			var tris := MapBuilder._triangles_of(mmi.multimesh.mesh) * mmi.multimesh.instance_count
			var size := mmi.multimesh.custom_aabb.size
			if tris > MapBuilder.INSTANCE_SPLIT and maxf(size.x, size.z) > MapBuilder.INSTANCE_CELL + 40.0 + 1.0:
				out.append("%s: %d triangles over %.0f x %.0f m" % [mmi.name, tris, size.x, size.z])
	return out


## The `site` of each entry of WORKER_LIST that has one, in its order, each once.
static func worker_sites() -> Array[String]:
	var out: Array[String] = []
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(WORKER_LIST))
	if not data is Dictionary or not data.get("main_thread") is Array:
		return out
	for e: Variant in data["main_thread"]:
		if e is Dictionary and str(e.get("site", "")) != "" and not str(e["site"]) in out:
			out.append(str(e["site"]))
	return out


## The triangles of the cached surfaces of the glb at `path` (centre.gd `_glb_surfaces`, read
## without loading anything), 0 when it is not cached or empty.
func _cached_tris(path: String) -> int:
	var have: Variant = Landmarks._glb_surfaces.get(path)
	if not have is Array:
		return 0
	var n := 0
	for surf: Dictionary in have:
		n += floori((surf["idx"] as PackedInt32Array).size() / 3.0)
	return n


## Builds the sector on a second thread while this one only sleeps (no frame, no queue flushed),
## as the streamer's `_join_worker`. The ms it took, or -1 past the deadline.
func _build_on_worker(key: Vector2i) -> int:
	var t0 := Time.get_ticks_msec()
	var t := Thread.new()
	t.start(func() -> void:
		_built = map.build_sector(key, false, false))
	while t.is_alive():
		OS.delay_msec(5)
		if Time.get_ticks_msec() - t0 > int(seconds * 1000.0):
			return -1
	t.wait_to_finish()
	return Time.get_ticks_msec() - t0
