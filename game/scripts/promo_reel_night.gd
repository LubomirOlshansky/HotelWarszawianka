extends Node3D
## The night-drive reel's takes (F 2026-12-18, "Warsaw, 2 a.m."), --reel=night,FILE,TAKE[,quit]:
## the player's car (its detailed body when the quality is High or up, models.gd RICH_BODIES)
## posed on one keyed line through the night rain, and one camera, both locked to the reel clock
## so a take renders the same every time. FILE is a JSON list of takes; TAKE names one of them:
##   {"name", "line": [[x, z], ...], "speed": m/s, "start": m along the line at t 0, "len": s,
##    "cam": {"mode": "follow"|"chase"|"fixed", "yaw", "pitch", "size", "lead": m, "at": [x, z]}}
## follow: the focus rides with the car, the view's yaw fixed in the world (a side or front
## three-quarter travelling with it); chase: the yaw turns with the car (yaw 0 = right behind,
## 180 = in front); fixed: the camera stands at `at` and the car drives through. Videos only.

const Models := preload("res://scripts/models.gd")

const LEAD_IN := 2.0
const FOLLOW := 0.6
## actor.gdshader siren mode: the light bar flashing.
const SIREN_ON := 2.0

var t := 0.0
var _quit := false
var _take: Dictionary = {}
var _main: Node = null
var _map: Node = null
var _curve := Curve2D.new()
var _car: Node3D
var _lamp_mats: Array[StandardMaterial3D] = []
var _beams: MeshInstance3D
var _spot: SpotLight3D
var _tt: Node3D = null
var _far_lit := false
var _pack: Node3D
var _trees_bare := false


static func make(v: PackedStringArray, map: Node, world: Node3D, m: Node) -> Node3D:
	var r: Node3D = (load("res://scripts/promo_reel_night.gd") as GDScript).new()
	r.name = "PromoReelNight"
	r._map = map
	r._main = m
	r._quit = v.has("quit")
	if v.size() >= 3:
		var f := FileAccess.open(v[1], FileAccess.READ)
		if f != null:
			for k: Dictionary in JSON.parse_string(f.get_as_text()):
				if str(k.get("name", "")) == v[2]:
					r._take = k
	if r._take.is_empty():
		push_error("--reel=night: take '%s' not found in %s" % [v[2] if v.size() >= 3 else "", v[1] if v.size() >= 2 else ""])
	r.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	world.add_child(r)
	r._build()
	return r


func _ground(p: Vector2) -> float:
	return float(_map.call("ground_height", p.x, p.y)) if _map != null else 0.0


