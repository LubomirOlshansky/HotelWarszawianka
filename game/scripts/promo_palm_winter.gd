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
var skid_t0 := 9.6
var skid_dur := 3.4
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


func setup(_flags: Object, trams: Object, traffic: Object, eggs: Node, life: Object = null) -> void:
	_traffic = traffic
	_eggs = eggs
	_life = life
	_trams = trams
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pw-skid="):
			skid_t0 = float(a.trim_prefix("--pw-skid="))
		elif a == "--pw-log":
			_car_log = true
		elif a.begins_with("--pw-freeze="):
			skid_freeze = float(a.trim_prefix("--pw-freeze="))
	_lit_mat = StandardMaterial3D.new()
	_lit_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lit_mat.vertex_color_use_as_albedo = true
	_festive_tram()
	_frosted_palm()
	get_tree().create_timer(_tram_t0, false).timeout.connect(_place_tram)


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
	_run_step()
	_taxis_winter()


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

## F's photos of the real 2026 Christmas tram (a Pesa Swing): coral-red body, a blue band along the
## bottom with a white wave, WARSZAWA in big white letters across the first two cars, small gold and
## white stars and trees on the doors, a light curtain (flat dots) along the upper edge. The yellow
## newest-tram mesh is repainted red and the livery is flat decals flush with the body.
const VIS_SIDE := 1.0
var _tram_t0 := 5.4

func _place_tram() -> void:
	var tram = _trams.trams[1]
	var west := Vector2(-0.937, 0.349)
	var ok: bool = _trams.place_near(tram, Vector2(-214.0, 250.0), -11.0 * 4.8, west, 11.0)
	print("PWTRAM placed west-bound: ", ok)


func _festive_tram() -> void:
	if _trams == null or _trams.trams.size() < 2:
		return
	dress_festive(_trams, _trams.trams[1], _lit_mat)


## Puts the Christmas livery on `tram` (any tram of `trams`): the newest-tram look repainted red, the
## decals flush with the body, the light curtain in `lit_mat` (an unshaded vertex-colour material).
static func dress_festive(trams: Object, tram: Object, lit_mat: Material) -> void:
	trams._dress(tram, trams._kind_look(Fleet.Kind.SMILE))
	for k in tram.n_cars:
		var body: Node3D = tram.cars[k]
		var mi0 := body.get_child(0) as MeshInstance3D
		mi0.mesh = _repaint(mi0.mesh)
		var box: AABB = mi0.mesh.get_aabb()
		var hw := box.size.x * 0.5 + 0.012
		var top := _wall_top(mi0.mesh, hw)
		var y0 := box.position.y
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var gl := SurfaceTool.new()
		gl.begin(Mesh.PRIMITIVE_TRIANGLES)
		var z0 := box.position.z + 0.5
		var z1 := box.end.z - 0.5
		var len := z1 - z0
		for side in [-1.0, 1.0]:
			var x: float = side * hw
			# Thick blue band, black skirt under it.
			Props.box(st, Vector3(x, y0 + 0.36, (z0 + z1) * 0.5), Vector3(0.02, 0.46, len), Color("#15171b"))
			Props.box(st, Vector3(x, y0 + 0.94, (z0 + z1) * 0.5), Vector3(0.02, 0.7, len), Color("#1f4fc4"))
			# The white wave over the band's top edge.
			var zz := z0
			while zz < z1:
				Props.box(st, Vector3(x, y0 + 1.34 + 0.09 * sin(zz * 0.8), zz), Vector3(0.024, 0.09, 0.34), Color("#f4f6f8"))
				zz += 0.3
			# Huge letters across cars 0 and 1 (tall: from the band to mid-window); decals elsewhere.
			var first_car_for_wars := 1 if side == VIS_SIDE else 0
			if k <= 1:
				var word := "WARS" if k == first_car_for_wars else "ZAWA"
				_text(st, word, side, hw + 0.012, 0.0, 0.3, y0 + 0.8 + 3.5 * 0.3, 0.1, k)
			var ndec := 3
			for j in ndec:
				var zc := lerpf(z0 + 1.0, z1 - 1.0, (j + 0.5) / float(ndec))
				_star(st, Vector3(x, top - 1.05 - 0.2 * (j % 2), zc), side, 0.14, Color("#f1d36b") if j % 2 == 0 else Color("#ffffff"))
				if k >= 2:
					_tree(st, Vector3(x, y0 + 1.9, zc + 0.9 * side), side, Color("#e8c050"))
			# The light curtain: a dense flat band of blue-white sparkle dots along the upper edge.
			var zl := z0 - 0.4
			while zl < z1 + 0.4:
				for r in 5:
					var h := int(zl * 7.0) * 31 + r * 17
					if h % 5 == 0:
						continue
					var yy := top - 0.12 - r * 0.17 - (0.06 if h % 3 == 0 else 0.0)
					var c := Color("#f2f8ff") if h % 4 != 0 else Color("#7fb0ff")
					Props.box(gl, Vector3(x, yy, zl), Vector3(0.03, 0.1, 0.1), c)
				zl += 0.2
		# Front: a blue star on top of the cab, the orange destination board.
		if k == 0:
			var zf := box.position.z - 0.02
			Props.box(st, Vector3(0, top - 0.55, zf), Vector3(1.5, 0.3, 0.03), Color("#14161a"))
			Props.box(gl, Vector3(0, top - 0.55, zf - 0.02), Vector3(1.3, 0.2, 0.03), Color("#ff9a18"))
			_star_front(gl, Vector3(0, top - 1.35, zf - 0.02), 0.2, Color("#4a8cff"))
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = Models.material()
		body.add_child(mi)
		var mg := MeshInstance3D.new()
		mg.mesh = gl.commit()
		mg.material_override = lit_mat
		mg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(mg)


