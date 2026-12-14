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
## The camera size the scene's screen points were written for.
const REF_SIZE := 96.0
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
	# The pixels are those of the frame the scene was staged in (--size=REF_SIZE); at another size the
	# same ground points sit nearer to or further from the middle (orthographic camera).
	var mid := Vector2(540, 960)
	var px := mid + (Vector2(sx, sy) - mid) * (REF_SIZE / _cam.size)
	var o := _cam.project_ray_origin(px)
	var d := _cam.project_ray_normal(px)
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
		_traffic_step(_t)
		_rider_step(_t)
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

## v8: 1.2 s later than v7, so the tram head is further back when the clip starts and the rider
## has a tram to wait for.
var _tram_t0 := 6.6

func _place_tram() -> void:
	var tram = _trams.trams[1]
	var west := Vector2(-0.937, 0.349)
	var ok: bool = _trams.place_near(tram, Vector2(-214.0, 250.0), -11.0 * 4.8, west, 11.0)
	print("PWTRAM placed west-bound: ", ok)


func _festive_tram() -> void:
	if _trams == null or _trams.trams.size() < 2:
		return
	dress_festive(_trams, _trams.trams[1], _lit_mat)


## Keep the fleet rig, its turned rear cab and the two existing reel materials. The
## light mesh inherits the car mesh's rotation and any shortening at the map edge.
static func dress_festive(trams: Object, tram: Object, lit_mat: Material) -> void:
	trams._dress(tram, trams._kind_look(Fleet.Kind.SMILE))
	for k in tram.n_cars:
		var car := tram.cars[k].get_child(0) as MeshInstance3D
		var wrap := ChristmasCar.new()
		wrap.build(k)
		car.mesh = wrap.body.mesh()
		var lights := MeshInstance3D.new()
		lights.mesh = wrap.lit.mesh()
		lights.material_override = lit_mat
		lights.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		car.add_child(lights)


