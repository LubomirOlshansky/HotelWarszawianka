extends Node3D
## The Pałac Saski reel (F 2026-12-02/03, "same corner, 100 years"; docs/saski-reel/README.md),
## --reel=saski[,START]: one car on one keyed drift line round the palace's south end and one
## camera move over Ogród Saski, both locked to the reel clock (START s after the city is up), so
## the takes of the three eras (--era=1930|2026|2030) match frame for frame and the cut can switch
## era at any frame. The car is posed, never driven: a 1930s saloon in 1930, today's hatchback in
## 2026 and 2030; tyre smoke while it slides; in 2030 it lifts off from 10.5 s. Videos only: built
## by main.gd when the flag is given, nothing otherwise.

const Models := preload("res://scripts/models.gd")

## The palace frame (plac.gd GROB / GROB_AXIS): N along the colonnade (north end), E towards the
## square. Every key below is in metres (u east, v north) from the colonnade's middle.
const O := Vector2(-865.75, -768.7)
const N := Vector2(-0.2425, -0.970)
const E := Vector2(0.970, -0.2425)
const LENGTH := 12.0

## The line (Królewska's real centreline, then the square): east along Królewska between the
## 1930 houses and Kronenberg's palace, a hard left slide onto the square's east road (today's
## lawns lie either side of it), then north-west across the paving past the Poniatowski statue
## (1930) or the arches and the Brühl dig's corner (2026), out north in front of the palace. [u, v].
const LINE := [
	[-40.0, -136.0], [0.0, -127.0], [40.0, -120.0], [80.0, -113.0], [110.0, -106.0],
	[135.0, -100.0], [148.0, -92.0], [154.0, -78.0], [152.0, -60.0], [138.0, -40.0],
	[115.0, -22.0], [90.0, -8.0], [72.0, 8.0], [66.0, 30.0], [66.0, 55.0], [65.0, 85.0],
	[64.0, 120.0], [58.0, 150.0], [40.0, 172.0], [15.0, 186.0],
]
## Distance along the line (m) at reel time t (s): [t, d].
const RUN := [[0.0, 222.0], [4.0, 300.0], [8.0, 385.0], [12.0, 470.0]]
## The slip (deg, nose further left than the way it goes = positive): [t, slip].
const SLIP := [[0.0, 10.0], [0.8, 38.0], [3.5, 44.0], [6.0, 30.0], [7.2, 8.0], [8.0, 0.0], [12.0, 0.0]]
## 2030: the lift (m over the ground) and nose-up (deg): [t, h, pitch].
const LIFT := [[0.0, 0.0, 0.0], [8.3, 0.0, 0.0], [9.0, 4.0, 10.0], [10.5, 28.0, 18.0], [12.0, 55.0, 22.0]]
## The camera (F 2026-12-04: the palace and Pałac Brühla together, not a swing round the square;
## view B of the six): [t, yaw, pitch, size, pull]. It looks west-north-west from over the square's
## south-east, the palace and Brühl side by side with Ogród Saski behind, and drifts only a few
## degrees; its focus is the car's own line (averaged over FOLLOW s either side, so it glides)
## leaned `pull` of the way to PIVOT, between the palace's middle and Brühl.
const CAM := [
	[0.0, 70.0, -42.0, 180.0, 0.5],
	[6.0, 78.0, -41.0, 175.0, 0.5],
	[12.0, 86.0, -40.0, 195.0, 0.45],
]
## The view's pivot in the palace frame (u east, v north, m).
const PIVOT := Vector2(-10.0, 60.0)
## The rebuild timelapse (`build`, F 2026-12-05): no car; one slow quarter turn at a low angle
## round a fixed focus, from over Hotel Europejski looking west (the square, the arches, the dig,
## the garden) to looking north from Plac Małachowskiego (the rebuilt palace and Brühl, Teatr
## Wielki behind): [t, yaw, pitch, size]. The cut adds the end card after it.
const BUILD_LENGTH := 13.8
const BUILD_CAM := [[0.0, 88.0, -24.0, 240.0], [13.8, 0.0, -22.0, 228.0]]
const BUILD_FOCUS := Vector2(10.0, 40.0)
## The rebuild reel's light (F 2026-12-05: "very straight", "sunlight a little"): a lower, warmer
## afternoon sun from the south-west over the Day look, the same for the whole take (no change of
## time, F). Only the reel's own Day look is touched.
const BUILD_SUN := {"sun_pitch": -27.0, "sun_yaw": -50.0, "sun": Color("#ffdcb0"), "sun_energy": 1.4}
const FOLLOW := 0.7
const FOLLOW_BACK := 0.0
## The focus leads the car this far along the view (m): main.gd's free view sits the focus a
## little below the frame's middle, so without it the car rides in the top third.
const LEAD := 8.0

