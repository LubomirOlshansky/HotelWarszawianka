extends Node3D
## One stitched sheet, batched course objects, one wake mesh and one spray pool.

const Arch := preload("res://scripts/river/river_arch.gd")
const WaterGrid := preload("res://scripts/river/river_water_grid.gd")
const Art := preload("res://scripts/river/river_models.gd")
const Bank := preload("res://scripts/river/river_bank.gd")
const Sim := preload("res://scripts/river/river_sim.gd")
const Spray := preload("res://scripts/river/river_spray.gd")
const Models := preload("res://scripts/models.gd")
const WaterShader := preload("res://shaders/river_water.gdshader")

const CHUNK := 120.0
const FLOAT_LENGTH := 2.4
const STRETCH_SIGHT := 105.0
const WAKE_STEP := 1.25
const WAKE_WHITE := Color("#f0fafa")
const WAKE_DARK := Color("#153a42")
const ARM_SLOPE := 0.3443

var sim: Sim
var water_y := 0.0
var _rig := Skeleton3D.new()
var _skin := Skin.new()
var _bank: Node3D
var _bank_frames: Array[Array] = []
var _bank_bounds: Array[AABB] = []
var _reaches: Array[MeshInstance3D] = []
var _spectators: Array[MultiMeshInstance3D] = []
var _moorings: Array[Array] = []
var water_grid := WaterGrid.new()
var _arches: Array[MeshInstance3D] = []
var water: MeshInstance3D
var _wake_mesh: MeshInstance3D
var _water_mat: ShaderMaterial
var _wake_mat: ShaderMaterial
var _boom_mat: ShaderMaterial
var _spray: Spray
var _rig_children: Array[Transform3D] = []
var _sprat_bone := -1
var _sprat_pose := Transform3D.IDENTITY
var _starter_bone := -1
var _starter_pose := Transform3D.IDENTITY
var _drops := PackedFloat32Array([0, 0, 0, 0])
var _slaps := PackedInt32Array([0, 0, 0, 0])
var _hits := PackedInt32Array([0, 0, 0, 0])
var _crest_spray := PackedInt32Array([0, 0, 0, 0])
var _leans := PackedFloat32Array([0, 0, 0, 0])
var _trails: Array[PackedVector2Array] = []


func build(heat: Sim, level: float, map: Node3D) -> void:
	sim = heat
	water_y = level
	_water_mat = _material()
	_wake_mat = _material()
	_wake_mat.set_shader_parameter("ribbons", true)
	_boom_mat = _material()
	_boom_mat.set_shader_parameter("floats", true)
	water_grid.build(sim, map, water_y, _water_mat)
	_churn()
	water = _instance(water_grid.mesh(), _water_mat)
	var flow := water_grid.along
	var cross := water_grid.across
	water.basis = Basis(Vector3(-cross.x, 0, -cross.y), Vector3.UP, Vector3(flow.x, 0, flow.y))
	water.position = Vector3(water_grid.origin.x, water_y, water_grid.origin.y)
	water.custom_aabb = AABB(Vector3(-520, 0, -576), Vector3(656, 18, 1152))
	_wake_mesh = _instance(null, _wake_mat)
	_wake_mesh.position.y = water_y + 0.08
	_rig.name = "RegattaRig"
	add_child(_rig)
	var moving := SurfaceTool.new()
	moving.begin(Mesh.PRIMITIVE_TRIANGLES)
	for kind: String in Sim.KINDS:
		var hull := Art.boat(kind) as MeshInstance3D
		_bind(moving, hull)
		for part: String in ["flag", "driver"]:
			var child := hull.get_node(part) as MeshInstance3D
			_rig_children.append(child.transform)
			_bind(moving, child)
		_trails.append(PackedVector2Array())
		hull.free()
	_spray = Spray.new()
	add_child(_spray)
	_furniture(moving)
	moving.index()
	var racers := _instance(moving.commit(), Models.material())
	racers.custom_aabb = AABB(Vector3(280, water_y - 2.0, -1120), Vector3(670, 16, 750))
	racers.skin = _skin
	racers.skeleton = racers.get_path_to(_rig)
	_bank = Bank.build(sim.data, water_y, map, water_grid)
	_batch_bank()
	add_child(_bank)
	_spectator_bunches()
	for row: Array in sim.data["arches"]:
		var s := float(row[0])
		var arch := Arch.build(sim.widths(s), str(row[1]), Color(str(row[2])), Sim.ARCH_HEADROOM)
		arch.transform = _transform(s, 0.0, 0.0, water_y)
		arch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(arch)
		_arches.append(arch)


