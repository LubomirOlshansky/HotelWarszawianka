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
## `site`), the same list tools/check_architecture.py holds every sector build script to. Prints
## `check_worker_build: OK`, else the sector and exit 1. From the map index alone, ~40 s.
##   godot --headless --path game --script res://tools/check_worker_build.gd [-- --seconds=S]

const Solidity := preload("res://scripts/solidity.gd")
const CityBarriers := preload("res://scripts/city_barriers.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const INDEX_JSON := "res://map/index.json"
## The functions allowed to read a file or a mesh in sector build code (tools/check_architecture.py's
## worker rule); an entry with a `site` names a site whose build reads what such a function cached.
const WORKER_LIST := "res://tools/worker_main_thread.json"
## A sector builds in ~15 s on one CI core; a stuck worker never ends.
const SECONDS := 120.0

var map: Node3D
var seconds := SECONDS
## The sites whose build reads a file, from WORKER_LIST; each one's sectors are built on the worker.
var sites: Array[String] = []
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
	for key in keys:
		var ms := _build_on_worker(key)
		if ms < 0:
			print("check_worker_build: the worker's build of %s did not end in %d s (it waits for the main thread)" % [
					MapBuilder.sector_name(key), int(seconds)])
			# The stuck thread cannot be joined: leave without waiting for it.
			OS.kill(OS.get_process_id())
			return
		print("check_worker_build: %s built on the worker in %d ms" % [MapBuilder.sector_name(key), ms])
	print("check_worker_build: OK")
	quit(0)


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
		var r: Node3D = map.build_sector(key, false, false)
		if r != null:
			r.free())
	while t.is_alive():
		OS.delay_msec(5)
		if Time.get_ticks_msec() - t0 > int(seconds * 1000.0):
			return -1
	t.wait_to_finish()
	return Time.get_ticks_msec() - t0