func _build() -> void:
	for k: Array in _take.get("line", [[0.0, 0.0], [10.0, 0.0]]):
		_curve.add_point(Vector2(float(k[0]), float(k[1])))
	for i in _curve.point_count:
		var a := _curve.get_point_position(maxi(i - 1, 0))
		var b := _curve.get_point_position(mini(i + 1, _curve.point_count - 1))
		var h := (b - a) / 6.0
		_curve.set_point_in(i, -h)
		_curve.set_point_out(i, h)
	_curve.bake_interval = 0.5
	var meshes: Array[ArrayMesh] = Models.player_meshes(Models.fin(Color("#b0201c"), Models.HERO, 1.0),
			Models.fin(Color("#f2efe6"), Models.HERO, 0.3), "player_bolonez", false, Models.rich_road)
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
		mat.emission_enabled = true
		mat.emission = Color("#fff8dc") if i == 1 else Color("#ff2a1c")
		mat.emission_energy_multiplier = 4.0 if i == 1 else 3.0
		_lamp_mats.append(mat)
		lamp.material_override = mat
		lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_car.add_child(lamp)
	if str(_take.get("car", "")) in ["tt", "maluch"]:  # dressed for the New Year ("wear": tree; the coupe also antlers)
		for c: Node3D in _car.get_children():
			c.visible = false
		_tt = (load("res://scripts/film_%s.gd" % _take["car"]) as GDScript).call("make", str(_take.get("wear", "tree")))
		for key: String in ["dance", "looks", "pop"]:
			if _take.has(key):
				_tt.set(key, float(_take[key]))
		_car.add_child(_tt)
	elif Models.film_body:  # --film-car: the close-up body; the game's own stays hidden, its lamps shape the beams
		for c: Node3D in _car.get_children():
			c.visible = false
		_car.add_child((load("res://scripts/film_car.gd") as GDScript).make(Color("#b0201c"), 1.0))
	# The night fan ahead and the twin tail streaks, as the game's car draws them (car.gd).
	_beams = MeshInstance3D.new()
	_beams.mesh = Models.headlight_pools(2.05, 0.58, 17.0, true, 0.52, meshes[2])
	_beams.material_override = Models.glow_material()
	_beams.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_beams.set_instance_shader_parameter(&"player_beams", true)
	_car.add_child(_beams)
	_spot = SpotLight3D.new()
	_spot.light_color = Color("#ffe6b8")
	_spot.spot_range = 34.0
	_spot.spot_angle = 34.0
	_spot.spot_attenuation = 0.8
	_spot.light_energy = 3.0
	_spot.shadow_enabled = false
	_spot.position = Vector3(0, 1.0, -2.2)
	_spot.rotation.x = deg_to_rad(-14.0)
	_car.add_child(_spot)
	add_child(_car)
	if _take.has("boars"):  # a pack after the car (film_boars.gd)
		_pack = (load("res://scripts/film_boars.gd") as GDScript).new(_take["boars"], float(_take.get("len", 4.0)))
		add_child(_pack)
	if _take.has("party"):
		(load("res://scripts/film_party.gd") as GDScript).call("make", _take["party"], _map, _main, self)
	_place(0.0)


func _process(dt: float) -> void:
	var player: Node3D = _main.get("car") if _main != null else null
	if player != null and player.visible:
		player.visible = false
	if _main != null and not bool(_main.get("_started")):
		_place(0.0)
		_camera(0.0)
		return
	if OS.has_environment("AW_SS"):  # the city drawn at this multiple of the picture's size, then scaled down
		(_main.get("sv") as SubViewport).scaling_3d_scale = float(OS.get_environment("AW_SS"))
	t += dt
	_hide_beacons()
	var tl := t - LEAD_IN
	var sw: Array = _take.get("sweep", [])
	if not sw.is_empty():
		var k: Dictionary = sw[clampi(int(tl * 30.0 / float(_take.get("each", 6.0))), 0, sw.size() - 1)]
		_take["cam"] = k
		_take["_d"] = float(k["d"])
		var fw := get_parent().get_node_or_null("FilmFireworks")
		if fw != null and k.has("hold"):
			(fw.get("show_file") as Dictionary).merge(k, true)
	if _quit and tl >= float(_take.get("len", 4.0)) + 0.2:
		get_tree().quit()
	_clear_lane(tl)
	_send_ambulance(tl)
	_place(tl)
	_drive_ambulance(tl)
	if _pack != null:
		_pack.call("run", tl, _behind.bind(tl))
	_mirror_sky()
	_camera(tl)


## The shells alight now, for the black paint to mirror: the brightest six.
func _mirror_sky() -> void:
	var sky := get_parent().get_node_or_null("FilmFireworks")
	if _tt == null or sky == null:
		return
	var now: float = sky.get("_clock")
	var rows: Array = []
	for s: Dictionary in sky.get("_shells"):
		var age: float = now - float(s["t"])
		if age < 0.0 or age > 4.0:
			continue
		var at: Vector3 = s["at"]
		var c: Vector3 = s["a"]
		rows.append([Vector4(at.x, at.y, at.z, s["r"]), Vector4(c.x, c.y, c.z, age)])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[1].w < b[1].w)
	_tt.call("mirror_sky", rows.slice(0, 6))


func _dist(tl: float) -> float:
	if _take.has("_d"):
		return float(_take["_d"]) + 0.01 * tl
	var d := float(_take.get("start", 0.0)) + float(_take.get("speed", 12.0)) * tl
	return clampf(d, 0.0, _curve.get_baked_length())


