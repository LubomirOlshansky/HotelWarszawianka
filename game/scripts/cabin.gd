extends Node3D
## One fitted interior. Only the wheel, speed hand and optional boar head move.
## All four parts share the exterior's vertex format, night light and material.

const Models := preload("res://scripts/models.gd")
const Access := preload("res://scripts/access.gd")
const Boar := preload("res://scripts/boar_models.gd")
const Tiers := preload("res://scripts/tiers.gd")
const LOCK := 130.0
const TRAVEL := 8.0
const TOY := Vector3(0.246, -0.193, -0.793)
const NECK := Vector3(0, 0.054, 0)
const INK := Color("#171923")
const SILVER := Color("#c3ccd2")
const RED := Color("#ff533a")
## The player's car paint (Models.HERO) under a roof: actor.gdshader gives a part of 8.25 almost no street-lamp light.
const INDOOR := Models.HERO + 0.25
const LINING_GLOW := 0.10
const PAINT_GLOW := 0.10
const TRIM_GLOW := 0.10
const MIRROR_GLOW := 0.05
const PALE_DIAL_GLOW := 0.14
const TOY_FUR_GLOW := 0.25
const TOY_IVORY_GLOW := 0.24
const TOY_NOSE_GLOW := 0.40
const FINISH_LUMA_LIMIT := 0.080
const FINISH_CHANNEL_LIMIT := 0.090
const HEADER_REACH := 1.72
const ROOF_JOIN := 0.018
const DOOR_WIDTH := 0.068
const LEFT_PILLARS := {"tt": 0.042, "mruczelago": 0.045}
## Spoke angles run counterclockwise from the right, in degrees.
enum { PAD, TRIM, LIGHT, PILLAR, RADIUS, GRIP, SPOKES }
const PROFILES := {
	"bolonez": [Color("#704833"), Color("#cf9859"), Color("#ffe098"), 0.043, 0.18, 0.033, [13, 167]],
	"mjata": [Color("#292736"), Color("#c9b593"), Color("#ecf6d3"), 0.026, 0.148, 0.023, [21, 159, 270]],
	"hatch": [Color("#3b4447"), Color("#d9c5a2"), Color("#ffebbf"), 0.037, 0.177, 0.019, [0, 180, 270]],
	"paszat": [Color("#505865"), Color("#aab6c2"), Color("#519cff"), 0.049, 0.182, 0.031, [14, 166, 237, 303]],
	"kadilak": [Color("#702238"), Color("#aa6033"), Color("#f6df98"), 0.051, 0.193, 0.024, [2, 178, 244, 296]],
	"gr86": [Color("#242531"), Color("#dc3534"), Color("#fff5ef"), 0.042, 0.16, 0.03, [8, 172, 270]],
	"tt": [Color("#353339"), SILVER, Color("#c6edff"), 0.055, 0.159, 0.038, [4, 176, 250, 290]],
	"porsza": [Color("#6a4a37"), Color("#e1af71"), Color("#c0e9cb"), 0.034, 0.181, 0.026, [27, 153, 270]],
	"bawarka": [Color("#32303a"), Color("#548bff"), Color("#ffa340"), 0.046, 0.174, 0.033, [16, 164, 260, 280]],
	"mruczelago": [Color("#332639"), Color("#fb529f"), Color("#ff99ce"), 0.058, 0.17, 0.032, [10, 170, 225, 315]],
}

var eye := Vector3.ZERO
## Raw glasshouse and sightline edges so the wet pane fits this same cabin.
var glass_low: Vector3
var glass_high: Vector3
var glass_opening := PackedVector3Array()
var glass_shelf := PackedVector3Array()
var _worn: Array = []
var _shell: MeshInstance3D
var _wheel: MeshInstance3D
var _needle: MeshInstance3D
var _head: MeshInstance3D
var _swing := Vector2.ZERO
var _velocity := Vector2.ZERO
var _rich := false
var _linear := false
var _dial := Vector3.ZERO
var gauge_face: AABB  ## The moving hand's full dial or strip, including its bezel.
var _span := 0.0
var _rim := Basis.from_scale(Vector3(1.0, 0.61, 1.0))
var _face := Basis(Vector3.UP, -0.30) * Basis(Vector3.RIGHT, -0.13)


func _init() -> void:
	name = "Cabin"
	_shell = _part()
	_wheel = _part()
	_needle = _part()
	_head = _part()
	_head.hide()


func _part() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.material_override = Models.material()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


func reset_motion() -> void:
	_swing = Vector2.ZERO
	_velocity = Vector2.ZERO
	_head.basis = _face


## Spring in degrees. Substep at low FPS, and discard a pause instead of integrating it.
func drive(steer: float, speed: float, brakes: bool, dt: float) -> void:
	_wheel.basis = _rim * Basis(Vector3.BACK, deg_to_rad(LOCK) * clampf(steer, -1.0, 1.0))
	var fraction := clampf(absf(speed) * 3.6 / 180.0, 0.0, 1.0)
	if _linear:
		_needle.position = _dial + Vector3.RIGHT * lerpf(-_span, _span, fraction)
	else:
		_needle.rotation.z = deg_to_rad(lerpf(125.0, -125.0, fraction))
	if not _head.visible:
		return
	if Access.calm or dt > 0.25:
		reset_motion()
		return
	var target := Vector2(-6.5 if brakes and speed > 0.5 else 0.0, -steer * 5.0 * minf(absf(speed) / 9.0, 1.0))
	var steps := maxi(1, ceili(dt * 90.0))
	var h := dt / steps
	for i in steps:
		_velocity += ((target - _swing) * 190.0 - _velocity * 10.0) * h
		_swing = (_swing + _velocity * h).limit_length(TRAVEL)
	_head.basis = Basis.from_euler(Vector3(deg_to_rad(_swing.x), 0, deg_to_rad(_swing.y))) * _face


