extends Node3D
## The party on THE WJU's roof (Spektrum Tower's club, landmarks/shared.gd `spektrum_layout`) when the late striker
## is fetched from it (striker_lift.gd, F 2026-12-23: "people hanging out, all of it, chill"): a floor full of
## dancers before the DJ's booth, groups with drinks round the lounge, strings of coloured lamps over the deck, and
## after dark coloured light turning on the floor and beams in the sky. It exists only on a run: `new`, add, free.
## Everybody is drawn SIZE times life, a little under Oskar (striker.gd): life size is a dot from the air.
## Local frame: the club's middle on its deck, not turned (x east, z south).
## Cost: the dancers two draw calls (each half is moved as a whole by its node, so no script per person), the rest of
## the guests one, the lamps' strings one, and after dark the floor's light and the beams one each.

const Models := preload("res://scripts/models.gd")
const CityLife := preload("res://scripts/city_life.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Access := preload("res://scripts/access.gd")
const Shared := preload("res://scripts/landmarks/shared.gd")

## The club's middle and its radius (`spektrum_plan` centre and rc; check_striker_lift.gd compares them).
const CENTRE := Vector2(-1677.083, -86.757)
const RADIUS := 11.567
const SIZE := 1.45

const DANCERS := 26
const GROUPS := 9
## Two people stand at least this far apart; from the deck's edge; from the bar in the middle.
const ELBOW := 0.95
const EDGE := 1.5
const BAR := 2.75
## The dance floor: this far round the booth, on the guests' side of it.
const FLOOR_R := 6.2
const BPM := 124.0

const SHIRTS: Array[Color] = [Color("#ff4f8b"), Color("#ffc23a"), Color("#38d6c9"), Color("#f4f1ea"), Color("#8f6bff"), Color("#ff7a3d"),
		Color("#4aa3ff"), Color("#e8413c"), Color("#b6e34a")]
const LAMPS: Array[Color] = [Color("#ff5fa2"), Color("#ffd15a"), Color("#4fe3d4"), Color("#a98bff")]
const MASTS := 8
const MAST_H := 4.6
const BULBS := 7

var _halves: Array[MultiMeshInstance3D] = []
var _floor: MeshInstance3D
var _beams: MeshInstance3D
var _t := 0.0
var _wave_until := 0.0

static var _dancer: ArrayMesh
static var _waving: ArrayMesh
static var _guest: ArrayMesh


func _init() -> void:
	name = "ClubParty"
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## `keep`: the free place on the deck (local x, z) and its radius: the sofa's rug, and the ring round it.
## `lit`: after dark, with the coloured light.
func build(keep: Vector2, keep_r: float, lit: bool) -> void:
	if _dancer == null:
		_dancer = _person(true)
		_waving = _person(true, true)
		_guest = _person(false)
	var plan := places(keep, keep_r)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for half in 2:
		var some: Array = []
		for i in range(half, plan["dancers"].size(), 2):
			some.append(plan["dancers"][i])
		_halves.append(_crowd(_dancer, some, rng))
	_crowd(_guest, plan["guests"], rng)
	_add(_strings_mesh(keep), Models.material())
	if lit:
		_floor = _add(_floor_mesh(), _glow(true))
		_beams = _add(_beams_mesh(), _glow(false))
		_beams.position = Vector3(0, 2.6, -RADIUS * 0.45)
		# One lamp with no shadow over the deck, or the guests are black shapes on the coloured floor.
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(keep.x * 0.6, 6.0, keep.y * 0.6)
		lamp.omni_range = 17.0
		lamp.light_energy = 3.0
		lamp.light_color = Color("#ffc9e6")
		lamp.light_specular = 0.0
		add_child(lamp)


## The dancers wave the sofa off using their existing two batches.
func wave() -> void:
	_wave_until = _t + 3.0


func _process(dt: float) -> void:
	_t += dt
	var beat := _t * BPM / 60.0
	for i in _halves.size():
		# Half the floor jumps on the beat, the other half between; everybody sways a little.
		_halves[i].position = Vector3(0.12 * sin(beat * PI * 0.5 + i * PI), absf(sin((beat + 0.5 * i) * PI)) * 0.42, 0)
		if _wave_until > 0.0:
			var pose := _waving if _t < _wave_until and (int(_t * 8.0) + i) % 2 == 0 else _dancer
			if _halves[i].multimesh.mesh != pose:
				_halves[i].multimesh.mesh = pose
	if _wave_until > 0.0 and _t >= _wave_until:
		_wave_until = 0.0
	if _floor != null:
		var pace := 0.25 if Access.calm else 1.0
		_floor.rotation.y = _t * 0.55 * pace
		_beams.rotation.y = -_t * 0.4 * pace


# --- who stands where ---------------------------------------------------------------------------

## The party's places (local): {dancers: [[spot, yaw]...], guests: [[spot, yaw]...]}, clear of the bar, the lounge, the
## booth, the palms, the parasols, the crowd's own dancers and the free place `keep`. The same every time.
static func places(keep: Vector2, keep_r: float) -> Dictionary:
	var plan := Shared.spektrum_layout(Vector2.ZERO, RADIUS)
	var booth: Vector2 = plan["dj"]
	var solid: Array[Vector3] = [Vector3(0, 0, BAR), Vector3(keep.x, keep.y, keep_r), Vector3(booth.x, booth.y, 1.9)]
	for g: Array in plan["groups"]:
		solid.append(Vector3(g[0].x, g[0].y, 2.0))
	for p: Vector2 in plan["palms"]:
		solid.append(Vector3(p.x, p.y, 0.8))
	for p: Vector2 in plan["parasols"]:
		solid.append(Vector3(p.x, p.y, 0.6))
	for d: Array in plan["dancers"]:
		solid.append(Vector3(d[0].x, d[0].y, 0.6))
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var dancers: Array = []
	var guests: Array = []
	var free := func(p: Vector2, own: float) -> bool:
		if p.length() > RADIUS - EDGE:
			return false
		for s in solid:
			if p.distance_to(Vector2(s.x, s.y)) < s.z + own:
				return false
		return true
	for i in 900:
		if dancers.size() >= DANCERS:
			break
		var p := booth + Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * FLOOR_R
		if free.call(p, 0.35):
			dancers.append([p, _facing(booth - p) + rng.randf_range(-0.5, 0.5)])
			solid.append(Vector3(p.x, p.y, ELBOW - 0.35))
	# Groups of three or four round a talk.
	var groups := 0
	for i in 900:
		if groups >= GROUPS:
			break
		var mid := Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * (RADIUS - EDGE)
		var n := rng.randi_range(3, 4)
		var turn := rng.randf() * TAU
		var spots: Array[Vector2] = []
		for k in n:
			var p := mid + Vector2.from_angle(turn + TAU * k / n) * 0.85
			if free.call(p, 0.35):
				spots.append(p)
		if spots.size() < 3:
			continue
		groups += 1
		for p in spots:
			guests.append([p, _facing(mid - p) + rng.randf_range(-0.25, 0.25)])
			solid.append(Vector3(p.x, p.y, ELBOW - 0.35))
	return {"dancers": dancers, "guests": guests}


## The turn of somebody (made facing -z) who looks along `d`.
static func _facing(d: Vector2) -> float:
	return atan2(-d.x, -d.y)


func _crowd(m: Mesh, who: Array, rng: RandomNumberGenerator) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = m
	mm.instance_count = who.size()
	var buf := PackedFloat32Array()
	buf.resize(who.size() * 16)
	for i in who.size():
		var p: Vector2 = who[i][0]
		CityLife.put(buf, i, Vector3(p.x, 0.02, p.y), who[i][1], Vector3.ONE * SIZE * rng.randf_range(0.93, 1.07),
				SHIRTS[rng.randi() % SHIRTS.size()], 2.0 + rng.randf() * 0.99)
	InstanceBuffers.send(mm.get_rid(), buf)
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = Models.material()
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n


func _add(m: Mesh, mat: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n


static func _glow(pools: bool) -> ShaderMaterial:
	var glow := ShaderMaterial.new()
	glow.shader = load("res://shaders/glow.gdshader")
	glow.set_shader_parameter("radial", pools)
	glow.set_shader_parameter("lift", 0.9 if pools else 0.0)
	glow.render_priority = 1
	return glow


# --- the meshes ---------------------------------------------------------------------------------

## A guest facing -z: a dancer has both arms up, the others hold a glass out.
static func _person(dancing: bool, waving := false) -> ArrayMesh:
	var s := Models.Shape.new()
	for x: float in [-0.12, 0.12]:
		s.box(Vector3(x, 0.4, 0), Vector3(0.18, 0.8, 0.2), Models.fin(Color.WHITE, Models.TROUSERS))
	s.box(Vector3(0, 1.08, 0), Vector3(0.48, 0.6, 0.28), Models.fin(Color.WHITE, Models.PAINT))
	s.box(Vector3(0, 1.55, 0), Vector3(0.27, 0.3, 0.27), Models.fin(Models.SKIN))
	s.box(Vector3(0, 1.71, 0.03), Vector3(0.3, 0.13, 0.31), Models.fin(Models.HAIR))
	if dancing:
		for x: float in [-1.0, 1.0]:
			var shoulder := Vector3(0.33 * x, 1.25, -0.04)
			var swing := Basis(Vector3.BACK, -0.65 * x) if waving else Basis.IDENTITY
			s.xform = Transform3D(swing, shoulder)
			s.box(Vector3(0, 0.35, 0), Vector3(0.12, 0.7, 0.13), Models.fin(Models.SKIN))
	else:
		s.box(Vector3(-0.31, 1.06, 0), Vector3(0.12, 0.6, 0.14), Models.fin(Models.SKIN))
		s.box(Vector3(0.31, 1.14, -0.2), Vector3(0.12, 0.13, 0.5), Models.fin(Models.SKIN))
		s.box(Vector3(0.31, 1.27, -0.42), Vector3(0.14, 0.26, 0.14), Models.fin(Color("#ffb03a"), Models.LIT_SIGN))
	return s.mesh()


## Masts round the deck, and strings of coloured lamps from each to the next and to the bar's roof,
## with none over the free place: the sofa has to stand out there.
static func _strings_mesh(keep: Vector2) -> ArrayMesh:
	var s := Models.Shape.new()
	var top := Vector3(0, MAST_H + 1.6, 0)
	for i in MASTS:
		var a := _mast(i)
		var b := _mast(i + 1)
		s.box(Vector3(a.x, MAST_H * 0.5, a.z), Vector3(0.16, MAST_H, 0.16), Models.fin(Color("#f4f1ea")))
		for k in BULBS:
			_bulb(s, a, b, (k + 0.5) / BULBS, i * BULBS + k, keep)
			if i % 2 == 0 and k > 0:
				_bulb(s, a, top, float(k) / BULBS, i + k, keep)
	return s.mesh()


static func _mast(i: int) -> Vector3:
	var p := Vector2.from_angle(TAU * (i + 0.25) / MASTS) * (RADIUS - 0.7)
	return Vector3(p.x, MAST_H, p.y)


## Lamp number `i` at `k` of the way from `a` to `b`, on a string that sags.
static func _bulb(s: Models.Shape, a: Vector3, b: Vector3, k: float, i: int, keep: Vector2) -> void:
	var at := a.lerp(b, k) - Vector3(0, 3.6 * k * (1.0 - k), 0)
	if Vector2(at.x, at.z).distance_to(keep) < 5.0:
		return
	s.box(at, Vector3(0.3, 0.3, 0.3), Models.fin(LAMPS[i % LAMPS.size()], Models.LIT_SIGN))


## Pools of coloured light that turn round the deck.
static func _floor_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in LAMPS.size() * 2:
		var p := Vector2.from_angle(TAU * i / (LAMPS.size() * 2.0)) * (RADIUS * (0.42 if i % 2 == 0 else 0.68))
		var c := LAMPS[i % LAMPS.size()]
		for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			st.set_color(Color(c, 0.85))
			st.set_uv(q)
			var at := p + (q - Vector2(0.5, 0.5)) * 7.5
			st.add_vertex(Vector3(at.x, 0.12, at.y))
	return st.commit()


## Four beams from the booth up into the sky, leaning out.
static func _beams_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in LAMPS.size():
		var out := Vector2.from_angle(TAU * i / LAMPS.size())
		var end := Vector3(out.x * 9.0, 19.0, out.y * 9.0)
		var c := LAMPS[i]
		for k in 6:
			st.set_color(Color(c, 0.3))
			st.add_vertex(Vector3.ZERO)
			for e in 2:
				var ring := Vector2.from_angle(TAU * (k + e) / 6.0) * 1.7
				st.set_color(Color(c, 0.03))
				st.add_vertex(end + Vector3(ring.x, 0, ring.y))
	return st.commit()
