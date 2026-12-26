extends Node3D
## Grey river objects, one stitched sheet, one wake mesh and the game's pooled spray.
## Static race furniture shares a surface per stretch. The moving props keep their own transforms.

const Art := preload("res://scripts/river/river_grey.gd")
const Sim := preload("res://scripts/river/river_sim.gd")
const Spray := preload("res://scripts/boat_spray.gd")
const Models := preload("res://scripts/models.gd")
const WaterShader := preload("res://shaders/river_water.gdshader")

const CHUNK := 120.0
const FLOAT_LENGTH := 2.4
const SNAP := 16.0
const WAKE_STEP := 1.7

var sim: Sim
var water_y := 0.0
var hulls: Array[Node3D] = []
var water: MeshInstance3D
var _wake_mesh: MeshInstance3D
var _water_mat: ShaderMaterial
var _wake_mat: ShaderMaterial
var _boom_mat: ShaderMaterial
var _spray: Spray
var _sprat: Node3D
var _starter_flag: MeshInstance3D
var _sprat_yaw := 0.0
var _drops := PackedFloat32Array([0, 0, 0, 0])
var _slaps := PackedInt32Array([0, 0, 0, 0])
var _trails: Array[PackedVector2Array] = []


func build(heat: Sim, level: float, map: Node3D) -> void:
	sim = heat
	water_y = level
	_water_mat = _material()
	_wake_mat = _material()
	_wake_mat.set_shader_parameter("ribbons", true)
	_boom_mat = _material()
	_boom_mat.set_shader_parameter("floats", true)
	_mask(map)
	water = _instance(_sheet(), _water_mat)
	water.position.y = water_y
	water.extra_cull_margin = 1.2
	_wake_mesh = _instance(null, _wake_mat)
	_wake_mesh.position.y = water_y + 0.035
	for kind: String in Sim.KINDS:
		var hull := Art.boat(kind)
		add_child(hull)
		hulls.append(hull)
		_trails.append(PackedVector2Array())
	_spray = Spray.new()
	add_child(_spray)
	_furniture()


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


## Use the city's baked distance field to clip the sheet at dry ground and mark the wash at the quay.
## The crop covers the complete visible river without putting the whole city's image on the GPU.
func _mask(map: Node3D) -> void:
	if map == null or not map.has_method("shore_distance"):
		return
	map.shore_distance(840.0, -460.0)
	var source: PackedByteArray = map.get("_shore")
	var size: Vector2i = map.get("_shore_size")
	var rect: Vector4 = map.get("water_rect")
	if source.is_empty() or size.x <= 0:
		return
	var pixel := rect.z / size.x
	var origin := Vector2(rect.x, rect.y)
	var lo := Vector2i(((Vector2(280.0, -1100.0) - Vector2.ONE * 510.0) - origin) / pixel).max(Vector2i.ZERO)
	var hi := Vector2i(((Vector2(935.0, -400.0) + Vector2.ONE * 510.0) - origin) / pixel).min(size)
	var span := hi - lo
	if span.x <= 0 or span.y <= 0:
		return
	var crop := PackedByteArray()
	for z in range(lo.y, hi.y):
		crop.append_array(source.slice(z * size.x + lo.x, z * size.x + hi.x))
	var image := Image.create_from_data(span.x, span.y, false, Image.FORMAT_R8, crop)
	var at := origin + Vector2(lo) * pixel
	_water_mat.set_shader_parameter("shoreline", ImageTexture.create_from_image(image))
	_water_mat.set_shader_parameter("shore_rect", Vector4(at.x, at.y, span.x * pixel, span.y * pixel))
	_water_mat.set_shader_parameter("has_shore", 1.0)


## Concentric grids share their edge vertices, including the half-steps at changes of resolution.
## Snap by the largest cell size so a vertex that stays in the same band keeps its world position.
func _sheet() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for level in 5:
		var cell := 1 << level
		var extent := 32 * cell
		var inner := extent / 2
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


func _append(st: SurfaceTool, mesh: Mesh, xf: Transform3D) -> void:
	for surface in mesh.get_surface_count():
		st.append_from(mesh, surface, xf)


func _transform(s: float, offset: float, along: float, y: float) -> Transform3D:
	var p := sim.point(s, offset)
	return Transform3D(Basis(Vector3.UP, Sim.angle(sim.direction(s)) + along), Vector3(p.x, y, p.y))