func _dir_at(d: float) -> Vector2:
	var a := _curve.sample_baked(maxf(d - 2.0, 0.0))
	var b := _curve.sample_baked(minf(d + 2.0, _curve.get_baked_length()))
	return (b - a).normalized() if b.distance_to(a) > 0.01 else Vector2(0, -1)


func _place(tl: float) -> void:
	var d := _dist(tl)
	var p := _curve.sample_baked(d)
	var dir := _dir_at(d)
	_car.position = Vector3(p.x, _ground(p), p.y)
	_car.rotation = Vector3(0.0, atan2(-dir.x, -dir.y), 0.0)


## The road `back` metres behind the car and `side` to its right, on the asphalt that is drawn.
func _behind(back: float, side: float, tl: float) -> Array:
	var d := maxf(_dist(tl) - back, 0.0)
	var p := _curve.sample_baked(d)
	var dir := _dir_at(d)
	p += Vector2(-dir.y, dir.x) * side
	var at := Vector3(p.x, _ground(p), p.y)
	var road: Node3D = _tt.get("_road") if _tt != null else null
	if road != null:
		at.y += maxf(0.0, float(road.call("_road_over", at)))
	return [at, dir]


func _camera(tl: float) -> void:
	if _main == null:
		return
	var c: Dictionary = _take.get("cam", {})
	var mode := str(c.get("mode", "follow"))
	var yaw := float(c.get("yaw", 0.0))
	var f := Vector2.ZERO
	var dir := Vector2.ZERO
	for i in 7:
		var d := _dist(tl + FOLLOW * (float(i) / 3.0 - 1.0))
		f += _curve.sample_baked(d)
		dir += _dir_at(d)
	f /= 7.0
	dir = dir.normalized()
	if mode == "fixed":
		var at: Array = c.get("at", [f.x, f.y])
		f = Vector2(float(at[0]), float(at[1]))
	else:
		f += dir * float(c.get("lead", 6.0))
		if mode == "chase":
			yaw += rad_to_deg(atan2(-dir.x, -dir.y))
	# off: the focus stands this many metres (x, z) from the car, so a far landmark shares the frame.
	var o: Array = c.get("off", [0.0, 0.0])
	f += Vector2(float(o[0]), float(o[1]))
	_main.set("_free_cam_at", Vector3(f.x, float(c["y"]) if c.has("y") else _ground(f), f.y))
	# free_pitch: the rising view (the player's default) holds 30 degrees whatever the take asks.
	if bool(c.get("free_pitch", false)):
		_main.get("fcam").mode = 0
	if _lens_node == null and (c.has("fov") or _take.has("windows")):
		_lens_node = Late.new()
		_lens_node.go = _lens
		_lens_node.process_priority = 1000
		add_child(_lens_node)
	_main.set("cam_yaw", yaw)
	_main.set("cam_yaw_target", yaw)
	_main.set("camera_pitch", float(c.get("pitch", -38.0)))
	_main.set("base_size", float(c.get("size", 60.0)))


## Road traffic on the reel car's own lane ahead of it is taken off the road (no car driving
## through the posed one).
func _clear_lane(tl: float) -> void:
	var tr = _main.get("traffic") if _main != null else null
	if tr == null:
		return
	var d0 := _dist(tl)
	for d in (tr.get("_active") as Array).duplicate():
		var p: Vector3 = d.get("pos")
		var q := Vector2(p.x, p.z)
		var off := _curve.get_closest_offset(q)
		if off < d0 - 8.0 or off > d0 + 120.0:
			continue
		if _take.has("keep") and q.distance_to(Vector2(float(_take["keep"][0]), float(_take["keep"][1]))) < 25.0:
			continue
		if _curve.sample_baked(off).distance_to(q) < (10.0 if _take.has("pass") else float(_take.get("clear", 2.8))) and d != _amb_driver():
			tr.call("remove", d)


