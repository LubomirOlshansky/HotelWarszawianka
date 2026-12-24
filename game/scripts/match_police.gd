extends Node3D
## The police outside Stadion Leguminy while the late striker's match is on (striker_lift.gd, F 2026-12-23: "as
## always, the police stand at the entrance when there is a match"): two vans and a patrol car with their blue lights
## going, a line of officers in yellow vests, crowd barriers and cones, at the driveways off Łazienkowska where the
## helicopter comes in. After dark the lights sweep the ground. It exists only while the match does.
## Officers and barriers are drawn SIZE times life, as the fans are (stadium_match.gd).
## Local frame: the match's (stadium_match.gd `frame`: the pitch's middle, +z along it), y 0 on the grass.
## Cost: the vehicles, the officers, the barriers one draw call each, and after dark one for either side's light.

const Models := preload("res://scripts/models.gd")
const CityLife := preload("res://scripts/city_life.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")

const SIZE := 1.5
const BLUE := Color(0.24, 0.48, 1.0)
## The police mesh's shapes (models.gd `_police`), with the flashing mode in the fours.
const CAR := 0.0 + 8.0
const VAN := 3.0 + 8.0
## [x, z, turn, shape], in the match's frame.
const CARS: Array[Array] = [[-73.5, -113.5, 1.35, VAN], [-83.5, -113.0, 1.75, VAN], [-78.5, -118.0, 1.57, CAR]]
## [x, z, turn]: the officers, facing the street (-z), two of them talking.
const OFFICERS: Array[Vector3] = [Vector3(-69.5, -117.5, 0.2), Vector3(-72.0, -118.0, 0.0), Vector3(-85.0, -117.5, -0.2), Vector3(-87.5, -117.0, 0.1),
		Vector3(-74.5, -117.0, 1.4), Vector3(-76.0, -116.0, -1.8), Vector3(-87.0, -114.5, 0.6), Vector3(-80.5, -115.4, 0.0)]
## Rows of barriers: from, to.
const FENCES: Array[Array] = [[Vector2(-71.0, -120.0), Vector2(-75.0, -120.0)], [Vector2(-82.0, -120.0), Vector2(-87.0, -120.0)]]

var _sides: Array[MeshInstance3D] = []

static var _officer: ArrayMesh


func _init() -> void:
	name = "MatchPolice"
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## `ground`: the height of the ground at a local (x, z). `lit`: after dark, with the light on the ground.
func build(ground: Callable, lit: bool) -> void:
	if _officer == null:
		_officer = _officer_mesh()
	var cars := _crowd(Models.police_mesh(), CARS.size())
	cars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var buf := PackedFloat32Array()
	buf.resize(CARS.size() * 16)
	for i in CARS.size():
		var c := CARS[i]
		CityLife.put(buf, i, Vector3(c[0], ground.call(Vector2(c[0], c[1])), c[1]), c[2], Vector3.ONE * 1.15, Color.WHITE, c[3])
	InstanceBuffers.send(cars.multimesh.get_rid(), buf)
	var men := _crowd(_officer, OFFICERS.size())
	buf.resize(OFFICERS.size() * 16)
	for i in OFFICERS.size():
		var o := OFFICERS[i]
		CityLife.put(buf, i, Vector3(o.x, ground.call(Vector2(o.x, o.y)), o.y), o.z, Vector3.ONE * SIZE * (0.96 + 0.03 * (i % 3)), Color.WHITE, 2.0)
	InstanceBuffers.send(men.multimesh.get_rid(), buf)
	var rail := MeshInstance3D.new()
	rail.mesh = _barriers_mesh(ground)
	rail.material_override = Models.material()
	add_child(rail)
	if lit:
		for side: float in [-1.0, 1.0]:
			_sides.append(_wash(ground, side))


func _process(_dt: float) -> void:
	for i in _sides.size():
		# The same beat as the lamps on the roofs (models.gd `advance_beacon`), steady with calm lights on.
		(_sides[i].material_override as ShaderMaterial).set_shader_parameter("strength", 1.3 * Models.emergency_lights[i])


