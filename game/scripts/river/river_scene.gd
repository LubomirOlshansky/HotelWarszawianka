extends Node3D
## One stitched sheet, batched course objects, one wake mesh and one spray pool.

const Art := preload("res://scripts/river/river_models.gd")
const Bank := preload("res://scripts/river/river_bank.gd")
const Sim := preload("res://scripts/river/river_sim.gd")
const Spray := preload("res://scripts/river/river_spray.gd")
const Models := preload("res://scripts/models.gd")
const WaterShader := preload("res://shaders/river_water.gdshader")

const CHUNK := 120.0
const FLOAT_LENGTH := 2.4
const SNAP := 32.0
const BANDS := [96, 128, 208, 352, 576]
const FIRST_CELL := 2
const STRETCH_SIGHT := 105.0
const WAKE_STEP := 1.7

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
var _bank_origin := Vector2.ZERO
var _along := Vector2.ZERO
var _across := Vector2.ZERO
var _sheet_basis := Basis.IDENTITY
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
	_banks()
	water = _instance(_sheet(), _water_mat)
	water.transform = Transform3D(_sheet_basis, Vector3(0.0, water_y, 0.0))
	water.extra_cull_margin = 1.2
	_wake_mesh = _instance(null, _wake_mat)
	_wake_mesh.position.y = water_y + 0.10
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
	_bank = Bank.build(sim.data, water_y, map)
	_batch_bank()
	add_child(_bank)
	_spectator_bunches()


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


## The lookup holds the surveyed left quay and the far bank. Collapse vertices outside
## those banks, so the blanket reaches into the wall even under bridges.
func _banks() -> void:
	var frame: Array = sim.data["bank_frame"]
	var left: Array = sim.data["left_edge"]
	var right: Array = sim.data["right_edge"]
	_bank_origin = Vector2(frame[0], frame[1])
	_along = Vector2(frame[2], frame[3]).normalized()
	_across = Vector2(-_along.y, _along.x)
	_sheet_basis = Basis(Vector3(-_across.x, 0, -_across.y), Vector3.UP, Vector3(_along.x, 0, _along.y))
	var texels := PackedByteArray()
	texels.resize(left.size() * 4)
	for i in left.size():
		var a: Array = left[i]
		var b: Array = right[i]
		var west := (Vector2(a[0], a[1]) - _bank_origin).dot(_across)
		var east := (Vector2(b[0], b[1]) - _bank_origin).dot(_across)
		var l := roundi(clampf((west + 128.0) / 640.0, 0.0, 1.0) * 65535.0)
		var r := roundi(clampf((east + 128.0) / 640.0, 0.0, 1.0) * 65535.0)
		texels[i * 4] = l >> 8
		texels[i * 4 + 1] = l & 255
		texels[i * 4 + 2] = r >> 8
		texels[i * 4 + 3] = r & 255
	# UNORM filtering also works on phones without linear filtering of float textures.
	var profile := Image.create_from_data(left.size(), 1, false, Image.FORMAT_RGBA8, texels)
	_water_mat.set_shader_parameter("bank_profile", ImageTexture.create_from_image(profile))
	_water_mat.set_shader_parameter("bank_frame", Vector4(_bank_origin.x, _bank_origin.y, _along.x, _along.y))
	_water_mat.set_shader_parameter("bank_span", Vector4(frame[4], 1.0 / (left.size() * float(frame[5])), 0.5 / left.size(), 0.0))
	var radii := Vector2.ZERO
	for i in 2:
		var turn: Array = sim.data["hairpins"][i]
		var dir := sim.direction(turn[0] + 0.01)
		var radial := Vector2(dir.y, -dir.x)
		var centre := sim.point(turn[0]) - radial * float(turn[2])
		radii[i] = float(turn[2])
		_water_mat.set_shader_parameter(["churn_a", "churn_b"][i], Vector4(centre.x, centre.y, radial.x, radial.y))
	_water_mat.set_shader_parameter("churn_radii", radii)


## Concentric grids share their edge vertices, including the half-steps at changes of resolution.
## Snap by the largest cell size so a vertex that stays in the same band keeps its world position.
func _sheet() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for level in BANDS.size():
		var cell := FIRST_CELL << level
		var extent: int = BANDS[level]
		var inner: int = BANDS[level - 1] if level > 0 else 0
		for z in range(-extent, extent, cell):
			for x in range(-extent, extent, cell):
				if level > 0 and x >= -inner and x < inner and z >= -inner and z < inner:
					continue
				var a := Vector3(x, 0, z)
				var b := a + Vector3.RIGHT * cell
				var c := b + Vector3.BACK * cell
				var d := a + Vector3.BACK * cell
				var split := Vector4i.ZERO
				if level > 0:
					split.x = int(z == inner and x >= -inner and x < inner)
					split.y = int(x + cell == -inner and z >= -inner and z < inner)
					split.z = int(z + cell == -inner and x >= -inner and x < inner)
					split.w = int(x == inner and z >= -inner and z < inner)
				if split == Vector4i.ZERO:
					_triangle(st, a, b, c)
					_triangle(st, a, c, d)
					continue
				var centre := (a + c) * 0.5
				var rim: Array[Vector3] = [a, b, c, d, a]
				for i in 4:
					var from := rim[i]
					var to := rim[i + 1]
					if split[i] == 1:
						var mid := (from + to) * 0.5
						_triangle(st, centre, from, mid)
						_triangle(st, centre, mid, to)
					else:
						_triangle(st, centre, from, to)
	st.index()
	return st.commit()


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
			var xf := _transform(s, offset, PI * 0.5, water_y - (0.21 if lower else 0.0))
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