const SMOKE_CAP := 96
const SMOKE_LIFE := 1.6

var era := 2026
var t := 0.0
var _start := 6.0
var _quit := false
var _main: Node = null
var _map: Node = null
var _curve := Curve2D.new()
var _car: Node3D
var _smoke: MultiMeshInstance3D
var _smoke_t: Array[float] = []
var _smoke_at: Array[Vector3] = []
var _smoke_next := 0
var _length := LENGTH
var _rebuild: Node3D = null  # promo_build.gd under `build`
var _rebuild_mode := false
## The rebuild reel's opening (F, 2026-12-07, v5): `pre=N` holds the start camera N s before the build
## clock runs (one fixed view for the glitch), and `finish` pins the build at its end under that held
## camera (the finished palace the glitch takes away; the cut keys the two takes against each other).
var _pre := 0.0
var _finish := false


## Builds the rig under `world` for `v` = [START]; `m` is main.gd (its free camera is driven).
static func make(v: PackedStringArray, map: Node, world: Node3D, m: Node) -> Node3D:
	var r: Node3D = (load("res://scripts/promo_reel.gd") as GDScript).new()
	r.name = "PromoReel"
	r._map = map
	r._main = m
	r.era = int(preload("res://scripts/landmarks.gd").era)
	if v.size() >= 2 and v[1].is_valid_float():
		r._start = float(v[1])
	r._quit = v.has("quit")
	r._rebuild_mode = v.has("build")
	for a: String in v:
		if a.begins_with("pre=") and a.substr(4).is_valid_float():
			r._pre = float(a.substr(4))
	r._finish = v.has("finish")
	if r._rebuild_mode:
		r._length = BUILD_LENGTH + r._pre
		if r._finish:
			r._length = r._pre + 0.5
	# Posed every rendered frame from the reel clock: no physics interpolation (the project has it
	# on; the smoke's MultiMesh would otherwise keep its parked transforms).
	r.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	world.add_child(r)
	r._build()
	return r


func _w(u: float, v: float) -> Vector2:
	return O + E * u + N * v


func _ground(p: Vector2) -> float:
	return float(_map.call("ground_height", p.x, p.y)) if _map != null else 0.0


func _build() -> void:
	for k: Array in LINE:
		_curve.add_point(_w(k[0], k[1]))
	# Smooth handles (Catmull-Rom) so the slide reads as one arc.
	for i in _curve.point_count:
		var a := _curve.get_point_position(maxi(i - 1, 0))
		var b := _curve.get_point_position(mini(i + 1, _curve.point_count - 1))
		var h := (b - a) / 6.0
		_curve.set_point_in(i, -h)
		_curve.set_point_out(i, h)
	_curve.bake_interval = 0.5
	if _rebuild_mode:
		var b: Node3D = (load("res://scripts/promo_build.gd") as GDScript).new()
		b.name = "PromoBuild"
		b.set("O", O)
		b.set("E", E)
		b.set("N", N)
		b.set("era", era)
		b.set("map", _map)
		get_parent().add_child(b)
		b.call("setup")
		_rebuild = b
		return
	_build_car()
	_build_smoke()
	_place(0.0)


