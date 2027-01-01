extends SceneTree
## The cars as the camera behind the car sees them (F 2026-12-31): the player's car through the real high
## lens, by day and at night with the brakes on, and the traffic families from behind, from the front and
## in the lanes beside it. The game's own meshes, shader and lens, no city, about 20 s. Needs a renderer:
##
##   xvfb-run -a godot --path game --resolution 1600x736 --quit-after 2400 --script res://tools/street_cars_sheet.gd
##       -- --nosave --out=DIR [--far] [--brake] [--lean] [--car=hatch] [--paint=#d8432f] [--stripe=#f4efe4] [--only=road,...]
##
## Pictures: road.png and road_night.png (the player's view), close.png and close_night.png (the car larger),
## side.png, and cars_, taxis_, vans_, police_, buses_, parked_, trams_ and bikes_rear.png and _front.png,
## train_0 to train_3 (each whole tram from the lane beside it), train_N_side.png and train_N_night.png

const Models := preload("res://scripts/models.gd")
const FleetLooks := preload("res://scripts/fleet_looks.gd")
const EyeView := preload("res://scripts/eye_view.gd")
const Car := preload("res://scripts/car.gd")
const Traffic := preload("res://scripts/traffic.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")
const NearCars := preload("res://scripts/near_cars.gd")
const LensFleet := preload("res://scripts/lens_fleet.gd")
const BikeRiders := preload("res://scripts/bike_riders.gd")

var out := "user://street_cars"
var rich := true
var far_bodies := false
var half_braking := false
var car := "hatch"
var paint := Color("#d8432f")
var stripe := Color("#f4efe4")
var only := PackedStringArray()
var cam := Camera3D.new()
var stage := Node3D.new()
var env := Environment.new()
var sun := DirectionalLight3D.new()
var tod := TimeOfDay.new()


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		if a.begins_with("--out="):
			out = v
		elif a.begins_with("--car="):
			car = v
		elif a.begins_with("--paint="):
			paint = Color(v)
		elif a.begins_with("--stripe="):
			stripe = Color(v)
		elif a.begins_with("--only="):
			only = v.split(",")
		elif a == "--lean":
			rich = false
		elif a == "--far":
			far_bodies = true
		elif a == "--brake":
			half_braking = true
	DirAccess.make_dir_recursive_absolute(out)
	_run.call_deferred()


func _run() -> void:
	var we := WorldEnvironment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	root.add_child(we)
	root.msaa_3d = Viewport.MSAA_4X
	sun.shadow_enabled = true
	root.add_child(sun)
	sun.look_at_from_position(Vector3(-5, 8, 4), Vector3.ZERO, Vector3.UP)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(400, 400)
	ground.mesh = plane
	var asphalt := StandardMaterial3D.new()
	asphalt.albedo_color = Color("#4b4d52")
	ground.material_override = asphalt
	root.add_child(ground)
	root.add_child(cam)
	root.add_child(stage)
	FleetLooks.dress_material(Models.material())
	tod.setup(env, sun, ShaderMaterial.new(), -52.0)
	root.add_child(tod)
	tod.set_process(false)
	for night: bool in [false, true]:
		var tag := "_night" if night else ""
		_light(night)
		_clear()
		_player(Vector3.ZERO, night)
		_road()
		_behind()
		await _shoot("road" + tag)
		_clear()
		_player(Vector3.ZERO, night)
		_aim(Vector3(0, 0.7, 0), 180.0, 24.0, 6.4)
		await _shoot("close" + tag)
	_light(false)
	_clear()
	_player(Vector3.ZERO, false)
	_aim(Vector3(0, 0.7, 0), 215.0, 16.0, 6.8)
	await _shoot("quarter")
	_aim(Vector3(0, 0.7, 0), 90.0, 5.0, 6.8)
	await _shoot("side")
	for kind: int in [Traffic.Kind.CAR, Traffic.Kind.TAXI, Traffic.Kind.VAN]:
		_clear()
		_family(kind)
		var label: String = ["cars", "taxis", "vans"][kind]
		var far := 17.0 if kind == Traffic.Kind.CAR else 13.0
		_aim(Vector3(0, 0.4, 0), 205.0, 24.0, far)
		await _shoot(label + "_rear")
		_aim(Vector3(0, 0.4, 0), 25.0, 24.0, far)
		await _shoot(label + "_front")
	await _others()
	quit(0)


