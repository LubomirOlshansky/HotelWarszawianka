extends SceneTree
## The quit fix (CI's firstlife EXIT HANG, 2026-11-27): quitting while the streamer's worker builds a
## runtime sector ends within seconds, not after the whole build (33-63 s on 2 cores).
##
## Sets up the runtime map (map_builder.gd `setup_streamed`, as sector_streamer.gd `open` does,
## without the roof pass), builds sector SLOW whole on the main thread (its time is
## what a quit waited before), then twice starts a streamer's worker on it and takes the streamer
## out of the tree, which is what quitting does (`_exit_tree`), at STOP_AT of that time. Checks: the
## worker was still building when the quit came (else the check proves nothing), the quit waited
## at most MAX_STOP_SHARE of the whole build (or MIN_STOP_MS), the builder handed back the map's
## own data and output node (`data`, `_out`), its flag is down again, and a small sector built
## afterwards by the same builder has the same nodes as one from a fresh builder (a stopped build
## leaves nothing behind for the next). Then the same at JUMP_AT for a jump: `_drop_task` for another
## sector (a teleport, tow or respawn loads that one at once) stops the build too and puts the
## worker's sector back in the queue.
## Headless is enough (it times the build and counts nodes; no mesh data is compared).
##   godot --headless --path game --script res://tools/check_stream_quit.gd
## Needs the sector split (tools/bake_sectors.py). Prints `check_stream_quit: OK` (exit 0) or the
## problems (exit 1).

const MapBuilder := preload("res://scripts/map_builder.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
## The sector the quit waited on in CI's firstlife hang: by the start (Plac Defilad, the Christmas
## market's site, whose build alone takes 20-23 s of the sector's 30 s on 4 cores). With no such
## sector, the biggest sector file.
const SLOW := Vector2i(-2, 1)
## When the quit comes, as shares of the sector's whole build: in the flat layers, and in the walls.
const STOP_AT: Array[float] = [0.15, 0.6]
## When the jump (a teleport to another sector) comes: in the landmarks.
const JUMP_AT := 0.6
## A quit may wait at most this share of the whole build (before the fix: the rest of it), or MIN_STOP_MS.
const MAX_STOP_SHARE := 0.35
const MIN_STOP_MS := 300

var problems: Array[String] = []


## A minimal prebuilt scene keeps this worker test independent of the asset bake.
class PrebuiltFixture extends SectorStreamer:
	var scene_path: String
	var quit_during_load := false

	func _scene_path(_key: Vector2i) -> String:
		if quit_during_load:
			_quitting = true
		return scene_path


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	await _prebuilt_jump()
	var index: Variant = JSON.parse_string(FileAccess.get_file_as_string(SectorStreamer.INDEX_JSON))
	if not index is Dictionary:
		print("check_stream_quit: FAIL (no %s: run tools/bake_sectors.py)" % SectorStreamer.INDEX_JSON)
		quit(1)
		return
	var keys := _by_size(index)
	var big := SLOW
	var small: Vector2i = keys[0]
	if not big in keys:
		big = keys[-1]
	var map: Node3D = MapBuilder.new()
	root.add_child(map)
	map.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
	var whole: Dictionary = map.data
	# The whole build of the busiest sector first, on the main thread: how long a quit waited before
	# (and the builder's lazy caches are warm, as in a game that has streamed a while).
	var t_full := Time.get_ticks_msec()
	map.build_sector(big, false, false).free()
	var full_ms := Time.get_ticks_msec() - t_full
	var stops: Array[String] = []
	for share: float in STOP_AT:
		var stop_ms := await _quit_during(map, big, int(full_ms * share))
		stops.append("%d ms at %d %%" % [stop_ms, roundi(share * 100.0)])
		if stop_ms > maxi(MIN_STOP_MS, int(full_ms * MAX_STOP_SHARE)):
			problems.append("the quit %d %% into the build of %s waited %d ms for the worker (the whole build takes %d ms; at most %d %% of it, or %d ms)" % [
					roundi(share * 100.0), MapBuilder.sector_name(big), stop_ms, full_ms, roundi(MAX_STOP_SHARE * 100.0), MIN_STOP_MS])
		if not is_same(map.data, whole):
			problems.append("the stopped build left the builder on the sector's data")
		if map._out != map:
			problems.append("the stopped build left the builder's output on the sector's root")
		if map.cancel_build:
			problems.append("cancel_build stays set after the quit")
	# The teleport fix: a jump to another sector while the worker builds this one stops the build too.
	var jump_ms := await _quit_during(map, big, int(full_ms * JUMP_AT), small)
	stops.append("a jump %d ms at %d %%" % [jump_ms, roundi(JUMP_AT * 100.0)])
	if jump_ms > maxi(MIN_STOP_MS, int(full_ms * MAX_STOP_SHARE)):
		problems.append("a jump to %s %d %% into the build of %s waited %d ms for the worker (the whole build takes %d ms; at most %d %% of it, or %d ms)" % [
				MapBuilder.sector_name(small), roundi(JUMP_AT * 100.0), MapBuilder.sector_name(big), jump_ms, full_ms, roundi(MAX_STOP_SHARE * 100.0), MIN_STOP_MS])
	if not is_same(map.data, whole) or map._out != map or map.cancel_build:
		problems.append("the jump's stopped build left the builder on the sector (data, output or cancel_build)")
	# Nothing of the stopped build carries into the next one.
	var after := _shape(map.build_sector(small))
	var fresh_map: Node3D = MapBuilder.new()
	root.add_child(fresh_map)
	fresh_map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string(SectorStreamer.INDEX_JSON)), ShaderMaterial.new(), ShaderMaterial.new())
	var fresh := _shape(fresh_map.build_sector(small))
	if after != fresh:
		problems.append("%s built after the stopped build differs from a fresh builder's (%d nodes against %d)" % [
				MapBuilder.sector_name(small), after.size(), fresh.size()])
	map.free()
	fresh_map.free()
	if problems.is_empty():
		print("check_stream_quit: OK (%s builds in %d ms; a quit during it waited %s; %s rebuilt the same after)" % [
				MapBuilder.sector_name(big), full_ms, ", ".join(stops), MapBuilder.sector_name(small)])
		quit(0)
	else:
		for p in problems:
			print("check_stream_quit: " + p)
		print("check_stream_quit: FAIL (%d problems)" % problems.size())
		quit(1)