## The two ends are alike in local space, nose towards -Z. Distribute the five
## window groups over the three SMILE pivots (11.2 m apart). The visible folds
## are closer to the cabs than the rig's joints, leaving room for the long bays.
class ChristmasCar:
	const RED := Color("#e1282c")
	const BLUE := Color("#2445ae")
	const BLACK := Color("#10121a")
	const GOLD := Color("#ffca53")
	const WHITE := Color("#fffefa")
	const END := 3.18
	const MIDDLE := 7.54  # 11.2 - END - 0.48 m of pleats
	const SILL := 1.35
	const HEADER := 2.46
	var body := Models.Shape.new()
	var lit := Models.Shape.new()
	var rng := RandomNumberGenerator.new()

	## A little reflected light keeps the wrap legible at night. The actor shader
	## treats its colours as sRGB, while the unshaded light material takes linear RGB.
	func paint(c: Color) -> Array:
		if c.v < 0.3:
			return Models.fin(c)
		return Models.fin(c, Models.HERO, 0.45 if c == RED else 0.62)

	func build(part: int) -> void:
		rng.seed = 3227 + part
		if part == 1:
			shell(-MIDDLE, -2.07)
			shell(-1.61, 1.61)
			shell(2.07, MIDDLE)
			for direction: float in [-1.0, 1.0]:
				folds(direction * 1.84, 0.46)
			pantograph()
		else:
			shell(-3.55, END)
			folds(END + 0.24, 0.48)
			cab(part == 2)
			# Keep the SMILE air conditioner low behind the curved edge.
			body.box(Vector3(0, 3.475, 0.6), Vector3(1.28, 0.11, 2.22), Models.fin(Color("#615e64")))
			for i in 9:
				body.box(Vector3(0, 3.54, i * 0.12), Vector3(1.07, 0.025, 0.065), Models.fin(Color("#393942")))
		body.box(Vector3(0, 0.19, 0), Vector3(2.05, 0.33, 2.7), Models.fin(BLACK))
		for side: float in [-1.0, 1.0]:
			# On each wall, local X reads left to right, Y is height, Z is
			# the distance off the paint. The back cab turns with its parent.
			plane(Transform3D(Basis(Vector3.UP, side * PI / 2), Vector3(side * 1.2, 0, 0)))
			if part == 1:
				section(1, -MIDDLE, -2.07, side)
				section(2, -1.61, 1.61, side)
				section(3, 2.07, MIDDLE, side)
			else:
				section(0 if part == 0 else 4, -3.55, END, side)
				cab_side(side)

	func plane(t: Transform3D) -> void:
		body.xform = t
		lit.xform = t

	## Shallow, rolled roof shoulders over a tall red fascia.
	func shell(a: float, b: float) -> void:
		var z := (a + b) * 0.5
		body.box(Vector3(0, 0.24, z), Vector3(2.30, 0.18, b - a), Models.fin(BLACK))
		body.box(Vector3(0, 1.75, z), Vector3(2.4, 2.90, b - a), paint(RED))
		var roof := PackedVector2Array([Vector2(-1.2, 3.2), Vector2(-1.15, 3.34),
			Vector2(-1.0, 3.42), Vector2(1.0, 3.42), Vector2(1.15, 3.34), Vector2(1.2, 3.2)])
		for i in roof.size() - 1:
			var l := roof[i]
			var r := roof[i + 1]
			body.quad(Vector3(l.x, l.y, a), Vector3(l.x, l.y, b), Vector3(r.x, r.y, b),
					Vector3(r.x, r.y, a), paint(RED), Vector3.UP)
		for end: float in [a, b]:
			for i in range(1, roof.size() - 1):
				body.tri(Vector3(-1.2, 3.2, end), Vector3(roof[i].x, roof[i].y, end),
						Vector3(roof[i + 1].x, roof[i + 1].y, end), paint(RED), Vector3(0, 0, end - z))

	func folds(z: float, width: float) -> void:
		body.box(Vector3(0, 1.8, z), Vector3(2.18, 2.98, width + 0.18), paint(Color("#69686a")))
		for i in 7:
			var at := z + (i - 3) * width / 7
			body.box(Vector3(0, 1.8, at), Vector3(2.27, 3.06, 0.045), paint(Color("#c6c3b9")))

	func pantograph() -> void:
		var metal := Models.fin(Color("#343340"))
		body.box(Vector3(0, 3.49, 0), Vector3(1.1, 0.14, 1.5), Models.fin(Color("#777783")))
		# Contact wire at 5.6 m, tram origin 0.1 m above the deck.
		var elbow := Vector3(0, 4.46, -0.90)
		Fleet.OldTram._strut(body, Vector3(0, 3.54, 0.55), elbow, 0.099, metal)
		for x: float in [-0.34, 0.34]:
			Fleet.OldTram._strut(body, elbow + Vector3(x * 0.3, 0, 0), Vector3(x, 5.42, 0.51), 0.061, metal)
			body.box(Vector3(0, 5.48, 0.51 + x * 0.3), Vector3(1.55, 0.045, 0.055), metal)
			body.box(Vector3(x, 5.43, 0.51), Vector3(0.065, 0.075, 0.29), metal)
		body.box(elbow, Vector3(0.32, 0.1, 0.1), metal)

	## Flat artwork. All offsets are metres from the current face.
	func panel(x: float, y: float, w: float, h: float, c: Color, d: float, light := false) -> void:
		var mesh := lit if light else body
		var finish := Models.fin(c.srgb_to_linear()) if light else paint(c)
		mesh.quad(Vector3(x, y, d), Vector3(x + w, y, d), Vector3(x + w, y + h, d),
				Vector3(x, y + h, d), finish, Vector3.BACK)

	## For a wash of light across glass or paint, shade the upper edge of
	## the same two triangles. Both wall transforms keep the Y axis upright.
	func wash(x: float, y: float, w: float, h: float, bottom: Color, top: Color, d: float, light := false) -> void:
		var mesh := lit if light else body
		panel(x, y, w, h, bottom, d, light)
		for i in range(mesh.pos.size() - 6, mesh.pos.size()):
			if mesh.pos[i].y > y + h * 0.5:
				mesh.col[i] = top.srgb_to_linear() if light else top

	func decal(points: PackedVector2Array, c: Color, d: float) -> void:
		var indices := Geometry2D.triangulate_polygon(points)
		for i in range(0, indices.size(), 3):
			var a := points[indices[i]]
			var b := points[indices[i + 1]]
			var q := points[indices[i + 2]]
			body.tri(Vector3(a.x, a.y, d), Vector3(b.x, b.y, d), Vector3(q.x, q.y, d), paint(c), Vector3.BACK)

	func stroke(a: Vector2, b: Vector2, width: float, c: Color, d: float) -> void:
		var t := (b - a).orthogonal().normalized() * width * 0.5
		decal([a + t, b + t, b - t, a - t], c, d)

	func star(x: float, y: float, r: float, c: Color, d: float, tips := 4) -> void:
		var points := PackedVector2Array()
		for i in tips * 2:
			points.append(Vector2(x, y) + Vector2.DOWN.rotated(i * PI / tips) * r * (1.0 if i % 2 == 0 else 0.39))
		decal(points, c, d)

	func disc(x: float, y: float, r: float, c: Color, d: float, light := false) -> void:
		var mesh := lit if light else body
		var finish := Models.fin(c.srgb_to_linear()) if light else paint(c)
		var p := Vector3(x, y, d)
		for i in 12:
			mesh.tri(p, p + Vector3.RIGHT.rotated(Vector3.BACK, i * TAU / 12) * r,
					p + Vector3.RIGHT.rotated(Vector3.BACK, (i + 1) * TAU / 12) * r, finish, Vector3.BACK)

	func sign_text(word: String, x: float, y: float, px: float, c: Color, d: float, light := false) -> void:
		var half := Models.PixelFont.width(word) * 0.5
		Models.PixelFont.each_pixel(word, 0, func(col: int, row: int) -> void:
			panel(x + (col - half) * px, y + (5 - row) * px, px, px, c, d, light))

	func section(id: int, z0: float, z1: float, side: float) -> void:
		var a := -z1 if side > 0 else z0
		var b := a + z1 - z0
		var end := id == 0 or id == 4
		var doors := side < 0 if id == 4 else side > 0
		var mid := (a + b) * 0.5
		band(a, b, id % 2 == 0)
		if end:
			# Narrow pane behind the driver, a broad pair over the bogie.
			var near := side * 2.43
			window_bay(near, 1.15 if doors else 0.71, doors)
			window_bay(side * 0.39, 2.18, false)
			window_bay(-side * 1.85, 2.04, false)
		elif id == 2:
			window_bay(mid, 2.72, false)
		else:
			for j in 4:
				var door := doors and (j == 0 or j == 3)
				window_bay(mid + (j - 1.5) * 1.285, 1.22, door)
		if id == 0:
			tree(side * 3.35, 0.70, 0.95)
			star(side * 2.53, 1.07, 0.15, GOLD, 0.018, 5)
			if side < 0:
				word("WAR", -1.83, 4.94)
			else:
				word("ZAWA", -3.1, 5.14)
		elif id == 1:
			word("SZAWA" if side < 0 else "WARS", a + 0.065, b - a - 0.13)
		elif id == 2:
			tree(mid - 1.32, 0.68, 0.77)
			star(mid + 1.14, 1.08, 0.17, GOLD, 0.018, 5)
		elif id == 3:
			carousel(mid)
			house(mid + 1.18, 0.74)
			tree(mid - 1.14, 0.74, 0.56)
		else:
			tree(side * 1.61, 0.68, 1.07)
			tree(-side * 2.98, 0.74, 0.84)
		if id >= 2:
			for j in int((b - a) * 2):
				var x := rng.randf_range(a + 0.07, b - 0.07)
				panel(x, rng.randf_range(0.86, 1.28), 0.034, 0.034, GOLD, 0.018)
		for j in int((b - a) * 3):
			var x := rng.randf_range(a + 0.09, b - 0.09)
			var y := rng.randf_range(2.54, 2.80)
			if j % 4 == 0:
				star(x, y, 0.085, GOLD if j % 8 == 0 else WHITE, 0.012)
			else:
				panel(x, y, 0.031, 0.031, GOLD, 0.01)
		curtain(a, b)

	func band(a: float, b: float, bogie: bool) -> void:
		var count := ceili((b - a) * 5)
		var prev := Vector2.ZERO
		for j in count + 1:
			var u := float(j) / count
			var x := lerpf(a, b, u)
			var y := 0.64 + 0.065 * sin(TAU * u)
			if bogie:
				y += 0.19 * pow(sin(PI * u), 6)
			if j > 0:
				decal([Vector2(prev.x, 0.30), Vector2(x, 0.30), Vector2(x, y), prev], BLUE, 0.004)
				decal([prev, Vector2(x, y), Vector2(x, y + 0.048), prev + Vector2(0, 0.048)], WHITE, 0.005)
			prev = Vector2(x, y)
		if bogie:
			for j in 16:
				var p := Vector2((a + b) * 0.5, 0.3)
				var scale := Vector2(1.42, 0.69)
				stroke(p + Vector2.from_angle(j * PI / 16) * scale, p + Vector2.from_angle((j + 1) * PI / 16) * scale,
						0.036, BLACK, 0.024)
			for i in 3:
				panel((a + b) * 0.5 - 0.74, 0.41 + 0.063 * i, 1.48, 0.019, Color("#142f83"), 0.014)

	## Tinted glass, interior poles, seat backs, transoms and door stiles.
	func window_bay(x: float, width: float, door: bool) -> void:
		var bottom := 0.39 if door else SILL
		var left := x - width * 0.5
		panel(left, bottom, width, HEADER - bottom, BLACK, 0.007)
		var panes := 2 if door or width > 1.7 else 1
		var span := width / panes
		for i in panes:
			var u := left + span * i + 0.055
			var w := span - 0.11
			var y := bottom + 0.075
			var h := HEADER - 0.13 - bottom
			var blue := rng.randf() < 0.54
			var tint := Color("#1923aa") if blue else Color("#263d63")
			wash(u, y, w, h, Color("#16213b"), tint, 0.009, true)
			wash(u, y + h - 0.21, w, 0.21, tint, Color("#3062fa") if blue else Color("#4a72a2"), 0.011, true)
			panel(u, y + h - 0.045, w, 0.028, Color("#8ecaff"), 0.013, true)
			var pole := u + w * rng.randf_range(0.46, 0.82)
			panel(pole, y, 0.028, h, Color("#8aa1c5"), 0.014)
			panel(u, y + h * 0.56, w, 0.038, BLACK, 0.016)
			panel(u + 0.05, y + 0.01, w * 0.35, 0.18, Color("#141932"), 0.016)
			if not door:
				panel(u + 0.06, y + 0.17, w * 0.32, 0.032, Color("#536285"), 0.018)
				panel(u + w * 0.51, y, w * 0.49, 0.32, Color("#375599") if blue else Color("#526073"), 0.012)
				panel(u + w * 0.55, y, w * 0.44, 0.18, Color("#202944"), 0.015)
		if door:
			panel(x - 0.035, bottom, 0.07, HEADER - bottom, RED, 0.017)
			panel(left, 0.33, width, 0.053, GOLD, 0.017)

	## Vary both the string lengths and the light spacing. Keep every point
	## above the glazing, stopping at each rubber joint.
	const LED := [Color("#3877ff"), Color("#56b7ff"), Color("#baeaff"), Color.WHITE, Color.WHITE]

	func curtain(a: float, b: float, corner := false) -> void:
		if not corner:
			wash(a, 2.82, b - a, 0.38, RED, Color("#7f85ea"), 0.007)
		var x := a + 0.036
		while x < b - 0.025:
			var drops := rng.randi_range(3, 6 if corner else 7)
			var y := 3.19 + rng.randf_range(-0.018, 0.018)
			for i in drops:
				var size := rng.randf_range(0.036, 0.061)
				var u := clampf(x + rng.randf_range(-0.023, 0.023), a + 0.03, b - 0.03)
				panel(u - size / 2, y - size / 2, size, size, LED[rng.randi() % LED.size()], 0.023, true)
				y -= rng.randf_range(0.06, 0.092)
			x += rng.randf_range(0.052, 0.088)

	## Wide, solid signwriting. Coordinates run from the baseline to the sill.
	const LETTERS := {
		"W": [[0, 1, 0.22, 1, 0.33, 0.40, 0.43, 1, 0.57, 1, 0.67, 0.40, 0.78, 1, 1, 1, 0.78, 0,
				0.59, 0, 0.5, 0.52, 0.41, 0, 0.22, 0]],
		"A": [[0, 0, 0.37, 1, 0.63, 1, 1, 0, 0.74, 0, 0.50, 0.73, 0.26, 0], [0.23, 0.18, 0.77, 0.18, 0.7, 0.38, 0.3, 0.38]],
		"R": [[0, 0, 0, 1, 0.64, 1, 0.84, 0.96, 0.97, 0.84, 1, 0.69, 0.95, 0.53, 0.79, 0.4,
				0.65, 0.38, 0.25, 0.38, 0.25, 0.57, 0.60, 0.57, 0.71, 0.60, 0.74, 0.69, 0.71, 0.77, 0.60, 0.80, 0.25, 0.8, 0.25, 0],
			[0.43, 0.41, 0.73, 0.41, 1, 0, 0.69, 0]],
		"S": [[0.93, 0.94, 0.69, 1, 0.32, 1, 0.13, 0.94, 0.03, 0.81, 0.03, 0.65, 0.14, 0.53,
				0.35, 0.45, 0.68, 0.35, 0.73, 0.29, 0.68, 0.22, 0.52, 0.19, 0.26, 0.21, 0.06, 0.29,
				0, 0.08, 0.28, 0, 0.67, 0, 0.88, 0.065, 0.99, 0.20, 0.99, 0.38, 0.87, 0.5, 0.69, 0.57,
				0.34, 0.66, 0.28, 0.72, 0.32, 0.79, 0.5, 0.81, 0.73, 0.78, 0.88, 0.73]],
		"Z": [[0, 1, 1, 1, 1, 0.83, 0.39, 0.22, 1, 0.22, 1, 0, 0, 0, 0, 0.18, 0.61, 0.78, 0, 0.78]]
	}

	func word(text: String, start: float, width: float) -> void:
		var units := float(text.length()) + (0.33 if text.contains("W") else 0.0)
		var scale := (width - 0.065 * (text.length() - 1)) / units
		for ch in text:
			var w := scale * (1.33 if ch == "W" else 1.0)
			for path: Array in LETTERS[ch]:
				var points := PackedVector2Array()
				for i in range(0, path.size(), 2):
					points.append(Vector2(start + w * path[i], SILL - 0.97 + 0.96 * path[i + 1]))
				decal(points, WHITE, 0.022)
			start += w + 0.065

	func tree(x: float, y: float, h: float) -> void:
		panel(x - 0.018, y, 0.036, h, GOLD, 0.012)
		for i in 4:
			var r := (0.32 - 0.05 * i) * h
			var p := Vector2(x, y + h * (0.12 + 0.2 * i))
			for s: float in [-1.0, 1.0]:
				decal([p, p + Vector2(s * r, 0.17 * h), p + Vector2(s * r * 0.8, 0.02 * h), p + Vector2(0, -0.09 * h)],
					Color("#36ad82"), 0.014)
				stroke(p, p + Vector2(s * r, 0.17 * h), 0.027, GOLD, 0.016)
		star(x, y + h, 0.10, GOLD, 0.018, 5)

	func carousel(x: float) -> void:
		panel(x - 0.45, 0.72, 0.90, 0.08, GOLD, 0.012)
		for i in 5:
			var u := x - 0.5 + i * 0.2
			panel(u + 0.08, 0.8, 0.035, 0.29, WHITE, 0.014)
			decal([Vector2(u, 1.09), Vector2(u + 0.2, 1.09), Vector2(x, 1.36)], GOLD if i % 2 else WHITE, 0.014)
			panel(u + 0.025, 0.86, 0.14, 0.08, Color("#54ae89") if i % 2 else GOLD, 0.016)
		star(x, 1.39, 0.08, GOLD, 0.018)

	func house(x: float, y: float) -> void:
		panel(x - 0.21, y, 0.42, 0.35, Color("#ce8037"), 0.012)
		for s: float in [-1.0, 1.0]:
			stroke(Vector2(x + s * 0.27, y + 0.32), Vector2(x, y + 0.55), 0.07, WHITE, 0.016)
			panel(x + s * 0.12 - 0.045, y + 0.16, 0.09, 0.12, GOLD, 0.016)
		panel(x - 0.05, y, 0.1, 0.2, BLUE, 0.016)

	## Cab cross sections from the flat centre of the screen around each
	## rounded corner to the shoulder. Rake starts above the red lamp panel.
	func nose_ring(y: float, inset: float) -> PackedVector3Array:
		var z := -5.25 + 0.24 * maxf(0, y - 1.23) + inset
		var ring := PackedVector3Array()
		for p: Vector2 in [Vector2(0, 0), Vector2(0.82, 0), Vector2(0.98, 0.045),
				Vector2(1.11, 0.17), Vector2(1.18, 0.36), Vector2(1.2, 0.57)]:
			ring.append(Vector3(p.x * (1.2 - inset) / 1.2, y, z + p.y))
		ring.append(Vector3(1.2 - inset, y, -3.55))
		return ring

	func cab(rear: bool) -> void:
		var heights := [0.16, 0.30, 0.69, 0.73, 0.86, 1.23, 2.99, 3.2, 3.34, 3.42]
		var inset := [0.10, 0.04, 0.04, 0.0, 0.0, 0.0, 0.0, 0.0, 0.05, 0.20]
		var colors := [BLACK, BLACK, Color("#34313a"), BLACK, RED, BLACK, RED, RED, RED]
		var lower := nose_ring(heights[0], inset[0])
		for row in colors.size():
			var upper := nose_ring(heights[row + 1], inset[row + 1])
			for i in lower.size() - 1:
				var finish := paint(colors[row])
				for s: float in [-1.0, 1.0]:
					var flip := Vector3(s, 1, 1)
					body.quad_flat(lower[i] * flip, lower[i + 1] * flip, upper[i + 1] * flip, upper[i] * flip,
							finish, Vector3(s, 0.2, -1))
			lower = upper
		for i in range(1, lower.size() - 1):
			for s: float in [-1.0, 1.0]:
				var flip := Vector3(s, 1, 1)
				body.tri(lower[0], lower[i] * flip, lower[i + 1] * flip, paint(RED), Vector3.UP)
		body.tri(lower[0], lower[-1], lower[-1] * Vector3(-1, 1, 1), paint(RED), Vector3.UP)
		# Return the glass onto the curved corners, with a black windscreen pillar.
		var sill := nose_ring(1.32, 0.0)
		var head := nose_ring(2.72, 0.0)
		for side: float in [-1.0, 1.0]:
			for i in [3, 4]:
				var offset := Vector3(0.009 * side, 0, -0.004)
				var flip := Vector3(side, 1, 1)
				body.quad(sill[i] * flip + offset, sill[i + 1] * flip + offset, head[i + 1] * flip + offset,
						head[i] * flip + offset, paint(Color("#34465d")), Vector3(side, 0, -1))
		plane(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -5.25)))
		panel(-0.72, 0.72, 1.44, 0.026, Color("#474450"), 0.006)
		panel(-0.58, 0.38, 1.16, 0.026, Color("#383746"), -0.033)
		sign_text("3227", 0, 1.05, 0.023, GOLD, 0.008)
		for s: float in [-1.0, 1.0]:
			star(s * 0.53, 0.49, 0.04, WHITE, -0.031)
			panel(s * 0.334, 0.86, 0.015, 0.37, Color("#972424"), 0.004)
			for i in 3:
				var x := s * (0.44 + 0.154 * i)
				disc(x, 1.05, 0.077, BLACK, 0.008)
				disc(x, 1.05, 0.056, Color("#8793a4"), 0.012)
				disc(x, 1.05, 0.041, Color("#ff4b29") if rear else Color("#fff5d4"), 0.016, true)
		var rake := Basis(Vector3.UP, PI)
		rake.y = Vector3(0, 1, 0.24)
		plane(Transform3D(rake, Vector3(0, 0, -5.25 - 1.23 * 0.24)))
		panel(-0.77, 1.31, 1.54, 1.21, Color("#27364a"), 0.01)
		decal([Vector2(-0.77, 1.58), Vector2(-0.77, 2.52), Vector2(0.30, 2.52), Vector2(-0.22, 1.58)], Color("#445469"), 0.015)
		panel(-0.70, 1.50, 0.15, 0.96, Color("#778797"), 0.017)
		panel(0.48, 1.50, 0.18, 0.96, Color("#192131"), 0.017)
		panel(-0.72, 1.34, 1.44, 0.12, Color("#8196aa"), 0.017)
		panel(-0.60, 1.46, 0.89, 0.075, Color("#5b7087"), 0.018)
		stroke(Vector2(0.35, 1.61), Vector2(0.63, 2.44), 0.045, Color("#7e92a3"), 0.019)
		for s: float in [-0.42, 0.36]:
			stroke(Vector2(s - 0.18, 1.27), Vector2(s + 0.16, 2.05), 0.025, BLACK, 0.022)
			stroke(Vector2(s + 0.15, 1.79), Vector2(s + 0.15, 2.32), 0.034, BLACK, 0.024)
		panel(-0.74, 2.58, 1.48, 0.35, Color("#49291b"), 0.01)
		sign_text("PRZEJAZD", 0, 2.84, 0.021, Color("#ffb42b"), 0.018, true)
		sign_text("TECHNICZNY", 0, 2.67, 0.021, Color("#ffb42b"), 0.018, true)
		for s: float in [-1.0, 1.0]:
			star(s * 0.52, 3.09, 0.052, WHITE, 0.012)
			star(s * 0.29, 3.18, 0.035, WHITE, 0.012)
			for i in 4:
				var x := s * (0.56 + i * 0.057)
				stroke(Vector2(x, 3.17), Vector2(x - s * 0.025, 3.32), 0.025, Color("#702129"), 0.014)
		star(0, 3.15, 0.155, WHITE, 0.012, 6)
		star(0, 3.15, 0.123, BLUE, 0.017, 6)
		plane(Transform3D.IDENTITY)

	func cab_side(side: float) -> void:
		var x := side * 3.55
		decal([Vector2(x + side * 0.05, 1.32), Vector2(x + side * 1.02, 1.32),
				Vector2(x + side * 0.68, 2.72), Vector2(x + side * 0.05, 2.72)], Color("#34465d"), 0.011)
		panel(x + side * 0.08, 1.37, side * 0.53, 0.42, Color("#172032"), 0.014)
		panel(x + side * 0.09, 1.82, side * 0.05, 0.84, Color("#91a0aa"), 0.014)
		panel(x + side * 0.05, 2.39, side * 0.7, 0.044, BLACK, 0.016)
		panel(x + side * 0.42, 1.79, side * 0.038, 0.60, BLACK, 0.016)
		panel(x + side * 0.25, 0.63, side * 0.14, 0.055, Color("#8c8884"), 0.014)
		disc(x + side * 0.45, 1.04, 0.136, WHITE, 0.01)
		disc(x + side * 0.45, 1.04, 0.071, RED, 0.016)
		sign_text("3227", x - side * 0.33, 2.61, 0.019, GOLD, 0.017)
		star(x - side * 0.71, 2.60, 0.071, WHITE, 0.02)
		curtain(minf(x, x + side * 0.53), maxf(x, x + side * 0.53), true)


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