func _crowd(m: Mesh, count: int) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = m
	mm.instance_count = count
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = Models.material()
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n


## The blue light that one side of every roof bar throws on the ground.
func _wash(ground: Callable, side: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c: Array in CARS:
		var right := Vector2(cos(c[2]), -sin(c[2])) * side
		var mid := Vector2(c[0], c[1]) + right * 3.4
		var y: float = ground.call(mid)
		for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			var at := mid + (q - Vector2(0.5, 0.5)) * 19.0
			st.set_color(BLUE)
			st.set_uv(q)
			st.add_vertex(Vector3(at.x, y + 0.15, at.y))
	var glow := ShaderMaterial.new()
	glow.shader = load("res://shaders/glow.gdshader")
	glow.set_shader_parameter("radial", true)
	glow.render_priority = 1
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = glow
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n


# --- the meshes ---------------------------------------------------------------------------------

## An officer facing -z, thumbs in the vest: navy uniform, lemon vest with a grey band, white cap.
static func _officer_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	var navy := Models.fin(Color("#26314f"))
	for x: float in [-0.13, 0.13]:
		s.box(Vector3(x, 0.42, 0), Vector3(0.2, 0.84, 0.22), navy)
	s.box(Vector3(0, 1.12, 0), Vector3(0.52, 0.6, 0.32), Models.fin(Color("#d9f03c")))
	s.box(Vector3(0, 1.0, 0), Vector3(0.54, 0.1, 0.34), Models.fin(Color("#e9edf0")))
	for x: float in [-1.0, 1.0]:
		s.box(Vector3(0.34 * x, 1.12, 0), Vector3(0.14, 0.56, 0.17), navy)
		s.box(Vector3(0.24 * x, 0.92, -0.15), Vector3(0.24, 0.13, 0.13), navy)
	s.box(Vector3(0, 1.57, 0), Vector3(0.27, 0.28, 0.27), Models.fin(Models.SKIN))
	s.box(Vector3(0, 1.74, 0), Vector3(0.36, 0.1, 0.36), Models.fin(Color("#f4f1ea")))
	s.box(Vector3(0, 1.69, -0.2), Vector3(0.28, 0.04, 0.14), Models.fin(Color("#15181f")))
	return s.mesh()


## The barriers and the cones, in the match's frame.
static func _barriers_mesh(ground: Callable) -> ArrayMesh:
	var s := Models.Shape.new()
	var steel := Models.fin(Color("#d5dbe0"))
	for f: Array in FENCES:
		var a: Vector2 = f[0]
		var b: Vector2 = f[1]
		var n := maxi(1, roundi(a.distance_to(b) / 2.5))
		for i in n:
			var mid := a.lerp(b, (i + 0.5) / n)
			var y: float = ground.call(mid)
			s.xform = Transform3D(Basis(Vector3.UP, -(b - a).angle()), Vector3(mid.x, y, mid.y))
			for h: float in [0.35, 1.5]:
				s.box(Vector3(0, h, 0), Vector3(2.3, 0.16, 0.12), steel)
			for k in 6:
				s.box(Vector3(-1.1 + k * 0.44, 0.9, 0), Vector3(0.1, 1.2, 0.08), steel)
			s.box(Vector3(0, 1.0, -0.08), Vector3(1.3, 0.5, 0.06), Models.fin(Color("#2f62d9") if i % 2 == 0 else Color("#f4f1ea")))
	s.xform = Transform3D.IDENTITY
	for c: Vector2 in [Vector2(-76.5, -120.4), Vector2(-78.5, -120.6), Vector2(-80.5, -120.4)]:
		var y: float = ground.call(c)
		s.box(Vector3(c.x, y + 0.06, c.y), Vector3(0.7, 0.12, 0.7), Models.fin(Color("#e8571f")))
		s.box(Vector3(c.x, y + 0.45, c.y), Vector3(0.36, 0.7, 0.36), Models.fin(Color("#ff6a2a")))
		s.box(Vector3(c.x, y + 0.55, c.y), Vector3(0.38, 0.2, 0.38), Models.fin(Color("#f4f1ea")))
	return s.mesh()