static func detailed(level := Tiers.level) -> bool:
	return not Tiers.blocks and level != Tiers.BLOCKS and level >= Tiers.MEDIUM


func fitted(model: String, paint: Color, stripe: Color, toy := false, rich := detailed()) -> bool:
	return not _worn.is_empty() and _worn[0] == model and _worn[1] == paint and _worn[2] == stripe \
			and _head.visible == toy and rich == _rich


## Keep the hand and toy in the same clear part of the view across different seat heights.
func fit(model: String, paint: Color, stripe: Color, toy := false, rich := detailed()) -> void:
	if fitted(model, paint, stripe, toy, rich):
		return
	var equip := toy and not _head.visible
	_worn = [model, paint, stripe]
	_rich = rich
	var style: Array = PROFILES[model]
	var shell := Models.Shape.new()
	_glasshouse(shell, model, paint, stripe, style)
	_dashboard(shell, model, paint, style)
	_wheel.mesh = _steering(model, style)
	# Leave the whole instrument above the rim, even as the spokes sweep past.
	_wheel.position = eye + Vector3(0, -0.301, -0.608)
	_head.visible = toy
	reset_motion()
	if toy:
		var head := Models.Shape.new()
		mascot(shell, head, eye + TOY, rich)
		_head.position = eye + TOY + NECK
		_head.mesh = head.mesh()
		if equip and not Access.calm:
			_velocity.x = 88.0
	else:
		_head.mesh = null
	_shell.mesh = shell.mesh()
	drive(0.0, 0.0, false, 0.0)


## Take the foot and head of the windscreen from the body's sections, including
## the coupe's two panes. The roadster has only the separate frame built by the kit.
func _glasshouse(s: Models.Shape, model: String, paint: Color, stripe: Color, style: Array) -> void:
	var kind: String = Models.PLAYER_BODIES[model]
	var sculpt: Dictionary = Models.SCULPT.get(kind, {})
	var low: Vector3
	var high: Vector3
	var sections: Array = []
	if sculpt.is_empty():
		var p := Models.spec(kind)
		low = Vector3(p.gw0, p.cowl_y, p.cowl_z)
		high = Vector3(p.gw1, p.roof_y, p.roof_z0)
		sections.append([-p.L * 0.5 + p.nose_in, 0, p.nose - 0.04, p.nose, p.W])
	else:
		if model == "mjata":
			low = Models.MJATA_FOOT
			high = Models.MJATA_HEADER
		else:
			var start: Array = sculpt.house[0]
			low = Vector3(start[3], start[2], start[0])
			for row: Array in sculpt.house:
				if row[5] != "ws":
					high = Vector3(row[4], row[2], row[0])
					break
		for row: Array in sculpt.lower:
			if row[0] < low.z - 0.04:
				sections.append(row)
	sections.append([low.z + 0.03, 0, low.y - 0.015, low.y, low.x + 0.04])
	glass_low = low
	glass_high = high
	glass_opening.clear()
	var height := minf(0.245, (high.y - low.y) * 0.54) + (0.032 if model == "kadilak" else 0.0)
	eye = Vector3(-low.x * 0.42, low.y + height, maxf(low.z + 0.99, high.z + 0.34))
	_bonnet(s, sections, model, paint, stripe)
	var lining := _finish(style[PAD])
	var colour := _finish(paint, PAINT_GLOW)
	var open := model == "mjata"
	var low_door := model in LEFT_PILLARS
	for side: float in [-1.0, 1.0]:
		var foot := Vector3(side * low.x, low.y, low.z)
		var edge := Vector3(side * high.x, high.y, high.z)
		var pillar: float = LEFT_PILLARS[model] if low_door and side < 0 else style[PILLAR]
		_beam(s, foot, edge, pillar, colour if open else lining)
		if model in ["bolonez", "paszat", "kadilak", "hatch"]:
			var offset := Vector3(-side * 0.024, 0, 0.013)
			_beam(s, foot + offset, edge + offset, 0.014, _finish(SILVER if model == "kadilak" else style[TRIM], TRIM_GLOW))
		if model in ["bolonez", "paszat"]:
			# Quarter-light divider at the forward corner of the door.
			_beam(s, foot + Vector3.BACK * (0.24 if model == "bolonez" else 0.38), edge, 0.024, lining)
		var door_end := Vector3(foot.x, foot.y + (-0.055 if low_door and side < 0 else 0.025), eye.z + 0.1)
		_beam(s, foot, door_end, DOOR_WIDTH, colour if open else lining)
		if side < 0:
			_door_panel(s, foot, door_end, lining)
		if not open:
			_beam(s, edge, edge + Vector3.BACK, 0.054, lining)
		elif _rich:
			_beam(s, foot + Vector3.UP * 0.032, edge, 0.015, _finish(INK))
	if open:
		s.box(Vector3(0, high.y + 0.01, high.z), Vector3(1.44, 0.03, 0.035), colour, true)
	else:
		var overlap := ROOF_JOIN + 0.002
		s.box(Vector3(0, high.y + 0.005, high.z + 0.44 - overlap * 0.5),
				Vector3(high.x * 2, 0.034, 0.88 + overlap), lining, true)
		_header(s, model, high, lining)
	# Rear view mirror kept to the passenger side, tucked against the header.
	var mirror := Vector3(0.012, high.y - 0.044, high.z + 0.02)
	s.box(mirror, Vector3(0.155, 0.048, 0.023), _finish(INK), true)
	_panel(s, mirror + Vector3.BACK * 0.012, 0.139, 0.034, _finish(Color("#8298ab"), MIRROR_GLOW))


