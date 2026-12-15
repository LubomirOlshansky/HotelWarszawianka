extends Node3D
## The Aleje Jerozolimskie time-and-weather reel (F 2026-12-13; reel-only branch, never merged),
## --reel=aleje[,START][,quit]: one red hatchback posed on one keyed line, westbound from the
## museum past SOWA onto the Rondo de Gaulle'a ring round the palm, and one side camera that
## travels with it from the museum side. Everything is locked to the reel clock (START s after the
## city is up) so takes in different looks match frame for frame. Videos only.

const Models := preload("res://scripts/models.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")

## 13 s (F 14 Dec 16:34, as in the plan doc): v5's 12 s stretched x13/12, the car a little slower.
const LENGTH := 14.8
## F 14 Dec: the 13 s story plays in 10 s of film (whole timeline 1.3x faster).
const TS := 1.3
## The westbound carriageway's centreline (centrum.json roads), then the ring's north edge round
## the palm and out west on Jerozolimskie (south of the ring Dom Partii hides the car). [x, z].
const LINE := [
	[75.0, 139.5], [44.0, 150.0], [-12.0, 169.0], [-36.0, 177.0], [-86.0, 190.0],
	[-114.0, 199.0], [-170.0, 218.0], [-189.0, 223.5], [-207.0, 225.5], [-218.0, 227.0],
	[-228.0, 230.0], [-238.0, 236.5], [-245.0, 241.5], [-256.0, 248.0], [-266.0, 254.0],
	[-277.0, 259.0], [-292.0, 266.0], [-320.0, 279.0], [-348.0, 292.0], [-376.0, 305.0],
]
## Distance along the line (m) at reel time t (s): [t, d].
## F 14 Dec 12:56: the take starts where v4 did (car at x 75 at t 0; F's frame from v5's 0:01).
## F 14 Dec 18:09: t 0 = v6's 0:01 frame (27 m on; no car park in frame); the later keys stay.
## A key before 0 (same spacing) so the car is at full speed in the first frame (F 14 Dec).
const RUN := [[-4.33, -66.0], [0.0, 27.0], [4.33, 120.0], [8.67, 250.0], [10.83, 310.0], [13.0, 370.0], [15.17, 426.0], [17.34, 482.0]]
## The camera: [t, yaw, pitch, size].
const CAM := [
	[0.0, -14.0, -39.0, 100.0],
	[6.5, -14.0, -40.0, 100.0],
	[9.75, -16.0, -46.0, 104.0],
	[13.0, -18.0, -48.0, 108.0],
	[14.8, -19.0, -49.0, 110.0],
	[16.0, -19.3, -49.3, 110.5],
]
## The cycle take (--reel=aleje,START,cycle): the game clock's hour (Warsaw, the launch's --date)
## and the rain, keyed on the reel clock: [t, hour] and [t, rain amount, street wetness]. The sun
## sweeps fast from day to night (F 14 Dec: no sunset look; ~0.7 s through the dusk), so the shadows turn and the lamps and
## windows switch on live. The winter look is a separate take (--reel=aleje,START,hold).
## The cinematic dusk (plan doc A): golden light held, the sun going down through a deep blue hour,
## the night share climbing so the windows wake one by one, all done before LUSTERKO enters (~5 s).
const HOURS := [[0.0, 15.5], [1.0, 15.9], [1.8, 18.7], [2.6, 19.25], [3.4, 19.95], [4.18, 21.0], [15.0, 22.8]]  # F: dusk 0.6 s longer  # --date=20260915; night before LUSTERKO
## --reel=aleje,START,cycle,night: night all through (the time-slice cut joins a day take to it).
const HOURS_NIGHT := [[0.0, 23.6], [15.0, 23.7]]
## A shower ramp as the car overtakes the tram; the road wets a beat after the rain.
const RAIN := [[0.0, 0.0, 0.0], [6.1, 0.0, 0.0], [6.6, 0.75, 0.25], [7.4, 0.75, 1.0], [15.0, 0.75, 1.0]]
## The winter take (--reel=aleje,START,winter): the snowfall [t, fall] swells at the end, and the
## palm's beds (Props.palm_garden, eggs.gd's PalmGarden) go under the snow (F 14 Dec).
## F 14 Dec 23:30: sunny snow with nothing falling first, then the sky greys and it snows at the end.
const SNOWFALL := [[0.0, 0.0], [12.9, 0.0], [13.9, 0.4], [14.8, 0.5]]
const OVERCAST := [[0.0, 0.0], [12.5, 0.0], [13.7, 0.75], [14.8, 0.85]]
const SNOW_WHITE := Color(0.84, 0.87, 0.92)
const FOLLOW := 0.8
## The focus leads the car this far along its way (m), so it has room ahead in the frame.
const LEAD := 10.0