## Mission markers (beacon.gd rings and light columns) stay out of the reel's frames.
var _beacon_check := 0.0
func _hide_beacons() -> void:
	if t < _beacon_check:
		return
	_beacon_check = t + 0.5
	for n: Node in get_tree().root.find_children("*", "Node3D", true, false):
		var sc: Script = n.get_script()
		if sc != null and sc.resource_path.ends_with("beacon.gd") and (n as Node3D).visible:
			(n as Node3D).visible = false


## REEL-LOCAL (F 21 Dec "an ambulance flies past at the palm"): take field "amb" = seconds into the
## take; road_life sends its ambulance up behind the reel car (the hidden player car is moved onto it
## for the call). Retries every 0.25 s for 2 s.
var _amb_next := 0.0
var _amb_done := false
func _send_ambulance(tl: float) -> void:
	if _amb_done or not _take.has("amb") or tl < float(_take["amb"]) or tl < _amb_next:
		return
	_amb_next = tl + 0.25
	var rl = _main.get("road_life")
	var pc: Node3D = _main.get("car")
	if rl == null or pc == null:
		_amb_done = true
		return
	pc.global_position = _car.global_position + Vector3.UP * 0.3
	pc.global_rotation = _car.global_rotation
	var ok: bool = rl.call("send", true)
	print("reel: ambulance send at %.2f s -> %s" % [tl, ok])
	if ok or tl > float(_take["amb"]) + 2.0:
		_amb_done = true


func _amb_driver():
	var rl = _main.get("road_life") if _main != null else null
	if rl == null:
		return null
	var run: Dictionary = rl.get("run")
	return run.get("d") if not run.is_empty() else null


## An ambulance that is part of the take ("pass": {"behind": m at t 0, "speed": m/s, "side": m left
## of the car's line}): the game's own shape, lights on, overtaking the red car and never touching it.
var _amb: MultiMeshInstance3D = null
var _amb_lights: Array[OmniLight3D] = []
func _drive_ambulance(tl: float) -> void:
	if not _take.has("pass"):
		return
	var k: Dictionary = _take["pass"]
	if _amb == null:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = Models.police_mesh()
		mm.instance_count = 1
		var c := Models.AMBULANCE_YELLOW
		mm.set_instance_transform(0, Transform3D.IDENTITY)
		mm.set_instance_custom_data(0, Color(c.r, c.g, c.b, 2.0 + 4.0 * SIREN_ON))
		_amb = MultiMeshInstance3D.new()
		_amb.multimesh = mm
		_amb.material_override = Models.material()
		add_child(_amb)
		for sgn: float in [-1.0, 1.0]:
			var l := OmniLight3D.new()
			l.light_color = Color("#2f6bff")
			l.omni_range = 13.0
			l.position = Vector3(sgn * 1.2, 3.0, 0.0)
			_amb.add_child(l)
			_amb_lights.append(l)
		var beams := MeshInstance3D.new()
		beams.mesh = _beams.mesh
		beams.material_override = Models.glow_material()
		beams.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_amb.add_child(beams)
	var d := float(_take.get("start", 0.0)) - float(k.get("behind", 14.0)) + float(k.get("speed", 19.0)) * tl
	d = clampf(d, 0.0, _curve.get_baked_length())
	var dir := _dir_at(d)
	var side := lerpf(float(k.get("side", 3.4)), float(k.get("side_to", k.get("side", 3.4))), smoothstep(0.6, 1.7, tl))
	var p := _curve.sample_baked(d) + Vector2(dir.y, -dir.x) * side
	_amb.position = Vector3(p.x, _ground(p), p.y)
	_amb.rotation = Vector3(0.0, atan2(-dir.x, -dir.y), 0.0)
	var on := fmod(maxf(tl, 0.0) * 2.5, 1.0) < 0.5
	_amb_lights[0].light_energy = 5.0 if on else 0.0
	_amb_lights[1].light_energy = 0.0 if on else 5.0


var _lens_node: Node = null


## Runs after main.gd has placed its own camera this frame.
class Late:
	extends Node
	var go: Callable
	func _process(_dt: float) -> void:
		go.call()


