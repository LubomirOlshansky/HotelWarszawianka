class_name PromoPalmWinter
extends Node3D
## The winter palm reel's extras at Rondo de Gaulle'a (--palm-winter; F 2026-12-12; reel-only branch,
## never merged): a frosted, lit palm, the festive tram (fairy lights and a WARSZAWA sign), a snowman
## and builders by the corner, and a car skidding on the ice. Everything is placed by screen pixel of
## the reel's frame (the camera is fixed), so the picture stays where the framing wants it.

const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")
const Fleet := preload("res://scripts/tram_fleet.gd")
const PALM := Vector2(-213.9, 238.5)
const SNOW := Color("#eef3f8")
const SNOW_SHADE := Color("#d3dde8")
## The skid starts this many seconds after the scene starts (--pw-skid=S moves it).
var skid_t0 := 11.0
var skid_dur := 3.0
var skid_freeze := -1.0

var _eggs: Node
var _life: Object
var _t := 0.0
var _dodge := {}
var _trams: Object
var _frame := 0
var _cam: Camera3D
var _gy := 0.0
var _car: Node3D
var _car_a := Vector3.ZERO
var _car_b := Vector3.ZERO
var _spray: CPUParticles3D
var _lit_mat: StandardMaterial3D


func setup(_flags: Object, trams: Object, _traffic: Object, eggs: Node, life: Object = null) -> void:
	_eggs = eggs
	_life = life
	_trams = trams
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pw-skid="):
			skid_t0 = float(a.trim_prefix("--pw-skid="))
		elif a.begins_with("--pw-freeze="):
			skid_freeze = float(a.trim_prefix("--pw-freeze="))
	_lit_mat = StandardMaterial3D.new()
	_lit_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lit_mat.vertex_color_use_as_albedo = true
	_festive_tram()
	_frosted_palm()


func ground(p: Vector2) -> Vector3:
	return _eggs._on_ground(p)


## The ground point at world (x, z).
func at_w(x: float, z: float) -> Vector3:
	return ground(Vector2(x, z))


## The ground point under screen pixel (sx, sy) of the reel's 1080-wide frame.
func at_px(sx: float, sy: float) -> Vector3:
	var o := _cam.project_ray_origin(Vector2(sx, sy))
	var d := _cam.project_ray_normal(Vector2(sx, sy))
	var q := o + d * ((_gy - o.y) / d.y)
	return Vector3(q.x, ground(Vector2(q.x, q.z)).y, q.z)


func _process(dt: float) -> void:
	_frame += 1
	_t += dt
	if _frame == 3:
		_cam = get_viewport().get_camera_3d()
		_gy = ground(PALM).y
		_scene()
	if _car != null:
		_skid(_t if skid_freeze < 0.0 else skid_freeze)
		_gang_dodge()


# --- meshes --------------------------------------------------------------------------------

