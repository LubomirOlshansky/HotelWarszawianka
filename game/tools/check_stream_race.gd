extends SceneTree
## Exercises the prebuilt streamer's jump, unload and quit paths with real sector meshes.
## In the drift quest the focus can be across town from the car. Its worker loads pieces
## while the main thread destroys the previous sector's nodes at the end of the frame.
## Then the 3D modes' art (threaded_art.gd) loads under the same fire: on a worker it gave two
## meshes one RID, and checks that only entered the padel hall failed now and then (2026-12-23).
## Between the two, the Christmas set (map_builder.gd `show_xmas`) on the phone's city: switched while its
## sectors are far away and while they load, it must be wholly there or wholly gone.

const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const CityMaps := SectorStreamer.CityMaps
const ThreadedArt := preload("res://scripts/threaded_art.gd")
const SharedArt := preload("res://scripts/chair3d/shared_art.gd")
const PadelDoor := preload("res://scripts/padel_door.gd")
const ErrorTrap := preload("res://scripts/error_trap.gd")
const GATE := Vector3(1326, 0, -787)
const CITY := Vector3(-768, 0, -768)
const FRAMES := 480
## Christmas pieces that stop a car [name, spot, half the length of the ray through it].
const XMAS := [["the tree on Plac Zamkowy", Vector2(-692.0, -1522.0), 7.0], ["the skate hire on the Rynek", Vector2(-820.4, -1756.2), 2.5]]
## The market's tree on Plac Defilad, 16 m on the roof grid (the two above are not on it).
const XMAS_ROOF := Vector2(-963.5, 288.4)

var problem := ""


class CheckedStreamer extends SectorStreamer:
	var fixture_scene := ""
	var ordinary_loads := 0

	func _scene_path(key: Vector2i) -> String:
		return super._scene_path(key) if fixture_scene.is_empty() else fixture_scene

	func _make(key: Vector2i) -> void:
		ordinary_loads += 1
		super._make(key)


class PreloadedSector extends SectorStreamer:
	func _make(key: Vector2i) -> void:
		# Stand-in for the synchronous read of the same sector from disk.
		_task_root = Node3D.new()
		_task_root.name = MapBuilder.sector_name(key)


func _initialize() -> void:
	preload("res://tools/fakes.gd").require_fixed_fps(self, "check_stream_race")
	_run()


func _run() -> void:
	await process_frame
	_force_preloaded()
	if problem != "":
		print("check_stream_race: FAIL (%s)" % problem)
		quit(1)
		return
	_early_fixture()
	if problem != "" or "--early-only" in OS.get_cmdline_user_args():
		if problem == "":
			print("check_stream_race: OK (early scene handoff bypasses the ordinary loader)")
		else:
			print("check_stream_race: FAIL (%s)" % problem)
		quit(0 if problem == "" else 1)
		return
	if not ResourceLoader.exists(SectorStreamer.INDEX_SCENE):
		print("check_stream_race: FAIL (needs the prebuilt map)")
		quit(1)
		return
	var errors := ErrorTrap.new()
	OS.add_logger(errors)
	var world := Node3D.new()
	var streamer := CheckedStreamer.new()
	var camera := Camera3D.new()
	root.add_child(world)
	root.add_child(streamer)
	world.add_child(camera)
	camera.rotation.x = -PI / 2.0
	streamer.sector_ready.connect(_check_meshes)
	var rendered := DisplayServer.get_name() != "headless"
	var was_on := LoadYield.on
	LoadYield.on = rendered
	streamer.open(world, true, null, null, GATE)
	LoadYield.on = was_on
	if rendered:
		if streamer._early == null:
			problem = "read beside the build: the early reader did not start"
		else:
			while streamer._early.is_alive():
				await process_frame
			_read_beside_build(streamer)
	for frame in (FRAMES if problem == "" else 0):
		var car := GATE if frame % 40 < 20 else CITY
		var away := CITY if car == GATE else GATE
		var focus := away if frame % 20 < 10 else car
		camera.position = focus + Vector3.UP * 50.0
		streamer.update(focus, car, camera)
		# Give the loader four bursts per frame. Exercise the same mesh allocator on
		# the main thread so a conflicting slot can be observed in a short run.
		for burst in 4:
			streamer._open_gate()
			_churn()
		await process_frame
		if problem != "":
			break
	for sector in streamer._sectors.get_children():
		for node in sector.get_children():
			if str(node.name).begins_with("@"):
				problem = "%s/%s keeps a saved automatic name: a node added in play can take it" % [sector.name, node.name]
	if problem == "":
		await _christmas(streamer, camera)
	var unloads := streamer.unloads
	var forced := streamer.forced
	if problem == "":
		await _map_slot_race(streamer)
	var maps: CityMaps = streamer.map.city_maps
	root.remove_child(streamer)
	if problem == "" and maps.free_slots() != CityMaps.SLOTS:
		problem = "map slots: quitting did not return every slot"
	streamer.free()
	world.free()
	if problem == "":
		await _art()
	OS.remove_logger(errors)
	if problem == "" and not errors.errors.is_empty():
		problem = errors.errors[0]["text"]
	if problem == "" and (unloads == 0 or forced == 0):
		problem = "the jumps did not force a load and unload"
	if problem == "":
		print("check_stream_race: OK (%d forced loads, %d unloads; Christmas and the last map slot checked)" % [forced, unloads])
		quit(0)
	else:
		print("check_stream_race: FAIL (%s)" % problem)
		quit(1)


