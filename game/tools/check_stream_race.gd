extends SceneTree
## Exercises the prebuilt streamer's jump, unload and quit paths with real sector meshes.
## In the drift quest the focus can be across town from the car. Its worker loads pieces
## while the main thread destroys the previous sector's nodes at the end of the frame.
## Then the 3D modes' art (threaded_art.gd) loads under the same fire: on a worker it gave two
## meshes one RID, and checks that only entered the padel hall failed now and then (2026-12-23).
## Between the two, the Christmas set (map_builder.gd `show_xmas`) on the phone's city: switched while its
## sectors are far away and while they load, it must be wholly there or wholly gone.

const SectorStreamer := preload("res://scripts/sector_streamer.gd")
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


func _initialize() -> void:
	preload("res://tools/fakes.gd").require_fixed_fps(self, "check_stream_race")
	_run()


func _run() -> void:
	await process_frame
	if not ResourceLoader.exists(SectorStreamer.INDEX_SCENE):
		print("check_stream_race: FAIL (needs the prebuilt map)")
		quit(1)
		return
	var errors := ErrorTrap.new()
	OS.add_logger(errors)
	var world := Node3D.new()
	var streamer := SectorStreamer.new()
	var camera := Camera3D.new()
	root.add_child(world)
	root.add_child(streamer)
	world.add_child(camera)
	camera.rotation.x = -PI / 2.0
	streamer.sector_ready.connect(_check_meshes)
	streamer.open(world, true, null, null, GATE)
	for frame in FRAMES:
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
	root.remove_child(streamer)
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
		print("check_stream_race: OK (%d forced loads, %d unloads; Christmas gone and back, twice switched as it loaded)" % [forced, unloads])
		quit(0)
	else:
		print("check_stream_race: FAIL (%s)" % problem)
		quit(1)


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