## Keep the boom aligned with the collision envelope. The left quay uses the city's own edge,
## except where the safe water line is set off from it, which gets the same visible floats.
func _furniture() -> void:
	var float_mesh := Art.float_piece()
	var pennant := Art.pennant()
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
			_append(chunk, float_mesh, xf)
			if i % 10 == 0:
				_append(chunk, pennant, xf)
	for row: Array in sim.data["boards"]:
		var s := float(row[1])
		var width := float(line[sim.index_at(s)][3])
		_append(chunks[int(s / CHUNK)], Art.board(str(row[0])), _transform(s, width + 1.2, 0.0, water_y))
	for row: Array in sim.data["props"]:
		var kind := str(row[0])
		var model: Node3D
		match kind:
			"sprat": model = Art.sprat()
			"water_tram": model = Art.water_tram()
			"pontoon": model = Art.pontoon()
			"jetty": model = Art.jetty()
			"dredger": model = Art.dredger()
			"sandbank": model = Art.sandbank()
			_: model = Art.start_pontoon()
		model.position = Vector3(row[2], water_y, row[3])
		model.rotation.y = atan2(row[4], row[5])
		if kind != "sprat" and model is MeshInstance3D and model.material_override == Models.material():
			_append(chunks[int(float(row[1]) / CHUNK)], model.mesh, model.transform)
			if kind == "start_pontoon":
				_place_flag(model.position)
			model.free()
			continue
		add_child(model)
		if kind == "sprat":
			_sprat = model
			_sprat_yaw = model.rotation.y
		elif kind == "start_pontoon":
			_place_flag(model.position)
	for st: SurfaceTool in chunks:
		var chunk := _instance(st.commit(), _boom_mat)
		chunk.extra_cull_margin = 1.3


func _place_flag(position_on_water: Vector3) -> void:
	_starter_flag = _instance(Art.pennant(), Models.material())
	_starter_flag.position = position_on_water + Vector3(0.4, 2.1, 0.0)


func at(hull: Sim.Hull) -> Vector3:
	return Vector3(hull.pos.x, water_y + sim.waves.height(hull.pos.x, hull.pos.y, sim.time) + hull.lift(), hull.pos.y)


## Called from the venue after it places the lens, so the water grid and FX use this frame's view.
func frame(eye: Vector3, dt: float, countdown: float) -> void:
	var anchor := Vector2(eye.x, eye.z).snapped(Vector2.ONE * SNAP)
	water.position = Vector3(anchor.x, water_y, anchor.y)
	for mat: ShaderMaterial in [_water_mat, _wake_mat, _boom_mat]:
		sim.waves.uniforms(mat, sim.time)
	if _starter_flag != null:
		var up := clampf(3.0 - countdown, 0.0, 1.0) if countdown > 0.0 else 0.0
		_starter_flag.rotation.z = -1.1 + up * 1.1
	if _sprat != null:
		_sprat.rotation.y = _sprat_yaw + sin(sim.time * 0.7) * 0.11
		_sprat.position.y = water_y + sim.waves.height(_sprat.position.x, _sprat.position.z, sim.time)
	var player := sim.boats[0]
	var hit := Vector4.ZERO
	for i in hulls.size():
		var hull := sim.boats[i]
		var node := hulls[i]
		var forward := hull.forward()
		var p := at(hull)
		var side := forward.cross(hull.vel)
		var bow := hull.pos + forward * 1.8
		var stern := hull.pos - forward * 1.8
		var pitch := (sim.waves.height(stern.x, stern.y, sim.time) - sim.waves.height(bow.x, bow.y, sim.time)) * 0.16
		node.rotation = Vector3(pitch - hull.lift() * 0.11, hull.yaw, clampf(side * 0.018, -0.18, 0.18))
		node.position = p
		_trail(i, hull, stern)
		if p.distance_squared_to(eye) < 70.0 * 70.0:
			_emit(i, hull, p, dt)
		if hull.scraping and (i == 0 or hit.z == 0.0):
			hit = Vector4(hull.pos.x, hull.pos.y, 1.0, 0.0)
	_boom_mat.set_shader_parameter("touch", hit)
	_ribbons(eye)
	_spray.step(dt, at(player))


func _trail(i: int, hull: Sim.Hull, stern: Vector2) -> void:
	var row := _trails[i]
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
				var light := (1.0 - float(j) / 19.0) * (0.55 if lane == 0.0 else 0.85)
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


func _emit(i: int, hull: Sim.Hull, p: Vector3, dt: float) -> void:
	if _slaps[i] != hull.slap:
		_slaps[i] = hull.slap
		_spray.burst(p, 7)
	var v := hull.vel.length()
	_drops[i] += dt * clampf((v - 9.0) * (0.85 if hull.burning > 0.0 else 0.35), 0.0, 24.0)
	if _drops[i] < 1.0:
		return
	_drops[i] -= 1.0
	var f := hull.forward()
	var forward := Vector3(f.x, 0.0, f.y)
	var side := Vector3(-f.y, 0.0, f.x) * (-1.0 if _spray.rand(0.0, 1.0) < 0.5 else 1.0)
	_spray.emit(p + forward * 1.7 + side * 0.58, forward * (v * 0.68) + side * _spray.rand(2.0, 6.0) + Vector3.UP * _spray.rand(2.5, 5.5))