## Start inside the beam and overlap the fascia at the foot. The panel fills only the view below the sill.
func _door_panel(s: Models.Shape, foot: Vector3, door_end: Vector3, lining: Array) -> void:
	var inset := Vector3.RIGHT * (DOOR_WIDTH * 0.5 - 0.001)
	var a := foot + inset
	var b := door_end + inset
	var bottom := eye.y - 0.85
	s.quad(a, b, Vector3(b.x, bottom, b.z), Vector3(a.x, bottom, a.z), lining, Vector3.RIGHT)


## Windscreen surrounds run from the roof to a model-specific lower edge.
## Stations are horizontal and vertical offsets per metre of viewing distance.
const HEADERS := {
	"bolonez": [0.29, 0.38, 0.38, 0.38, 0.26],
	"hatch": [0.10, 0.36, 0.46, 0.36, 0.10],
	"paszat": [0.32, 0.32, 0.32, 0.32, 0.32],
	"kadilak": [0.21, 0.34, 0.34, 0.34, 0.21],
	"gr86": [0.11, 0.43, 0.32, 0.43, 0.11],
	"tt": [0.04, 0.32, 0.39, 0.32, 0.04],
	"porsza": [0.19, 0.42, 0.36, 0.42, 0.19],
	"bawarka": [0.27, 0.29, 0.42, 0.42, 0.32],
	"mruczelago": [0.02, 0.29, 0.36, 0.29, 0.02],
}


func _header(s: Models.Shape, model: String, high: Vector3, lining: Array) -> void:
	var depth := eye.z - high.z + ROOF_JOIN
	var edges: Array[Vector3] = []
	var shade := _finish(INK if model in ["gr86", "tt", "mruczelago"] else PROFILES[model][PAD])
	for i in 5:
		var x: float = [-1.18, -0.47, 0.0, 0.47, 1.18][i]
		edges.append(eye + Vector3(x, minf(HEADERS[model][i], (high.y - eye.y) / depth), -1) * depth)
	glass_opening.append_array(edges)
	## Continue level past the picture and reach the roof rails even when the driver is off centre.
	var left := minf(eye.x - depth * HEADER_REACH, -high.x)
	var right := maxf(eye.x + depth * HEADER_REACH, high.x)
	edges.push_front(Vector3(left, edges[0].y, edges[0].z))
	edges.append(Vector3(right, edges[-1].y, edges[-1].z))
	var rise := Vector3.UP * depth * 0.62
	var trim := lining
	if model in ["kadilak", "tt"]:
		trim = _finish(SILVER, TRIM_GLOW)
	elif model in ["gr86", "mruczelago", "bawarka"]:
		trim = _finish(PROFILES[model][TRIM], TRIM_GLOW)
	for i in range(1, edges.size()):
		var prior := edges[i - 1]
		var edge := edges[i]
		s.quad(prior, edge, edge + rise, prior + rise, shade, Vector3.BACK)
		_beam(s, prior, edge, depth * 0.021, trim)


func _bonnet(s: Models.Shape, rows: Array, model: String, paint: Color, stripe: Color) -> void:
	var body := _finish(Color("#a3abb6") if model == "bawarka" else paint, PAINT_GLOW)
	var across := [-0.92, -0.66, -0.46, -0.42, -0.36, 0.0, 0.92] if model == "bawarka" else [-1.0, -0.84, -0.47, -0.12, 0.12, 0.47, 0.84, 1.0]
	var bands := _finish(stripe, PAINT_GLOW)
	var prev: Array[Vector3] = []
	for row: Array in rows:
		var line: Array[Vector3] = []
		for t: float in across:
			var y := lerpf(row[3], row[2], absf(t))
			if model == "kadilak":
				y -= 0.055 * smoothstep(1.35, 2.8, -float(row[0]))
			if model == "porsza" and absf(t) == 0.84:
				y += 0.065 * smoothstep(0.75, 1.5, -float(row[0]))
			# Roll the nose below the windscreen seal. A nearly horizontal
			# bonnet sliced through the dash as thin strips of body paint.
			var drop := 0.19 if model == "porsza" and absf(t) >= 0.84 else 0.235
			line.append(Vector3(t * float(row[4]), minf(y, eye.y - (eye.z - row[0]) * drop), row[0]))
		if not prev.is_empty():
			for i in line.size() - 1:
				var finish := bands if model in ["hatch", "tt"] and i in [2, 4] else body
				if model == "bawarka" and i in [1, 3]:
					finish = _finish(Color("#1d3f8f") if i == 1 else Color("#5aa8e6"), PAINT_GLOW)
				s.quad_flat(prev[i], prev[i + 1], line[i + 1], line[i], finish, Vector3.UP)
		prev = line