## Puts BUILD_SUN into the time of day's Day look and applies it.
func _reel_sun() -> void:
	var tod: Node = _main.get("tod") if _main != null else null
	if tod == null:
		return
	var looks: Array = tod.get("_looks")
	if not looks.is_empty():
		(looks[0] as Dictionary).merge(BUILD_SUN, true)
	var now: Variant = tod.get("_to")
	if now is Dictionary:
		(now as Dictionary).merge(BUILD_SUN, true)
	tod.call("refresh")


func _build_car() -> void:
	var kind := "player_saloon30" if era == 1930 else "player"
	var paint := Color("#16171a") if era == 1930 else Color("#c8302a")
	var stripe := Color("#16171a") if era == 1930 else Color("#f2efe6")
	var meshes: Array[ArrayMesh] = Models.player_meshes(Models.fin(paint, Models.HERO, 1.0),
			Models.fin(stripe, Models.HERO, 0.3), kind)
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


func _build_smoke() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var s := SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	s.radial_segments = 8
	s.rings = 4
	mm.mesh = s
	mm.instance_count = SMOKE_CAP
	# The puffs start parked at the origin; without a box of its own the pool's bounds stay there and
	# the whole cloud is culled away from the square.
	mm.custom_aabb = AABB(Vector3(-1300.0, -50.0, -1150.0), Vector3(900.0, 250.0, 900.0))
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.93, 0.93, 0.92)
	# After the post-process quad, which repaints the screen from a copy taken before the
	# transparent pass (as drift_stadium.gd): at the default priority the puffs are painted over.
	mat.render_priority = 1
	_smoke = MultiMeshInstance3D.new()
	_smoke.multimesh = mm
	_smoke.material_override = mat
	_smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_smoke.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_smoke)
	for i in SMOKE_CAP:
		_smoke_t.append(SMOKE_LIFE)
		_smoke_at.append(Vector3.ZERO)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.001), Vector3.ZERO))
		mm.set_instance_color(i, Color(1, 1, 1, 0))


func _process(dt: float) -> void:
	# The reel clock runs from the first frame the game is up (main.gd `_started`), so every take
	# counts the same frames whatever the load took; START s later the reel's t = 0 (printed with
	# the frame number, which the cut uses as its first frame).
	if _main != null and not bool(_main.get("_started")):
		if not _rebuild_mode:
			_place(0.0)
		_camera(0.0)
		return
	if _rebuild_mode and t == 0.0:
		_reel_sun()  # once the city and its time of day are up
	var was := t
	t += dt
	if was < _start and t >= _start:
		print("reel: t 0 at frame %d" % Engine.get_frames_drawn())
	if _quit and t >= _start + _length + 0.2:
		get_tree().quit()  # --reel=saski,START,quit: one loop, then stop (the take's end)
	var tl := fposmod(t - _start, _length) if t >= _start else 0.0
	if _rebuild_mode:
		var tb := maxf(tl - _pre, 0.0)
		_rebuild.call("frame", BUILD_LENGTH if _finish else tb, tl)
		_camera(0.0 if _finish else tb)
		return
	_place(tl)
	_camera(tl)
	_smoke_frame(dt if t >= _start else 0.0)


## Linear in a key table's column `c` at time `x`, eased (smoothstep) inside each span.
static func _keyed(ks: Array, x: float, c: int) -> float:
	var i := 0
	while i < ks.size() - 2 and x > float(ks[i + 1][0]):
		i += 1
	var k0: Array = ks[i]
	var k1: Array = ks[i + 1]
	var f := clampf((x - float(k0[0])) / maxf(float(k1[0]) - float(k0[0]), 0.001), 0.0, 1.0)
	return lerpf(float(k0[c]), float(k1[c]), f * f * (3.0 - 2.0 * f))


## Catmull-Rom through a key table's column `c` (no stops at the keys: one continuous move).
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