## The yellow of the newest tram's mesh made coral red, its grey roof whitish.
static func _repaint(m: Mesh) -> ArrayMesh:
	var out := ArrayMesh.new()
	for sf in m.get_surface_count():
		var arr := m.surface_get_arrays(sf)
		var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]
		for i in cols.size():
			var c := cols[i]
			if c.s > 0.55 and c.h > 0.08 and c.h < 0.17:
				cols[i] = Color("#ff5b57") * (c.v / 0.95)
			elif c.b > c.r * 1.15 and c.b > c.g and c.v < 0.45 and c.v > 0.12:
				cols[i] = Color("#2f6bff") if c.v > 0.28 else Color("#2552d6")  # the windows glow blue
			elif c.s < 0.12 and c.v > 0.45 and c.v < 0.7:
				cols[i] = Color("#d6dadd")
		arr[Mesh.ARRAY_COLOR] = cols
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out


static func _wall_top(m: Mesh, hw: float) -> float:
	var top := 0.0
	for sf in m.get_surface_count():
		var v: PackedVector3Array = m.surface_get_arrays(sf)[Mesh.ARRAY_VERTEX]
		for p in v:
			if absf(p.x) > hw - 0.05 and p.y > top:
				top = p.y
	return top


static func _star(st: SurfaceTool, at: Vector3, side: float, r: float, col: Color) -> void:
	for d in [Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(0, -1, 0), Vector3(0, 0, -1), Vector3.ZERO]:
		Props.box(st, at + Vector3(0, d.y * r, d.z * r), Vector3(0.026, r * 0.9, r * 0.9), col)


static func _star_front(st: SurfaceTool, at: Vector3, r: float, col: Color) -> void:
	for d in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, -1, 0), Vector3.ZERO]:
		Props.box(st, at + Vector3(d.x * r, d.y * r, 0), Vector3(r * 0.9, r * 0.9, 0.03), col)