# --- the story: the Kadilak loses grip on the roundabout, bumps a car, the police move off ---------

const DRIVE_V := 8.0   ## m/s, the Kadilak's steady drive on the ring
const HIT_V := 4.5     ## m/s, what is left of it at the bump
const T_DRIFT := 9.6   ## the rear starts to swing out
const T_HIT := 11.4    ## the bump
const POLICE_V := 14.0     ## m/s, steady from off the frame's left edge
const POLICE_BRAKE := 1.2  ## s of braking before it stops short of the crash
const T_STOP := 15.2       ## the police car stands still
const T_BELL := 8.93       ## the tram rings at the rider (the sound mix uses it)
const RIDER_V := 6.0       ## m/s, the courier on a moped coming to the tracks
const T_BRAKE := 9.15      ## he brakes
const T_WAIT := 10.35      ## he stands, waiting for the tram

var _path := PackedVector2Array()  ## the Kadilak's centre, ending where it bumps
var _other: Node3D
var _police: Node3D
var _pol_path := PackedVector2Array()
var _pol_seen := false
var _rider: Node3D
var _rider_path := PackedVector2Array()
var _extras: Array = []  ## background cars: {node, path, v, d0}
var _lamps: Array[MeshInstance3D] = []
var _halos: Array[MeshInstance3D] = []
var _burst: CPUParticles3D
var _car_u := 0.0
var _gang_base := {}
var _car_log := false
var _last2 := Vector2.ZERO
var _last_t := 0.0