## Where the car is (x, z) at reel time `tl` (the same in every era).
func _at(tl: float) -> Vector2:
	return _curve.sample_baked(_spline(RUN, clampf(tl, 0.0, LENGTH), 1))


func _place(tl: float) -> void:
	var d := _spline(RUN, tl, 1)
	var p := _curve.sample_baked(d)
	var ahead := _curve.sample_baked(minf(d + 2.0, _curve.get_baked_length()))
	var dir := (ahead - p).normalized() if ahead.distance_to(p) > 0.01 else E
	var heading := atan2(-dir.x, -dir.y)  # the car's front is local -Z
	var slip := deg_to_rad(_keyed(SLIP, tl, 1))
	var h := 0.0
	var nose := 0.0
	if era == 2030:
		h = maxf(_spline(LIFT, tl, 1), 0.0)
		nose = deg_to_rad(_spline(LIFT, tl, 2))
	_car.position = Vector3(p.x, _ground(p) + h, p.y)
	_car.rotation = Vector3(nose, heading + slip, 0.0)
	# Smoke from both rear wheels while it slides (thinner dust in 1930), one puff per 0.9 m.
	if absf(slip) > deg_to_rad(12.0) and h < 0.5 and t >= _start:
		var b := Basis.from_euler(_car.rotation)
		for side: float in [-0.75, 0.75]:
			_puff(_car.position + b.x * side + b.z * 1.4 + Vector3(0, 0.4, 0))


func _camera(tl: float) -> void:
	if _main == null:
		return
	if _rebuild_mode:
		var bf := _w(BUILD_FOCUS.x, BUILD_FOCUS.y)
		var yaw := _keyed(BUILD_CAM, tl, 1)
		_main.set("_free_cam_at", Vector3(bf.x, _ground(bf), bf.y))
		_main.set("cam_yaw", yaw)
		_main.set("cam_yaw_target", yaw)
		_main.set("camera_pitch", _keyed(BUILD_CAM, tl, 2))
		_main.set("base_size", _keyed(BUILD_CAM, tl, 3))
		return
	var f := Vector2.ZERO
	for i in 7:
		f += _at(tl + FOLLOW * (float(i) / 3.0 - 1.0))
	f = (f / 7.0).lerp(_w(PIVOT.x, PIVOT.y), clampf(_spline(CAM, tl, 4), 0.0, 1.0)) - E * FOLLOW_BACK
	var yaw := deg_to_rad(_spline(CAM, tl, 1))
	f += Vector2(-sin(yaw), -cos(yaw)) * LEAD
	# In 2030 the camera rises with the flying car (70 % of its height), so it stays in the frame.
	var lift := maxf(_spline(LIFT, tl, 1), 0.0) if era == 2030 else 0.0
	_main.set("_free_cam_at", Vector3(f.x, _ground(f) + lift * 0.7, f.y))
	_main.set("cam_yaw", _spline(CAM, tl, 1))
	_main.set("cam_yaw_target", _spline(CAM, tl, 1))
	_main.set("camera_pitch", _spline(CAM, tl, 2))
	_main.set("base_size", _spline(CAM, tl, 3))


func _puff(at: Vector3) -> void:
	_smoke_t[_smoke_next] = 0.0
	_smoke_at[_smoke_next] = at
	_smoke_next = (_smoke_next + 1) % SMOKE_CAP


func _smoke_frame(dt: float) -> void:
	var mm := _smoke.multimesh
	var a := 0.5 if era == 1930 else 0.75
	for i in SMOKE_CAP:
		if _smoke_t[i] >= SMOKE_LIFE:
			continue
		_smoke_t[i] += dt
		var k := minf(_smoke_t[i] / SMOKE_LIFE, 1.0)
		var sc := lerpf(0.9, 4.6, sqrt(k))
		var p: Vector3 = _smoke_at[i] + Vector3(0.0, 1.6 * k, 0.0)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(sc, sc * 0.75, sc)), p))
		mm.set_instance_color(i, Color(1, 1, 1, a * (1.0 - k) * (1.0 - k)))