var t := 0.0
var _start := 2.0
var _quit := false
var _cycle := false
var _winter := false
var _night := false
var _beds_done := false
var _queue_on := false
## The lit tram we overtake (plan doc): its middle is beside the car at TRAM_PASS s, rolling west at
## TRAM_V m/s; trams.gd's own night lights. Cycle take only.
const TRAM_PASS := 6.3
const TRAM_V := 11.0
var _tram: Object = null
## F 14 Dec: SOGO's entrance glows violet onto the wet pavement at its foot (reel only).
const SOGO_GLOW := [Vector3(-83.7, 2.6, 163.5), Vector3(-62.0, 2.6, 165.0)]
var _glows: Array[OmniLight3D] = []
var _base_utc := 0.0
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
	r._cycle = v.has("cycle")
	r._winter = v.has("winter")
	r._night = v.has("night")
	r.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	r.process_priority = -10  # before trams.gd: the reel's tram keeps its speed
	world.add_child(r)
	# The reel's own wet look (city_maps.gdshaderinc, building.gdshader): extra puddles along the
	# Aleje and glossy roofs, only while it rains (the shaders also wait for the rain and wetness).
	RenderingServer.global_shader_parameter_set("reel_puddle", 1.0 if r._cycle else 0.0)
	r._build()
	return r


## Landscape takes zoom in (env REEL_SIZE_K, e.g. 0.6): the ortho size is the view height.
## The graded look's lights (the rig's own HOURS), for the trams' lamps.
var _lamps_on := false
var _lights := 0.0
var _lamp_mats: Array[StandardMaterial3D] = []
var _beams: MeshInstance3D
var _spot: SpotLight3D
var _size_k := float(OS.get_environment("REEL_SIZE_K")) if OS.get_environment("REEL_SIZE_K") != "" else 1.0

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
		# Lit like the game's car at night (car.gd _make_body / _apply_brake_lights; F 15 Dec).
		mat.emission_enabled = true
		mat.emission = Color("#fff8dc") if i == 1 else Color("#ff2a1c")
		mat.emission_energy_multiplier = 0.0
		_lamp_mats.append(mat)
		lamp.material_override = mat
		lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_car.add_child(lamp)
	# The game car's night lights: the soft fan + tail streaks on the road and its one spotlight.
	_beams = MeshInstance3D.new()
	_beams.mesh = Models.headlight_pools(2.05, 0.58, 17.0, true, 0.52, meshes[2])
	_beams.material_override = Models.glow_material()
	_beams.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_beams.set_instance_shader_parameter(&"player_beams", true)
	_beams.visible = false
	_car.add_child(_beams)
	_spot = SpotLight3D.new()
	_spot.light_color = Color("#ffe6b8")
	_spot.spot_range = 34.0
	_spot.spot_angle = 34.0
	_spot.spot_attenuation = 0.8
	_spot.shadow_enabled = false
	_spot.position = Vector3(0, 1.0, -2.2)
	_spot.rotation.x = deg_to_rad(-14.0)
	_spot.visible = false
	_car.add_child(_spot)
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
	if _quit and t >= _start + LENGTH / TS + 0.2:
		get_tree().quit()
	var tl := clampf((t - _start) * TS, 0.0, LENGTH)
	_tram_step(tl)
	_clear_lane()
	_place(tl)
	_camera(tl)
	_look(tl)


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


## F 14 Dec: "drives too fast" -> the car covers only CAR_K of RUN's way from its start
## (~70 km/h on film instead of ~125); looks keep their times.
const CAR_K := 0.6
## F 14 Dec 23:30: v8, started ~1 s further down the road (night on LUSTERKO, rain on Smolna).
const DIST_SHIFT := 17.0


