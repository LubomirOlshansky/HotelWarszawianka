extends SceneTree
## Exercises the prebuilt streamer's jump, unload and quit paths with real sector meshes.
## In the drift quest the focus can be across town from the car. Its worker loads pieces
## while the main thread destroys the previous sector's nodes at the end of the frame.
## Then the 3D modes' art (threaded_art.gd) loads under the same fire: on a worker it gave two
## meshes one RID, and checks that only entered the padel hall failed now and then (2026-12-23).

const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const ThreadedArt := preload("res://scripts/threaded_art.gd")
const SharedArt := preload("res://scripts/chair3d/shared_art.gd")
const PadelDoor := preload("res://scripts/padel_door.gd")
const ErrorTrap := preload("res://scripts/error_trap.gd")
const GATE := Vector3(1326, 0, -787)
const CITY := Vector3(-768, 0, -768)
const FRAMES := 480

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
		print("check_stream_race: OK (%d forced loads, %d unloads)" % [forced, unloads])
		quit(0)
	else:
		print("check_stream_race: FAIL (%s)" % problem)
		quit(1)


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