func _body(mesh: Mesh, repaint := Color(0, 0, 0, 0)) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	var m := mesh
	if repaint.a > 0.0:
		var out := ArrayMesh.new()
		for sf in mesh.get_surface_count():
			var arr := mesh.surface_get_arrays(sf)
			var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]
			for i in cols.size():
				if cols[i].r > 0.97 and cols[i].g > 0.97 and cols[i].b > 0.97:
					cols[i] = repaint
			arr[Mesh.ARRAY_COLOR] = cols
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		m = out
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.45
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	root.add_child(mi)
	return root


func _puffs(amount: int, size: float, col: Color, speed: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = 0.8
	p.emitting = false
	p.local_coords = false
	p.direction = Vector3(0, 1, 0)
	p.spread = 75.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -7, 0)
	var bm := BoxMesh.new()
	bm.size = Vector3(size, size, size)
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.albedo_color = col
	bm.material = pm
	p.mesh = bm
	return p


func _world2(q: Vector2) -> Vector2:
	var w := at_px(q.x, q.y)
	return Vector2(w.x, w.z)


func _skid_car() -> void:
	# Screen points of the hero frame, so the whole story happens where the camera sees it.
	_path = PackedVector2Array()
	for q: Vector2 in [Vector2(985, 1418), Vector2(830, 1474), Vector2(690, 1496), Vector2(570, 1478), Vector2(505, 1452)]:
		_path.append(_world2(q))
	# The police come along the ring's lane from beyond the left edge (the legal way there).
	_pol_path = _screen_path([Vector2(-700, 783), Vector2(-330, 985), Vector2(0, 1165), Vector2(150, 1248), Vector2(265, 1316), Vector2(318, 1348)])
	_extra_cars()
	_courier()
	print("PWPATH ", _path, " police ", _pol_path)
	_car = _body(Models.player_meshes(Models.fin(Color("#f2e6c4"), Models.HERO, 0.0),
			Models.fin(Color("#b5382f"), Models.HERO, 0.0), "player_kadilak", false)[0])
	_spray = _puffs(60, 0.14, Color.WHITE, 3.5)
	_car.add_child(_spray)
	_spray.position = Vector3(0, 0.3, 1.8)
	_other = _body(Models.player_meshes(Models.fin(Color("#e0a526"), Models.HERO, 0.0),
			Models.fin(Color("#2a2d33"), Models.HERO, 0.0), "player", false)[0])
	_police = _body(Models._police(0).mesh(), Models.POLICE_SILVER)
	# The light bar: big unshaded red and blue lamps and their glow on the snow, so it reads by day.
	for side: float in [-1.0, 1.0]:
		var col := Color("#ff2a2a") if side < 0.0 else Color("#2a6bff")
		for halo in [false, true]:
			var bm := BoxMesh.new()
			bm.size = Vector3(0.5, 0.24, 0.36) if not halo else Vector3(2.4, 0.04, 2.4)
			var mat := StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color = col if not halo else Color(col, 0.3)
			if halo:
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			bm.material = mat
			var mi := MeshInstance3D.new()
			mi.mesh = bm
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.position = Vector3(side * 0.3, 1.74, -0.05) if not halo else Vector3(side * 1.3, 0.1, 0.0)
			mi.visible = false
			_police.add_child(mi)
			(_halos if halo else _lamps).append(mi)
	_burst = _puffs(40, 0.22, Color("#fff2b0"), 6.0)
	_burst.one_shot = true
	_burst.explosiveness = 1.0
	add_child(_burst)