func _dist(tl: float) -> float:
	var r := _spline(RUN, clampf(tl, 0.0, LENGTH), 1)
	r = 27.0 + (r - 27.0) * CAR_K + DIST_SHIFT
	return clampf(r, 0.0, _curve.get_baked_length())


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
		f += (p1 - p0).normalized() * LEAD * clampf(1.0 - (tl - 9.75) / 3.25, 0.3, 1.0)
	_main.set("_free_cam_at", Vector3(f.x, _ground(f), f.y))
	_main.set("cam_yaw", _spline(CAM, tl, 1))
	_main.set("cam_yaw_target", _spline(CAM, tl, 1))
	_main.set("camera_pitch", _spline(CAM, tl, 2))
	_main.set("base_size", _spline(CAM, tl, 3) * _size_k)


## Linear in a key table's column `c` at `x`, eased inside each span.
static func _keyed(ks: Array, x: float, c: int) -> float:
	var i := 0
	while i < ks.size() - 2 and x > float(ks[i + 1][0]):
		i += 1
	var k0: Array = ks[i]
	var k1: Array = ks[i + 1]
	var f := clampf((x - float(k0[0])) / maxf(float(k1[0]) - float(k0[0]), 0.001), 0.0, 1.0)
	return lerpf(float(k0[c]), float(k1[c]), f * f * (3.0 - 2.0 * f))


## The clock is frozen in every take (no drift between takes); the cycle take moves it and the
## rain by the keys above. Needs --game-clock (and --wet-hold=0,0 so the weather stays ours).
func _look(tl: float) -> void:
	var tod: Node = _main.get("tod") if _main != null else null
	if tod == null or not bool(tod.get("game_clock")):
		return
	tod.set("speed", 0.0)
	tod.set("hold_speed", 0.0)
	if _winter:
		_snow(tl)
	_club_queue(tl)
	if not _cycle:
		return
	if _base_utc == 0.0:
		var now := float(tod.call("now_utc"))
		var off := float(tod.call("warsaw_offset", now))
		_base_utc = floorf((now + off) / 86400.0) * 86400.0 - off
	tod.set("_game_utc", _base_utc + _keyed(HOURS_NIGHT if _night else HOURS, tl, 1) * 3600.0)
	tod.set("_wake_t", -1.0)
	var look: Dictionary = tod.call("_live_look")
	tod.set("_to", look)
	tod.set("_t", 1.0)
	tod.call("_apply", look)
	tod.call("update_night_share")
	_lamps_on = float(look.get("lights_on", 0.0)) > 0.05
	_lights = float(look.get("lights_on", 0.0))
	_car_lights()
	_sogo_glow(tl)
	var w: Node = _main.get("weather")
	if w != null:
		var a := _keyed(RAIN, tl, 1)
		w.set("amount", a)
		w.set("wet", _keyed(RAIN, tl, 2))
		var st := 1 if a > 0.15 else 0
		var flip := int(w.get("state")) != st
		w.set("state", st)
		w.call("_apply", true)
		if flip:
			w.emit_signal("changed", st)  # umbrellas, the rain bed and the rest that listen


## Winter: the snowfall by SNOWFALL, and once, the palm's garden recoloured under the snow (tops
## white, sides grey-white, so the violet and the grass read as covered mounds).
func _snow(tl: float) -> void:
	var w: Node = _main.get("weather")
	if w != null:
		w.call("set_snow", float(w.get("snow_cover")), _keyed(SNOWFALL, tl, 1))
	var tod: Node = _main.get("tod")
	if tod != null:
		TimeOfDay.overcast = _keyed(OVERCAST, tl, 1)
		tod.call("_apply", tod.call("_live_look"))
	if _beds_done:
		return
	var g := get_tree().root.find_child("PalmGarden", true, false) as MeshInstance3D
	if g == null or g.mesh == null:
		return
	_beds_done = true
	var arrays := g.mesh.surface_get_arrays(0)
	var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var nrm: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i in cols.size():
		var up := clampf(nrm[i].y, 0.0, 1.0) if i < nrm.size() else 1.0
		var c := cols[i]
		if maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) < 0.04:
			continue  # the kerb stays its grey
		cols[i] = c.lerp(SNOW_WHITE * (0.82 + 0.18 * up), lerpf(0.55, 0.92, up))
	arrays[Mesh.ARRAY_COLOR] = cols
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	g.mesh = m
	print("reel: palm garden under snow (%d verts)" % cols.size())