## Bake each crowd pose into its quay surface. Each visible reach then takes one draw
## and changing which crowd is shown only swaps the mesh.
func _batch_bank() -> void:
	for reach: MeshInstance3D in _bank.get_children():
		var frames: Array[ArrayMesh] = []
		var bounds := reach.get_aabb()
		for people: MeshInstance3D in reach.get_children():
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			st.append_from(reach.mesh, 0, Transform3D.IDENTITY)
			st.append_from(people.mesh, 0, people.transform)
			st.index()
			var frame := st.commit()
			frame.surface_set_material(0, Models.material())
			frames.append(frame)
			bounds = bounds.merge(frame.get_aabb())
			people.free()
		reach.mesh = frames[0]
		_bank_frames.append(frames)
		_bank_bounds.append(bounds)


## Rigid skinning keeps the hulls, drivers and flags in one drawable surface.
func _bind(st: SurfaceTool, node: MeshInstance3D) -> int:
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
	return id


func _pose(bone: int, xf: Transform3D) -> void:
	_rig.set_bone_pose_position(bone, xf.origin)
	_rig.set_bone_pose_rotation(bone, xf.basis.get_rotation_quaternion())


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
	sim.waves.configure(material)
	return material


func _churn() -> void:
	var radii := Vector2.ZERO
	for i in 2:
		var turn: Array = sim.data["hairpins"][i]
		var dir := sim.direction(turn[0] + 0.01)
		var radial := Vector2(dir.y, -dir.x)
		var centre := sim.point(turn[0]) - radial * float(turn[2])
		radii[i] = float(turn[2])
		_water_mat.set_shader_parameter(["churn_a", "churn_b"][i], Vector4(centre.x, centre.y, radial.x, radial.y))
	_water_mat.set_shader_parameter("churn_radii", radii)


func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)


func _append(st: SurfaceTool, mesh: Mesh, xf: Transform3D, floating := false) -> void:
	var data := mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var colors: PackedColorArray = data[Mesh.ARRAY_COLOR]
	for i in indices:
		st.set_normal((xf.basis * normals[i]).normalized())
		st.set_color(colors[i])
		st.set_uv(Vector2(0.0, float(floating)))
		st.add_vertex(xf * vertices[i])


func _transform(s: float, offset: float, along: float, y: float) -> Transform3D:
	var p := sim.point(s, offset)
	return Transform3D(Basis(Vector3.UP, Sim.angle(sim.direction(s)) + along), Vector3(p.x, y, p.y))


## Keep the boom aligned with the collision envelope. The left quay uses the city's own edge,
## except where the safe water line is set off from it, which gets the same visible floats.
func _furniture(moving: SurfaceTool) -> void:
	var float_mesh := Art.float_piece()
	var pennant := Art.pennant()
	var foam := Color("#c2e2db")
	var line: Array = sim.data["line"]
	var chunks: Array[SurfaceTool] = []
	var count := ceili(sim.length / CHUNK)
	for i in count:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		chunks.append(st)
	for i in ceili(sim.length / FLOAT_LENGTH):
		var s := float(i) * FLOAT_LENGTH
		var k := sim.index_at(s)
		var row: Array = line[k]
		var next: Array = line[(k + 1) % line.size()]
		var mix_at := (s - k * sim.spacing) / minf(sim.spacing, sim.length - k * sim.spacing)
		var chunk := chunks[mini(int(s / CHUNK), count - 1)]
		var left := lerpf(row[2], next[2], mix_at)
		var right := lerpf(row[3], next[3], mix_at)
		var low := false
		for stretch: Array in sim.data["low_boom"]:
			low = low or (s >= float(stretch[0]) and s <= float(stretch[1]))
		for offset: float in [-left, right]:
			var lower := low and offset > 0.0
			var xf := _transform(s, offset, PI * 0.5, water_y + 0.18 - (0.21 if lower else 0.0))
			_append(chunk, float_mesh, xf, true)
			if i % 10 == 0:
				var marker := xf.scaled_local(Vector3(1.0, 2.2 / 1.66, 1.0))
				marker.origin.y = water_y
				_append(chunk, pennant, marker, true)
			if i % 3 != 1:
				_float_wash(chunk, s, offset, foam, i)
	for row: Array in sim.data["boards"]:
		var s := float(row[1])
		var width := float(line[sim.index_at(s)][3])
		_append(chunks[int(s / CHUNK)], Art.board(str(row[0])), _transform(s, width + 2.3, 0.0, water_y), true)
	for row: Array in sim.data["props"]:
		var kind := str(row[0])
		var model: MeshInstance3D
		match kind:
			"sprat": model = Art.sprat() as MeshInstance3D
			"water_tram": model = Art.water_tram() as MeshInstance3D
			"pontoon": model = Art.pontoon() as MeshInstance3D
			"jetty": model = Art.jetty() as MeshInstance3D
			"dredger": model = Art.dredger() as MeshInstance3D
			"sandbank": model = Art.sandbank() as MeshInstance3D
			_: model = Art.start_pontoon() as MeshInstance3D
		model.position = Vector3(row[2], water_y, row[3])
		model.rotation.y = atan2(row[4], row[5])
		var placement := model.transform
		if kind == "sprat":
			_sprat_bone = _bind(moving, model)
			_sprat_pose = placement
		else:
			_append(chunks[int(float(row[1]) / CHUNK)], model.mesh, placement)
		if kind == "start_pontoon":
			var flag := model.get_node("flag") as MeshInstance3D
			_starter_bone = _bind(moving, flag)
			_starter_pose = placement * flag.transform
		model.free()
	for st: SurfaceTool in chunks:
		st.index()
		var chunk := _instance(st.commit(), _boom_mat)
		chunk.extra_cull_margin = 1.3
		_reaches.append(chunk)