## Match the actor shader's HERO colour at full night, before its upward-face dimming.
## Both limits matter: a red frame can glare through a single channel while chrome raises the whole image.
static func _finish(colour: Color, glow := LINING_GLOW) -> Array:
	var linear := colour.srgb_to_linear()
	var tint := Vector3(linear.r, linear.g + 0.028, linear.b + 0.008)
	var luma := tint.dot(Vector3(0.2126, 0.7152, 0.0722))
	var peak := maxf(tint.x, maxf(tint.y, tint.z))
	return Models.fin(colour, INDOOR, minf(glow, minf(FINISH_LUMA_LIMIT / luma, FINISH_CHANNEL_LIMIT / peak)))


## Flat inlays face the seat and cost two triangles.
static func _panel(s: Models.Shape, at: Vector3, w: float, h: float, finish: Array) -> void:
	var x := Vector3.RIGHT * w * 0.5
	var y := Vector3.UP * h * 0.5
	s.quad(at - x - y, at + x - y, at + x + y, at - x + y, finish, Vector3.BACK)


static func _circle(a: float) -> Vector3:
	return Vector3(sin(a), cos(a), 0)


## A recessed face with a faceted bezel, also used for eyeball vents.
func _pod(s: Models.Shape, at: Vector3, r: float, edge: Color, face: Array, n := 12) -> void:
	var sides := n * 2 if _rich and n != 6 else n
	for i in sides:
		var a := _circle(TAU * i / sides) * r
		var b := _circle(TAU * (i + 1) / sides) * r
		var c := at + Vector3.BACK * 0.004
		s.quad(at + a, at + b, c + b * 0.83, c + a * 0.83, _finish(edge, TRIM_GLOW), Vector3.BACK)
		s.tri(c, c + a * 0.83, c + b * 0.83, face, Vector3.BACK)


func _clock(s: Models.Shape, at: Vector3, r: float, light: Color, live: bool, sides := 12) -> void:
	# A short barrel behind the ring closes its silhouette above the dash.
	for i in sides:
		var a := _circle(TAU * i / sides) * r
		var b := _circle(TAU * (i + 1) / sides) * r
		s.quad(at + a, at + b, at + b + Vector3.FORWARD * 0.066, at + a + Vector3.FORWARD * 0.066, _finish(INK), a + b)
	var pale: bool = _worn[0] == "hatch" or (live and _worn[0] == "gr86")
	var face := Models.fin(light, INDOOR, PALE_DIAL_GLOW) if pale else _finish(INK)
	_pod(s, at, r, SILVER if pale else light.darkened(0.4), face, sides)
	var front := at + Vector3.BACK * 0.006
	var count := 16 if _rich else 8
	for i in count + 1:
		var d := _circle(deg_to_rad(lerpf(-125, 125, float(i) / count)))
		var w := Vector3(-d.y, d.x, 0) * (0.0032 if i % 2 == 0 else 0.0021)
		s.quad(front + d * r * 0.76 - w, front + d * r * 0.76 + w, front + d * r * 0.59 + w, front + d * r * 0.59 - w,
				Models.fin(INK if pale else light, INDOOR, 1.0), Vector3.BACK)
	if live:
		gauge_face = AABB(at - Vector3(r, r, 0), Vector3(r * 2, r * 2, 0.01))
		_hand(front + Vector3.BACK * 0.003, r * 0.72)
	else:
		_beam(s, front, front + Vector3(-0.43, 0.45, 0) * r, 0.004, Models.fin(RED, INDOOR, 1.0))


func _hand(at: Vector3, length: float) -> void:
	var shape := Models.Shape.new()
	_panel(shape, Vector3.UP * length * 0.38, 0.011, length * 1.24, Models.fin(RED, INDOOR, 1.5))
	_panel(shape, Vector3.BACK * 0.001, 0.014, 0.012, Models.fin(SILVER, INDOOR, 0.7))
	_needle.mesh = shape.mesh()
	_dial = at
	_needle.position = at
	_needle.rotation = Vector3.ZERO


## Cross section of the five folds under the windscreen, from door to
## passenger side. Each pair gives the front edge's drop and depth in cm.
## The flat shelf behind the edge carries the spring in every car.
const FASCIA := {
	"bolonez": [[20, 58], [20, 66], [20, 66], [20, 66], [21, 70]],
	"mjata": [[25, 54], [21, 67], [24, 69], [21, 67], [25, 54]],
	"hatch": [[18, 61], [22, 67], [22, 67], [22, 67], [18, 61]],
	"paszat": [[19, 58], [19, 67], [19, 67], [23, 67], [23, 67]],
	"kadilak": [[21, 60], [21, 66], [21, 66], [21, 66], [21, 60]],
	"gr86": [[27, 54], [21, 66], [24, 67], [21, 66], [27, 54]],
	"tt": [[18, 57], [24, 66], [25, 68], [24, 66], [18, 57]],
	"porsza": [[17, 60], [22, 67], [25, 67], [22, 67], [17, 60]],
	"bawarka": [[22, 56], [20, 66], [20, 66], [25, 67], [22, 62]],
	"mruczelago": [[27, 55], [19, 68], [24, 67], [19, 68], [27, 55]],
}