## Lusterko's line on Aleje 6 (F 14 Dec: the club's door with its crowd and guards): held at
## LUSTERKO_LINE from night on in the cycle take, and all along in the winter take.
const LUSTERKO_LINE := 16
func _club_queue(tl: float) -> void:
	if _queue_on:  # held from the run-in on: nobody pops in at the door (F 14 Dec)
		return
	var c: Node = _main.get("crowds")
	if c == null:
		return
	_queue_on = true
	c.call("hold_queue", "lusterko", LUSTERKO_LINE)


func _tram_step(tl: float) -> void:
	if not _cycle or _main == null:
		return
	var tr: Object = _main.get("trams")
	if tr == null or (tr.get("trams") as Array).size() < 2:
		return
	if _tram == null:
		if t < _start:
			return
		_tram = (tr.get("trams") as Array)[1]
		var p := _curve.sample_baked(_dist(TRAM_PASS))
		var half: float = tr.call("length_of", _tram) * 0.5
		var ok: bool = tr.call("place_near", _tram, p, half - TRAM_V * (TRAM_PASS - tl), Vector2(-0.947, 0.321), TRAM_V)
		print("reel: tram placed %s, passes %s at %.1f s" % [ok, p, TRAM_PASS])
	_tram.set("v", TRAM_V)
	_tram.set("dwell", 0.0)
	# The reel grades the night itself and never flips tod.lit(), so the trams' night_lights (head
	# cones, red tail) stayed off while every car had its beams (F 15 Dec). Follow the graded light.
	var on := _lamps_on
	if absf(tl - 6.3) < 0.02:
		print("reel: tram lamps on=%s" % on)
	for tm: Object in (tr.get("trams") as Array):
		for g: String in ["cones", "tail"]:
			var n := tm.get(g) as Node3D
			if n != null and n.visible != on:
				n.visible = on

## The reel car's lamps follow the graded night (the reel car is a posed model, not car.gd).
func _car_lights() -> void:
	if _beams == null:
		return
	var on := _lights > 0.001
	_beams.visible = on
	_spot.visible = on
	_spot.light_energy = 3.0 * _lights
	for k in _lamp_mats.size():
		_lamp_mats[k].emission_energy_multiplier = (4.0 if k == 0 else 3.0) * _lights if on else 0.0


func _sogo_glow(tl: float) -> void:
	if _glows.is_empty() and _car != null:
		for p: Vector3 in SOGO_GLOW:
			var l := OmniLight3D.new()
			l.light_color = Color(0.78, 0.18, 0.85)
			l.omni_range = 13.0
			l.omni_attenuation = 1.2
			l.shadow_enabled = false
			get_tree().root.add_child(l)
			l.global_position = Vector3(p.x, _car.global_position.y + p.y, p.z)
			_glows.append(l)
	var k := clampf((tl - 3.0) / 1.0, 0.0, 1.0)
	for l in _glows:
		l.light_energy = 2.6 * k
		l.visible = k > 0.0


## F 14 Dec: our posed car drove through a traffic car. Traffic in our path goes: all of it along
## the whole route before the take starts, then any that turns up ahead of us later (released while
## it is still far up the road, or at the latest a car length ahead).
func _clear_lane() -> void:
	var tr = _main.get("traffic") if _main != null else null
	if tr == null:
		return
	var d0 := _dist(clampf((t - _start) * TS, 0.0, LENGTH))
	var far := _curve.get_baked_length() if t < _start else d0 + 140.0
	var near := -6.0 if t < _start else -4.0
	for d in (tr.get("_active") as Array).duplicate():
		var p: Vector3 = d.get("pos")
		var q := Vector2(p.x, p.z)
		var off := _curve.get_closest_offset(q)
		if off < d0 + near or off > far:
			continue
		if _curve.sample_baked(off).distance_to(q) < 2.6:
			tr.call("remove", d)