## A resume snap can need a queued sector immediately, while the title still holds its packed scene.
func _force_preloaded() -> void:
	var streamer := PreloadedSector.new()
	var map := SectorStreamer.MapBuilder.new()
	root.add_child(map)
	root.add_child(streamer)
	streamer.map = map
	streamer._sectors = map
	streamer.prebuilt = true
	streamer.hurry = true
	streamer._car = Vector3.ZERO
	var key := Vector2i.ZERO
	var far := Vector2i(2, 0)
	streamer.keys.assign([key, far])
	streamer._state[key] = {"s": SectorStreamer.QUEUED}
	streamer._state[far] = {"s": SectorStreamer.IN, "want": true}
	map.city_maps = CityMaps.new()
	var grid := Vector4(0.0, 0.0, SectorStreamer.SECTOR, 0.0)
	map.city_maps.setup(streamer.keys, grid, grid, 1)
	map.city_maps.reserve(far)
	var scene := PackedScene.new()
	var pre_read := Node3D.new()
	pre_read.name = SectorStreamer.MapBuilder.sector_name(key)
	pre_read.set_meta("pre_read", true)
	var side := int(map.city_maps.fine.w)
	var rgba := Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
	var rg := Image.create_empty(side, side, false, Image.FORMAT_RG8)
	pre_read.set_meta("map_slices", [rgba, rg, rgba])
	scene.pack(pre_read)
	pre_read.free()
	streamer._early_held[key] = [scene]
	streamer._load_now(key)
	var state: Dictionary = streamer._state[key]
	if state["s"] != SectorStreamer.IN or not (state["root"] as Node3D).has_meta("pre_read"):
		problem = "forced preload: queued sector did not use the held scene"
	elif not map.city_maps.has(key) or map.city_maps.has(far) or streamer._early_held.has(key):
		problem = "forced preload: the map slot or the held scene was not released as expected"
	else:
		print("forced preload: held scene went IN and took the occupied map slot")
	streamer.free()
	map.free()


## The sectors read beside the build under the title: one that is wanted goes in without a worker and lets go of
## what was held for it; the first update after the title lets go of the rest.
func _read_beside_build(streamer: CheckedStreamer) -> void:
	streamer._tend_early()
	var remaining := streamer._early_held.keys()
	if remaining.size() < 2:
		problem = "read beside the build: expected held scenes for the requested sector and its neighbour"
		return
	var key: Vector2i = remaining.pop_front()
	var ordinary_before := streamer.ordinary_loads
	streamer._state[key]["s"] = SectorStreamer.WANTED
	streamer._poll_worker(Vector3.ZERO)
	if streamer.ordinary_loads != ordinary_before:
		problem = "read beside the build: the ordinary loader ran for a held scene"
		return
	if streamer._state[key]["s"] != SectorStreamer.ADDING or streamer._thread != null:
		problem = "read beside the build: the sector was not taken from what was read"
		return
	for step in 400:
		if streamer._state[key]["s"] == SectorStreamer.IN:
			break
		streamer._add_nodes(Time.get_ticks_usec())
	streamer._tend_early()
	var kept := remaining.all(func(other: Vector2i) -> bool: return streamer._early_held.has(other))
	if streamer._state[key]["s"] != SectorStreamer.IN or streamer._early_held.has(key) or not kept:
		problem = "read beside the build: under the title only the sector that is in lets go of its pieces"
		return
	streamer.hurry = false
	streamer._tend_early()
	if not streamer._early_held.is_empty():
		problem = "read beside the build: pieces still held after the title"