## Everything else with wheels or rails: services, buses, the fire engine and lorry, parked cars, trams, bikes.
func _others() -> void:
	var sets := {"police": [[Traffic.Kind.POLICE, 0, -4.8], [Traffic.Kind.POLICE, 1, -1.6], [Traffic.Kind.POLICE, 2, 1.6], [Traffic.Kind.POLICE, 3, 4.8]],
			"buses": [[Traffic.Kind.BUS, 1, -4.0], [Traffic.Kind.BUS, 2, 0.0], [Traffic.Kind.BUS, 3, 4.0]]}
	for label: String in sets:
		_clear()
		for r: Array in sets[label]:
			_batch(r[0], [[r[1], 0, [13, 12, 9, 6][r[1]], Vector3(r[2], 0, 0), 0.0, false]], _mesh(r[0]))
		await _both(label, 17.0 if label == "police" else 30.0)
	_clear()
	var lot := MultiMesh.new()
	lot.transform_format = MultiMesh.TRANSFORM_3D
	lot.use_custom_data = true
	Models.InstanceBuffers.prepare(lot)
	lot.mesh = Models.parked_mesh()
	lot.instance_count = 12
	Models.InstanceBuffers.whiten(lot)
	for i in 12:
		lot.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3((i % 4 - 1.5) * 2.7, 0, (i / 4 - 1) * 5.6)))
		lot.set_instance_custom_data(i, Models.parked_paint(i * 7.3, i * 3.1, i))
	_add_lot(lot)
	await _both("parked", 17.0)
	_clear()
	var fleet: GDScript = load("res://scripts/tram_fleet.gd")
	for k in 4:
		var bodies: Array = fleet.meshes(k)
		var mi := MeshInstance3D.new()
		mi.mesh = bodies[bodies.size() - 1]
		mi.material_override = Models.material()
		stage.add_child(mi)
		# The three-part trams turn their rear cab round.
		mi.transform = Transform3D(Basis(Vector3.UP, PI if bodies.size() == 3 else 0.0), Vector3((k - 1.5) * 3.4, 0, 0))
	await _both("trams", 21.0)
	for night: bool in [false, true]:
		for k in 4:
			var label := "train_%d%s" % [k, "_night" if night else ""]
			if not only.is_empty() and not label in only and not label + "_side" in only:
				continue
			_light(night)
			_clear()
			_train(fleet, k)
			cam.fov = EyeView.HIGH_FOV
			cam.look_at_from_position(Vector3(3.6, 3.4, 9.5), Vector3(0.9, 1.2, -6.0), Vector3.UP)
			await _shoot(label)
			if not night:
				cam.fov = 40.0
				cam.look_at_from_position(Vector3(-25.0, 3.0, -25.0), Vector3(0, 1.7, -16.5), Vector3.UP)
				await _shoot(label + "_side")
	_light(false)
	_clear()
	var bikes := MultiMesh.new()
	bikes.transform_format = MultiMesh.TRANSFORM_3D
	bikes.use_custom_data = true
	Models.InstanceBuffers.prepare(bikes)
	bikes.mesh = _mesh(Traffic.Kind.BIKE)
	bikes.instance_count = 4
	Models.InstanceBuffers.whiten(bikes)
	for i in 4:
		bikes.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3((i - 1.5) * 1.7, 0, 0)))
		var c := Color(["#c8553d", "#20b2a0", "#2f4566", "#1d1e21"][i])
		bikes.set_instance_custom_data(i, Color(c.r, c.g, c.b, float(i)))
	_add_lot(bikes)
	await _both("bikes", 7.0)


## A whole tram of kind `k` with its rear at the origin, as trams.gd strings its cars.
func _train(fleet: GDScript, k: int) -> void:
	var bodies: Array = fleet.meshes(k)
	var pair := bodies.size() == 2
	var long: float = fleet.PAIR_CAR if pair else 10.5
	var gap: float = fleet.PAIR_JOINT if pair else 0.7
	for i in bodies.size():
		var mi := MeshInstance3D.new()
		mi.mesh = bodies[i]
		mi.material_override = Models.material()
		stage.add_child(mi)
		mi.transform = Transform3D(Basis(Vector3.UP, PI if i == 2 else 0.0), Vector3(0, 0, -long * 0.5 - (bodies.size() - 1 - i) * (long + gap)))


func _add_lot(mm: MultiMesh) -> void:
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = Models.material()
	stage.add_child(mi)


## The set from behind and from the front.
func _both(label: String, far: float) -> void:
	_aim(Vector3(0, 0.6, 0), 205.0, 20.0, far)
	await _shoot(label + "_rear")
	_aim(Vector3(0, 0.6, 0), 25.0, 20.0, far)
	await _shoot(label + "_front")


func _clear() -> void:
	for c in stage.get_children():
		stage.remove_child(c)
		c.free()


## The game's own clock sets the sun, the sky and the shaders' night, as in the city.
func _light(night: bool) -> void:
	tod.set_mode(TimeOfDay.NIGHT if night else TimeOfDay.DAY, true)
	env.glow_enabled = night


## The real car node's body: its meshes, lamps and beams, standing still.
func _player(at: Vector3, night: bool) -> void:
	Models.rich_road = rich
	var c := Car.new()
	c.set_physics_process(false)
	c.paint = paint
	c.stripe = stripe
	stage.add_child(c)
	c.position = at
	c.set_model(car)
	c.lift_beams(true)
	c.lights = 1.0 if night else 0.0
	c.brakes_on = night
	c._apply_lights()
	c._apply_headlight_level()