## Park the worker just before its load to prove what it does when a jump wakes it up.
func _prebuilt_jump() -> void:
	var path := "user://check_stream_quit_%d.scn" % OS.get_process_id()
	var node := Node3D.new()
	var scene := PackedScene.new()
	scene.pack(node)
	node.free()
	if ResourceSaver.save(scene, path) != OK:
		problems.append("D08 could not save the prebuilt scene fixture")
		return
	var key := Vector2i.ZERO
	var other := Vector2i.RIGHT
	for need: Vector2i in [other, key]:
		var streamer := PrebuiltFixture.new()
		streamer.prebuilt = true
		streamer.gate_pieces = false
		streamer.scene_path = path
		streamer.map = MapBuilder.new()  # a sector handed over asks it what is shown (`show_xmas_in`)
		streamer.add_child(streamer.map)
		streamer._sectors = Node3D.new()
		streamer.add_child(streamer._sectors)
		root.add_child(streamer)
		streamer._state[key] = {"s": SectorStreamer.LOADING}
		streamer._task_key = key
		streamer._thread = Thread.new()
		streamer._thread.start(func() -> void:
			streamer._wait_gate()
			streamer._make(key))
		while not streamer._gate_waiting:
			await process_frame
		streamer._drop_task(need)
		if need == other:
			if streamer._state[key]["s"] != SectorStreamer.WANTED or streamer._task_t[1] != 0:
				problems.append("D08 a jump to another sector loaded the old prebuilt scene before requeuing it")
			streamer._make(other)
			if streamer._task_root == null:
				problems.append("D08 the old task's abort also blocked the destination load")
		elif streamer._state[key]["s"] != SectorStreamer.ADDING:
			problems.append("D08 a jump to the worker's own sector did not keep its scene")
		streamer.free()
	_prebuilt_quit_during_load(path, key)
	await _prebuilt_quit_at_gate(path, key)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