func _fascia(s: Models.Shape, model: String, paint: Color, style: Array) -> void:
	var pad: Color = style[PAD]
	var accent: Color = style[TRIM]
	var broad := model in ["mjata", "kadilak", "hatch", "mruczelago"]
	if model in ["mjata", "hatch"]:
		accent = paint.lightened(0.13)
	var previous: Array[Vector3] = []
	var surfaces := [_finish(INK), _finish(pad), _finish(pad),
			_finish(accent, TRIM_GLOW), _finish(pad.darkened(0.26))]
	for i in 5:
		# The dash ends inside the door's beam (_glasshouse stands it at eye.x / 0.42): past it a scrap of
		# shelf and trim hung in the side window over a low door.
		var x := maxf([-0.64, -0.225, 0.0, 0.33, 1.15][i], eye.x / 0.42 + 0.02 - eye.x)
		var section: Array = FASCIA[model][i]
		var front := eye + Vector3(x, -section[0] * 0.01, -section[1] * 0.01)
		var row: Array[Vector3] = [
			eye + Vector3(x, -0.207, -1.015), eye + Vector3(x, -0.193, -0.86),
			eye + Vector3(x, -0.193, -0.726), front,
			front + Vector3(0, -0.066 if broad else -0.029, 0.018),
			front + Vector3(0, -0.35, 0.018)]
		if i == 0:
			glass_shelf = PackedVector3Array([row[0], row[1]])
		if i > 0:
			for k in 5:
				s.quad_flat(previous[k], row[k], row[k + 1], previous[k + 1], surfaces[k], Vector3.UP if k < 3 else Vector3.BACK)
		previous = row
	# Large end fittings flank the wheel. The passenger controls sit nearer
	# the driver than the pedals in the picture, on the same raised console.
	var left := eye + Vector3(-0.252, -0.257, -0.592)
	if model in ["mjata", "tt", "gr86"]:
		_vent(s, left, SILVER if model == "tt" else accent)
	elif model in ["bolonez", "paszat", "bawarka"]:
		_slats(s, left, 0.105, accent)
	elif model == "mruczelago":
		_pod(s, left, 0.058, accent, _finish(INK), 6)
	elif model == "hatch":
		_pod(s, left, 0.04, SILVER, _finish(INK), 8)
	elif model == "porsza":
		_slats(s, left, 0.114, SILVER)