## On the open leg the boats lie in alternating bunches clear of the racing booms.
## Model sheets can run before the optional fleet factory lands.
func _spectator_bunches() -> void:
	var factory := Callable(Art, "spectator_boat")
	if not factory.is_valid():
		return
	var groups: Array[Array] = [[], [], [], [], [], [], [], []]
	var first := float(sim.data["hairpins"][0][1]) + 36.0
	var last := float(sim.data["hairpins"][1][0]) - 53.0
	for i in 26:
		var bunch := i / 4
		var s := lerpf(first, last, float(bunch) / 6.0) + (i % 4 - 1.5) * 8.4
		var side := -1.0 if (i + bunch) % 2 == 0 else 1.0
		var row: Array = sim.data["line"][sim.index_at(s)]
		var width := float(row[2 if side < 0.0 else 3])
		var offset := side * (width + lerpf(4.0, 11.6, fposmod(i * 0.618, 1.0)))
		var kind := (bunch + 3 * (i % 2)) % groups.size()
		groups[kind].append(_transform(s, offset, side * 0.34 + sin(i) * 0.64, water_y))
	for i in groups.size():
		var positions := groups[i]
		var mesh: Mesh = factory.call(i)
		if positions.is_empty() or mesh == null:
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
	var relative := eye_xz - _bank_origin
	var anchor := _bank_origin + _along * snappedf(relative.dot(_along), SNAP) + _across * snappedf(relative.dot(_across), SNAP)
	water.position = Vector3(anchor.x, water_y, anchor.y)
	var clock := sim.time - countdown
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
		if row.size() > 19:
			row.resize(19)
	_trails[i] = row


func _ribbons(eye: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var drew := false
	for row in _trails:
		if row.size() < 2 or row[0].distance_squared_to(Vector2(eye.x, eye.z)) > 145.0 * 145.0:
			continue
		for j in row.size() - 1:
			var a := row[j]
			var b := row[j + 1]
			var dir := (a - b).normalized()
			var side := Vector2(-dir.y, dir.x)
			for lane: float in [-1.0, 0.0, 1.0]:
				var spread := 0.55 + j * 0.22
				var spread_b := spread + 0.22
				var light := (1.0 - float(j) / 19.0) * (0.73 if lane == 0.0 else 0.94)
				light *= 0.80 + 0.20 * sin(j * 2.9 + lane * 1.3 + sim.time * 8.0)
				var width := (0.13 + spread * 0.06) * (1.0 - float(j) / 20.0)
				st.set_color(Color(0.26, 0.34, 0.31).lerp(Color(0.84, 0.89, 0.86), light))
				var p := a + side * (lane * spread - width)
				var q := a + side * (lane * spread + width)
				var r := b + side * (lane * spread_b + width)
				var s := b + side * (lane * spread_b - width)
				_triangle(st, Vector3(p.x, 0, p.y), Vector3(q.x, 0, q.y), Vector3(r.x, 0, r.y))
				_triangle(st, Vector3(p.x, 0, p.y), Vector3(r.x, 0, r.y), Vector3(s.x, 0, s.y))
				drew = true
	_wake_mesh.mesh = st.commit() if drew else null


func _emit(i: int, hull: Sim.Hull, p: Vector3, dt: float, near: bool) -> void:
	var landing := _slaps[i] != hull.slap
	var impact := _hits[i] != hull.impacts
	_slaps[i] = hull.slap
	_hits[i] = hull.impacts
	if not near:
		return
	var heading := hull.forward()
	var forward := Vector3(heading.x, 0.0, heading.y)
	var right := Vector3.UP.cross(forward)
	var speed := hull.vel.length()
	var drift := Vector3(hull.vel.x, 0.0, hull.vel.y)
	if landing or impact:
		_spray.burst(p + Vector3.UP * 0.12, drift * 0.52, forward, 32 if landing else 23)
	if hull.air > 0.0 or speed < 8.0:
		return
	var boost := 1.35 if hull.burning > 0.0 else 1.0
	_drops[i] += dt * minf((speed - 8.0) * 2.8, 96.0) * boost
	var beam: Vector2 = Sim.CONTACT[i][0]
	var half_length := float(Sim.HALF_LENGTH[i])
	while _drops[i] >= 1.0:
		_drops[i] -= 1.0
		var side := right * (-1.0 if _spray.rand(0.0, 1.0) < 0.5 else 1.0)
		var bow := p + forward * (half_length * _spray.rand(0.45, 0.77)) + side * (beam.y * 0.48)
		_spray.emit(bow, drift * _spray.rand(0.52, 0.78) + side * _spray.rand(2.5, 6.5)
				+ Vector3.UP * _spray.rand(1.4, 3.7), _spray.rand(0.10, 0.20), _spray.rand(0.16, 0.32))
		var stern := p - forward * half_length + side * _spray.rand(0.02, 0.48)
		_spray.emit(stern, drift * _spray.rand(0.26, 0.49) - forward * _spray.rand(1.6, 3.8)
				+ side * _spray.rand(0.7, 3.1) + Vector3.UP * _spray.rand(2.6, 5.8) * boost,
				_spray.rand(0.11, 0.23), _spray.rand(0.23, 0.42))