## A take with "fov" is filmed through a real lens. Two ways to hold it:
##   car mount: `back` m from the car, `up` m over it, looking along yaw and pitch, `side` m to the
##     right; mode "chase" turns the yaw with the car (0 behind, 180 in front of it);
##   tripod: `stand` [x, z, metres over the ground]; `look` true pans with the car, `tilt` degrees
##     and `turn` degrees keep it off the centre of the frame, else yaw and pitch stay put.
## `to` holds the end values of any number above: the camera eases to them over the take
## (`u` freezes that ease at 0..1 for a sweep).
func _lens() -> void:
	_city()
	var c: Dictionary = _take.get("cam", {})
	var cam: Camera3D = _main.get("cam")
	if not c.has("fov"):
		if cam.projection != Camera3D.PROJECTION_ORTHOGONAL:
			cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		return
	var tl := t - LEAD_IN
	var u := float(c["u"]) if c.has("u") else clampf(tl / float(_take.get("len", 4.0)), 0.0, 1.0)
	u = u * u * (3.0 - 2.0 * u)
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = _key(c, "fov", 35.0, u)
	cam.near = 0.3
	cam.far = 3000.0
	var pitch := _key(c, "pitch", -10.0, u)
	var yaw := _key(c, "yaw", 0.0, u)
	var at := _car.global_position
	if c.has("stand"):
		var s: Array = c["stand"]
		var p := Vector2(float(s[0]), float(s[1]))
		at = Vector3(p.x, _ground(p) + float(s[2]) + _key(c, "rise", 0.0, u), p.y)
		var away := _key(c, "dolly", 0.0, u)  # metres backwards along the look
		at += Vector3(sin(deg_to_rad(yaw)), 0.0, cos(deg_to_rad(yaw))) * away
		if bool(c.get("look", false)):
			var to := _car.global_position + Vector3.UP * 0.8 - at
			yaw = rad_to_deg(atan2(-to.x, -to.z)) + _key(c, "turn", 0.0, u)
			pitch = rad_to_deg(atan2(to.y, Vector2(to.x, to.z).length())) + _key(c, "tilt", 0.0, u)
		cam.global_transform = Transform3D(_aim(yaw + _key(c, "pan", 0.0, u), pitch), at)
		return
	if str(c.get("mode", "follow")) == "chase":
		var dir := Vector2.ZERO
		for i in 9:
			dir += _dir_at(_dist(tl + 0.15 * float(i - 4)))
		yaw += rad_to_deg(atan2(-dir.x, -dir.y))
	var back := _key(c, "back", 20.0, u)
	var high := _key(c, "up", 6.0, u)
	if bool(c.get("aim", false)):  # a crane: the pitch keeps the car in place while back and up change
		pitch = _key(c, "tilt", 0.0, u) - rad_to_deg(atan2(high - 0.8, back))
	var b := _aim(yaw, pitch)
	var flat := Vector3(sin(deg_to_rad(yaw)), 0.0, cos(deg_to_rad(yaw)))
	var eye := _aim(yaw + _key(c, "pan", 0.0, u), pitch)  # "pan" turns the lens and leaves the camera where it is
	cam.global_transform = Transform3D(eye, at + flat * back
			+ Vector3.UP * high + b.x * _key(c, "side", 0.0, u))