static func _tree(st: SurfaceTool, at: Vector3, side: float, col: Color) -> void:
	for j in 3:
		Props.box(st, at + Vector3(0, 0.34 - j * 0.2, 0), Vector3(0.026, 0.18, 0.2 + j * 0.2), col)
	Props.box(st, at + Vector3(0, -0.4, 0), Vector3(0.026, 0.14, 0.08), Color("#8a5a2a"))


const GLYPHS := {
	"W": ["10001", "10001", "10001", "10101", "10101", "11011", "10001"],
	"A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
	"R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
	"S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
	"Z": ["11111", "00001", "00010", "00100", "01000", "10000", "11111"],
}


## `text` in pixel blocks (size `px` m) on the tram's side `side`, centred on z = 0, centre height `y`,
## reading towards the tram's nose (-Z) on its right side and towards its tail on its left.
static func _text(st: SurfaceTool, text: String, side: float, x: float, _unused: float, px: float, y: float, _w: float, car: int) -> void:
	var step := 6.0 * px
	var total := step * text.length() - px
	var dir := -side
	for i in text.length():
		var g: Array = GLYPHS[text[i]]
		var wave := 0.14 * sin(i * 1.1 + car * 2.0)
		for r in 7:
			for c in 5:
				if g[r][c] == "1":
					var along := -total * 0.5 + i * step + c * px
					Props.box(st, Vector3(side * x, y + wave + (3 - r) * px, dir * along), Vector3(0.026, px * 0.97, px * 0.97), Color("#ffffff"))


# --- the scene: snowmen, builders, the skidding car -------------------------------------------

func _scene() -> void:
	_hide_summer(get_tree().root)
	_dads()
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
	for bp: Vector3 in [at_w(-164.6, 250.4), at_w(-161.6, 252.8), at_w(-167.6, 252.6), at_w(-158.6, 252.2)]:
		_breath(self, bp + Vector3(0, 1.6, 0))
	_ball(st, at_w(-166.4, 253.0) + Vector3(0, 0.45, 0), 0.45, SNOW)
	_mi(st.commit(), Vector3.ZERO)


func _skid_car() -> void:
	var m := Models.player_meshes(Models.fin(Color("#f2e6c4"), Models.HERO, 0.0),
			Models.fin(Color("#b5382f"), Models.HERO, 0.0), "player_kadilak", false)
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
	var dist := _p0.distance_to(_p1)
	# The slide's exponent makes its first speed equal the drive's, so nothing jumps or stops; its
	# first tangent is the drive's (a Bezier curve), so the nose doesn't snap either.
	var ease_p := DRIVE_V * skid_dur / dist
	var bend := _p0 + _in_dir * dist * 0.5
	var pos2: Vector2
	var tan := _in_dir
	if t < skid_t0:
		# Driving in from the first frame, back along the route's points.
		var back := DRIVE_V * (skid_t0 - t)
		var k := _route_in.size() - 1
		while k > 1 and back > _route_in[k].distance_to(_route_in[k - 1]):
			back -= _route_in[k].distance_to(_route_in[k - 1])
			k -= 1
		tan = (_route_in[k] - _route_in[k - 1]).normalized()
		pos2 = _route_in[k] - tan * back
	else:
		var w0 := 1.0 - pow(1.0 - u, ease_p)
		pos2 = _p0.lerp(bend, w0).lerp(bend.lerp(_p1, w0), w0)
		tan = (bend - _p0).lerp(_p1 - bend, w0).normalized()
	if u > 0.9:
		var w := u - 0.9
		pos2 += _kn * 0.35 * maxf(sin(w * 40.0), 0.0) * exp(-30.0 * w)  # the kerb nudges it back
	var pos := Vector3(pos2.x, ground(pos2).y, pos2.y)
	# Grip goes: two quick fishtails (the steering fighting it), then the rear swings right round.
	var wag := deg_to_rad(16.0) * sin(u * 34.0) * smoothstep(0.0, 0.05, u) * (1.0 - smoothstep(0.12, 0.3, u))
	var swing := deg_to_rad(96.0) * smoothstep(0.12, 0.62, u) - deg_to_rad(8.0) * smoothstep(0.7, 1.0, u)
	var heading := atan2(-tan.x, -tan.y)
	_car.position = pos
	_car.rotation = Vector3(0, heading + (wag + swing) * _slip_sign, 0)
	if u > 0.9:
		_car.rotation.z = 0.06 * exp(-20.0 * (u - 0.9)) * sin((u - 0.9) * 90.0)
	_spray.emitting = u > 0.02 and u < 0.93
	_car_u = u
	if _car_log and _frame % 6 == 0:
		var v := pos2.distance_to(_last2) / maxf(_t - _last_t, 0.001) if _last_t > 0.0 else 0.0
		print("PWCAR t=%.2f u=%.2f pos=(%.2f, %.2f) v=%.1f yaw=%.0f px=%s" % [t, u, pos2.x, pos2.y, v,
				rad_to_deg(_car.rotation.y), str(_cam.unproject_position(pos).round()) if _cam != null else "?"])
		_last2 = pos2
		_last_t = _t