## A prebuilt worker woken by scene exit must not start loading its scene.
func _prebuilt_quit_at_gate(path: String, key: Vector2i) -> void:
	var streamer := PrebuiltFixture.new()
	streamer.prebuilt = true
	streamer.gate_pieces = false
	streamer.scene_path = path
	root.add_child(streamer)
	streamer._thread = Thread.new()
	streamer._thread.start(func() -> void:
		streamer._wait_gate()
		streamer._make(key))
	while not streamer._gate_waiting:
		await process_frame
	root.remove_child(streamer)
	if streamer._task_t[1] != 0:
		problems.append("D17 quitting with a parked prebuilt worker still loaded its scene")
	streamer.free()


## A load already in flight may complete, but there is no need to instantiate it after quit.
func _prebuilt_quit_during_load(path: String, key: Vector2i) -> void:
	var streamer := PrebuiltFixture.new()
	streamer.prebuilt = true
	streamer.scene_path = path
	streamer.quit_during_load = true
	root.add_child(streamer)
	streamer._make(key)
	if streamer._task_t[1] == 0 or streamer._task_root != null:
		problems.append("D17 the prebuilt task instantiated its scene after quit during load")
	streamer.free()


## Starts the streamer's worker on `key` as `_poll_worker` does, lets it run `after_ms`, then takes
## the streamer out of the tree as quitting does (`_exit_tree`): the ms that took.
## With `jump_to` (a sector key), the main thread loads that one at once instead (a teleport, a tow,
## a respawn: `_load_now` calls `_drop_task`): the ms `_drop_task` took, the worker's sector back in
## the queue.
func _quit_during(map: Node3D, key: Vector2i, after_ms: int, jump_to: Variant = null) -> int:
	var streamer := SectorStreamer.new()
	streamer.map = map
	streamer.prebuilt = false
	root.add_child(streamer)
	streamer._task_key = key
	streamer._thread = Thread.new()
	streamer._thread.start(streamer._make.bind(key), Thread.PRIORITY_LOW)
	var t_wait := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t_wait < after_ms:
		await process_frame
	if not streamer._thread.is_alive():
		problems.append("the build of %s ended within %d ms, before the quit: nothing was stopped" % [MapBuilder.sector_name(key), after_ms])
	var t0 := Time.get_ticks_msec()
	if jump_to != null:
		streamer._state[key] = {"s": SectorStreamer.LOADING}
		streamer._drop_task(jump_to)
	else:
		root.remove_child(streamer)
	var ms := Time.get_ticks_msec() - t0
	if streamer._thread != null:
		problems.append("the streamer still holds its worker after %s" % ("_drop_task" if jump_to != null else "_exit_tree"))
	if jump_to != null:
		if streamer._task_root != null:
			problems.append("the jump kept the stopped build's partial root")
		if streamer._state[key]["s"] != SectorStreamer.WANTED:
			problems.append("the jump left the worker's sector %s in state %s, not back in the queue" % [MapBuilder.sector_name(key), streamer._state[key]["s"]])
		root.remove_child(streamer)
	streamer.free()
	return ms


## The index's sector keys, the smallest sector file first.
func _by_size(index: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var size := {}
	for k: Array in index["sectors"]["keys"]:
		var key := Vector2i(int(k[0]), int(k[1]))
		var f := FileAccess.open(MapBuilder.SECTOR_DIR + "%d_%d.json" % [key.x, key.y], FileAccess.READ)
		size[key] = f.get_length() if f != null else 0
		out.append(key)
	out.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return size[a] < size[b])
	return out


## A built sector's nodes (path, class, and a mesh's vertex count and a MultiMesh's instances),
## sorted; the root is freed. An unnamed node's path carries Godot's running counter
## (`@MeshInstance3D@304`), which differs between two builders by how many nodes each made before,
## so the counter is dropped: only the shape is compared.
func _shape(sector: Node3D) -> Array[String]:
	var out: Array[String] = []
	var auto := RegEx.create_from_string("@([A-Za-z0-9_]+)@[0-9]+")
	for n in sector.find_children("*", "", true, false):
		var s := "%s %s" % [auto.sub(str(sector.get_path_to(n)), "@$1@", true), n.get_class()]
		var mm := n as MultiMeshInstance3D
		if mm != null and mm.multimesh != null:
			s += " x%d" % mm.multimesh.instance_count
		out.append(s)
	out.sort()
	sector.free()
	return out