## The point `d` metres along the route (before its start: straight back), and the way there.
func _along(d: float) -> Array:
	var k := 0
	var left := d
	while k < _path.size() - 2 and left > _path[k].distance_to(_path[k + 1]):
		left -= _path[k].distance_to(_path[k + 1])
		k += 1
	var dir := (_path[k + 1] - _path[k]).normalized()
	var next := dir
	var seg := _path[k].distance_to(_path[k + 1])
	if k < _path.size() - 2:
		next = dir.slerp((_path[k + 2] - _path[k + 1]).normalized(), clampf(left / seg, 0.0, 1.0))
	return [_path[k] + dir * left, next]


func _place(n: Node3D, p2: Vector2, way: Vector2, turn := 0.0, hop := 0.0) -> void:
	n.position = Vector3(p2.x, ground(p2).y + hop, p2.y)
	n.rotation = Vector3(0, atan2(-way.x, -way.y) + turn, 0)


func _skid(t: float) -> void:
	var length := 0.0
	for k in _path.size() - 1:
		length += _path[k].distance_to(_path[k + 1])
	# Distance still to go to the bump: steady, then the grip goes and it slows, never stopping.
	var slow := T_HIT - T_DRIFT
	var to_go := 0.0
	if t < T_DRIFT:
		to_go = DRIVE_V * (T_DRIFT - t) + (DRIVE_V + HIT_V) * 0.5 * slow
	elif t < T_HIT:
		var r := T_HIT - t
		to_go = HIT_V * r + (DRIVE_V - HIT_V) * r * r / (2.0 * slow)
	var w := clampf((t - T_HIT) / 0.9, 0.0, 1.0)
	var ease_w := 1.0 - (1.0 - w) * (1.0 - w)
	var here := _along(length - to_go)
	var dir: Vector2 = here[1]
	var p2: Vector2 = here[0]
	var end_dir := (_path[_path.size() - 1] - _path[_path.size() - 2]).normalized()
	if t >= T_HIT:
		p2 += end_dir * HIT_V * 0.9 * 0.3 * ease_w  # the last of the slide
		dir = end_dir
	# The rear swings out gently, then the bump stops the swing with a little rebound.
	var slip := deg_to_rad(52.0) * smoothstep(T_DRIFT, T_HIT, t)
	slip += deg_to_rad(9.0) * sin((t - T_DRIFT) * 7.0) * smoothstep(T_DRIFT, T_DRIFT + 0.3, t) * (1.0 - smoothstep(T_DRIFT + 0.5, T_HIT, t))
	slip -= deg_to_rad(10.0) * ease_w
	_place(_car, p2, dir, slip)
	# The other car creeps ahead in the lane and gets a soft shove.
	var hit_at := _path[_path.size() - 1] + end_dir * 3.4
	var op := hit_at - end_dir * 1.4 * maxf(T_HIT - t, 0.0) + end_dir * 1.5 * ease_w
	_place(_other, op, end_dir, deg_to_rad(-24.0) * ease_w, 0.18 * sin(PI * clampf((t - T_HIT) / 0.3, 0.0, 1.0)))
	_spray.emitting = t > T_DRIFT + 0.1 and t < T_HIT + 0.2
	if t >= T_HIT and _last_t < T_HIT:
		var mid := _path[_path.size() - 1] + end_dir * 2.2
		_burst.position = Vector3(mid.x, ground(mid).y + 0.9, mid.y)
		_burst.emitting = true
	# The police: already driving with its lamps on when it enters the frame, braking at the end.
	var v_left := POLICE_V * POLICE_BRAKE * 0.5
	var left := 0.0
	if t < T_STOP - POLICE_BRAKE:
		left = v_left + POLICE_V * (T_STOP - POLICE_BRAKE - t)
	elif t < T_STOP:
		left = POLICE_V * (T_STOP - t) * (T_STOP - t) / (2.0 * POLICE_BRAKE)
	var pol := _point_on(_pol_path, _length(_pol_path) - left)
	_place(_police, pol[0], pol[1])
	var red := int(t * 6.0) % 2 == 0
	for k in _lamps.size():
		_lamps[k].visible = true
		_lamps[k].scale = Vector3.ONE * (1.25 if (k == 0) == red else 0.75)
		_halos[k].visible = (k == 0) == red
	if not _pol_seen and _cam.unproject_position(_police.position).x > 0.0:
		_pol_seen = true
		print("PWPOLICE enters t=%.2f" % t)
	_car_u = clampf((t - T_DRIFT) / (T_HIT + 0.9 - T_DRIFT), 0.0, 1.0)
	if _car_log and _frame % 6 == 0:
		var v := p2.distance_to(_last2) / maxf(t - _last_t, 0.001) if _last_t > 0.0 else 0.0
		print("PWCAR t=%.2f pos=(%.2f, %.2f) v=%.1f yaw=%.0f px=%s police=%s" % [t, p2.x, p2.y, v,
				rad_to_deg(_car.rotation.y), str(_cam.unproject_position(_car.position).round()),
				str(_cam.unproject_position(_police.position).round())])
		_last2 = p2
	_last_t = t


