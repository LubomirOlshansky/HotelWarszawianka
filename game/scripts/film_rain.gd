class_name FilmRain
extends Node3D
## The filming rain (F 2026-12-22, "make the rain look real when filmed, from any angle and close
## up"): --film-rain[=HOW MUCH], for reel takes at Max on the Mac. Never made without the flag, so a
## phone pays nothing for it. It replaces the post pass's flat streaks (weather.gd `film`) with drops
## in the city's own space (film_rain.gdshader): five shells of air from the lens to past the car,
## the cones under the street lamps, the car's headlights, splashes round the car and rings on every
## level surface (film_rings.gdshader). Colours, light, wetness and puddles stay the game's.
##
## Everything runs on the frame's own time, so a take renders the same every time.

const RAIN := preload("res://shaders/film_rain.gdshader")
const RINGS := preload("res://shaders/film_rings.gdshader")
## The virtual lens for the orthographic view: a 24 degree tele, as the numbered shots look.
const LENS := 24.0
const DROPS := 6000
## The shells: nearest and farthest distance (shares of the distance to the subject), drops wanted in
## the frame at full rain, strength, softness (out of focus, pixels).
const SHELLS := [
	[0.05, 0.14, 26.0, 0.30, 2.5],
	[0.14, 0.36, 100.0, 0.46, 0.6],
	[0.36, 0.75, 280.0, 0.85, 0.0],
	[0.75, 1.4, 520.0, 0.8, 0.0],
	[1.4, 3.6, 420.0, 0.26, 0.0],
]
## The share of a moving camera's speed the air takes along. At 0 the rain lies nearly flat beside a car
## at 45 km/h (true, but it reads as a storm); this keeps the lean and leaves the rain falling.
const CARRY := 0.55
const LAMP_DROPS := 70
const BEAM_DROPS := 420
const SPLASHES := 900
const SPLASH_LIFE := 0.17

## 0..1; 0.45 is the reel's light rain.
var amount := 0.45
## The parts drawn (--film-rain=AMOUNT,PARTS): s shells, l lamps, h headlights, p splashes, r rings.
var parts := "slhpr"
var _main: Node
var _clock := 0.0
var _mats: Array[ShaderMaterial] = []
var _shells: Array[ShaderMaterial] = []
var _offsets: Array[Vector3] = []
var _turns: Array[float] = []
var _lamps: MultiMeshInstance3D
var _lamp_key := Vector4(INF, 0, 0, 0)
var _beam: MeshInstance3D
var _splash: MultiMeshInstance3D
var _splash_i := 0
var _splash_due := 0.0
var _rings: ShaderMaterial
var _eye := Vector3.INF
var _rng := RandomNumberGenerator.new()


static func make(m: Node, world: Node3D, spec: String) -> FilmRain:
	var r := FilmRain.new()
	r.name = "FilmRain"
	r._main = m
	var v := spec.split(",")
	if v[0] != "":
		r.amount = clampf(float(v[0]), 0.0, 1.0)
	if v.size() > 1:
		r.parts = v[1]
	var weather: Node = m.get("weather")
	if weather != null:
		weather.set("film", true)
		weather.call("refresh")
	world.add_child(r)
	return r


func _ready() -> void:
	process_priority = 2000  # after main.gd's camera and a reel rig's own lens
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_rng.seed = 2026
	var air := _cards(DROPS, 11)
	for k in SHELLS.size():
		var mat := _material(0)
		mat.set_shader_parameter(&"near_soft", SHELLS[k][4])
		mat.set_shader_parameter(&"line_px", 1.6)
		_shells.append(mat)
		_offsets.append(Vector3.ZERO)
		_turns.append(0.0)
		var n := MeshInstance3D.new()
		n.mesh = air
		n.visible = parts.contains("s")
		_add(n, mat)
	_lamps = _instances(_cards(LAMP_DROPS, 12), 1024, 1, "l")
	_beam = MeshInstance3D.new()
	_beam.mesh = _cards(BEAM_DROPS, 13)
	_beam.visible = parts.contains("h")
	_add(_beam, _material(2))
	_splash = _instances(_cards(5, 14), SPLASHES, 3, "p")
	_splash.multimesh.visible_instance_count = SPLASHES
	for i in SPLASHES:
		_splash.multimesh.set_instance_custom_data(i, Color(-10.0, 0.0, 0.0, 0.0))
	_rings = ShaderMaterial.new()
	_rings.shader = RINGS
	var quad := MeshInstance3D.new()
	var mesh := QuadMesh.new()
	mesh.size = Vector2(2, 2)
	mesh.flip_faces = true
	quad.mesh = mesh
	quad.visible = parts.contains("r")
	_add(quad, _rings)