func _dashboard(s: Models.Shape, model: String, paint: Color, style: Array) -> void:
	var pad: Color = style[PAD]
	var trim: Color = style[TRIM]
	var lit: Color = style[LIGHT]
	_fascia(s, model, paint, style)
	var centre := eye + Vector3(0.269, -0.268, -0.621)
	var at := eye + Vector3(0, -0.137, -0.710)
	_linear = model in ["bolonez", "kadilak"]
	match model:
		"bolonez", "kadilak":
			if model == "kadilak":
				at.x -= 0.024  # leave the passenger end clear for the toy
			_span = 0.104 if model == "bolonez" else 0.125
			var width := _span * 2.0 + 0.05
			# A low surround on the long Kadilak dial clears the passenger-side kerb.
			var height := 0.118 if model == "kadilak" else 0.124
			s.box(at + Vector3(0, height * 0.5 - 0.095, -0.033), Vector3(width + 0.032, height, 0.13), _finish(pad.darkened(0.28)))
			var front := at + Vector3(0, -0.012, 0.034)
			gauge_face = AABB(front - Vector3(width * 0.5, 0.041, 0), Vector3(width, 0.082, 0.005))
			_panel(s, front, width, 0.082, _finish(INK))
			if model == "bolonez":
				# Folded brown visor and the amber telltales under its lip.
				var top := front + Vector3(0, 0.046, -0.009)
				var lip := Vector3.RIGHT * (width * 0.5 + 0.017)
				var back := Vector3(0, -0.047, -0.102)
				s.quad(top - lip, top + lip, top + lip + back, top - lip + back, _finish(pad), Vector3.UP)
				_beam(s, top - lip, top + lip, 0.011, _finish(trim, TRIM_GLOW))
				for i in 4:
					_panel(s, front + Vector3(0.016 * i - 0.024, -0.031, 0.001), 0.01, 0.007, Models.fin(trim if i != 2 else RED, INDOOR, 0.7))
			var n := 24 if _rich else 12
			for i in n + 1:
				var x := lerpf(-_span, _span, float(i) / n)
				_panel(s, front + Vector3(x, 0.006, 0.002), 0.004, 0.026 if i % 3 == 0 else 0.012, Models.fin(lit, INDOOR, 1.1))
			_panel(s, front + Vector3(0, -0.018, 0.002), width - 0.035, 0.004, Models.fin(lit, INDOOR, 0.9))
			_hand(front + Vector3(0, -0.019, 0.004), 0.048)
			if model == "kadilak":
				_panel(s, centre + Vector3(0, 0.012, -0.005), 0.67, 0.094, _finish(trim, TRIM_GLOW))
				for i in 4:
					_panel(s, centre + Vector3(0, i * 0.015 - 0.009, -0.004), 0.67, 0.003, _finish(trim.lightened(0.23), TRIM_GLOW))
				_slats(s, centre + Vector3(0.048, 0.01, 0), 0.245, SILVER)
				return
			s.box(centre, Vector3(0.225, 0.11, 0.036), _finish(INK))
			_panel(s, centre + Vector3(0, 0.02, 0.02), 0.134, 0.015, _finish(Color("#070608")))
			for side: float in [-1.0, 1.0]:
				_pod(s, centre + Vector3(side * 0.09, 0.02, 0.02), 0.014, trim, _finish(INK), 8)
			_panel(s, centre + Vector3(0, -0.018, 0.02), 0.11, 0.013, Models.fin(lit, INDOOR, 0.85))
		"mjata":
			# A painted fascia and a curved instrument hood around the two clocks.
			s.box(centre + Vector3(0, 0.072, -0.009), Vector3(0.28, 0.024, 0.014), _finish(paint, PAINT_GLOW))
			_panel(s, centre + Vector3(0, 0.017, 0.01), 0.024, 0.022, Models.fin(RED, INDOOR, 0.62))
			for i in 10:
				var a := _circle(PI * (i * 0.1 - 0.5)) * Vector3(0.142, 0.074, 0)
				var b := _circle(PI * ((i + 1) * 0.1 - 0.5)) * Vector3(0.142, 0.074, 0)
				var hood := at + Vector3(0, -0.018, 0.012)
				var back := Vector3.FORWARD * 0.1
				s.quad(hood + a, hood + b, hood + b + back, hood + a + back, _finish(INK), a + b)
				s.tri(hood, hood + a, hood + b, _finish(pad), Vector3.BACK)
			for side: float in [-1.0, 1.0]:
				_clock(s, at + Vector3(0.063 * side, -0.018, 0.032), 0.061, lit, side < 0)
				_vent(s, centre + Vector3(0.07 * side, 0.019, 0), trim)

		"hatch":
			s.box(centre + Vector3(0.032, 0.046, 0), Vector3(0.29, 0.045, 0.037), _finish(paint, PAINT_GLOW))
			for side: float in [-1.0, 1.0]:
				_clock(s, at + Vector3(side * 0.067, -0.016, 0.034), 0.066, lit, side > 0)
			_panel(s, centre, 0.207, 0.067, _finish(INK))
			_panel(s, centre + Vector3(0, 0, 0.003), 0.13, 0.027, Models.fin(Color("#66df85"), INDOOR, 0.9))
			for i in 9:
				_panel(s, centre + Vector3((i - 4) * 0.013, 0, 0.004), 0.004, 0.016, _finish(INK))
		"paszat", "bawarka", "tt":
			if model == "paszat":
				s.box(at + Vector3(0, -0.049, -0.043), Vector3(0.33, 0.147, 0.12), _finish(INK))
				_slats(s, centre + Vector3(0.04, 0.024, 0), 0.313, trim)
			elif model == "bawarka":
				s.xform = Transform3D(Basis(Vector3.UP, -0.29), centre + Vector3(0, 0, 0.036))
				s.box(Vector3.FORWARD * 0.05, Vector3(0.24, 0.16, 0.1), _finish(pad))
				_slats(s, Vector3(0, 0.029, 0.003), 0.213, lit)
				_panel(s, Vector3(0, -0.026, 0.004), 0.115, 0.021, Models.fin(lit, INDOOR, 0.85))
				s.xform = Transform3D.IDENTITY
			else:
				for i in range(-1, 2):
					_vent(s, centre + Vector3(i * 0.099, 0.028, 0.006), SILVER)
			for side: float in [-1.0, 1.0]:
				var dial := at + Vector3(side * 0.071, -0.013 if model == "tt" else -0.016, 0.038)
				if model == "tt":
					_pod(s, dial + Vector3.FORWARD * 0.012, 0.074, SILVER, _finish(INK))
				var radius := 0.066
				if model == "bawarka":
					radius = 0.076 if side < 0 else 0.05
					dial += Vector3(0.009, 0.005 if side < 0 else -0.015, 0)
				if model == "paszat":
					# Blue rectangular instrument pockets in a wide estate binnacle.
					_panel(s, dial + Vector3.FORWARD * 0.008, 0.138, 0.108, _finish(lit.darkened(0.3), TRIM_GLOW))
					_panel(s, dial + Vector3.FORWARD * 0.006, 0.126, 0.096, _finish(INK))
					radius = 0.057
				_clock(s, dial, radius, lit, side < 0)
		"gr86", "porsza", "mruczelago":
			if model == "porsza":
				for side: float in [-1.0, 1.0]:
					_clock(s, at + Vector3(side * 0.156, -0.037, 0.012), 0.041, lit, false)
			else:
				_panel(s, centre + Vector3(0.04, 0.025, 0), 0.26, 0.06, _finish(INK))
				for i in 5:
					var key := centre + Vector3(i * 0.043 - 0.045, 0.027, 0.013)
					s.box(key, Vector3(0.019, 0.035, 0.02), _finish(trim if i % 2 == 0 else SILVER, TRIM_GLOW))
			var sides := 6 if model == "mruczelago" else 12
			for side: float in [-1.0, 1.0]:
				var flank := at + Vector3(side * 0.094, -0.026, 0.032)
				if model == "gr86":
					_panel(s, flank, 0.112, 0.077, _finish(INK))
					for i in 4:
						_panel(s, flank + Vector3(side * 0.012, i * 0.014 - 0.021, 0.003), 0.058 - i * 0.009, 0.008, Models.fin(trim, INDOOR, 0.84))
				else:
					_clock(s, flank, 0.052, lit, false, sides)
			_clock(s, at + Vector3(0, -0.005, 0.052), 0.075, lit, true, sides)