## The city keeps the party's time: "midnight": the second the Palace's minute hand reaches twelve;
## "windows": {"from", "beat", "low", "high"}: more and fewer homes light up on every beat.
## The towers beyond the loaded sectors are plain dark shapes: on film they get lit rooms too.
func _light_far() -> void:
	var glow := Shader.new()
	glow.code = """shader_type spatial;
render_mode unshaded;
varying vec3 at;
varying vec3 wall;
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wall = COLOR.rgb;
}
void fragment() {
	vec3 n = normalize(cross(dFdx(at), dFdy(at)));  // the far shapes carry no normals
	vec2 g = vec2((abs(n.x) > abs(n.z) ? at.z : at.x) / 2.7, at.y / 3.6);
	vec2 f = abs(fract(g) - 0.5);
	float on = step(0.70, hash(floor(g) + 9.1)) * step(f.x, 0.36) * step(f.y, 0.28);
	ALBEDO = wall * vec3(0.045, 0.050, 0.080) + vec3(1.0, 0.76, 0.46) * mix(0.25, 0.5, hash(floor(g) * 0.37)) * on
			* step(abs(n.y), 0.4) * step(8.0, at.y);
}"""
	var mat := ShaderMaterial.new()
	mat.shader = glow
	var far := _map.find_children("p_*", "GeometryInstance3D", true, false)
	print("far shapes lit: ", far.size())
	for g: Node in far:
		(g as GeometryInstance3D).material_override = mat
	# A tower with a material of its own takes the film's switch as well.
	for g: Node in _map.find_children("*", "MeshInstance3D", true, false):
		var mi := g as MeshInstance3D
		var all: Array[Material] = [mi.material_override]
		if mi.mesh != null:
			for i in mi.mesh.get_surface_count():
				all.append(mi.get_active_material(i))
		for m in all:
			var sm := m as ShaderMaterial
			if sm != null and sm.shader != null and "film_lit" in sm.shader.code:
				sm.set_shader_parameter(&"film_lit", float(_take["lit"]))


func _city() -> void:
	var tl := t - LEAD_IN
	if bool(_take.get("bare_trees", false)) and not _trees_bare:  # after the level's own trees went in
		_trees_bare = true  # boughs and twigs for the game's leafless crowns, which read as stones up close
		(load("res://scripts/still_reel_winter.gd") as GDScript).call("bare_trees", _map)
	if _take.has("lit") and not _far_lit:
		_far_lit = true
		_light_far()
	(_main.get("building_mat") as ShaderMaterial).set_shader_parameter(&"film_lit", float(_take.get("lit", 0.0)))
	if _tt != null and _take.has("wing"):  # [the second its spoiler starts up, the second it is out]
		var w: Array = _take["wing"]
		_tt.call("lift_wing", clampf((tl - float(w[0])) / (float(w[1]) - float(w[0])), 0.0, 1.0))
	if _take.has("midnight"):
		var k := clampf((tl - float(_take["midnight"])) / 0.12, 0.0, 1.0)
		(_main.get("building_mat") as ShaderMaterial).set_shader_parameter(&"film_dial", 1.0)
		var m := 58.0 + 2.0 * k * (1.0 + 0.12 * sin(k * PI))  # a tick that overshoots a little
		(_main.get("building_mat") as ShaderMaterial).set_shader_parameter(&"clock_hands",
				Vector2(TAU * (11.0 + m / 60.0) / 12.0, TAU * m / 60.0))
	if _take.has("windows"):
		var w: Dictionary = _take["windows"]
		var b := (tl - float(w["from"])) / float(w["beat"])
		var share := float(w["low"])
		if b >= 0.0:
			share = lerpf(float(w["high"]), float(w["low"]), smoothstep(0.35, 1.0, fposmod(b, 1.0)))
		RenderingServer.global_shader_parameter_set(&"night_share", Vector4(share, share * 0.8, 0.9, 0.0))


func _aim(yaw: float, pitch: float) -> Basis:
	return Basis.from_euler(Vector3(deg_to_rad(pitch), deg_to_rad(yaw), 0.0))


## A take's camera value: from its own to "to", or, where "track" has it, off a table of `rate` values a second
## that starts at "from" seconds (an edit's moves, which run at full speed through the cut).
func _key(c: Dictionary, k: String, or_else: float, u: float) -> float:
	var track: Dictionary = c.get("track", {})
	if track.has(k):
		var row: Array = track[k]
		var x := clampf((t - LEAD_IN - float(track["from"])) * float(track["rate"]), 0.0, row.size() - 1.001)
		return lerpf(float(row[int(x)]), float(row[int(x) + 1]), x - floorf(x))
	var a := float(c.get(k, or_else))
	return lerpf(a, float((c.get("to", {}) as Dictionary).get(k, a)), u)