## `count` quads whose vertices carry the drop's random numbers instead of a place.
func _cards(count: int, rnd: int) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = rnd
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var idx := PackedInt32Array()
	for i in count:
		var s := Vector3(g.randf(), g.randf(), g.randf())
		var more := Vector2(g.randf(), g.randf())
		for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			v.append(s)
			uv.append(c)
			uv2.append(more)
		var o := i * 4
		idx.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_TEX_UV2] = uv2
	a[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return mesh


func _material(mode: int) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = RAIN
	mat.set_shader_parameter(&"mode", mode)
	_mats.append(mat)
	return mat


func _add(n: GeometryInstance3D, mat: ShaderMaterial) -> void:
	mat.render_priority = 2  # over the post pass and the wet streaks
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3.ONE * -1.0e5, Vector3.ONE * 2.0e5)
	add_child(n)


func _instances(mesh: Mesh, count: int, mode: int, part: String) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = count
	mm.visible_instance_count = 0
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.visible = parts.contains(part)
	_add(n, _material(mode))
	return n


func _process(dt: float) -> void:
	var cam: Camera3D = _main.get("cam")
	if cam == null or dt <= 0.0:
		return
	_clock += dt
	var gt := cam.global_transform
	var fwd := -gt.basis.z
	var car := _car()
	var focus: Vector3 = _main.get("cam_focus")
	var ortho := cam.projection == Camera3D.PROJECTION_ORTHOGONAL
	# How far the subject is: the focus plane of the lens.
	var reach := 0.0
	var tall := tan(deg_to_rad((LENS if ortho else cam.fov) * 0.5))
	var eye := gt.origin
	var focus_z := 0.0
	if ortho:
		reach = cam.size * 0.5 / tall
		var ahead := (focus - gt.origin).dot(fwd)
		eye = gt.origin + fwd * (ahead - reach)
		focus_z = -ahead
	else:
		var to := (car.global_position if car != null else focus) - gt.origin
		reach = clampf(to.dot(fwd), 8.0, 260.0)
	var eye_vel := Vector3.ZERO
	if _eye.is_finite():
		eye_vel = (eye - _eye) / dt
		if eye_vel.length() > 60.0:
			eye_vel = Vector3.ZERO  # a cut
	_eye = eye
	var air := eye_vel * CARRY
	eye_vel -= air
	var fall := Vector3(1.3 + 0.7 * sin(_clock * 0.7), -9.0, 0.5 + 0.5 * sin(_clock * 0.43 + 1.0))
	for mat in _mats:
		mat.set_shader_parameter(&"fall", fall)
		mat.set_shader_parameter(&"eye_vel", eye_vel)
		mat.set_shader_parameter(&"eye_back", reach if ortho else 0.0)
		mat.set_shader_parameter(&"focus_z", focus_z)
		mat.set_shader_parameter(&"clock", _clock)
	var view := cam.get_viewport().get_visible_rect().size
	# A close-up holds less air between the lens and the car, so fewer drops;
	# a wide shot more, or the rain is lost in a phone-sized video.
	var thin := clampf(reach / 18.0, 0.45, 1.0) + 0.5 * smoothstep(40.0, 110.0, reach)
	# From far away the drops over dark streets need a little more of the city's sky glow.
	var sky := lerpf(0.085, 0.3, smoothstep(25.0, 280.0, reach))
	for k in SHELLS.size():
		_shells[k].set_shader_parameter(&"air_light", sky)
		var s: Array = SHELLS[k]
		var near := maxf(float(s[0]) * reach, 0.8)
		var far := maxf(float(s[1]) * reach, near + 1.5)
		var mid := (near + far) * 0.5
		var h := 2.0 * tall * mid
		var w := h * view.x / maxf(view.y, 1.0)
		var box := maxf(far - near, maxf(h, w)) * 1.25
		# The drops keep their places in the air while the box round them moves with the lens.
		var c := eye + fwd * mid
		var prev: Vector3 = _shells[k].get_shader_parameter(&"centre") if _shells[k].get_shader_parameter(&"centre") != null else c
		_offsets[k] = (_offsets[k] + ((fall + air) * dt - (c - prev)) / box).posmod(1.0)
		_turns[k] += dt / box
		var seen := h * w * (far - near) / (box * box * box)
		_shells[k].set_shader_parameter(&"centre", c)
		_shells[k].set_shader_parameter(&"box", box)
		_shells[k].set_shader_parameter(&"offset", _offsets[k])
		_shells[k].set_shader_parameter(&"turns", _turns[k])
		_shells[k].set_shader_parameter(&"span", Vector2(near, far))
		_shells[k].set_shader_parameter(&"share", clampf(float(s[2]) * thin * amount / (seen * DROPS), 0.0, 1.0))
		_shells[k].set_shader_parameter(&"strength", float(s[3]))
	_feed_lamps()
	_beam.visible = parts.contains("h") and car != null
	if car != null:
		_beam.global_transform = car.global_transform
	for n: GeometryInstance3D in [_lamps, _beam]:
		var mat := n.material_override as ShaderMaterial
		mat.set_shader_parameter(&"share", clampf(amount * 1.3, 0.0, 1.0))
		mat.set_shader_parameter(&"strength", 0.5)
	(_splash.material_override as ShaderMaterial).set_shader_parameter(&"strength", 0.6)
	_feed_splashes(dt, car, gt.origin if not ortho else focus)
	_rings.set_shader_parameter(&"clock", _clock)
	_rings.set_shader_parameter(&"share", amount * 0.8)
	_rings.set_shader_parameter(&"strength", 0.6)