## The car drives in from the frame's right on the south carriageway, loses grip and slides into the
## palm island's kerb (the bed outline, eggs.gd PALM_BEDS; its outward normal `_kn`). The route's
## points are screen points of the hero frame, so the whole drive is where the camera sees it.
func _setup_path() -> void:
	_route_in = PackedVector2Array()
	for q: Vector2 in [Vector2(1250, 1350), Vector2(960, 1430), Vector2(720, 1497)]:
		var w := at_px(q.x, q.y)
		_route_in.append(Vector2(w.x, w.z))
	_p0 = _route_in[_route_in.size() - 1]
	_in_dir = (_p0 - _route_in[_route_in.size() - 2]).normalized()
	_p1 = Vector2(-214.5, 231.2)
	_tw = (_p1 - _p0).normalized()
	_kn = Vector2(0.0, -1.0)
	_car_a = Vector3(_p0.x, 0, _p0.y)
	print("PWPATH ", _route_in, " p1=", _p1)


var _route_in := PackedVector2Array()
var _in_dir := Vector2.ZERO
const DRIVE_V := 13.0
var _p1 := Vector2.ZERO
var _car_log := false
var _last2 := Vector2.ZERO
var _last_t := 0.0
var _slip_sign := 1.0
var _kn := Vector2.ZERO
var _tw := Vector2.ZERO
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


# --- winter edits to the city ------------------------------------------------------------------

## The summer terrace's loungers, the lawn's deckchairs and the parked taxis are gone; the palm island's
## flowers (violet, gold, green) turn to dry straw and snow.
func _hide_summer(n: Node) -> void:
	var nm := String(n.name)
	if nm in ["Lezaks", "LawnChairs", "InnerRoadTaxis"]:
		(n as Node3D).visible = false
	elif nm == "PalmGarden":
		var mi := n as MeshInstance3D
		mi.mesh = _dry(mi.mesh)
	for c in n.get_children():
		_hide_summer(c)


func _dry(m: Mesh) -> ArrayMesh:
	var out := ArrayMesh.new()
	for sf in m.get_surface_count():
		var arr := m.surface_get_arrays(sf)
		var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]
		for i in cols.size():
			var c := cols[i]
			if c.b > c.g * 1.05 and c.b > c.r * 0.9:
				cols[i] = Color("#a99f86")      # violet: dry stalks
			elif c.r > c.g * 0.9 and c.g > c.b * 1.2:
				cols[i] = Color("#c9bf9b")      # gold: straw
			else:
				cols[i] = Color("#cfd8de").lerp(Color("#7d8a72"), 0.25)  # green under frost
		arr[Mesh.ARRAY_COLOR] = cols
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out


# --- two dads running with sleds -----------------------------------------------------------------