## The headless renderer uses the ordinary loader on the same thread. A small prebuilt scene
## exercises both choices without a renderer or baked city files.
func _early_fixture() -> void:
	var path := "user://check_stream_race_%d.scn" % OS.get_process_id()
	var node := Node3D.new()
	var scene := PackedScene.new()
	var packed := scene.pack(node)
	node.free()
	if packed != OK or ResourceSaver.save(scene, path) != OK:
		problem = "read beside the build: could not save the prebuilt fixture"
		return
	var streamer := CheckedStreamer.new()
	streamer.prebuilt = true
	streamer.hurry = true
	streamer.fixture_scene = path
	streamer.keys.assign([Vector2i.ZERO, Vector2i.RIGHT])
	var map := SectorStreamer.MapBuilder.new()
	map.open_maps(streamer.keys, 1)
	streamer.map = map
	streamer.add_child(map)
	streamer._sectors = Node3D.new()
	map.add_child(streamer._sectors)
	for key in streamer.keys:
		streamer._state[key] = {"s": SectorStreamer.QUEUED}
	root.add_child(streamer)
	streamer._early_run(streamer.keys)
	_read_beside_build(streamer)
	streamer.free()
	DirAccess.remove_absolute(path)


## Starts adding on the last slot, then makes another sector finish before the first map upload.
func _map_slot_race(streamer: SectorStreamer) -> void:
	streamer._drop_task()
	streamer._car = Vector3.INF  # the city is emptied by hand here: no car stands in it
	for key: Vector2i in streamer.keys:
		if streamer._state[key]["s"] != SectorStreamer.QUEUED:
			streamer._unload(key)
	await process_frame
	var maps: CityMaps = streamer.map.city_maps
	if maps.free_slots() != CityMaps.SLOTS:
		problem = "map slots: unloading did not return every slot"
		return
	var sliced: Dictionary[Vector2i, bool] = {}
	streamer.sector_ready.connect(func(sector: Node3D) -> void:
		if sector.has_meta("map_slices"):
			sliced[SectorStreamer._key_of(str(sector.name).trim_prefix("s_"))] = true)
	var streamed := Vector2i(-1, 2)
	var forced := Vector2i(0, -3)
	for key: Vector2i in streamer.keys:
		if maps.free_slots() == 1:
			break
		if key != streamed and key != forced:
			streamer._load_now(key)
	if maps.free_slots() != 1:
		problem = "map slots: could not fill all but one slot"
		return
	streamer._state[streamed]["s"] = SectorStreamer.WANTED
	streamer._poll_worker(Vector3.ZERO)
	var adding: Dictionary = streamer._state[streamed]
	if adding["s"] != SectorStreamer.ADDING or adding["map_part"] != 0 or not sliced.has(streamed):
		problem = "map slots: the streamed sector did not reach ADDING with slices waiting"
		return
	streamer._load_now(forced)
	if streamer._state[forced]["s"] != SectorStreamer.IN or not sliced.has(forced) or not maps.has(forced):
		problem = "map slots: the forced sector did not finish with its slices"
		return
	var queue: Array = adding["queue"]
	for step in queue.size() + 3:
		streamer._add_nodes(Time.get_ticks_usec())
		if adding["s"] == SectorStreamer.IN:
			break
	if adding["s"] != SectorStreamer.IN:
		problem = "map slots: the streamed sector did not finish"
		return
	var taken := 0
	for key: Vector2i in streamer.keys:
		if streamer._state[key]["s"] == SectorStreamer.IN and sliced.has(key):
			if not maps.has(key):
				problem = "map slots: %s is IN with slices and no slot" % SectorStreamer.MapBuilder.sector_name(key)
				return
			taken += 1
	if taken + maps.free_slots() != CityMaps.SLOTS:
		problem = "map slots: %d taken plus %d free, expected %d" % [taken, maps.free_slots(), CityMaps.SLOTS]
		return
	streamer._unload(streamed)
	streamer._state[streamed]["s"] = SectorStreamer.WANTED
	streamer._poll_worker(Vector3.ZERO)
	if streamer._state[streamed]["s"] != SectorStreamer.ADDING:
		problem = "map slots: the streamed sector did not return to ADDING"
		return
	streamer._unload(streamed)
	if maps.has(streamed) or maps.free_slots() != CityMaps.SLOTS - taken + 1:
		problem = "map slots: unloading an unfinished sector did not return its slot"