## What stands around the player in a street: cars ahead, beside and coming the other way.
func _road() -> void:
	_put(Traffic.Kind.CAR, [[0, 0, 12, Vector3(3.4, 0, -3.5), 0.0], [1, 0, 8, Vector3(0.2, 0, -14.0), 0.0],
			[2, 0, 16, Vector3(-3.4, 0, -6.0), 180.0], [3, 1, 20, Vector3(3.4, 0, -13.0), 0.0],
			[0, 1, 25, Vector3(-3.4, 0, -17.0), 180.0], [1, 1, 5, Vector3(-3.4, 0, 1.5), 180.0]])
	_put(Traffic.Kind.TAXI, [[0, 0, 5, Vector3(3.4, 0, -21.0), 0.0]])
	_put(Traffic.Kind.VAN, [[0, 0, 5, Vector3(0.1, 0, -23.0), 0.0]])


func _family(kind: int) -> void:
	var rows: Array = []
	if kind == Traffic.Kind.CAR:
		var shades := [[12, 16, 5], [8, 17, 13], [24, 15, 20], [2, 18, 9]]
		for shape in 4:
			for cabin in 3:
				rows.append([shape, cabin, shades[shape][cabin], Vector3((shape - 1.5) * 3.0, 0, (cabin - 1) * 5.6), 0.0])
	else:
		for shape in 4:
			rows.append([shape, 0, [5, 12, 9, 6][shape], Vector3((shape - 1.5) * 3.4, 0, 0), 0.0])
	_put(kind, rows)


## Mark alternating traffic rows before splitting by cabin, so day and night show the same comparison.
func _put(kind: int, rows: Array) -> void:
	for i in rows.size():
		rows[i].append(half_braking and kind == Traffic.Kind.CAR and i % 2 == 0)
	if kind == Traffic.Kind.CAR and not far_bodies:
		for cabin in NearCars.CABINS:
			var bank := rows.filter(func(row: Array) -> bool: return row[1] == cabin)
			if not bank.is_empty():
				_batch(kind, bank, NearCars.family_mesh(cabin))
	else:
		_batch(kind, rows, _mesh(kind))


## The street lens's body of a kind, or with --far (or while it has no maker) the one from above.
func _mesh(kind: int) -> ArrayMesh:
	var street: ArrayMesh = null if far_bodies else LensFleet.mesh(kind)
	if street != null:
		return street
	match kind:
		Traffic.Kind.POLICE: return Models.police_mesh(rich)
		Traffic.Kind.BIKE: return BikeRiders.bike_mesh(true)
	return Models.traffic_mesh(kind, rich)


func _batch(kind: int, rows: Array, mesh: ArrayMesh) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	Models.InstanceBuffers.prepare(mm)
	mm.mesh = mesh
	mm.instance_count = rows.size()
	Models.InstanceBuffers.whiten(mm)
	for i in rows.size():
		var r: Array = rows[i]
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, deg_to_rad(r[4])), r[3]))
		var colour: Color = FleetLooks.SWATCHES[r[2]]
		if kind == Traffic.Kind.POLICE:
			colour = [Models.POLICE_SILVER, Models.GUARD_MUSTARD, Models.AMBULANCE_YELLOW, Models.POLICE_SILVER][r[0]]
		if kind == Traffic.Kind.CAR:
			colour = FleetLooks.pack(colour, r[1], [0, 1, 0, 3][r[0]])
		var alpha := Traffic.body_alpha(kind, r[0], false)
		if r[5]:
			alpha += float(Traffic.BRAKE_BIT)
		mm.set_instance_custom_data(i, Color(colour.r, colour.g, colour.b, alpha))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = Models.material()
	mi.custom_aabb = AABB(Vector3(-60, -1, -60), Vector3(120, 8, 120))
	stage.add_child(mi)


## follow_camera.gd VIEW_HIGH, the view F calls "behind", at rest.
func _behind() -> void:
	cam.fov = EyeView.HIGH_FOV
	cam.position = Vector3(0, EyeView.HIGH_UP, EyeView.HIGH_BACK)
	cam.rotation = Vector3(deg_to_rad(-EyeView.HIGH_DOWN), 0, 0)


## Yaw 0 looks at the nose (the cars face -Z).
func _aim(at: Vector3, yaw: float, pitch: float, far: float) -> void:
	cam.fov = 34.0
	var y := deg_to_rad(yaw)
	var p := deg_to_rad(pitch)
	cam.look_at_from_position(at + Vector3(sin(y) * cos(p), sin(p), -cos(y) * cos(p)) * far, at, Vector3.UP)


func _shoot(label: String) -> void:
	if not only.is_empty() and not label in only:
		return
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, label])
	print("street_cars_sheet: ", label)
