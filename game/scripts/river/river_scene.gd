extends Node3D
## Everything the boat race draws: one sheet of water, the four boats and their drivers, what lies in the lane,
## what floats beside it, the quay with its people, the wake and the spray. Heights come from the same waves as
## the hulls, over the still level of `river_water_grid.gd`.

const WaterGrid := preload("res://scripts/river/river_water_grid.gd")
const Boats := preload("res://scripts/river/river_model_boats.gd")
const Toys := preload("res://scripts/river/river_model_toys.gd")
const Sets := preload("res://scripts/river/river_model_sets.gd")
const Life := preload("res://scripts/river/river_life.gd")
const Bank := preload("res://scripts/river/river_bank.gd")
const Sim := preload("res://scripts/river/river_sim.gd")
const Fans := preload("res://scripts/river/river_model_fans.gd")
const Spray := preload("res://scripts/river/river_spray.gd")
const Models := preload("res://scripts/models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const WaterShader := preload("res://shaders/river_water.gdshader")

## By graphics level, Low to Max: how far ahead things float (m), the spray's pool, the share of its drops.
const SIGHT := [95.0, 115.0, 140.0, 170.0, 210.0]
const DROPS := [224, 384, 640, 768, 1024]
const WET := [0.32, 0.55, 0.85, 1.0, 1.25]
const BEHIND := 16.0
const ROLLER := 4.6
const WAKE_STEP := 1.25
const TOO_NEAR := 6.6
const FOAM := [Color("#f4fbfb"), Color("#dcecee"), Color("#b9d6db")]
const SHOWMAN := 2
## Where a boar that came aboard sits, on each boat.
const STERNS := [Vector3(0.0, 1.0, -2.3), Vector3(0.0, 1.05, -2.6), Vector3(0.0, 1.1, -1.2), Vector3(0.0, 1.2, -2.6)]
const SHADE := Color("#0b3440")
const ARM_SLOPE := 0.3443
const SHARP := 0.014
const FANS := ["melon", "swan", "granny", "sup", "kayak", "pierog", "sofa"]
const BONES := 4  ## hull, flag, driver, right arm
const GOLD := Vector3(1.0, 0.76, 0.16)
const PINK := Vector3(1.0, 0.45, 0.62)
const WHITE := Vector3(0.97, 0.99, 1.0)


## One mesh drawn at many places, filled again each frame with those in sight.
class Flock:
	var node := MultiMeshInstance3D.new()
	var buffer := PackedFloat32Array()
	var live := 0

	func _init(mesh: Mesh, most: int) -> void:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		InstanceBuffers.prepare(mm)
		mm.mesh = mesh
		mm.instance_count = most
		mm.visible_instance_count = 0
		mm.custom_aabb = AABB(Vector3(-2000, -60, -2000), Vector3(4000, 120, 4000))
		node.multimesh = mm
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		buffer.resize(most * 16)

	func add(b: Basis, o: Vector3, beat := 0.0) -> void:
		var i := live * 16
		if i >= buffer.size():
			return
		buffer[i] = b.x.x
		buffer[i + 1] = b.y.x
		buffer[i + 2] = b.z.x
		buffer[i + 3] = o.x
		buffer[i + 4] = b.x.y
		buffer[i + 5] = b.y.y
		buffer[i + 6] = b.z.y
		buffer[i + 7] = o.y
		buffer[i + 8] = b.x.z
		buffer[i + 9] = b.y.z
		buffer[i + 10] = b.z.z
		buffer[i + 11] = o.z
		buffer[i + 12] = beat
		live += 1

	func send() -> void:
		node.multimesh.visible_instance_count = live
		node.visible = live > 0
		if live > 0:
			InstanceBuffers.send(node.multimesh.get_rid(), buffer)
		live = 0


## A model that stands or floats at one place along the course.
class Prop:
	var node: MeshInstance3D
	var s := 0.0
	var base := Transform3D.IDENTITY
	var rides := 0.0  ## how much of the waves it follows
	var reach := 0.0


var sim: Sim
var water_y := 0.0
var look := 2
var water_grid := WaterGrid.new()
var water: MeshInstance3D
var bank: Bank
var _sight := 140.0
var _rig := Skeleton3D.new()
var _skin := Skin.new()
var _rest: Array[Transform3D] = []  ## flag, driver and arm of each boat, on the boat
var _water_mat: ShaderMaterial
var _wake_mat: ShaderMaterial
var _wake_mesh: MeshInstance3D
var _spray: Spray
var _props: Array[Prop] = []
var _rollers: Array[Flock] = []
var _roller_ends: Array[Array] = []  ## per side: rows of [s, x, z, still level]
var _sprats: Flock
var _flamingos: Flock
var _ducks: Flock
var _sows: Flock
var _piglets: Flock
var _fans: Array[Flock] = []  ## the audience afloat, by kind
var _boards: Flock
var _arrows: Array[Array] = []
var _pops: Dictionary = {}  ## sprats on their way up: index -> seconds
var _owed := PackedFloat32Array([0, 0, 0, 0])
var _decks: Array[Transform3D] = [Transform3D(), Transform3D(), Transform3D(), Transform3D()]
var _seats: Array[Transform3D] = [Transform3D(), Transform3D(), Transform3D(), Transform3D()]
var _leans := PackedFloat32Array([0, 0, 0, 0])
var _arms := PackedFloat32Array([0, 0, 0, 0])
var _glances := PackedFloat32Array([0, 0, 0, 0])
var _trails: Array[PackedVector2Array] = []


func build(heat: Sim, level: float, map: Node3D, quality := 2) -> void:
	sim = heat
	water_y = level
	look = clampi(quality, 0, 4)
	_sight = SIGHT[look]
	_water_mat = _material()
	_wake_mat = _material()
	_wake_mat.set_shader_parameter("ribbons", true)
	water_grid.build(sim, map, water_y, _water_mat)
	water = _instance(water_grid.mesh(), _water_mat)
	var flow := water_grid.along
	var cross := water_grid.across
	water.basis = Basis(Vector3(-cross.x, 0, -cross.y), Vector3.UP, Vector3(flow.x, 0, flow.y))
	water.position = Vector3(water_grid.origin.x, water_y, water_grid.origin.y)
	water.custom_aabb = AABB(Vector3(-520, -4, -576), Vector3(656, 22, 1152))
	_wake_mesh = _instance(null, _wake_mat)
	_wake_mesh.position.y = water_y + 0.07
	_racers()
	_spray = Spray.new(DROPS[look])
	add_child(_spray)
	_lane()
	bank = Bank.new()
	add_child(bank)
	bank.build(sim.data, water_y, map, water_grid, look)


func _instance(mesh: Mesh, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(node)
	return node


func _material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = WaterShader
	material.set_shader_parameter("look", look)
	sim.waves.configure(material)
	return material


## The still water at a place, as the city measures heights.
func level_at(p: Vector2) -> float:
	return water_y + water_grid.still_at(p)


## Hulls, flags, drivers and their right arms in one skinned mesh.
func _racers() -> void:
	_rig.name = "RegattaRig"
	add_child(_rig)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for kind: String in Sim.KINDS:
		var hull := Boats.new().build(kind) as MeshInstance3D
		_bind(st, hull)
		for path: String in ["flag", "driver", "driver/arm"]:
			var part := hull.get_node(path) as MeshInstance3D
			_rest.append(part.transform)
			_bind(st, part)
		_trails.append(PackedVector2Array())
		hull.free()
	st.index()
	var racers := _instance(st.commit(), Models.material())
	racers.custom_aabb = AABB(Vector3(-2000, -60, -2000), Vector3(4000, 120, 4000))
	racers.skin = _skin
	racers.skeleton = racers.get_path_to(_rig)


func _bind(st: SurfaceTool, node: MeshInstance3D) -> void:
	var id := _rig.get_bone_count()
	_rig.add_bone("%s_%d" % [node.name, id])
	_skin.add_bind(id, Transform3D.IDENTITY)
	var data := node.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var colors: PackedColorArray = data[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	for i in indices:
		st.set_bones(PackedInt32Array([id, 0, 0, 0]))
		st.set_weights(PackedFloat32Array([1.0, 0.0, 0.0, 0.0]))
		st.set_normal(normals[i])
		st.set_color(colors[i])
		st.set_uv(uv[i])
		st.add_vertex(vertices[i])


func _pose(bone: int, xf: Transform3D) -> void:
	_rig.set_bone_pose_position(bone, xf.origin)
	_rig.set_bone_pose_rotation(bone, xf.basis.get_rotation_quaternion())


func _flock(mesh: Mesh, most: int) -> Flock:
	var flock := Flock.new(mesh, most)
	add_child(flock.node)
	return flock


func _place(mesh: Mesh, at: Vector2, forward: Vector2, s: float, rides: float, reach := 8.0) -> Prop:
	var prop := Prop.new()
	prop.node = _instance(mesh, null)
	prop.s = s
	prop.rides = rides
	prop.reach = reach
	prop.base = Transform3D(Basis(Vector3.UP, Sim.angle(forward)), Vector3(at.x, level_at(at), at.y))
	prop.node.transform = prop.base
	_props.append(prop)
	return prop


## What lies in the lane and beside it.
func _lane() -> void:
	for row: Array in sim.data["ramps"]:
		_place(Toys.ramp(row[6], row[7], row[8]), Vector2(row[2], row[3]), Vector2(row[4], row[5]), row[0], 0.0)
	for row: Array in sim.data["gates"]:
		var at := Vector2(row[3], row[4])
		var forward := Vector2(row[5], row[6])
		if row[0] == "sprat":
			_place(Toys.mouth(), at + forward * 3.0, forward, row[1], 0.0, 14.0)
		else:
			var w := sim.widths(row[1])
			var middle := sim.point(row[1], (w.y - w.x) * 0.5)
			_place(Toys.gantry(_word(str(row[7])), w.x + w.y + 1.6), middle, forward, row[1], 0.0, 6.0)
	for row: Array in sim.data["sets"]:
		var at := Vector2(row[2], row[3])
		var forward := Vector2(row[4], row[5])
		if row[0] == "fireboat":
			forward = -forward  # its water cannon throws to one side: away from the lane's far edge, over the boats
		_place(Sets.afloat(row[0]), at, forward, row[1], 0.75, 12.0)
	_edges()
	_sprats = _flock(Toys.sprat(), 64)
	_flamingos = _flock(Toys.flamingo(), 10)
	_ducks = _flock(Toys.duck(), Sim.DUCKS)
	_sows = _flock(Toys.boar(false), 4)
	_piglets = _flock(Toys.boar(true), 16)
	_boards = _flock(Toys.arrow(), 24)
	_plan_arrows()
	for kind in FANS.size():
		_fans.append(_flock(Fans.craft(kind), 6))


func _word(word: String) -> String:
	return "META" if word == "META" else word


## The inflated rollers along the lane: always on the river side, on the bank side where there is no wall.
func _edges() -> void:
	for kind in 4:
		_rollers.append(_flock(Toys.roller(kind), 64))
	for side: float in [-1.0, 1.0]:
		var ends := []
		var s := 0.0
		while s < sim.length - 1.0:
			var w := sim.widths(s)
			var p := sim.point(s, -w.x - 0.45 if side < 0.0 else w.y + 0.45)
			var stone := side < 0.0 and int((sim.data["line"][sim.index_at(s)] as Array)[4]) == 1
			ends.append([s, p.x, p.y, water_grid.still_at(p), stone])
			s += ROLLER
		_roller_ends.append(ends)


## Three boards on the outside of every sharp bend, pointing into it.
func _plan_arrows() -> void:
	var s := 60.0
	while s < sim.length - 60.0:
		if sim._curves[sim.index_at(s)] < SHARP:
			s += 4.0
			continue
		var turn := sim.direction(s).angle_to(sim.direction(s + 16.0))
		var side := -signf(turn)  # turning right (plus), the outside is on the left
		for i in 3:
			var at_s := s + 2.0 + i * 8.0
			var w := sim.widths(at_s)
			var p := sim.point(at_s, (w.y + 1.9) if side > 0.0 else (-w.x - 1.9))
			var forward := sim.direction(at_s)
			# The board faces the boats; its arrow (+X) points to the inside of the bend.
			var b := Basis(Vector3.UP, Sim.angle(forward) + (0.0 if side > 0.0 else PI))
			_arrows.append([at_s, Transform3D(b, Vector3(p.x, level_at(p), p.y))])
		s += 34.0


func _arrow_boards(here: float, clock: float) -> void:
	for row: Array in _arrows:
		if _seen(row[0], here, 0.0):
			var xf: Transform3D = row[1]
			_boards.add(xf.basis * Basis(Vector3.RIGHT, 0.08 * sin(clock * 1.8 + float(row[0]))),
					xf.origin + Vector3.UP * sim.waves.height(xf.origin.x, xf.origin.z, clock))
	_boards.send()


## Which roller lies there: chevrons through the bends, a run of gherkins or sausages now and then, else red.
func _roller_kind(i: int, s: float) -> int:
	# The yellow ones start well before the bend.
	if maxf(sim._curves[sim.index_at(s)], maxf(sim._curves[sim.index_at(s + 12.0)], sim._curves[sim.index_at(s + 25.0)])) > SHARP:
		return 1
	var food := (i / 9) % 7
	return 2 if food == 3 else (3 if food == 6 else 0)


## Where a hull is drawn.
func at(hull: Sim.Hull, _countdown := 0.0) -> Vector3:
	return Vector3(hull.pos.x, level_at(hull.pos) + hull.y, hull.pos.y)


## Called once a picture, after the view has its lens.
func frame(eye: Vector3, dt: float, countdown: float) -> void:
	var clock := sim.time - countdown
	var eye_xz := Vector2(eye.x, eye.z)
	var z := snappedf(water_grid.local(eye_xz).y, WaterGrid.SNAP)
	var anchor := water_grid.world(Vector2(0, z))
	water.position = Vector3(anchor.x, water_y, anchor.y)
	for mat: ShaderMaterial in [_water_mat, _wake_mat]:
		sim.waves.uniforms(mat, clock)
	var player := sim.boats[0]
	var other := sim.boats[1]
	for hull in sim.boats:
		if hull.kind > 0 and hull.pos.distance_squared_to(eye_xz) < other.pos.distance_squared_to(eye_xz):
			other = hull
	var life := Life.life()
	life.set_shader_parameter("clock", clock)
	life.set_shader_parameter("heroes", Vector4(player.pos.x, player.pos.y, other.pos.x, other.pos.y))
	for i in sim.boats.size():
		_boat(i, sim.boats[i], clock, dt, eye)
	_ribbons(eye_xz, clock)
	_spray.step(dt, at(player), level_at(player.pos) + 0.05)
	_afloat(player.s, clock, dt)
	bank.window(water_grid.local(eye_xz).y, clock)


func _boat(i: int, hull: Sim.Hull, clock: float, dt: float, eye: Vector3) -> void:
	var p := at(hull)
	var pitch := hull.pitch
	if i == SHOWMAN and hull.lip and hull.air > 0.0:
		# Kamil turns his ski right over on every ramp.
		pitch += TAU * smoothstep(0.0, 1.0, (hull.air - 0.05) / 0.8)
	var xf := Transform3D(Basis.from_euler(Vector3(-pitch, hull.yaw, -hull.roll)), p)
	_decks[i] = xf
	if i > 0 and p.distance_squared_to(eye) < TOO_NEAR * TOO_NEAR:
		# A boat on the player's tail would fill the lens: it isn't drawn until it is clear of it.
		xf.origin.y -= 60.0
	_pose(i * BONES, xf)
	var flag := _rest[i * 3].rotated_local(Vector3.UP, sin(clock * 25.0 + i) * 0.22)
	_pose(i * BONES + 1, xf * flag.rotated_local(Vector3.RIGHT, sin(clock * 31.0 + i) * 0.14))
	_driver(i, hull, xf, clock, dt)
	var stern := hull.pos - hull.forward() * (float(Sim.HALF_LENGTH[i]) - 0.18)
	_trail(i, hull, stern)
	if p.distance_squared_to(eye) < 70.0 * 70.0 and (i == 0 or p.distance_squared_to(eye) > 49.0):
		_wet(i, hull, p, dt)


## The people aboard never sit still: they lean into bends, bounce on their seats, stand up on a jump, shake a
## fist after a knock and look round at whoever chases them.
func _driver(i: int, hull: Sim.Hull, xf: Transform3D, clock: float, dt: float) -> void:
	var quick := 1.0 - exp(-10.0 * dt)
	_leans[i] = lerpf(_leans[i], clampf(hull.steering * (1.35 if hull.carving else 1.0), -1.3, 1.3), quick)
	var trick := sin(minf(hull.spin, 1.0) * PI * 0.5) if hull.air > 0.0 else 0.0
	var done := hull.finish_time > 0.0
	var angry := hull.shaken > 0.0
	var arm := 0.0
	if done:
		arm = 2.3 + 0.4 * sin(clock * 9.0)
	elif trick > 0.0:
		arm = [1.9, 1.2, 2.7, 1.6][i] * trick + 0.25 * sin(clock * 13.0) * trick
	elif angry:
		arm = 1.9 + 0.5 * sin(clock * 22.0)
	elif i == 3:
		arm = 0.9 * smoothstep(0.55, 0.9, sin(clock * 0.9))  # a sip now and then
	_arms[i] = lerpf(_arms[i], arm, quick)
	var glance := 0.0
	if i > 0 and not done and hull.air == 0.0:
		var gap := hull.s - sim.boats[0].s
		if gap > 3.0 and gap < 34.0 and fposmod(clock + i * 1.7, 4.2) < 1.5:
			glance = 1.9 if i != 2 else -1.9
	_glances[i] = lerpf(_glances[i], glance, 1.0 - exp(-7.0 * dt))
	var driver := _rest[i * 3 + 1]
	# The seat lets go when the hull drops and pushes back when it lands.
	driver.origin.y += clampf(-hull.rise * 0.028, -0.05, 0.26) + trick * [0.36, 0.24, 0.5, 0.3][i]
	driver = driver.rotated_local(Vector3.UP, _glances[i])
	driver = driver.rotated_local(Vector3.BACK, -deg_to_rad(25.0) * _leans[i])
	var bow := -0.24 if hull.burning > 0.0 else 0.0
	driver = driver.rotated_local(Vector3.RIGHT, bow - trick * 0.22 + (0.34 * (1.0 - hull.landed / 0.18) if hull.landed < 0.18 else 0.0) + clampf(hull.pitch, -0.3, 0.3) * 0.7)
	_pose(i * BONES + 2, xf * driver)
	_seats[i] = xf * driver
	var shoulder := _rest[i * 3 + 2].rotated_local(Vector3.RIGHT, -_arms[i])
	if trick > 0.0 and i == 0:
		shoulder = shoulder.rotated_local(Vector3.BACK, 0.95 * trick)
	_pose(i * BONES + 3, xf * driver * shoulder)


func _seen(s: float, here: float, reach: float) -> bool:
	return s > here - BEHIND - reach and s < here + _sight + reach


func _afloat(here: float, clock: float, dt: float) -> void:
	for prop in _props:
		var shown := _seen(prop.s, here, prop.reach)
		prop.node.visible = shown
		if not shown or prop.rides <= 0.0:
			continue
		var o := prop.base.origin
		var pose := prop.base.rotated_local(Vector3.BACK, sin(clock * 1.3 + prop.s) * 0.035)
		pose = pose.rotated_local(Vector3.RIGHT, sin(clock * 1.7 + prop.s * 0.3) * 0.03)
		pose.origin.y = o.y + sim.waves.height(o.x, o.z, clock) * prop.rides
		prop.node.transform = pose
	_roll_edges(here, clock)
	for i in sim.sprats.size():
		var sprat := sim.sprats[i]
		if sprat.w > here + _sight:
			break
		var up := float(_pops.get(i, 0.0))
		if sprat.w < here - 3.0 or (sim.taken[i] & 1 and up <= 0.0):
			continue
		if up > 0.0:
			# Caught: it leaps up over the boat that has it and is gone.
			up += dt * 2.6
			_pops[i] = up if up < 1.0 else 0.0
			var boat := sim.boats[0]
			var over := at(boat) + Vector3(boat.forward().x, 0.0, boat.forward().y) * 1.6
			_sprats.add(Basis(Vector3.UP, clock * 14.0).scaled(Vector3.ONE * lerpf(1.25, 0.35, up * up)),
					over + Vector3.UP * (1.3 + 2.6 * up), i * 0.13)
			continue
		var size := 1.45
		var y := sprat.z + 0.16 * sin(clock * 4.0 + i)
		var turn := clock * 2.2 + i * 0.5
		_sprats.add(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size),
				Vector3(sprat.x, level_at(Vector2(sprat.x, sprat.y)) + maxf(y, sim.waves.height(sprat.x, sprat.y, clock) + 0.5), sprat.y), i * 0.13)
	_sprats.send()
	for i in sim.bumpers.size():
		_bumper(sim.bumpers[i], i, here, clock)
	for i in sim.boats.size():
		var hull := sim.boats[i]
		if hull.ring > 0.0 and hull.ring < Sim.RING - 0.35:
			# The one that was struck comes down over the driver, who has to race on in it.
			var fall := clampf((Sim.RING - 0.35 - hull.ring) / 0.45, 0.0, 1.0)
			var waist := _seats[i] * Vector3(0.0, 0.42 + 2.6 * (1.0 - fall) * (1.0 - fall), 0.0)
			_flamingos.add(_seats[i].basis.rotated(Vector3.UP, (1.0 - fall) * 5.0 + 0.2 * sin(clock * 9.0)).scaled(Vector3.ONE * 0.44), waist, i * 0.2)
	_flamingos.send()
	_ducks.send()
	_arrow_boards(here, clock)
	_boars(here, clock)
	_audience(here, clock)


## The small craft beside the lane ride the same waves as the race, tipping with their slope.
func _audience(here: float, clock: float) -> void:
	var fans: Array = sim.data["fans"]
	for i in range(0, fans.size(), 2 if look == 0 else 1):
		var row: Array = fans[i]
		if not _seen(row[1], here, 0.0):
			continue
		var p := Vector2(row[2], row[3])
		var y := sim.waves.height(p.x, p.y, clock)
		var forward := sim.direction(row[1])
		var slope := (sim.waves.height(p.x + forward.x * 1.5, p.y + forward.y * 1.5, clock) - y) / 1.5
		var b := Basis(Vector3.UP, Sim.angle(forward) + float(row[4])) * Basis(Vector3.RIGHT, -atan(slope) * 0.8)
		b *= Basis(Vector3.BACK, 0.07 * sin(clock * 1.7 + p.x))
		_fans[int(row[0])].add(b, Vector3(p.x, level_at(p) + y, p.y), float(row[1]) * 0.17)
	for flock in _fans:
		flock.send()


func _roll_edges(here: float, clock: float) -> void:
	var first := maxi(0, int((here - BEHIND) / ROLLER))
	for ends: Array in _roller_ends:
		var last := mini(ends.size() - 1, int((here + _sight) / ROLLER))
		var from := Vector3.ZERO
		for i in range(first, last + 1):
			var row: Array = ends[i]
			var p := Vector2(row[1], row[2])
			var y := sim.waves.height(p.x, p.y, clock)
			# It gives where a boat leans on it.
			for hull in sim.boats:
				if hull.scraping:
					var away := p - hull.pos
					var near := maxf(0.0, 1.0 - away.length() / 7.0)
					p += away.normalized() * near * 0.9
					y -= near * 0.2
			var to := Vector3(p.x, water_y + float(row[3]) + y + 0.06, p.y)
			if i > first and not ends[i - 1][4]:
				var along := to - from
				var b := Basis(Vector3.UP.cross(along).normalized() * 1.5, Vector3.UP * 1.5, along / ROLLER)
				_rollers[_roller_kind(i, row[0])].add(b, (from + to) * 0.5, i * 0.1)
			from = to
	for flock in _rollers:
		flock.send()


func _bumper(bumper: Sim.Bumper, i: int, here: float, clock: float) -> void:
	if not _seen(bumper.s, here, 2.0) or absf(bumper.at.x) > 5000.0:
		return
	var since := sim.time - bumper.hit
	var p := bumper.at
	var gone := sim.time - bumper.taken
	if gone > 0.35 and gone < Sim.RING + 0.5:
		return  # it is round somebody's waist
	var y := sim.waves.height(p.x, p.y, clock)
	var tilt := 0.1 * sin(clock * 1.9 + i)
	var turn := sin(clock * 0.6 + i * 2.0) * 0.5 + 0.3
	if since < 2.5:
		# Struck: it flies off, spins and drifts back.
		p += bumper.push * since * exp(-2.0 * since)
		y += maxf(0.0, 6.5 * since - 9.0 * since * since)
		turn += since * 11.0 * exp(-1.5 * since)
		tilt += 0.7 * sin(since * 11.0) * exp(-1.8 * since)
	var age := clampf((sim.time - bumper.born) * 3.0, 0.0, 1.0) if bumper.duck else 1.0
	var forward := sim.direction(bumper.s)
	var b := Basis(Vector3.UP, Sim.angle(-forward) + turn) * Basis(Vector3.BACK, tilt)
	var o := Vector3(p.x, level_at(bumper.at) + y, p.y)
	if bumper.duck:
		_ducks.add(b.scaled(Vector3.ONE * lerpf(0.2, 1.15, age)), o + Vector3.UP * sin(age * PI) * 1.6, i * 0.2)
	else:
		_flamingos.add(b, o, i * 0.2)


func _boars(here: float, clock: float) -> void:
	for family in sim.boars.size():
		var place := sim.boars[family]
		var s := float((sim.data["boars"][family] as Array)[0])
		if not _seen(s, here, 4.0):
			continue
		var side := Vector2(-place.w, place.z)
		for i in Sim.BOARS:
			var p := sim.boar_at(family, i)
			var since := sim.time - sim.boar_hits[family * Sim.BOARS + i]
			var y := sim.waves.height(p.x, p.y, clock)
			var b := Basis(Vector3.UP, Sim.angle(side * sim.boar_heading(family, i)))
			if since < 1.0:
				y += maxf(0.0, 8.0 * since - 9.0 * since * since)
				b = b * Basis(Vector3.RIGHT, -TAU * minf(1.0, since / 0.85))
			var o := Vector3(p.x, level_at(p) + y, p.y)
			if i == 0:
				_sows.add(b.scaled(Vector3.ONE * 1.35), o, family * 0.3)
			else:
				_piglets.add(b.scaled(Vector3.ONE * 1.35), o, i * 0.23)
	for i in sim.boats.size():
		var hull := sim.boats[i]
		if hull.guest <= 0.0:
			continue
		# The one that was hit comes aboard, looks back at everybody and gets off with a somersault.
		var since := Sim.GUEST - hull.guest
		var sit: Vector3 = STERNS[i]
		sit.y += 0.2 * absf(sin(clock * 7.0)) + clampf(-hull.rise * 0.05, 0.0, 0.5)
		var pose := _decks[i] * Transform3D(Basis(Vector3.UP, PI + 0.5 * sin(clock * 1.6)), sit)
		if since < 0.8:
			pose.origin.y += 3.0 * sin(since / 0.8 * PI) + (1.0 - since / 0.8) * -1.0
			pose.basis = pose.basis * Basis(Vector3.RIGHT, -TAU * since / 0.8)
		elif hull.guest < 0.8:
			var off := 1.0 - hull.guest / 0.8
			var back := hull.forward()
			pose.origin += Vector3(-back.x, 0.0, -back.y) * off * 6.0 + Vector3.UP * (3.2 * sin(off * PI) - off * 1.2)
			pose.basis = pose.basis * Basis(Vector3.RIGHT, TAU * off)
		_piglets.add(pose.basis.scaled(Vector3.ONE * 1.25), pose.origin, i * 0.4)
	_sows.send()
	_piglets.send()


## Splashes and sparks for what the simulation reports.
func happened(what: String, who: int, value: float) -> void:
	var hull := sim.boats[who]
	var p := at(hull)
	var surface := level_at(hull.pos) + sim.waves.height(hull.pos.x, hull.pos.y, sim.time) + 0.13
	var here := Vector3(p.x, surface, p.z)
	var heading := hull.forward()
	var forward := Vector3(heading.x, 0.0, heading.y)
	var drift := Vector3(hull.vel.x, 0.0, hull.vel.y)
	var share := float(WET[look])
	match what:
		"land", "splash":
			var hard := clampf(hull.slam / 9.0, 0.55, 1.25)
			_spray.fans(here, drift * 0.85, forward, int((40 + 60.0 * minf(value, 1.5)) * share), WHITE, hard)
			_spray.ring(here, drift * 0.6, int(36 * share), WHITE, 0.9)
		"stone", "roller", "bump", "boar", "duck", "flamingo":
			_spray.burst(here, drift * 0.5, forward, int(40 * share), PINK if what == "flamingo" else WHITE)
		"carve":
			_spray.burst(here - forward * 2.0, drift * 0.3, forward, int(50 * share), WHITE)
		"gate":
			_spray.ring(here + Vector3.UP, drift * 0.85, int(60 * share), GOLD, 1.5)
		"sprat":
			if who == 0:
				_pops[int(value)] = 0.01
				_spray.ring(here + forward * 3.0 + Vector3.UP * 1.2, drift * 0.95, maxi(5, int(9 * share)), GOLD, 0.6)


func _trail(i: int, hull: Sim.Hull, stern: Vector2) -> void:
	var row := _trails[i]
	if hull.air > 0.0:
		return
	if hull.recovering > 0.0 or (not row.is_empty() and row[0].distance_squared_to(stern) > 36.0):
		row.clear()
	if hull.vel.length() > 5.0 and (row.is_empty() or row[0].distance_squared_to(stern) >= WAKE_STEP * WAKE_STEP):
		row.insert(0, stern)
		if row.size() > 18:
			row.resize(18)
	_trails[i] = row


func _ribbons(eye: Vector2, _clock: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for hull in sim.boats:
		if hull.pos.distance_squared_to(eye) <= 120.0 * 120.0:
			_wash(st, hull, _trails[hull.kind])
			_shade(st, hull)
	_wake_mesh.mesh = st.commit()


## A dark shape on the water under a flying hull: without it nobody can tell how high it is.
func _shade(st: SurfaceTool, hull: Sim.Hull) -> void:
	var high := hull.y - hull.under
	if high < 0.45:
		return
	var y := water_grid.still_at(hull.pos)
	var forward := hull.forward() * float(Sim.HALF_LENGTH[hull.kind]) * (1.0 - minf(high, 4.0) * 0.08)
	var side := Vector2(-forward.y, forward.x) * 0.42
	st.set_color(SHADE)
	var last := hull.pos + forward
	for i in range(1, 9):
		var turn := TAU * i / 8.0
		var next := hull.pos + forward * cos(turn) + side * sin(turn)
		for p: Vector2 in [hull.pos, last, next]:
			st.add_vertex(Vector3(p.x, y, p.y))
		last = next


func _wash(st: SurfaceTool, hull: Sim.Hull, row: PackedVector2Array) -> void:
	if row.is_empty() or hull.vel.length_squared() <= 16.0:
		return
	var y := water_grid.still_at(hull.pos)
	var beam: float = Sim.CONTACT[hull.kind][0].y
	var half_length := float(Sim.HALF_LENGTH[hull.kind])
	var stern_at := half_length * 1.77
	var previous := hull.pos + hull.forward() * (half_length * 0.77) if hull.air == 0.0 else row[0]
	var back := 0.0 if hull.air == 0.0 else stern_at
	var probe := back + 0.33
	var active := smoothstep(4.0, 18.0, hull.vel.length())
	for next in row:
		var delta := previous - next
		var distance := delta.length()
		if distance < 0.05:
			continue
		var dir := delta / distance
		var across := Vector2(-dir.y, dir.x)
		var end := minf(back + distance, 22.0)
		while probe < end:
			var centre := previous - dir * (probe - back)
			var seed := probe * 37.4 + hull.kind * 23.7
			var tail := smoothstep(2.0, 22.0, probe)
			for side: float in [-1.0, 1.0]:
				var roll := _foam_roll(seed + side)
				if roll < active * lerpf(0.98, 0.24, tail):
					var arm := 0.15 + probe * ARM_SLOPE + (roll - 0.5) * tail * 0.65
					var width := lerpf(0.15, 0.76, smoothstep(0.7, 15.0, probe))
					var p := centre + across * side * arm
					_wedge(st, p, (dir - across * side * ARM_SLOPE).normalized(), width, seed + side, y)
			var stern := probe - stern_at
			if stern >= -0.7 and stern < 12.0:
				var density := active * (1.0 - smoothstep(1.0, 12.0, stern))
				for lane in 3:
					var roll := _foam_roll(seed + 5.0 + lane)
					if roll < density:
						var shift := (lane - 1) * beam * 0.63 + (roll - 0.5) * beam * 0.44
						_wedge(st, centre + across * shift, dir, beam * lerpf(0.18, 0.56, roll), seed + 5.0 + lane, y)
			probe += lerpf(0.63, 1.25, tail)
		if end >= 22.0:
			break
		back = end
		previous = next


static func _foam_roll(seed: float) -> float:
	return fposmod(sin(seed) * 43758.5453, 1.0)


func _wedge(st: SurfaceTool, p: Vector2, dir: Vector2, width: float, seed: float, y: float) -> void:
	var side := Vector2(-dir.y, dir.x) * width
	var roll := _foam_roll(seed + 1.59)
	var length := lerpf(0.7, 1.9, roll)
	var ink: Color = FOAM[floori(_foam_roll(seed + 4.87) * FOAM.size())]
	var tail := p - dir * (length * 0.5)
	st.set_color(ink)
	for corner: Vector2 in [tail - side * 0.5, tail + side * 0.5 + dir * (length * roll * 0.35),
			tail + dir * length + side * (roll - 0.5)]:
		st.add_vertex(Vector3(corner.x, y, corner.y))


## The spray a hull throws while it is on the water, more in a carve and from the outer side.
func _wet(i: int, hull: Sim.Hull, p: Vector3, dt: float) -> void:
	var speed := hull.vel.length()
	if hull.air > 0.0 or speed < 8.0:
		return
	var heading := hull.forward()
	var forward := Vector3(heading.x, 0.0, heading.y)
	var right := Vector3.UP.cross(forward)
	var drift := Vector3(hull.vel.x, 0.0, hull.vel.y)
	var share := float(WET[look])
	_owed[i] += dt * minf((speed - 8.0) * 5.0, 170.0) * share * (1.8 if hull.carving else 1.0) * (1.0 if i == 0 else 0.55)
	var beam: Vector2 = Sim.CONTACT[i][0]
	var half_length := float(Sim.HALF_LENGTH[i])
	while _owed[i] >= 1.0:
		_owed[i] -= 1.0
		for sign_side: float in [-1.0, 1.0]:
			var side := right * sign_side
			var heavy := 1.0
			if hull.carving:
				heavy = 1.7 if sign_side * hull.steering < 0.0 else 0.5
			var bow := p + forward * (half_length * _spray.rand(0.3, 0.76)) + side * (beam.y * 0.63)
			_spray.emit(bow, drift * _spray.rand(0.57, 0.81) + side * _spray.rand(3.0, 9.5) * heavy
					+ Vector3.UP * _spray.rand(1.7, 5.2) * heavy, _spray.rand(0.07, 0.15), _spray.rand(0.16, 0.36), WHITE)
		if hull.burning > 0.0 or hull.run > 0.0:
			var stern := p - forward * half_length + right * _spray.rand(-0.4, 0.4)
			_spray.emit(stern, drift * _spray.rand(0.14, 0.41) + right * _spray.rand(-2.8, 2.8)
					+ Vector3.UP * _spray.rand(4.0, 9.5), _spray.rand(0.1, 0.2), _spray.rand(0.22, 0.44), WHITE)
