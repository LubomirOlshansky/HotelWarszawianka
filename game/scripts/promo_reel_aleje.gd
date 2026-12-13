extends Node3D
## The Aleje Jerozolimskie time-and-weather reel (F 2026-12-13; reel-only branch, never merged),
## --reel=aleje[,START][,quit]: one red hatchback posed on one keyed line, westbound from the
## museum past SOWA onto the Rondo de Gaulle'a ring round the palm, and one side camera that
## travels with it from the museum side. Everything is locked to the reel clock (START s after the
## city is up) so takes in different looks match frame for frame. Videos only.

const Models := preload("res://scripts/models.gd")

const LENGTH := 14.0
## The westbound carriageway's centreline (centrum.json roads), then the ring's north edge round
## the palm and out west on Jerozolimskie (south of the ring Dom Partii hides the car). [x, z].
const LINE := [
	[128.0, 122.0], [100.0, 131.0], [44.0, 150.0], [-12.0, 169.0], [-36.0, 177.0], [-86.0, 190.0],
	[-114.0, 199.0], [-170.0, 218.0], [-189.0, 223.5], [-207.0, 225.5], [-218.0, 227.0],
	[-228.0, 230.0], [-238.0, 236.5], [-245.0, 241.5], [-256.0, 248.0], [-266.0, 254.0],
	[-277.0, 259.0], [-292.0, 266.0],
]
## Distance along the line (m) at reel time t (s): [t, d].
const RUN := [[0.0, 0.0], [4.0, 150.0], [8.0, 290.0], [11.0, 372.0], [14.0, 440.0]]
## The camera: [t, yaw, pitch, size].
const CAM := [
	[0.0, -14.0, -39.0, 100.0],
	[7.0, -14.0, -40.0, 100.0],
	[10.5, -16.0, -46.0, 104.0],
	[14.0, -18.0, -48.0, 108.0],
]
const FOLLOW := 0.8
## The focus leads the car this far along its way (m), so it has room ahead in the frame.
const LEAD := 10.0

var t := 0.0
var _start := 2.0
var _quit := false
var _main: Node = null
var _map: Node = null
var _curve := Curve2D.new()
var _car: Node3D


static func make(v: PackedStringArray, map: Node, world: Node3D, m: Node) -> Node3D:
	var r: Node3D = (load("res://scripts/promo_reel_aleje.gd") as GDScript).new()
	r.name = "PromoReelAleje"
	r._map = map
	r._main = m
	if v.size() >= 2 and v[1].is_valid_float():
		r._start = float(v[1])
	r._quit = v.has("quit")
	r.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	world.add_child(r)
	r._build()
	return r


func _ground(p: Vector2) -> float:
	return float(_map.call("ground_height", p.x, p.y)) if _map != null else 0.0


func _build() -> void:
	for k: Array in LINE:
		_curve.add_point(Vector2(k[0], k[1]))
	for i in _curve.point_count:
		var a := _curve.get_point_position(maxi(i - 1, 0))
		var b := _curve.get_point_position(mini(i + 1, _curve.point_count - 1))
		var h := (b - a) / 6.0
		_curve.set_point_in(i, -h)
		_curve.set_point_out(i, h)
	_curve.bake_interval = 0.5
	var meshes: Array[ArrayMesh] = Models.player_meshes(Models.fin(Color("#c8302a"), Models.HERO, 1.0),
			Models.fin(Color("#f2efe6"), Models.HERO, 0.3), "player")
	_car = Node3D.new()
	_car.name = "ReelCar"
	var body := MeshInstance3D.new()
	body.mesh = meshes[0]
	body.material_override = Models.material()
	_car.add_child(body)
	for i in [1, 2]:
		var lamp := MeshInstance3D.new()
		lamp.mesh = meshes[i]
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#fff3c4") if i == 1 else Color("#b3241f")
		mat.roughness = 0.8
		lamp.material_override = mat
		lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_car.add_child(lamp)
	add_child(_car)
	_place(0.0)


func _process(dt: float) -> void:
	if _main != null and not bool(_main.get("_started")):
		_place(0.0)
		_camera(0.0)
		return
	var was := t
	t += dt
	if was < _start and t >= _start:
		print("reel: t 0 at frame %d" % Engine.get_frames_drawn())
	if _quit and t >= _start + LENGTH + 0.2:
		get_tree().quit()
	var tl := clampf(t - _start, 0.0, LENGTH)
	_place(tl)
	_camera(tl)


static func _spline(ks: Array, x: float, c: int) -> float:
	var i := 0
	while i < ks.size() - 2 and x > float(ks[i + 1][0]):
		i += 1
	var t0 := float(ks[i][0])
	var t1 := float(ks[i + 1][0])
	var f := clampf((x - t0) / maxf(t1 - t0, 0.001), 0.0, 1.0)
	var p0 := float(ks[maxi(i - 1, 0)][c])
	var p1 := float(ks[i][c])
	var p2 := float(ks[i + 1][c])
	var p3 := float(ks[mini(i + 2, ks.size() - 1)][c])
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * f + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * f * f
			+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * f * f * f)


func _dist(tl: float) -> float:
	return clampf(_spline(RUN, clampf(tl, 0.0, LENGTH), 1), 0.0, _curve.get_baked_length())


func _place(tl: float) -> void:
	var d := _dist(tl)
	var p := _curve.sample_baked(d)
	var ahead := _curve.sample_baked(minf(d + 2.0, _curve.get_baked_length()))
	var dir := (ahead - p).normalized() if ahead.distance_to(p) > 0.01 else Vector2(-0.93, 0.36)
	_car.position = Vector3(p.x, _ground(p), p.y)
	_car.rotation = Vector3(0.0, atan2(-dir.x, -dir.y), 0.0)


func _camera(tl: float) -> void:
	if _main == null:
		return
	var f := Vector2.ZERO
	for i in 7:
		var d := _dist(tl + FOLLOW * (float(i) / 3.0 - 1.0))
		f += _curve.sample_baked(d)
	f /= 7.0
	var d0 := _dist(tl)
	var p0 := _curve.sample_baked(d0)
	var p1 := _curve.sample_baked(minf(d0 + 3.0, _curve.get_baked_length()))
	if p1.distance_to(p0) > 0.01:
		f += (p1 - p0).normalized() * LEAD * clampf(1.0 - (tl - 10.0) / 4.0, 0.0, 1.0)
	_main.set("_free_cam_at", Vector3(f.x, _ground(f), f.y))
	_main.set("cam_yaw", _spline(CAM, tl, 1))
	_main.set("cam_yaw_target", _spline(CAM, tl, 1))
	_main.set("camera_pitch", _spline(CAM, tl, 2))
	_main.set("base_size", _spline(CAM, tl, 3))