func _screen_path(px: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in px:
		out.append(_world2(q))
	return out


static func _length(path: PackedVector2Array) -> float:
	var out := 0.0
	for k in path.size() - 1:
		out += path[k].distance_to(path[k + 1])
	return out


## The point `d` metres along `path` (beyond either end: straight on) and the way there, turning
## smoothly into the next leg.
static func _point_on(path: PackedVector2Array, d: float) -> Array:
	var k := 0
	var left := d
	while k < path.size() - 2 and left > path[k].distance_to(path[k + 1]):
		left -= path[k].distance_to(path[k + 1])
		k += 1
	var seg := path[k].distance_to(path[k + 1])
	var dir := (path[k + 1] - path[k]) / seg
	var at := path[k] + dir * left
	if k < path.size() - 2 and left > seg - 2.0:
		dir = dir.slerp((path[k + 2] - path[k + 1]).normalized(), clampf((left - seg + 2.0) / 4.0, 0.0, 1.0))
	elif k > 0 and left < 2.0:
		dir = (path[k] - path[k - 1]).normalized().slerp(dir, clampf(0.5 + left / 4.0, 0.0, 1.0))
	return [at, dir]


# --- v8: steady background cars (the city's own are off: --traffic=none) ----------------------------

const T_CLIP := 8.0  ## the scene time the clip starts at (tools/clip.sh --skip=8)


func _extra_cars() -> void:
	# On the upper roads, the legal way, each at one speed for the whole clip. `d0`: where it is
	# along its path when the clip starts.
	for c: Array in [
			[[Vector2(-700, 302), Vector2(-160, 540), Vector2(180, 690), Vector2(470, 820), Vector2(620, 866), Vector2(760, 850), Vector2(900, 778), Vector2(1300, 545), Vector2(1600, 372)], 7.0, 9.0, "#1f3f6e"],
			[[Vector2(-700, 302), Vector2(-160, 540), Vector2(180, 690), Vector2(470, 820), Vector2(620, 866), Vector2(760, 850), Vector2(900, 778), Vector2(1300, 545), Vector2(1600, 372)], 7.0, -22.0, "#7a1f2b"]]:
		var node := _body(Models.player_meshes(Models.fin(Color(String(c[3])), Models.HERO, 0.0),
				Models.fin(Color("#2a2d33"), Models.HERO, 0.0), "player", false)[0])
		var path := _screen_path(c[0])
		# `d0` counts from the second point: the first only carries the car in from outside a wide frame.
		_extras.append({"node": node, "path": path, "v": float(c[1]), "d0": float(c[2]) + path[0].distance_to(path[1])})


func _traffic_step(t: float) -> void:
	for c: Dictionary in _extras:
		var path: PackedVector2Array = c["path"]
		var d := float(c["d0"]) + float(c["v"]) * (t - T_CLIP)
		var node := c["node"] as Node3D
		node.visible = d >= 0.0 and d <= _length(path)
		if node.visible:
			var here := _point_on(path, d)
			_place(node, here[0], here[1])


# --- v8: the courier on a moped who stops for the ringing tram --------------------------------------

## The city's own Pędzik couriers go, so the one rider in the story is the one the eye finds; then
## ours: a bright jacket and helmet on a dark motorbike, a headlight and a brake light.
func _courier() -> void:
	for n in get_parent().get_children():
		var sc: Script = n.get_script()
		if sc != null and sc.resource_path.ends_with("city_life.gd"):
			n.pedzik_on = false
			n._pedziks.clear()
			n._kerbers.clear()
			n._waiting.clear()
	_rider_path = _screen_path([Vector2(1190, 1275), Vector2(900, 1138), Vector2(760, 1084), Vector2(668, 1068)])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var black := Color("#1a1b20")
	var jacket := Color("#ffc61a")
	# Forward is -Z: wheels, frame, tank, seat, bars.
	for z: float in [-0.75, 0.75]:
		Props.box(st, Vector3(0, 0.36, z), Vector3(0.18, 0.72, 0.72), black)
		Props.box(st, Vector3(0, 0.36, z), Vector3(0.2, 0.24, 0.24), Color("#b9bcc2"))
	Props.box(st, Vector3(0, 0.62, 0.0), Vector3(0.36, 0.34, 1.25), Color("#c8262b"))
	Props.box(st, Vector3(0, 0.84, 0.35), Vector3(0.3, 0.12, 0.7), black)
	Props.beam(st, Vector3(0, 0.45, -0.75), Vector3(0, 1.15, -0.5), 0.12, 0.12, Color("#b9bcc2"))
	Props.box(st, Vector3(0, 1.15, -0.5), Vector3(0.8, 0.07, 0.07), black)
	# The rider: legs, a leaning back, arms to the bars, a white helmet with a dark visor.
	for x: float in [-0.22, 0.22]:
		Props.beam(st, Vector3(x, 0.95, 0.3), Vector3(x * 1.2, 0.72, -0.2), 0.18, 0.18, Color("#2b3140"))
		Props.beam(st, Vector3(x * 1.2, 0.72, -0.2), Vector3(x * 1.3, 0.3, -0.05), 0.16, 0.16, Color("#2b3140"))
		Props.beam(st, Vector3(x * 1.3, 1.48, 0.0), Vector3(x * 1.5, 1.17, -0.48), 0.14, 0.14, jacket.darkened(0.1))
	Props.obox(st, Vector3(0, 1.28, 0.16), Basis(Vector3.RIGHT, -0.4), Vector3(0.56, 0.7, 0.36), jacket)
	Props.box(st, Vector3(0, 1.85, -0.04), Vector3(0.4, 0.38, 0.42), Color("#f4f6f8"))
	Props.box(st, Vector3(0, 1.85, -0.26), Vector3(0.34, 0.14, 0.04), black)
	_rider = _body(st.commit())
	_rider.scale = Vector3.ONE * 1.35
	for lamp: Array in [[Vector3(0, 0.98, -0.82), Color("#fff6c8")], [Vector3(0, 0.82, 0.86), Color("#ff2a2a")]]:
		var bm := BoxMesh.new()
		bm.size = Vector3(0.26, 0.2, 0.14)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = lamp[1]
		bm.material = mat
		var mi := MeshInstance3D.new()
		mi.mesh = bm
		mi.position = lamp[0]
		_rider.add_child(mi)


func _rider_step(t: float) -> void:
	var brake := T_WAIT - T_BRAKE
	var left := 0.0
	if t < T_BRAKE:
		left = RIDER_V * brake * 0.5 + RIDER_V * (T_BRAKE - t)
	elif t < T_WAIT:
		left = RIDER_V * (T_WAIT - t) * (T_WAIT - t) / (2.0 * brake)
	var here := _point_on(_rider_path, _length(_rider_path) - left)
	var p2: Vector2 = here[0]
	var way: Vector2 = here[1]
	_rider.position = Vector3(p2.x, ground(p2).y, p2.y)
	_rider.rotation = Vector3(0, atan2(-way.x, -way.y), 0)
	if _car_log and _frame % 6 == 0:
		var head := Vector2.ZERO
		if _trams != null and _trams.trams.size() > 1:
			head = _cam.unproject_position((_trams.trams[1].cars[0] as Node3D).global_position)
		print("PWRIDER t=%.2f px=%s tramcar0=%s" % [t, str(_cam.unproject_position(_rider.position).round()), str(head.round())])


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
	# A friendly sled race on the plaza between the steps and the planter walls (upper left), well
	# clear of every road; screen points of the hero frame.
	_dad(Color("#2f5fa8"), Color("#e8c020"), Color("#d8353c"), _route([Vector2(120, 430), Vector2(230, 438), Vector2(330, 464), Vector2(480, 532)]), 7.2, 2.4)
	_dad(Color("#2a8a56"), Color("#c8262b"), Color("#f08a24"), _route([Vector2(70, 525), Vector2(125, 478), Vector2(220, 470), Vector2(325, 488), Vector2(440, 550)]), 7.4, 2.4)
	_kid(Color("#8a3ab0"), Color("#f2f2f2"), _route([Vector2(75, 560), Vector2(120, 505), Vector2(205, 495), Vector2(300, 497), Vector2(390, 545)]), 7.5, 2.35)


## A child running beside the sleds: the builders' little person, bobbing along its route.
func _kid(coat: Color, hat: Color, route: PackedVector2Array, t0: float, v: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_person(st, Vector3.ZERO, 0.0, coat, hat, 0.75, 2)
	var root := Node3D.new()
	add_child(root)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = Models.material()
	root.add_child(mi)
	root.visible = false
	_runners.append({"root": root, "legs": [], "arms": [], "route": route, "t0": t0, "v": v})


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
		for i in legs.size():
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