func _float_wash(st: SurfaceTool, s: float, offset: float, foam: Color, i: int) -> void:
	var at := _transform(s, offset, 0.0, water_y + 0.065)
	var side := -signf(offset)
	var width := 0.26 + 0.12 * sin(i * 2.4)
	st.set_normal(Vector3.UP)
	st.set_uv(Vector2(1.0, 1.0))
	st.set_color(foam)
	_triangle(st, at * Vector3(side * 0.25, 0.0, -0.94), at * Vector3(side * (0.31 + width), 0.0, 0.51),
			at * Vector3(side * 0.27, 0.0, 1.04))


## Six reaches on alternating banks, with open water between groups. The offset
## is measured to the nearest side of the hull, using its rotated mesh bounds.
func _spectator_bunches() -> void:
	var groups: Array[Array] = [[], [], [], [], [], [], [], []]
	var meshes: Array[Mesh] = []
	for i in groups.size():
		meshes.append(Art.spectator_boat(i))
	var reaches := [[882.0, -1, 5], [1001.0, 1, 4], [1100.0, -1, 5],
			[1287.0, -1, 4], [1401.0, 1, 6], [1510.0, -1, 5]]
	for bunch in reaches.size():
		var reach: Array = reaches[bunch]
		var side := float(reach[1])
		for i in int(reach[2]):
			var s := float(reach[0]) + i * 9.0
			var kind := (bunch * 3 + i) % groups.size()
			var bounds := meshes[kind].get_aabb()
			var yaw := side * (0.09 + 0.15 * sin(i * 2.5 + bunch))
			var beam := bounds.size.x * 0.5 * absf(cos(yaw)) + bounds.size.z * 0.5 * absf(sin(yaw))
			var width := sim.widths(s)
			var offset := side * ((width.x if side < 0.0 else width.y) + beam + lerpf(2.0, 4.4, fposmod(i * 0.618, 1.0)))
			groups[kind].append(_transform(s, offset, yaw, water_y))
	for i in groups.size():
		var positions := groups[i]
		var mesh := meshes[i]
		if positions.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = positions.size()
		var fleet := MultiMeshInstance3D.new()
		fleet.multimesh = mm
		fleet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fleet.extra_cull_margin = 1.0
		add_child(fleet)
		_spectators.append(fleet)
		_moorings.append(positions)


func at(hull: Sim.Hull, countdown := 0.0) -> Vector3:
	var height := sim.waves.height(hull.pos.x, hull.pos.y, sim.time - countdown)
	return Vector3(hull.pos.x, water_y + height + hull.lift() + sim.ramp_height(hull), hull.pos.y)