func _slats(s: Models.Shape, at: Vector3, width: float, trim: Color) -> void:
	_panel(s, at, width, 0.062, _finish(INK))
	for i in range(-1, 2):
		_panel(s, at + Vector3(0, 0.014 * i, 0.002), width - 0.02, 0.004, _finish(trim, TRIM_GLOW))
	_panel(s, at + Vector3.BACK * 0.004, 0.009, 0.062, _finish(INK))


func _vent(s: Models.Shape, at: Vector3, trim: Color) -> void:
	_pod(s, at, 0.044, trim, _finish(INK))
	for i in range(-1, 2):
		_panel(s, at + Vector3(0, 0.012 * i, 0.006), 0.054, 0.005, _finish(SILVER.darkened(0.42), TRIM_GLOW))


## A continuous folded rim. The back is never seen from the driver's seat.
func _steering(model: String, style: Array) -> ArrayMesh:
	var w := Models.Shape.new()
	var r: float = style[RADIUS]
	var grip: float = style[GRIP]
	var steel := model in ["tt", "kadilak"]
	var rim := _finish(SILVER if model == "kadilak" else Color("#743e25") if model == "porsza" else INK, TRIM_GLOW)
	var spoke := _finish(SILVER if steel else style[PAD].lightened(0.16), TRIM_GLOW)
	var n := 36 if _rich else 24
	if model == "mruczelago":
		n = 8
	elif model == "bolonez":
		n = 16
	var ring: Array[Vector3] = []
	var outline := PackedVector3Array()
	var crest := Vector3.BACK * grip * 0.55
	for i in n:
		var a := _circle(TAU * i / n)
		if model == "mruczelago":
			a.y = clampf(a.y, -0.6, 0.72)
		elif model == "gr86":
			a.y = clampf(a.y, -0.68, 0.87)
		elif model == "bolonez":
			a.x = clampf(a.x, -0.9, 0.9)
		ring.append(a)
		outline.append(a * r + crest)
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		# A rim mark is a finish on the same folded faces, including the flattened top.
		var stripe := model in ["gr86", "bawarka", "mruczelago"] and i in [0, n - 1]
		var material := _finish(style[TRIM], TRIM_GLOW) if stripe else rim
		var edge := outline[i]
		var end := outline[(i + 1) % n]
		for side: float in [-1.0, 1.0]:
			var outer := r + grip * side * 0.5
			w.quad(a * outer, b * outer, end, edge, material, Vector3.BACK + (a + b) * side)
	for angle: float in style[SPOKES]:
		var to := _circle(deg_to_rad(90.0 - angle)) * (r * 2.0)
		_beam(w, Vector3.ZERO, to, grip * (1.7 if model in ["bolonez", "gr86"] else 1.1), spoke, outline)
		if model in ["mjata", "hatch", "porsza", "gr86"]:
			var inset := Vector3.BACK * grip * 0.68
			_beam(w, inset, to + inset, grip * 0.48, _finish(style[TRIM], TRIM_GLOW), outline, 0.83)
	if model in ["mjata", "hatch", "tt", "porsza"]:
		var boss := Vector3.BACK * 0.036
		_pod(w, boss, 0.062 if model == "tt" else 0.046, SILVER if steel else style[TRIM], _finish(INK), 8)
		_panel(w, boss + Vector3.BACK * 0.006, 0.026, 0.016, _finish(style[PAD].lightened(0.35), TRIM_GLOW))
	else:
		var wide := model in ["bolonez", "paszat", "kadilak"]
		var width := 0.182 if wide else 0.105
		w.box(Vector3.ZERO, Vector3(width, 0.086, 0.06), _finish(style[PAD]))
		_panel(w, Vector3(0, 0.005, 0.032), width * 0.72, 0.026, _finish(style[TRIM], TRIM_GLOW))
		if model in ["gr86", "bawarka", "mruczelago"]:
			for side: float in [-1, 1]:
				var at := Vector3(side * 0.081, 0.017, 0.036)
				_panel(w, at, 0.034, 0.046, _finish(INK))
				_panel(w, at + Vector3.BACK * 0.002, 0.017, 0.021, _finish(style[TRIM], TRIM_GLOW))
	return w.mesh()


## A square bar. Wheel spokes end each corner on the actual rim crest, including between its stations.
## The narrower inlays stop short of that joint to leave the grip visible.
static func _beam(s: Models.Shape, a: Vector3, b: Vector3, thick: float, f: Array,
		rim := PackedVector3Array(), reach := 1.0) -> void:
	var way := (b - a).normalized()
	var u := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized() * thick * 0.5
	var v := way.cross(u).normalized() * thick * 0.5
	var ring: Array[Vector3] = [u + v, v - u, -u - v, u - v]
	var ends: Array[Vector3] = []
	for corner: Vector3 in ring:
		ends.append(b + corner if rim.is_empty() else _spoke_end(a + corner, b + corner, rim, reach))
	for i in 4:
		var c := ring[i]
		var j := (i + 1) % 4
		var d := ring[j]
		s.quad(a + c, a + d, ends[j], ends[i], f, c + d)