## The car the shot is about: a reel rig's posed one, else the player's.
func _car() -> Node3D:
	var reel := get_parent().find_child("ReelCar", true, false) as Node3D
	return reel if reel != null else _main.get("car") as Node3D


## The lamps the wet streets already chose for this view (wet_streaks.gd), one cone each.
func _feed_lamps() -> void:
	var ws: WetStreaks = _main.get("wet_streaks")
	var n := mini(ws.shown, 1024) if ws.visible else 0
	var key := Vector4(ws._focus.x, ws._focus.z, ws._size, n)
	if key == _lamp_key:
		return
	_lamp_key = key
	var mm := _lamps.multimesh
	for i in n:
		var f := ws.feet[i]
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(f.x, f.y + f.w, f.z)))
		mm.set_instance_custom_data(i, Color(ws._buf[i * 16 + 12], ws._buf[i * 16 + 13], ws._buf[i * 16 + 14], f.w))
	mm.visible_instance_count = n


## New splashes on the ground near the car and near a low lens, and on the car's roof and bonnet.
func _feed_splashes(dt: float, car: Node3D, near: Vector3) -> void:
	if not _splash.visible:
		return
	var map: Node = _main.get("map")
	_splash_due += dt * amount * SPLASHES / SPLASH_LIFE
	while _splash_due >= 1.0:
		_splash_due -= 1.0
		var p := Vector3.ZERO
		if car != null and _rng.randf() < 0.05:
			var on := Vector2(_rng.randf_range(-0.75, 0.75), _rng.randf_range(-2.0, 2.0))
			p = car.global_transform * Vector3(on.x, 1.38 if absf(on.y - 0.2) < 0.8 else 0.95, on.y)
		else:
			var mid := car.global_position if car != null and _rng.randf() < 0.6 else near
			var a := _rng.randf() * TAU
			var r := 20.0 * sqrt(_rng.randf())
			p = Vector3(mid.x + cos(a) * r, 0.0, mid.z + sin(a) * r)
			p.y = float(map.call("ground_height", p.x, p.z))
		_splash.multimesh.set_instance_transform(_splash_i, Transform3D(Basis(), p))
		_splash.multimesh.set_instance_custom_data(_splash_i,
				Color(_clock - _rng.randf() * dt, _rng.randf_range(0.5, 1.2), 0.0, 0.0))
		_splash_i = (_splash_i + 1) % SPLASHES