## Called from the venue after it places the lens, so the water grid and FX use this frame's view.
func frame(eye: Vector3, dt: float, countdown: float) -> void:
	var eye_xz := Vector2(eye.x, eye.z)
	var z := snappedf(water_grid.local(eye_xz).y, WaterGrid.SNAP)
	var anchor := water_grid.world(Vector2(0, z))
	water.position = Vector3(anchor.x, water_y, anchor.y)
	var clock := sim.time - countdown
	for arch in _arches:
		arch.visible = arch.position.distance_squared_to(eye) < 145.0 * 145.0
		arch.position.y = water_y + sim.waves.height(arch.position.x, arch.position.z, clock)
	for mat: ShaderMaterial in [_water_mat, _wake_mat, _boom_mat]:
		sim.waves.uniforms(mat, clock)
	var up := clampf(3.0 - countdown, 0.0, 1.0) if countdown > 0.0 else 0.0
	var raised := _starter_pose.rotated_local(Vector3.BACK, -1.05 * (1.0 - up))
	_pose(_starter_bone, raised.rotated_local(Vector3.UP, sin(clock * 10.0) * 0.10))
	var sprat := _sprat_pose.rotated_local(Vector3.UP, sin(clock * 0.7) * 0.11)
	sprat.origin.y += sim.waves.height(sprat.origin.x, sprat.origin.z, clock)
	_pose(_sprat_bone, sprat)
	var player := sim.boats[0]
	var hit := Vector4.ZERO
	for i in sim.boats.size():
		var hull := sim.boats[i]
		var forward := hull.forward()
		var p := at(hull, countdown)
		var side := forward.cross(hull.vel)
		var bow := hull.pos + forward * 1.8
		var stern := hull.pos - forward * (float(Sim.HALF_LENGTH[i]) - 0.18)
		var pitch := (sim.waves.height(stern.x, stern.y, clock) - sim.waves.height(bow.x, bow.y, clock)) * 0.15
		var tilt := sim.ramp_height(hull) * 0.14
		var xf := Transform3D(Basis.from_euler(Vector3(pitch - hull.lift() * 0.11 - tilt, hull.yaw,
				clampf(side * 0.018, -0.18, 0.18))), p)
		_pose(i * 3, xf)
		var flag := _rig_children[i * 2].rotated_local(Vector3.UP, sin(clock * 25.0 + i) * 0.22)
		flag = flag.rotated_local(Vector3.RIGHT, sin(clock * 31.0 + i) * 0.14)
		_pose(i * 3 + 1, xf * flag)
		_leans[i] = lerpf(_leans[i], clampf(hull.steering * 2.3, -1.0, 1.0), 1.0 - exp(-9.0 * dt))
		var driver := _rig_children[i * 2 + 1].rotated_local(Vector3.BACK, -deg_to_rad(14.0) * _leans[i])
		_pose(i * 3 + 2, xf * driver)
		_trail(i, hull, stern)
		_emit(i, hull, p, dt, p.distance_squared_to(eye) < 70.0 * 70.0)
		if hull.scraping and (i == 0 or hit.z == 0.0):
			hit = Vector4(hull.pos.x, hull.pos.y, 1.0, 0.0)
	_boom_mat.set_shader_parameter("touch", hit)
	_ribbons(eye)
	_spray.step(dt, at(player, countdown), water_y + 0.10)
	_stretch_frame(eye, clock)
	_fleet_frame(eye, clock)


func _distance_squared(bounds: AABB, point: Vector3) -> float:
	var x := point.x - clampf(point.x, bounds.position.x, bounds.end.x)
	var z := point.z - clampf(point.z, bounds.position.z, bounds.end.z)
	return x * x + z * z


func _near(bounds: AABB, eye: Vector3) -> bool:
	return _distance_squared(bounds, eye) <= STRETCH_SIGHT * STRETCH_SIGHT


func _stretch_frame(eye: Vector3, clock: float) -> void:
	for reach in _reaches:
		reach.visible = _near(reach.get_aabb(), eye)
	for reach: MeshInstance3D in _bank.get_children():
		var index := reach.get_index()
		var bounds := _bank_bounds[index]
		reach.visible = _near(bounds, eye)
		if not reach.visible:
			continue
		var frames := _bank_frames[index]
		var beat := posmod(floori(clock / 0.45) + index, 2)
		if frames.size() == 3:
			var standing := not sim.boats[0].laps.is_empty()
			for hull in sim.boats:
				standing = standing or _distance_squared(bounds, Vector3(hull.pos.x, 0.0, hull.pos.y)) <= 60.0 * 60.0
			if standing:
				beat = 2
		if reach.mesh != frames[beat]:
			reach.mesh = frames[beat]