## Leaves for GATE, switches the set there, comes back, and switches it again as the sectors load.
func _christmas(streamer: SectorStreamer, camera: Camera3D) -> void:
	for turn: Array in [[false, 0], [true, 0], [false, 3], [true, 3], [false, 1]]:  # [the set at the end, switches on the way in]
		var on: bool = turn[0]
		await _go(streamer, camera, GATE, 0, on)
		for row: Array in XMAS:
			var st: Dictionary = streamer._state.get(SectorStreamer.MapBuilder.sector_of(row[1].x, row[1].y), {})
			if st.get("s", SectorStreamer.QUEUED) != SectorStreamer.QUEUED:
				problem = "Christmas: %s never left the city" % row[0]
		streamer.map.show_xmas(on)
		await _go(streamer, camera, Vector3(-755.0, 0.0, -1640.0), int(turn[1]), on)
		await physics_frame
		await physics_frame
		for row: Array in XMAS:
			_xmas_spot(streamer.map, row, on)
		if problem != "":
			return


## Moves the view and the car to `to` and waits until every sector round it is in. `flips` switches on the way end at `on`.
func _go(streamer: SectorStreamer, camera: Camera3D, to: Vector3, flips: int, on: bool) -> void:
	camera.position = to + Vector3.UP * 50.0
	for frame in 400:
		# The view first, so the sectors come in piece by piece; then the car, which loads what is left at once.
		streamer.update(to, to if frame > 200 else GATE, camera)
		if frame < flips * 2:
			streamer.map.show_xmas(on == (frame % 2 == 1))
		await process_frame
		if frame > 200 and streamer._thread == null and streamer._state.values().all(func(s: Dictionary) -> bool: return s["s"] in [SectorStreamer.QUEUED, SectorStreamer.IN]):
			return


func _xmas_spot(map: Node3D, row: Array, on: bool) -> void:
	var at: Vector2 = row[1]
	var ground: float = map.ground_height(at.x, at.y)
	var half := Vector3(float(row[2]), 0.0, 0.0)
	var mid := Vector3(at.x, ground + 1.2, at.y)
	var hit := root.world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(mid - half, mid + half))
	if hit.is_empty() == on:
		problem = "Christmas %s, %s: %s" % ["on" if on else "off", row[0],
				"nothing stops a car" if hit.is_empty() else "%s stops a car" % hit["collider"].name]
	if (map.roof_height(XMAS_ROOF.x, XMAS_ROOF.y) > map.ground_height(XMAS_ROOF.x, XMAS_ROOF.y) + 1.5) != on:
		problem = "Christmas %s: the roof grid at the market's tree is %.1f m" % ["on" if on else "off", map.roof_height(XMAS_ROOF.x, XMAS_ROOF.y)]
	for n in get_nodes_in_group(&"xmas_set"):
		var shown: bool = (n as CollisionObject3D).collision_layer != 0 if n is CollisionObject3D else (n as Node3D).visible
		if shown != on:
			problem = "Christmas %s: %s is %s" % ["on" if on else "off", n.get_path(), "still there" if shown else "missing"]
			return


## Makes and frees meshes on the main thread, so a load on another one meets it in the allocator.
func _churn() -> void:
	for i in 3000:
		var rid := RenderingServer.mesh_create()
		RenderingServer.free_rid(rid)


func _art() -> void:
	var paths := PadelDoor.ART_3D + SharedArt._files()
	ThreadedArt.request(paths)
	while not ThreadedArt.ready(paths):
		ThreadedArt.poll(paths)
		_churn()
		await process_frame
	if not ThreadedArt.failed(paths).is_empty():
		problem = "the 3D art did not load: %s" % [ThreadedArt.failed(paths)]


## Compare the live renderer entry with the ArrayMesh that the scene still owns.
func _check_meshes(sector: Node3D) -> void:
	for node: MeshInstance3D in sector.find_children("*", "MeshInstance3D", true, false):
		var mesh := node.mesh as ArrayMesh
		if mesh != null and RenderingServer.mesh_get_surface_count(mesh.get_rid()) != mesh.get_surface_count():
			problem = "%s has lost its mesh RID %d" % [mesh.resource_path, mesh.get_rid().get_id()]
			return