func _mi(mesh: Mesh, at: Vector3, yaw := 0.0, lit := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = _lit_mat if lit else Models.material()
	m.position = at
	m.rotation.y = yaw
	add_child(m)
	return m


static func _bulb(st: SurfaceTool, at: Vector3, k: int, s := 0.16) -> void:
	var cols := [Color("#fff0c0"), Color("#ff4a3a"), Color("#fff0c0"), Color("#4ac860"), Color("#fff0c0"), Color("#4a8cff")]
	Props.box(st, at, Vector3(s, s, s), cols[k % cols.size()])


# --- the frosted, lit palm -----------------------------------------------------------------

func _frosted_palm() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bulbs := SurfaceTool.new()
	bulbs.begin(Mesh.PRIMITIVE_TRIANGLES)
	# The same crown as Props.palm(), rebuilt: snow on the fronds' tops, bulbs along them.
	var t := 17.0 / 18.0
	var top := Vector3(0.25 * t * t, 0.3 + 17 * 0.72 + 0.74, -0.1 * t * t)
	var hub := top + Vector3(0, 0.6, 0)
	var rings := [[70.0, 7, 3.9], [40.0, 11, 4.4], [8.0, 12, 4.6], [-28.0, 10, 4.2]]
	var n := 0
	var b := 0
	var lift := Vector3(0, 0.1, 0)
	for ring: Array in rings:
		var count := int(ring[1])
		for k in count:
			var az := TAU * (k + 0.5 * (n % 2)) / count + 0.15 * n
			var el := deg_to_rad(float(ring[0]) + 6.0 * sin(k * 2.3))
			var dir := Vector3(cos(az) * cos(el), sin(el), sin(az) * cos(el))
			var length := float(ring[2])
			var mid := hub + dir * length * 0.55
			var bent := (dir + Vector3(0, -0.45, 0)).normalized()
			var tip := mid + bent * length * 0.45
			if float(ring[0]) > -20.0:
				Props.beam(st, hub + dir * length * 0.12 + lift, mid + lift, 0.7, 0.07, SNOW)
				Props.beam(st, mid + lift, tip + lift, 0.45, 0.07, SNOW_SHADE if k % 2 == 0 else SNOW)
			for j in 4:
				var f := (j + 1) / 5.0
				var p := mid.lerp(tip, f) if f > 0.5 else hub.lerp(mid, f * 2.0)
				_bulb(bulbs, p + Vector3(0, 0.25, 0), b)
				b += 1
		n += 1
	# A spiral of lights up the trunk.
	for i in 46:
		var a := i * 0.62
		var y := 0.9 + i * 0.26
		var lean := Vector3(0.25 * pow(y / 13.0, 2.0), 0, -0.1 * pow(y / 13.0, 2.0))
		_bulb(bulbs, Vector3(cos(a) * 0.62, y, sin(a) * 0.62) + lean, b)
		b += 1
	# Snow on the granite plinth.
	Props.box(st, Vector3(0, 0.33, 0), Vector3(1.35, 0.08, 1.35), SNOW)
	var at := ground(PALM)
	_mi(st.commit(), at, 0.6)
	_mi(bulbs.commit(), at, 0.6, true)


# --- the festive tram ----------------------------------------------------------------------

## The east tram becomes today's yellow one dressed for Christmas: a string of fairy lights along both
## roof edges and in swags between the doors, a ring round the windscreen, and WARSZAWA on its sides.
func _festive_tram() -> void:
	if _trams == null or _trams.trams.size() < 2:
		return
	var tram = _trams.trams[1]
	if not "--pw-nodress" in OS.get_cmdline_user_args():
		_trams._dress(tram, _trams._kind_look(Fleet.Kind.SMILE))
	for k in tram.n_cars:
		var body: Node3D = tram.cars[k]
		var box: AABB = (body.get_child(0) as MeshInstance3D).mesh.get_aabb()
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n := 0
		var hw := box.size.x * 0.5 + 0.03
		var top := box.end.y
		var z0 := box.position.z + 0.3
		var z1 := box.end.z - 0.3
		for side in [-1.0, 1.0]:
			var z := z0
			while z < z1:
				_bulb(st, Vector3(side * hw, top - 0.32, z), n)
				n += 1
				z += 0.42
			var spans := 5
			for sp in spans:
				var za := lerpf(z0, z1, float(sp) / spans)
				var zb := lerpf(z0, z1, float(sp + 1) / spans)
				for j in range(1, 8):
					var u := j / 8.0
					var y := top - 0.5 - 0.55 * sin(u * PI)
					_bulb(st, Vector3(side * (hw + 0.02), y, lerpf(za, zb, u)), n, 0.13)
					n += 1
		var z2 := z0
		while z2 < z1:
			_bulb(st, Vector3(0, top + 0.12, z2), n)
			n += 1
			z2 += 0.5
		if k == 0 or k == tram.n_cars - 1:
			var zf := box.position.z - 0.03 if k == 0 else box.end.z + 0.03
			for j in 16:
				var a := TAU * j / 16.0
				_bulb(st, Vector3(cos(a) * hw * 0.72, top - 1.25 + sin(a) * 0.55, zf), n, 0.13)
				n += 1
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = _lit_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(mi)
		if k < 3:
			for side in [-1.0, 1.0]:
				var panel := SurfaceTool.new()
				panel.begin(Mesh.PRIMITIVE_TRIANGLES)
				Props.box(panel, Vector3(0, 0, 0), Vector3(0.08, 1.0, 6.2), Color("#b01830"))
				Props.box(panel, Vector3(side * 0.035, 0, 0), Vector3(0.02, 0.86, 6.0), Color("#fff4dc"))
				var py := box.position.y + 1.05
				_text(panel, "WARSZAWA", side, 0.055, 0.0, 0.1)
				var pm := MeshInstance3D.new()
				pm.mesh = panel.commit()
				pm.material_override = Models.material()
				pm.position = Vector3(side * (hw + 0.02), py, 0.0)
				body.add_child(pm)


const GLYPHS := {
	"W": ["10001", "10001", "10001", "10101", "10101", "11011", "10001"],
	"A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
	"R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
	"S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
	"Z": ["11111", "00001", "00010", "00100", "01000", "10000", "11111"],
}


## `text` in pixel blocks (size `px` m) on the tram's side `side`, centred on z = 0, centre height `y`,
## reading towards the tram's nose (-Z) on its right side and towards its tail on its left.
func _text(st: SurfaceTool, text: String, side: float, x: float, y: float, px: float) -> void:
	var step := 6.0 * px
	var total := step * text.length() - px
	var dir := -side  # the reading direction along Z seen from outside
	for i in text.length():
		var g: Array = GLYPHS[text[i]]
		for r in 7:
			for c in 5:
				if g[r][c] == "1":
					var along := -total * 0.5 + i * step + c * px
					Props.box(st, Vector3(side * x, y + (3 - r) * px, dir * along), Vector3(0.03, px * 0.95, px * 0.95), Color("#b01830"))


# --- the scene: snowmen, builders, the skidding car -------------------------------------------

func _scene() -> void:
	_snow_corner()
	_skid_car()


func _ball(st: SurfaceTool, c: Vector3, r: float, col: Color) -> void:
	var d := r * 2.0
	for q in [0.0, PI * 0.25]:
		Props.obox(st, c, Basis(Vector3.UP, q), Vector3(d * 0.86, d, d * 0.86), col)
		Props.obox(st, c, Basis(Vector3.UP, q) * Basis(Vector3.RIGHT, PI * 0.25), Vector3(d * 0.86, d * 0.86, d * 0.9), col.darkened(0.03))


func _snowman(st: SurfaceTool, at: Vector3, k: float, yaw: float, finished := true) -> void:
	var b := Basis(Vector3.UP, yaw)
	_ball(st, at + Vector3(0, 0.55 * k, 0), 0.55 * k, SNOW)
	_ball(st, at + Vector3(0, 1.4 * k, 0), 0.42 * k, SNOW)
	if not finished:
		_ball(st, at + b * Vector3(0.9 * k, 0.3 * k, 0.5 * k), 0.3 * k, SNOW)
		return
	var head := at + Vector3(0, 2.0 * k, 0)
	_ball(st, head, 0.3 * k, SNOW)
	Props.obox(st, head + b * Vector3(0, 0.3 * k, 0), b, Vector3(0.7 * k, 0.07 * k, 0.7 * k), Color("#1c1c20"))
	Props.obox(st, head + b * Vector3(0, 0.5 * k, 0), b, Vector3(0.42 * k, 0.4 * k, 0.42 * k), Color("#1c1c20"))
	Props.obox(st, head + b * Vector3(0, 0.03 * k, 0.36 * k), b, Vector3(0.09 * k, 0.09 * k, 0.34 * k), Color("#ee7a22"))
	for e in [-1.0, 1.0]:
		Props.obox(st, head + b * Vector3(e * 0.13 * k, 0.1 * k, 0.28 * k), b, Vector3(0.06 * k, 0.06 * k, 0.05 * k), Color("#16161a"))
		Props.beam(st, at + Vector3(0, 1.45 * k, 0) + b * Vector3(e * 0.38 * k, 0, 0), at + Vector3(0, 1.75 * k, 0) + b * Vector3(e * 1.05 * k, 0, 0.05 * k), 0.06 * k, 0.06 * k, Color("#6b4a2a"))
	Props.obox(st, at + Vector3(0, 1.72 * k, 0), b, Vector3(0.78 * k, 0.12 * k, 0.78 * k), Color("#c8262b"))
	for j in 3:
		Props.obox(st, at + b * Vector3(0, (1.2 - 0.25 * j) * k, 0.4 * k), b, Vector3(0.07 * k, 0.07 * k, 0.05 * k), Color("#16161a"))


func _person(st: SurfaceTool, at: Vector3, yaw: float, coat: Color, hat: Color, s := 1.0, pose := 0) -> void:
	var b := Basis(Vector3.UP, yaw)
	var lean := 0.0
	if pose == 1:
		lean = 0.45
	if pose == 2:
		lean = 0.15
	var hip := Vector3(0, 0.82 * s, 0)
	for side in [-1.0, 1.0]:
		Props.obox(st, at + b * Vector3(side * 0.11 * s, 0.4 * s, 0.0), b, Vector3(0.17, 0.82, 0.2) * s, Color("#2b3140"))
	var tb := b * Basis(Vector3.RIGHT, lean)
	var chest := at + hip + b * Vector3(0, 0.3 * s * cos(lean), 0.3 * s * sin(lean))
	Props.obox(st, chest, tb, Vector3(0.46, 0.62, 0.28) * s, coat)
	var neck := at + hip + b * Vector3(0, 0.68 * s * cos(lean), 0.68 * s * sin(lean))
	Props.obox(st, neck + tb * Vector3(0, 0.15 * s, 0), tb, Vector3(0.26, 0.26, 0.26) * s, Color("#e2b48c"))
	Props.obox(st, neck + tb * Vector3(0, 0.3 * s, 0), tb, Vector3(0.3, 0.14, 0.3) * s, hat)
	var sh := at + hip + b * Vector3(0, 0.52 * s * cos(lean), 0.52 * s * sin(lean))
	for side in [-1.0, 1.0]:
		var hand := sh + b * Vector3(side * 0.22 * s, -0.2 * s, 0.1 * s)
		if pose == 1:
			hand = sh + b * Vector3(side * 0.2 * s, -0.15 * s, 0.6 * s)
		elif pose == 2:
			hand = sh + b * Vector3(side * 0.22 * s, 0.3 * s, 0.25 * s)
		Props.beam(st, sh + b * Vector3(side * 0.26 * s, 0, 0), hand, 0.13 * s, 0.13 * s, coat.darkened(0.1))


func _snow_corner() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_snowman(st, at_w(-163.0, 252.2), 1.5, 0.4)
	_snowman(st, at_w(-160.4, 250.4), 1.0, -0.3)
	_snowman(st, at_w(-166.4, 250.0), 0.95, 0.9, false)
	_person(st, at_w(-164.6, 250.4), 0.5, Color("#c8262b"), Color("#f2f2f2"), 1.0, 2)
	_person(st, at_w(-161.6, 252.8), -2.4, Color("#2f6fb0"), Color("#e8c020"), 0.62, 0)
	_person(st, at_w(-167.6, 252.6), 1.6, Color("#3a8a4a"), Color("#c8262b"), 1.0, 1)
	_person(st, at_w(-158.6, 252.2), -1.0, Color("#e8a020"), Color("#2b3140"), 0.7, 0)
	_ball(st, at_w(-166.4, 253.0) + Vector3(0, 0.45, 0), 0.45, SNOW)
	_mi(st.commit(), Vector3.ZERO)


func _skid_car() -> void:
	var m := Models.player_meshes(Models.fin(Color("#d8452c"), Models.HERO, 0.0),
			Models.fin(Color("#f2f2f2"), Models.HERO, 0.0), "player", false)
	_car = Node3D.new()
	add_child(_car)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.45
	var mi := MeshInstance3D.new()
	mi.mesh = m[0]
	mi.material_override = mat
	_car.add_child(mi)
	_setup_path()
	_spray = CPUParticles3D.new()
	_spray.amount = 60
	_spray.lifetime = 0.9
	_spray.emitting = false
	_spray.direction = Vector3(0, 1, 0)
	_spray.spread = 60.0
	_spray.initial_velocity_min = 1.0
	_spray.initial_velocity_max = 3.5
	_spray.gravity = Vector3(0, -6, 0)
	var bm := BoxMesh.new()
	bm.size = Vector3(0.14, 0.14, 0.14)
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.albedo_color = Color.WHITE
	bm.material = pm
	_spray.mesh = bm
	_car.add_child(_spray)
	_spray.position = Vector3(0, 0.3, 0.8)


## The car slides sideways on the ice and softly taps the kerb: heading along A to B, the tail
## swings round to ~70 degrees, the speed drains, a small rock when the kerb stops it.
func _skid(t: float) -> void:
	var u := clampf((t - skid_t0) / skid_dur, 0.0, 1.0)
	var along := 1.0 - pow(1.0 - u, 2.2)
	var near := lerpf(4.6, 1.9, smoothstep(0.25, 0.92, u))
	var pos2 := _p0 + _tw * (_run * along) + _kn * near
	if u > 0.9:
		var w := u - 0.9
		pos2 += _kn * 0.35 * maxf(sin(w * 40.0), 0.0) * exp(-30.0 * w)  # the kerb nudges it back
	var pos := Vector3(pos2.x, ground(pos2).y, pos2.y)
	var slip := deg_to_rad(72.0) * (1.0 - exp(-5.0 * u)) * (1.0 + 0.08 * sin(u * 9.0))
	var heading := atan2(-_tw.x, -_tw.y)
	_car.position = pos
	_car.rotation = Vector3(0, heading + slip, 0)
	if u > 0.9:
		_car.rotation.z = 0.06 * exp(-20.0 * (u - 0.9)) * sin((u - 0.9) * 90.0)
	_spray.emitting = u > 0.02 and u < 0.93
	_car_u = u


## Where the car is on the road: it comes west along the island's south kerb and slides in at its
## curved end (the bed outline, eggs.gd PALM_BEDS), the kerb's outward normal `_kn`.
func _setup_path() -> void:
	var k := Vector2(-223.4, 235.1)
	_kn = Vector2(-0.35, -0.94)
	_tw = Vector2(-0.94, 0.35)
	_run = 18.0
	_p0 = k - _tw * _run + _kn * 0.0
	_car_a = Vector3(_p0.x, 0, _p0.y)


var _kn := Vector2.ZERO
var _tw := Vector2.ZERO
var _run := 18.0
var _p0 := Vector2.ZERO
var _car_u := 0.0
var _gang_base := {}


## The scoot gang brakes and swerves away while the car slides by.
func _gang_dodge() -> void:
	if _life == null:
		for n in get_parent().get_children():
			var sc: Script = n.get_script()
			if sc != null and sc.resource_path.ends_with("city_life.gd"):
				_life = n
		if _life == null:
			return
	var here := Vector2(_car.position.x, _car.position.z)
	for m: Object in _life._mob:
		if m.kind != "scoot":
			continue
		var id: int = m.get_instance_id()
		if not _gang_base.has(id):
			_gang_base[id] = [m.v, m.off]
		var mp: Vector2 = m.p2
		var d: float = mp.distance_to(here)
		var base: Array = _gang_base[id]
		if d < 20.0 and _car_u > 0.0 and _car_u < 1.0:
			m.v = lerpf(m.v, 0.4, 0.2)
			m.want_off = float(base[1]) + _away
		else:
			m.v = lerpf(m.v, float(base[0]), 0.05)
			m.want_off = float(base[1])
	if _frame % 30 == 0:
		for m: Object in _life._mob:
			if m.kind == "scoot":
				print("PWGANG t=%.1f at %s v=%.1f off=%.2f car=%s" % [_t, m.p2, m.v, m.off, here])
				break


var _away := 1.2