func _fleet_frame(eye: Vector3, clock: float) -> void:
	for i in _spectators.size():
		var batch := _spectators[i].multimesh
		var live := 0
		for base: Transform3D in _moorings[i]:
			if not _near(AABB(base.origin, Vector3.ZERO), eye):
				continue
			var p := base.origin
			var sway := sin(clock * 1.9 + p.x * 0.31)
			var pose := base.rotated_local(Vector3.BACK, sway * 0.09)
			pose.origin.y += sim.waves.height(p.x, p.z, clock) + sway * 0.075
			pose.origin.y += water_grid.extra_height(water_grid.local(Vector2(p.x, p.z)))
			batch.set_instance_transform(live, pose)
			live += 1
		batch.visible_instance_count = live
		_spectators[i].visible = live > 0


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


func _ribbons(eye: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var visible_hulls: Array[int] = []
	var eye_xz := Vector2(eye.x, eye.z)
	for i in sim.boats.size():
		var hull := sim.boats[i]
		if hull.pos.distance_squared_to(eye_xz) > 145.0 * 145.0:
			continue
		visible_hulls.append(i)
		_contact_patch(st, hull)
	for i in visible_hulls:
		var hull := sim.boats[i]
		if hull.air == 0.0:
			_waterline(st, hull)
		_wash(st, hull, _trails[i])
	_wake_mesh.mesh = st.commit() if not visible_hulls.is_empty() else null


## Put the soft contact polygon down first. Its edge resolves to the water tone.
func _contact_patch(st: SurfaceTool, hull: Sim.Hull) -> void:
	var forward := hull.forward()
	var side := Vector2(-forward.y, forward.x)
	var half_length := float(Sim.HALF_LENGTH[hull.kind])
	var beam: float = Sim.CONTACT[hull.kind][0].y
	var colour := WAKE_DARK
	colour.a = lerpf(0.49, 0.12, smoothstep(0.0, 1.6, hull.lift()))
	for i in 12:
		var a := TAU * i / 12
		var b := TAU * (i + 1) / 12
		var p := hull.pos + forward * (cos(a) * half_length * 1.02) + side * (sin(a) * (beam + 0.46))
		var q := hull.pos + forward * (cos(b) * half_length * 1.02) + side * (sin(b) * (beam + 0.46))
		_wake_vertex(st, hull.pos, colour)
		_wake_vertex(st, p, Color(colour, 0))
		_wake_vertex(st, q, Color(colour, 0))


func _waterline(st: SurfaceTool, hull: Sim.Hull) -> void:
	var forward := hull.forward()
	var right := Vector2(-forward.y, forward.x)
	var half_length := float(Sim.HALF_LENGTH[hull.kind])
	var beam: float = Sim.CONTACT[hull.kind][0].y
	var light := smoothstep(0.0, 18.0, hull.vel.length()) * 0.85 + 0.11
	var widths := [0.79, 0.94, 0.92, 0.66, 0.20, 0.04]
	for side: float in [-1, 1]:
		for i in widths.size() - 1:
			var a := hull.pos + forward * lerpf(-half_length, half_length, i / 5.0) + right * (side * beam * float(widths[i]))
			var b := hull.pos + forward * lerpf(-half_length, half_length, (i + 1) / 5.0) + right * (side * beam * float(widths[i + 1]))
			_foam_strip(st, a, b, right * 0.15, right * 0.12, light, light, 0.028)


func _wash(st: SurfaceTool, hull: Sim.Hull, row: PackedVector2Array) -> void:
	if row.size() < 2 or hull.vel.length_squared() <= 16.0:
		return
	var forward := hull.forward()
	var beam: float = Sim.CONTACT[hull.kind][0].y
	var half_length := float(Sim.HALF_LENGTH[hull.kind])
	var previous := hull.pos + forward * (half_length * 0.77) if hull.air == 0.0 else row[0]
	var back := 0.0
	var last_step := 0.0
	var active := smoothstep(4.0, 22.0, hull.vel.length())
	for i in row.size():
		var next := row[i]
		var delta := previous - next
		var distance := delta.length()
		if distance < 0.05:
			continue
		if back >= 22.0:
			break
		var dir := delta / distance
		var across := Vector2(-dir.y, dir.x)
		var end := minf(back + distance, 22.0)
		next = previous - dir * (end - back)
		var patch := fposmod(sin(next.dot(Vector2(0.37, 0.59))) * 11.67, 1.0)
		for side: float in [-1, 1]:
			var start_width := 0.15 + back * ARM_SLOPE
			var end_width := 0.15 + end * ARM_SLOPE
			var a := previous + across * side * (start_width + last_step)
			var b := next + across * side * (end_width + (patch - 0.5) * 0.36)
			_foam_strip(st, a, b, across * (0.21 + last_step * 0.4), across * (0.16 + patch * 0.15),
					active * (1.0 - smoothstep(3.0, 22.0, back)), active * (1.0 - smoothstep(3.0, 22.0, end)), 0.015)
		if i > 0:
			var stern_back := maxf(0.0, back - half_length * 1.77)
			if stern_back < 12.0:
				var light := active * (1.0 - smoothstep(7.8, 12.0, stern_back)) * lerpf(0.38, 0.97, patch)
				for cell in 3:
					var shift := (cell - 1) * beam * 0.57 + (patch - 0.5) * 0.38
					var width := beam * (0.28 + 0.14 * fposmod(patch + cell * 0.39, 1.0))
					_foam_strip(st, previous + across * shift, next + across * (shift - last_step), across * width,
							across * width * 0.88, light, light * lerpf(0.68, 1.0, patch), 0.019)
		back = end
		previous = next
		last_step = (patch - 0.5) * 0.36


func _foam_strip(st: SurfaceTool, a: Vector2, b: Vector2, u: Vector2, v: Vector2, light: float, tail: float, y: float) -> void:
	for side: float in [-1, 1]:
		_wake_vertex(st, a, Color(WAKE_WHITE, light), y)
		_wake_vertex(st, b, Color(WAKE_WHITE, tail), y)
		_wake_vertex(st, b + side * v, Color(WAKE_WHITE, 0), y)
		_wake_vertex(st, a, Color(WAKE_WHITE, light), y)
		_wake_vertex(st, b + side * v, Color(WAKE_WHITE, 0), y)
		_wake_vertex(st, a + side * u, Color(WAKE_WHITE, 0), y)


func _wake_vertex(st: SurfaceTool, p: Vector2, ink: Color, y := 0.0) -> void:
	st.set_color(ink)
	st.add_vertex(Vector3(p.x, y, p.y))


func _emit(i: int, hull: Sim.Hull, p: Vector3, dt: float, near: bool) -> void:
	var landing := _slaps[i] != hull.slap
	var impact := _hits[i] != hull.impacts
	var crest := _crest_spray[i] != hull.crest_spray
	_slaps[i] = hull.slap
	_hits[i] = hull.impacts
	_crest_spray[i] = hull.crest_spray
	if not near:
		return
	var heading := hull.forward()
	var forward := Vector3(heading.x, 0.0, heading.y)
	var right := Vector3.UP.cross(forward)
	var speed := hull.vel.length()
	var drift := Vector3(hull.vel.x, 0.0, hull.vel.y)
	if landing or impact or crest:
		var surface := water_y + sim.waves.height(p.x, p.z, sim.time)
		_spray.burst(Vector3(p.x, surface + 0.13, p.z), drift * 0.52, forward,
				72 if crest or landing else 35)
	if hull.air > 0.0 or speed < 8.0:
		return
	var boost := hull.burning > 0.0
	_drops[i] += dt * minf((speed - 8.0) * 8.7, 288.0)
	var beam: Vector2 = Sim.CONTACT[i][0]
	var half_length := float(Sim.HALF_LENGTH[i])
	while _drops[i] >= 1.0:
		_drops[i] -= 1.0
		for sign_side: float in [-1.0, 1.0]:
			var side := right * sign_side
			var bow := p + forward * (half_length * _spray.rand(0.34, 0.76)) + side * (beam.y * 0.63)
			_spray.emit(bow, drift * _spray.rand(0.57, 0.81) + side * _spray.rand(3.0, 10.2)
					+ Vector3.UP * _spray.rand(1.7, 4.9), _spray.rand(0.06, 0.13), _spray.rand(0.14, 0.29))
		if boost:
			var stern := p - forward * half_length + right * _spray.rand(-0.39, 0.39)
			_spray.emit(stern, drift * _spray.rand(0.14, 0.41) + right * _spray.rand(-2.5, 2.5)
					+ Vector3.UP * _spray.rand(3.8, 8.2), _spray.rand(0.08, 0.16), _spray.rand(0.20, 0.38))