var _traffic: Object
var _runners: Array = []


func _dads() -> void:
	# Screen points of the hero frame: from the pavement by the upper-left entrance down the left
	# plaza, never on a carriageway; both inside the middle 80 % of the width.
	_dad(Color("#2f5fa8"), Color("#e8c020"), Color("#d8353c"), _route([Vector2(170, 400), Vector2(130, 520), Vector2(128, 690), Vector2(190, 790), Vector2(330, 870)]), 5.6, 3.7)
	_dad(Color("#2a8a56"), Color("#c8262b"), Color("#f08a24"), _route([Vector2(300, 450), Vector2(215, 470), Vector2(135, 545), Vector2(135, 680), Vector2(200, 780), Vector2(330, 850)]), 7.4, 3.7)


func _route(px: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in px:
		var w := at_px(q.x, q.y)
		out.append(Vector2(w.x, w.z))
	print("PWROUTE ", out)
	return out


func _limb(parent: Node3D, at: Vector3, size: Vector3, col: Color) -> MeshInstance3D:
	var piv := Node3D.new()
	piv.position = at
	parent.add_child(piv)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Props.box(st, Vector3(0, -size.y * 0.5, 0), size, col)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = Models.material()
	piv.add_child(mi)
	return piv as MeshInstance3D if false else mi


func _dad(coat: Color, hat: Color, kid_coat: Color, route: PackedVector2Array, t0: float, v: float) -> void:
	var root := Node3D.new()
	add_child(root)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Torso, head, beanie (forward is +Z).
	var tb := Basis(Vector3.RIGHT, 0.25)
	Props.obox(st, Vector3(0, 1.25, 0.1), tb, Vector3(0.5, 0.66, 0.3), coat)
	Props.obox(st, Vector3(0, 1.8, 0.2), tb, Vector3(0.27, 0.27, 0.27), Color("#e2b48c"))
	Props.obox(st, Vector3(0, 1.97, 0.2), tb, Vector3(0.31, 0.15, 0.31), hat)
	# The sled behind him: wood, runners, a kid in a coat and a beanie.
	var sl := Vector3(0, 0.0, -3.4)
	Props.box(st, sl + Vector3(0, 0.22, 0), Vector3(0.6, 0.07, 1.2), Color("#8a5a2a"))
	for r in [-0.25, 0.25]:
		Props.box(st, sl + Vector3(r, 0.09, 0), Vector3(0.06, 0.1, 1.3), Color("#3a3a40"))
	Props.box(st, sl + Vector3(0, 0.55, -0.05), Vector3(0.36, 0.5, 0.26), kid_coat)
	Props.box(st, sl + Vector3(0, 0.95, 0.0), Vector3(0.24, 0.24, 0.24), Color("#e2b48c"))
	Props.box(st, sl + Vector3(0, 1.1, 0.0), Vector3(0.27, 0.12, 0.27), hat)
	for sd in [-1.0, 1.0]:
		Props.beam(st, sl + Vector3(sd * 0.22, 0.6, 0.0), sl + Vector3(sd * 0.32, 0.95, 0.12), 0.1, 0.1, kid_coat.darkened(0.1))
	# The rope from his hands to the sled's front.
	Props.beam(st, Vector3(0.0, 1.0, 0.3), sl + Vector3(0, 0.28, 0.6), 0.03, 0.03, Color("#b8452c"))
	var body := MeshInstance3D.new()
	body.mesh = st.commit()
	body.material_override = Models.material()
	root.add_child(body)
	var legs: Array[Node3D] = []
	var arms: Array[Node3D] = []
	for side in [-1.0, 1.0]:
		var lp := Node3D.new()
		lp.position = Vector3(side * 0.13, 0.9, 0.0)
		root.add_child(lp)
		var lst := SurfaceTool.new()
		lst.begin(Mesh.PRIMITIVE_TRIANGLES)
		Props.box(lst, Vector3(0, -0.45, 0), Vector3(0.18, 0.9, 0.22), Color("#2b3140"))
		var lm := MeshInstance3D.new()
		lm.mesh = lst.commit()
		lm.material_override = Models.material()
		lp.add_child(lm)
		legs.append(lp)
		var ap := Node3D.new()
		ap.position = Vector3(side * 0.34, 1.5, 0.15)
		root.add_child(ap)
		var ast := SurfaceTool.new()
		ast.begin(Mesh.PRIMITIVE_TRIANGLES)
		Props.box(ast, Vector3(0, -0.3, 0), Vector3(0.13, 0.6, 0.15), coat.darkened(0.1))
		var am := MeshInstance3D.new()
		am.mesh = ast.commit()
		am.material_override = Models.material()
		ap.add_child(am)
		arms.append(ap)
	_breath(root, Vector3(0, 1.75, 0.45))
	root.visible = false
	_runners.append({"root": root, "legs": legs, "arms": arms, "route": route, "t0": t0, "v": v})


func _run_step() -> void:
	for r: Dictionary in _runners:
		var route: PackedVector2Array = r["route"]
		var left: float = (_t - float(r["t0"])) * float(r["v"])
		var root := r["root"] as Node3D
		var k := 0
		while k < route.size() - 2 and left > route[k].distance_to(route[k + 1]):
			left -= route[k].distance_to(route[k + 1])
			k += 1
		var seg := route[k].distance_to(route[k + 1])
		root.visible = left >= 0.0 and left <= seg
		if not root.visible:
			continue
		var p2 := route[k].lerp(route[k + 1], left / seg)
		var dir := route[k + 1] - route[k]
		var gy := ground(p2).y
		var ph: float = _t * 9.0
		root.position = Vector3(p2.x, gy + 0.06 * absf(sin(ph)), p2.y)
		root.rotation.y = atan2(dir.x, dir.y)
		var legs: Array = r["legs"]
		var arms: Array = r["arms"]
		for i in 2:
			var sg := 1.0 if i == 0 else -1.0
			(legs[i] as Node3D).rotation.x = sg * 0.85 * sin(ph)
			(arms[i] as Node3D).rotation.x = -0.9 + sg * 0.15 * sin(ph)


# --- winter taxis ------------------------------------------------------------------------------------

const TAXI_WINTER := ["#2b2f3a", "#7a1f2b", "#2f5b46", "#c9ced4", "#1f3f6e", "#5a4632"]


## The city's white taxis repainted (graphite, burgundy, green, silver, navy, brown) as they spawn;
## the roof sign stays so they still read as taxis. Traffic's kind 1 is TAXI.
func _taxis_winter() -> void:
	if _traffic == null or _frame % 6 != 0:
		return
	for d: Object in _traffic._active:
		if d.kind == 1 and not d.ghost:
			d.paint = Color(TAXI_WINTER[d.get_instance_id() % TAXI_WINTER.size()])


# --- breath ----------------------------------------------------------------------------------------

## A small slow puff of cold breath at `at` (world), parented to `parent` (local `at` when given).
func _breath(parent: Node3D, at: Vector3) -> void:
	var pf := CPUParticles3D.new()
	pf.amount = 6
	pf.lifetime = 1.4
	pf.direction = Vector3(0, 0.3, 1)
	pf.spread = 25.0
	pf.initial_velocity_min = 0.15
	pf.initial_velocity_max = 0.35
	pf.gravity = Vector3(0, 0.2, 0)
	pf.local_coords = false
	var bm := BoxMesh.new()
	bm.size = Vector3(0.22, 0.2, 0.22)
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.albedo_color = Color(1, 1, 1, 0.8)
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.material = pm
	pf.mesh = bm
	pf.scale_amount_min = 0.5
	pf.scale_amount_max = 1.3
	parent.add_child(pf)
	pf.position = at
