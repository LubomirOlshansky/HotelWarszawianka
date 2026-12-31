extends SceneTree
## The Centralna taxi rank (centralna_taxis.gd, area pass 2026-12-03; audit of #1281): on the
## prebuilt station sector, the ten taxi bays are clear of every lane corridor, of each other, of the
## map's parked cars and of the taxi story's drop point (-1400.5, 640) by DROP_CLEAR m; a car hitting
## both rank heads from the side pushes the taxi (soft, like every parked car); the settings switch
## turns them hard and back; a stopped car at a rank head gets one PL/EN `taxi_rank` line, with a
## shared 40 s cooldown. Prints `check_centralna_taxis: OK` (exit 0) or the failures (exit 1).
##   godot --headless --path game --script res://tools/check_centralna_taxis.gd

const Models := preload("res://scripts/models.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const Rank := preload("res://scripts/centralna_taxis.gd")
const Soft := preload("res://scripts/soft_things.gd")
const Streamer := preload("res://scripts/sector_streamer.gd")
const Graph := preload("res://scripts/lane_graph.gd")
const Car := preload("res://scripts/car.gd")
const Bubbles := preload("res://scripts/bubbles.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Lang := preload("res://scripts/lang.gd")
const Hud := preload("res://scripts/hud.gd")
const Messages := preload("res://scripts/messages.gd")
const DT := 1.0 / 60.0
## The taxi story's drop-off on the south forecourt (taxi_stories.json): no bay within this many metres.
const DROP := Vector2(-1400.5, 640.0)
const DROP_CLEAR := 8.0

var failures := 0
var vehicle := [Vector3.ZERO, 0.0, false]

func expect(condition: bool, desc: String) -> void:
	if not condition:
		failures += 1
		print("FAIL ", desc)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var map := (load("res://map/index.res") as PackedScene).instantiate()
	root.add_child(map)
	Streamer.ready_prebuilt(map)
	var sector := (load("res://map/sectors/s_-3_1.scn") as PackedScene).instantiate() as Node3D
	root.add_child(sector)
	var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var graph := Graph.new(source["graph"], map)
	var soft := Soft.new()
	root.add_child(soft)
	soft.set_physics_process(false)
	soft.graph = graph
	soft.ground_at = map.terrain_height
	soft.add_sector(sector)
	var regular := soft.car_count()

	var dialogue := Dialogue.new()
	var bubbles := Bubbles.new()
	root.add_child(bubbles)
	dialogue.bubbles = bubbles
	root.add_child(dialogue)
	var rank := Rank.new()
	rank.map = map
	rank.ctx = {"parked": soft.add_parked, "dialogue": dialogue, "vehicle": func() -> Array: return vehicle}
	root.add_child(rank)
	rank.build()
	expect(rank.exposure_points().is_empty(), "driver feet are absent outside a place pass")
	var sample := Exposure.new()
	sample.place_mode = true
	Exposure.active = sample
	var census := Rank.new()
	census.map = map
	root.add_child(census)
	census.build()
	Exposure.active = null
	var feet := census.exposure_points()
	expect(feet.size() == 7, "the census retains all seven poured driver feet")
	for foot: Vector3 in feet:
		expect(absf(foot.y - map.terrain_height(foot.x, foot.z) - 0.02) < 0.001, "driver feet use the poured height")
	census.hide()
	expect(census.exposure_points().is_empty(), "hidden rank does not return people")
	census.free()
	var placed := soft.get_node("PlacedParked")
	var metadata: Dictionary = placed.get_meta(&"soft_cars")
	var rows: PackedFloat64Array = metadata["cars"]
	var draw := placed.get_child(0) as MultiMeshInstance3D
	var solid := placed.get_node("Solid_parked") as StaticBody3D
	var mesh := draw.multimesh.mesh
	var tris := Rank.mesh_triangles(mesh)
	expect(tris <= 234 and mesh.get_surface_count() == 1, "rank taxi budget and single surface")
	var parts: PackedVector2Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
	var sign := 0
	for part in parts:
		expect(part.x in [Models.FIXED, Models.LIT_SIGN], "rank taxi has only its sign powered")
		sign += int(part.x == Models.LIT_SIGN)
	expect(sign > 0, "rank taxi still has its illuminated sign")
	expect(rows.size() == 80 and draw.multimesh.instance_count == 10 and soft.car_count() == regular + 10, "ten slots")
	expect(solid.collision_layer == 0, "soft layer off")
	var parked: Array = source["parked"]
	var boxes: Array[PackedVector2Array] = []
	for i in range(0, rows.size(), 8):
		var bay := Soft.bay_of(rows, i)
		var at := Vector2(bay.origin.x, bay.origin.z)
		var segments := Soft.corridor_segments(graph, at, 55.0, bay.origin.y)
		var footprint := Soft.box_of(bay, Soft.CAR_HALF)
		expect(not Soft.in_corridor(bay, segments), "lane %s" % at)
		for other: PackedVector2Array in boxes:
			expect(not Soft.polys_meet(footprint, other), "bay overlap %s" % at)
		boxes.append(footprint)
		for j in range(0, parked.size(), 4):
			var old := Vector2(parked[j], parked[j + 1])
			if at.distance_squared_to(old) > 100:
				continue
			var xf := Transform3D(Basis(Vector3.UP, parked[j + 2]), Vector3(old.x, 0, old.y))
			expect(not Soft.polys_meet(footprint, Soft.box_of(xf, Soft.CAR_HALF)), "parked overlap %d" % (j / 4))
		expect(at.distance_to(DROP) > DROP_CLEAR, "story drop %s" % at)
		print("bay %d X=%.2f Z=%.2f Y=%.2f" % [i / 8 + 1, at.x, at.y, bay.origin.y])

	var car := Car.new()
	root.add_child(car)
	car.set_physics_process(false)
	soft.car = car
	await physics_frame
	await physics_frame
	for i in [0, 48]:
		var bay := Soft.bay_of(rows, i)
		var side := bay.basis.x * (1.0 if i == 0 else -1.0)
		var start := bay.origin + side * 4.7
		start.y = map.terrain_height(start.x, start.z)
		car.global_position = start
		car.rotation.y = atan2(side.x, side.z)
		soft.reset_motion()
		car.vel = -side * 6.0
		soft.step(DT)
		var id := Soft.car_id(bay.origin.x, bay.origin.z)
		var taxi := soft.parked(id)
		for frame in 40:
			car.global_position += car.vel * DT
			soft.step(DT)
			if taxi.state != Soft.BAY:
				break
		expect(taxi.state != Soft.BAY and car.vel.length() < 6.0, "swept contact " + id)
		car.vel = Vector3.ZERO
		for frame in 100:
			soft.step(DT)
		print("push %s: %.2f m slide, start Y %.2f" % [id, taxi.xf.origin.distance_to(bay.origin), start.y])
	soft.set_soft(false)
	expect(solid.collision_layer == 1 and soft.car_count() == 0 and soft.off_bay_count() == 0, "hard layer and reset")
	soft.set_soft(true)
	expect(solid.collision_layer == 0 and soft.car_count() == regular + 10, "live re-enable")

	var south := Soft.bay_of(rows, 0).origin
	var east := Soft.bay_of(rows, 48).origin
	vehicle = [south + Vector3(0, 0, 16), 0.0, false]
	rank._speak_at_stop()
	expect(bubbles.count() == 0, "outside radius")
	vehicle = [south, 5.0, false]
	rank._speak_at_stop()
	expect(bubbles.count() == 0, "moving")
	vehicle = [south, 0.0, true]
	rank._speak_at_stop()
	expect(bubbles.count() == 0, "flying")
	vehicle = [south, 0.0, false]
	Lang.set_code("pl")
	rank._speak_at_stop()
	var lines: Array = dialogue.lines["taxi_rank"]
	expect(lines.size() == 9 and bubbles.count() == 1, "south bubble")
	if bubbles.count() > 0:
		var shown: String = bubbles._bubbles[0]["line"]
		expect(lines.any(func(pair: Array) -> bool: return pair[0] == shown), "Polish line")
	expect(rank._next_line_ms - Time.get_ticks_msec() >= 39_000, "sets 40 s cooldown")
	bubbles._bubbles.clear()
	bubbles.chatter.tick(80.0)
	vehicle = [east, 0.0, false]
	rank._speak_at_stop()
	expect(bubbles.count() == 0, "shared cooldown")
	rank._next_line_ms = 0
	Lang.set_code("en")
	rank._speak_at_stop()
	expect(bubbles.count() == 1, "east bubble after cooldown")
	if bubbles.count() > 0:
		var shown: String = bubbles._bubbles[0]["line"]
		expect(lines.any(func(pair: Array) -> bool: return pair[1] == shown), "English line")
	bubbles._bubbles.clear()
	bubbles.chatter.tick(80.0)
	rank._next_line_ms = 0
	rank._speak_at_stop()
	expect(bubbles.count() == 0, "one line per stop")
	await _check_passing_rank(rank, dialogue)

	print("taxi mesh: %d triangles per instance, %d total; drivers %d" % [tris, tris * 10, rank.total_triangles()])
	if failures == 0:
		print("check_centralna_taxis: OK (10 bays clear of lanes, parked cars and the story drop, both heads push, settings toggle, PL/EN stop chatter and 40 km/h pass)")
	else:
		print("check_centralna_taxis: FAIL (%d)" % failures)
	quit(1 if failures else 0)


## Run the rank timer's handler with the real dialogue, HUD and lens.
func _check_passing_rank(rank: Rank, dialogue: Dialogue) -> void:
	var view := SubViewport.new()
	view.size = Vector2i(844, 390)
	view.own_world_3d = true
	root.add_child(view)
	var hud := Hud.new()
	var cam := Camera3D.new()
	view.add_child(hud)
	view.add_child(cam)
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.fov = 56.0
	cam.rotation_degrees.x = -4.0
	var b := Bubbles.new()
	b.pt = hud.pt
	b.project = cam.unproject_position
	b.kmh = func() -> float: return float(vehicle[1])
	hud.add_speech(b)
	b.set_process(false)
	hud.set_street_zoom(true, false, true, true)
	hud.set_speed(40)
	hud.messages.driven = Messages.NEW_PLAYER_S
	hud.bind_street_camera(cam, func() -> Vector3: return vehicle[0], b.project)
	var original := dialogue.bubbles
	dialogue.bubbles = b
	var speaker := rank._speakers[0]
	vehicle = [speaker + Vector3(-11.0, 0.0, -39.0), 40.0, false]
	cam.position = vehicle[0] + Vector3(0.0, 1.35, 0.55)
	cam.force_update_transform()
	await process_frame
	rank._speak_at_stop()
	expect(b.count() == 0 and rank._next_pass_ms == 0, "rank behind the car spent a passing opportunity")
	vehicle[0] = speaker + Vector3(-11.0, 0.0, 39.0)
	cam.position = vehicle[0] + Vector3(0.0, 1.35, 0.55)
	cam.force_update_transform()
	rank._speak_at_stop()
	var rows := b.layout()
	expect(rows.size() == 1 and (rows[0][3].para as TextParagraph).get_line_count() == 1, "no readable rank line at 40 km/h")
	b.clear()
	b.chatter.clock += 60.0
	hud.messages.tick(60.0, Messages.FREE, 40.0)
	rank._speak_at_stop()
	expect(b.count() == 0, "repeat taxi pass ignored its cooldown")
	dialogue.bubbles = original
	view.free()