static func _spoke_end(start: Vector3, end: Vector3, rim: PackedVector3Array, reach: float) -> Vector3:
	var a := Vector2(start.x, start.y)
	var b := Vector2(end.x, end.y)
	for i in rim.size():
		var u := rim[i]
		var v := rim[(i + 1) % rim.size()]
		var hit: Variant = Geometry2D.segment_intersects_segment(a, b, Vector2(u.x, u.y), Vector2(v.x, v.y))
		if hit is Vector2:
			var at := a.lerp(hit, reach)
			var z := minf(end.z, u.z - 0.001) if reach == 1.0 else end.z
			return Vector3(at.x, at.y, z)
	return start


## The boar family's palette on a palm-sized toy. The flared foot, haunches
## and spring join the dash. The head's origin is at the top of the spring.
static func mascot(base: Models.Shape, head: Models.Shape, at: Vector3, rich: bool) -> void:
	base.box(at + Vector3.UP * 0.006, Vector3(0.089, 0.012, 0.073), _finish(Boar.HOOF))
	base.box(at + Vector3.UP * 0.025, Vector3(0.061, 0.028, 0.051), Models.fin(Boar.COAT, INDOOR, TOY_FUR_GLOW))
	base.box(at + Vector3.UP * 0.047, Vector3(0.016, 0.019, 0.016), _finish(SILVER, TRIM_GLOW))
	if rich:
		for i in 3:
			base.box(at + Vector3.UP * (0.041 + i * 0.005), Vector3(0.024, 0.003, 0.024), _finish(Boar.MANE))
	var fur := Models.fin(Boar.COAT_LIGHT, INDOOR, TOY_FUR_GLOW)
	var ivory := Models.fin(Boar.IVORY, INDOOR, TOY_IVORY_GLOW)
	# Wide cheeks narrowing to the pink disc.
	var prev: Array[Vector3] = []
	for ring: Vector4 in [Vector4(0.033, 0.028, 0.031, -0.032), Vector4(0.047, 0.036, 0.035, 0.009),
			Vector4(0.033, 0.026, 0.03, 0.032), Vector4(0.021, 0.015, 0.022, 0.049)]:
		var line: Array[Vector3] = []
		for i in 8:
			var d := _circle(TAU * (i + 0.5) / 8.0)
			line.append(Vector3(d.x * ring.x, ring.z + d.y * ring.y, ring.w))
		if not prev.is_empty():
			for i in 8:
				var j := (i + 1) % 8
				head.quad(prev[i], prev[j], line[j], line[i], fur, _circle(TAU * (i + 1) / 8.0))
		prev = line
	head.box(Vector3(0, 0.022, 0.05), Vector3(0.048, 0.032, 0.011), Models.fin(Boar.NOSE, INDOOR, TOY_NOSE_GLOW), true)
	for side: float in [-1.0, 1.0]:
		var ear := Vector3(side * 0.048, 0.083, -0.003)
		var tip := Vector3(side * 0.035, 0.034, 0.052)
		_spike(head, ear, Vector3(side * 0.031, 0.052, 0), 0.013, fur)
		_spike(head, tip, Vector3(side * 0.021, 0.01, 0.038), 0.007, ivory)
		head.tri(ear + Vector3(0, -0.005, 0.004), Vector3(side * 0.041, 0.059, 0.012),
				Vector3(side * 0.03, 0.063, 0.012), _finish(Boar.EAR_IN), Vector3.BACK)
		var eye_at := Vector3(side * 0.023, 0.047, 0.031)
		head.box(eye_at, Vector3(0.018, 0.018, 0.012), ivory)
		_panel(head, eye_at + Vector3(-side * 0.002, 0, 0.007), 0.01, 0.012, _finish(Boar.EYE))
		_panel(head, Vector3(side * 0.009, 0.023, 0.056), 0.008, 0.012, _finish(Boar.NOSTRIL))
		if rich:
			_panel(head, eye_at + Vector3(-0.002, 0.003, 0.008), 0.004, 0.004, Models.fin(Color.WHITE, INDOOR, 0.8))
			_panel(head, Vector3(side * 0.028, 0.033, 0.036), 0.01, 0.004, _finish(Boar.BLUSH))
	for i in 3:
		var crest := Vector3((i - 1) * 0.013, 0.062, 0.005)
		_spike(head, crest + Vector3(-0.005, 0.031 if i == 1 else 0.022, -0.01), crest, 0.009, _finish(Boar.MANE))
		if rich:
			_panel(head, crest + Vector3(0, 0.01, 0.006), 0.005, 0.004, _finish(Boar.MANE_TIP))


static func _spike(s: Models.Shape, tip: Vector3, foot: Vector3, r: float, f: Array) -> void:
	for i in 4:
		var a := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 4)
		var b := Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + 1) / 4)
		s.tri(foot + a * r, foot + b * r, tip, f, a + b)
