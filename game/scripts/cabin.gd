extends Node3D
## One fitted interior: the glasshouse, the mirror, the moving parts and the kit that the cars draw with.
## What makes a car itself (dash, doors, console, wheel, its joke) is its own script in scripts/cabins/, read when
## the car is fitted, so nine unused interiors cost the launch nothing. Only the wheel, the speed hand, the optional
## boar head and a car's own hanging charm move. All parts share the exterior's vertex format and material.
##
## A car's script (scripts/cabins/ID.gd) has:
##   const LOOK := {pad, trim, light: its colours; pillar: metres wide;
##       optional: left_pillar, pillar_trim, quarter (a second pillar this far behind the first), sill_drop,
##       painted (pillars and sills in the car's paint), open (no roof)}
##   static func build(c: Cabin, s: Shape, paint: Color, stripe: Color)   everything fixed to the car
##   static func wheel(c: Cabin, w: Shape)   the steering wheel, centred on the origin, facing +Z
##   static func charm(c: Cabin, h: Shape)   optional: what hangs under the mirror, pivot at the origin

const Models := preload("res://scripts/models.gd")
const Access := preload("res://scripts/access.gd")
const Boar := preload("res://scripts/boar_models.gd")
const Tiers := preload("res://scripts/tiers.gd")
const CARS := "res://scripts/cabins/%s.gd"
const LOCK := 130.0
const TRAVEL := 8.0
const TOY := Vector3(0.246, -0.193, -0.793)
const NECK := Vector3(0, 0.054, 0)
const WHEEL := Vector3(0, -0.301, -0.608)
## The shelf under the windscreen, from the seat: its height and its far and near edges.
const SHELF := Vector3(-0.193, -1.015, -0.726)
const INK := Color("#171923")
const SILVER := Color("#c3ccd2")
const RED := Color("#ff533a")
## The player's car paint (Models.HERO) under a roof: actor.gdshader gives a part of 8.25 almost no street-lamp light.
const INDOOR := Models.HERO + 0.25
const GLOW := 0.10
const PALE_DIAL_GLOW := 0.14
const TOY_FUR_GLOW := 0.25
const TOY_IVORY_GLOW := 0.24
const TOY_NOSE_GLOW := 0.40
const FINISH_LUMA_LIMIT := 0.080
const FINISH_CHANNEL_LIMIT := 0.090
const HEADER_REACH := 1.72
const ROOF_JOIN := 0.018
const DOOR_WIDTH := 0.068
## The charm swings up to this many degrees, and hangs at the mirror's far end, off the road ahead (per metre).
const SWING := 10.0
const HOOK := Vector3(0.19, -0.045, 0.008)

## --interiors=plain (a phone's speed comparison, dev_flags.gd): glasshouse, a bare dash, wheel and boar only.
static var plain := false

var eye := Vector3.ZERO
var rich := false
var look: Dictionary = {}
## Raw glasshouse and sightline edges so the wet pane fits this same cabin.
var glass_low: Vector3
var glass_high: Vector3
var glass_opening := PackedVector3Array()
var glass_shelf := PackedVector3Array()
var mirror: Vector3  ## The middle of the mirror's glass.
var gauge_face: AABB  ## The moving hand's full dial or strip, including its bezel.
## The left and right sill's inner top edge, windscreen end and seat end, for a door card.
var sills: Array[PackedVector3Array] = []
var _hood: Array = []
var _car: GDScript
var _worn: Array = []
var _shell: MeshInstance3D
var _wheel: MeshInstance3D
var _needle: MeshInstance3D
var _head: MeshInstance3D
var _charm: MeshInstance3D
var _swing := Vector2.ZERO
var _velocity := Vector2.ZERO
var _sway := Vector2.ZERO
var _sway_speed := Vector2.ZERO
var _linear := false
var _dial := Vector3.ZERO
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
	_charm = _part()
	_charm.hide()


func _part() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.material_override = Models.material()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


func reset_motion() -> void:
	_swing = Vector2.ZERO
	_velocity = Vector2.ZERO
	_sway = Vector2.ZERO
	_sway_speed = Vector2.ZERO
	_head.basis = _face
	_charm.basis = Basis.IDENTITY


## Spring in degrees. Substep at low FPS, and discard a pause instead of integrating it.
func drive(steer: float, speed: float, brakes: bool, dt: float) -> void:
	_wheel.basis = _rim * Basis(Vector3.BACK, deg_to_rad(LOCK) * clampf(steer, -1.0, 1.0))
	var fraction := clampf(absf(speed) * 3.6 / 180.0, 0.0, 1.0)
	if _linear:
		_needle.position = _dial + Vector3.RIGHT * lerpf(-_span, _span, fraction)
	else:
		_needle.rotation.z = deg_to_rad(lerpf(125.0, -125.0, fraction))
	if not _head.visible and not _charm.visible:
		return
	if Access.calm or dt > 0.25:
		reset_motion()
		return
	var turn := steer * minf(absf(speed) / 9.0, 1.0)
	var stop := brakes and speed > 0.5
	var target := Vector2(-6.5 if stop else 0.0, -turn * 5.0)
	var hang := Vector2(11.0 if stop else 0.0, -turn * 12.0)
	var steps := maxi(1, ceili(dt * 90.0))
	var h := dt / steps
	for i in steps:
		_velocity += ((target - _swing) * 190.0 - _velocity * 10.0) * h
		_swing = (_swing + _velocity * h).limit_length(TRAVEL)
		_sway_speed += ((hang - _sway) * 46.0 - _sway_speed * 2.2) * h
		_sway = (_sway + _sway_speed * h).limit_length(SWING)
	_head.basis = Basis.from_euler(Vector3(deg_to_rad(_swing.x), 0, deg_to_rad(_swing.y))) * _face
	_charm.basis = Basis.from_euler(Vector3(deg_to_rad(_sway.x), 0, deg_to_rad(_sway.y)))


static func detailed(level := Tiers.level) -> bool:
	return not Tiers.blocks and level != Tiers.BLOCKS and level >= Tiers.MEDIUM


static func has(model: String) -> bool:
	return ResourceLoader.exists(CARS % model)


## The cars read so far: a second visit to the garage costs nothing.
static var _read := {}
static var _reading := {}


static func ready(model: String) -> bool:
	return _read.has(model)


## Read a car's script on a worker. The engine reads models.gd again for its types, 0.07 s in the cloud and longer on
## a phone, so eye_view.gd waits for this behind the title's or the garage's cover. Taken a frame after it is in, or the
## request's load token can stay in memory for good (load_yield.gd late_more, TD-22).
static func read(model: String, tree: SceneTree) -> void:
	var path := CARS % model
	# A second request for the same car waits for the first: each one to the engine needs its own answer taken.
	while _reading.has(model):
		await tree.process_frame
	if ready(model) or ResourceLoader.load_threaded_request(path) != OK:
		return
	_reading[model] = true
	while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await tree.process_frame
	await tree.process_frame
	_read[model] = ResourceLoader.load_threaded_get(path)
	_reading.erase(model)


## A flat board with the outline of this car's own dash, for `plain`: it hides the same road, so the comparison
## measures the interior and not the street behind it.
func _bare(s: Models.Shape, own: Models.Shape) -> void:
	const STEP := 0.05
	const DEPTH := 0.70
	var tops := PackedFloat32Array()
	tops.resize(53)
	tops.fill(-1.3)
	for i in range(0, own.pos.size(), 3):
		var seen: Array[Vector2] = []
		for k in 3:
			var p := own.pos[i + k] - eye
			if p.z > -0.1:
				break
			seen.append(Vector2(p.x, p.y) / -p.z)
		if seen.size() < 3 or maxf(seen[0].y, maxf(seen[1].y, seen[2].y)) > 0.1:
			continue  # behind the driver, or up at the roof
		for k in 3:
			var a := seen[k]
			var b := seen[(k + 1) % 3]
			for column in range(maxi(0, ceili((minf(a.x, b.x) + 1.1) / STEP)), mini(52, floori((maxf(a.x, b.x) + 1.1) / STEP)) + 1):
				var t := 0.5 if is_equal_approx(a.x, b.x) else (column * STEP - 1.1 - a.x) / (b.x - a.x)
				tops[column] = maxf(tops[column], lerpf(a.y, b.y, clampf(t, 0.0, 1.0)))
	for i in tops.size() - 1:
		var left := i * STEP - 1.1
		var at := eye + Vector3.FORWARD * DEPTH
		s.quad(at + Vector3(left, tops[i], 0) * DEPTH, at + Vector3(left + STEP, tops[i + 1], 0) * DEPTH,
				at + Vector3(left + STEP, -1.3, 0) * DEPTH, at + Vector3(left, -1.3, 0) * DEPTH, finish(look.pad), Vector3.BACK)


func fitted(model: String, paint: Color, stripe: Color, toy := false, fine := detailed()) -> bool:
	return not _worn.is_empty() and _worn[0] == model and _worn[1] == paint and _worn[2] == stripe \
			and _head.visible == toy and rich == fine


## Keep the hand and toy in the same clear part of the view across different seat heights.
func fit(model: String, paint: Color, stripe: Color, toy := false, fine := detailed()) -> void:
	if fitted(model, paint, stripe, toy, fine):
		return
	var equip := toy and not _head.visible
	_worn = [model, paint, stripe]
	rich = fine
	if not ready(model):
		_read[model] = load(CARS % model)
	_car = _read[model]
	look = _car.LOOK
	_linear = false
	var shell := Models.Shape.new()
	_glasshouse(shell, model, paint)
	print("cabin: %s %s" % [model, "plain" if plain else "own"])
	if plain:
		var own := Models.Shape.new()
		_car.build(self, own, paint, stripe)
		_bare(shell, own)
	else:
		_car.build(self, shell, paint, stripe)
	var wheel := Models.Shape.new()
	_car.wheel(self, wheel)
	_wheel.mesh = wheel.mesh()
	# Leave the whole instrument above the rim, even as the spokes sweep past.
	_wheel.position = eye + WHEEL
	_head.visible = toy
	_charm.visible = not plain and _car.has_method("charm")
	reset_motion()
	if _charm.visible:
		var hung := Models.Shape.new()
		_car.charm(self, hung)
		_charm.mesh = hung.mesh()
		_charm.position = mirror + HOOK * (eye.z - mirror.z)
	else:
		_charm.mesh = null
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
func _glasshouse(s: Models.Shape, model: String, paint: Color) -> void:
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
	_hood = sections
	var pad: Color = look.pad
	var lining := finish(paint if look.get("painted", false) else pad)
	var open: bool = look.get("open", false)
	sills.clear()
	for side: float in [-1.0, 1.0]:
		var foot := Vector3(side * low.x, low.y, low.z)
		var edge := Vector3(side * high.x, high.y, high.z)
		var pillar: float = look.get("left_pillar", look.pillar) if side < 0 else look.pillar
		# A tall roof's pillar ends at the level roof edge, or it would stand in front of it.
		var head := edge
		if not open:
			var rise := edge - foot
			var over := (edge.y - eye.y) - ROOF_EDGE * (eye.z - edge.z)
			head = edge - rise * clampf(over / (rise.y + ROOF_EDGE * rise.z), 0.0, 1.0)
		beam(s, foot, head, pillar, lining)
		if look.has("pillar_trim"):
			var offset := Vector3(-side * 0.024, 0, 0.013)
			beam(s, foot + offset, head + offset, 0.014, finish(look.pillar_trim))
		if look.has("quarter"):
			beam(s, foot + Vector3.BACK * float(look.quarter), edge, 0.024, lining)
		var drop: float = look.get("sill_drop", -0.025) if side < 0 else -0.025
		var door_end := Vector3(foot.x, foot.y - drop, eye.z + 0.1)
		beam(s, foot, door_end, DOOR_WIDTH, lining)
		var inset := Vector3.LEFT * side * (DOOR_WIDTH * 0.5 - 0.001)
		var bottom := eye.y - 0.85
		var a := foot + inset
		var b := door_end + inset
		sills.append(PackedVector3Array([a, b]))
		if side < 0:
			# The panel fills only the view below the sill.
			s.quad(a, b, Vector3(b.x, bottom, b.z), Vector3(a.x, bottom, a.z), finish(pad), Vector3.RIGHT)
		if not open:
			# Its lower face stays at the roof's height, so no step shows beside the level front edge.
			var rail := edge + Vector3.UP * 0.027
			beam(s, rail, rail + Vector3.BACK, 0.054, finish(ROOF))
		elif rich:
			beam(s, foot + Vector3.UP * 0.032, edge, 0.015, finish(INK))
	if open:
		s.box(Vector3(0, high.y + 0.01, high.z), Vector3(1.44, 0.03, 0.035), finish(ROOF), true)
	else:
		var overlap := ROOF_JOIN + 0.002
		s.box(Vector3(0, high.y + 0.005, high.z + 0.44 - overlap * 0.5),
				Vector3(high.x * 2, 0.034, 0.88 + overlap), finish(ROOF), true)
		_header(s, high)
	# The same place in every driver's view, just ahead of the roof's edge and under a low roof.
	var ahead := eye.z - high.z - 0.022
	var top := INF if open else (high.y - 0.012 - eye.y) / ahead - MIRROR_HALF.y
	mirror = eye + Vector3(MIRROR.x, minf(MIRROR.y, top), -1.0) * ahead
	glass_shelf = PackedVector3Array([eye + Vector3(sills[0][0].x - eye.x, SHELF.x - 0.014, SHELF.y),
			eye + Vector3(sills[0][0].x - eye.x, SHELF.x, -0.86)])


## The mirror's middle and half size, per metre ahead of the eye: over the road's sky, in the gap that the game's own
## buttons leave at the top (view button on its left, music on its right, the job line under both).
const MIRROR := Vector2(0.55, 0.35)
const MIRROR_HALF := Vector2(0.20, 0.07)
## The roof's edge over the windscreen, per metre ahead of the eye: one level line in one quiet dark in every car (F,
## 1 January 2027), just under the picture's top at rest, or at the roof itself where a body sits lower.
const ROOF_EDGE := 0.415
const ROOF := Color("#23252d")


func _header(s: Models.Shape, high: Vector3) -> void:
	var depth := eye.z - high.z + ROOF_JOIN
	var level := eye.y + minf(ROOF_EDGE * depth, high.y - eye.y)
	# Level past the picture, and out to the roof rails even when the driver is off centre.
	var left := Vector3(minf(eye.x - depth * HEADER_REACH, -high.x), level, eye.z - depth)
	var right := Vector3(maxf(eye.x + depth * HEADER_REACH, high.x), level, left.z)
	glass_opening.append_array([left, right])
	var rise := Vector3.UP * depth * 0.62
	s.quad(left, right, right + rise, left + rise, finish(ROOF), Vector3.BACK)
	beam(s, left, right, depth * 0.021, finish(ROOF))


## The short stem from the mirror's top up to the roof.
func mirror_arm(s: Models.Shape, colour: Color) -> void:
	var ahead := eye.z - mirror.z
	beam(s, mirror + Vector3(0, 0.05 * ahead, -0.010), mirror + Vector3(0, 0.15 * ahead, -0.010), 0.014, finish(colour))


## The street behind in the mirror: sky, a row of houses and the road running away. Draw the mirror's frame around it.
func mirror_glass(s: Models.Shape, half := Vector2(0.18, 0.05)) -> void:
	var ahead := eye.z - mirror.z
	var w := half.x * 2.0 * ahead
	var h := half.y * ahead
	panel(s, mirror + Vector3(0, h * 0.45, 0), w, h * 1.1, finish(Color("#6b8093"), 0.0))
	panel(s, mirror + Vector3(0, -h * 0.55, 0), w, h * 0.9, finish(Color("#4b535d"), 0.0))
	var houses := finish(Color("#465060"), 0.0)
	for block: Vector3 in [Vector3(-0.41, 0.18, 0.72), Vector3(-0.245, 0.15, 0.46), Vector3(-0.11, 0.12, 0.24),
			Vector3(0.12, 0.10, 0.20), Vector3(0.25, 0.16, 0.52), Vector3(0.415, 0.17, 0.66)]:
		panel(s, mirror + Vector3(w * block.x, h * (block.z * 0.5 - 0.1), 0.0006), w * block.y, h * block.z, houses)
	var road := finish(Color("#2c323b"), 0.0)
	var far := mirror + Vector3(0, -h * 0.1, 0.0007)
	s.quad(far + Vector3.LEFT * w * 0.03, far + Vector3.RIGHT * w * 0.03, mirror + Vector3(w * 0.30, -h, 0.0007),
			mirror + Vector3(-w * 0.30, -h, 0.0007), road, Vector3.BACK)


## The bonnet seen over the dash. `across` are stations from -1 to 1 of its half width, `finishes` one per strip between
## them, `drops` the slope under the eye that each station stays below (0.235 hides it, 0.17 shows it over the dash).
func bonnet(s: Models.Shape, across: Array, finishes: Array, drops: Array) -> void:
	var prev: Array[Vector3] = []
	for row: Array in _hood:
		var line: Array[Vector3] = []
		for i in across.size():
			var t: float = across[i]
			var y := lerpf(row[3], row[2], absf(t))
			line.append(Vector3(t * float(row[4]), minf(y, eye.y - (eye.z - row[0]) * float(drops[i])), row[0]))
		if not prev.is_empty():
			for i in line.size() - 1:
				s.quad_flat(prev[i], prev[i + 1], line[i + 1], line[i], finishes[i], Vector3.UP)
		prev = line


## Match the actor shader's HERO colour at full night, before its upward-face dimming.
## Both limits matter: a red frame can glare through a single channel while chrome raises the whole image.
static func finish(colour: Color, glow := GLOW) -> Array:
	var linear := colour.srgb_to_linear()
	var tint := Vector3(linear.r, linear.g + 0.028, linear.b + 0.008)
	var luma := tint.dot(Vector3(0.2126, 0.7152, 0.0722))
	var peak := maxf(tint.x, maxf(tint.y, tint.z))
	return Models.fin(colour, INDOOR, minf(glow, minf(FINISH_LUMA_LIMIT / luma, FINISH_CHANNEL_LIMIT / peak)))


## Something that shines by itself: a dial's marks, a display, a warning light. check_cabin.gd adds up all of a car's
## lamps as the driver sees them, so a few small ones are fine and a shining dash is not.
static func lamp(colour: Color, glow := 1.0) -> Array:
	return Models.fin(colour, INDOOR, glow)


## Flat inlays face the seat and cost two triangles.
static func panel(s: Models.Shape, at: Vector3, w: float, h: float, finish: Array) -> void:
	var x := Vector3.RIGHT * w * 0.5
	var y := Vector3.UP * h * 0.5
	s.quad(at - x - y, at + x - y, at + x + y, at - x + y, finish, Vector3.BACK)


static func circle(a: float) -> Vector3:
	return Vector3(sin(a), cos(a), 0)


## A recessed face with a faceted bezel, also used for eyeball vents.
func pod(s: Models.Shape, at: Vector3, r: float, edge: Color, face: Array, n := 12) -> void:
	var sides := n * 2 if rich and n != 6 else n
	for i in sides:
		var a := circle(TAU * i / sides) * r
		var b := circle(TAU * (i + 1) / sides) * r
		var c := at + Vector3.BACK * 0.004
		s.quad(at + a, at + b, c + b * 0.83, c + a * 0.83, finish(edge), Vector3.BACK)
		s.tri(c, c + a * 0.83, c + b * 0.83, face, Vector3.BACK)


## A round clock on a short barrel. `marks` shine, `face` is dark or, for a white dial, pale(); `live` gives it the speed hand.
func clock(s: Models.Shape, at: Vector3, r: float, edge: Color, marks: Array, face: Array, live: bool, sides := 12) -> void:
	# A short barrel behind the ring closes its silhouette above the dash.
	for i in sides:
		var a := circle(TAU * i / sides) * r
		var b := circle(TAU * (i + 1) / sides) * r
		s.quad(at + a, at + b, at + b + Vector3.FORWARD * 0.066, at + a + Vector3.FORWARD * 0.066, finish(INK), a + b)
	pod(s, at, r, edge, face, sides)
	var front := at + Vector3.BACK * 0.006
	var count := 16 if rich else 8
	for i in count + 1:
		var d := circle(deg_to_rad(lerpf(-125, 125, float(i) / count)))
		var w := Vector3(-d.y, d.x, 0) * (0.0032 if i % 2 == 0 else 0.0021)
		s.quad(front + d * r * 0.76 - w, front + d * r * 0.76 + w, front + d * r * 0.59 + w, front + d * r * 0.59 - w,
				marks, Vector3.BACK)
	if live:
		gauge_face = AABB(at - Vector3(r, r, 0), Vector3(r * 2, r * 2, 0.01))
		_hand(front + Vector3.BACK * 0.003, r * 0.72)
	else:
		beam(s, front, front + Vector3(-0.43, 0.45, 0) * r, 0.004, lamp(RED))


static func pale(colour: Color) -> Array:
	return lamp(colour, PALE_DIAL_GLOW)


## A strip speedometer: the hand slides `span` metres each way from `at`, over a face of this width and height.
func strip_hand(at: Vector3, span: float, width: float, height: float, length := 0.048) -> void:
	_linear = true
	_span = span
	gauge_face = AABB(at - Vector3(width * 0.5, height * 0.5, 0), Vector3(width, height, 0.005))
	_hand(at + Vector3(0, -0.019, 0.004), length)


func _hand(at: Vector3, length: float) -> void:
	var shape := Models.Shape.new()
	panel(shape, Vector3.UP * length * 0.38, 0.011, length * 1.24, lamp(RED, 1.5))
	panel(shape, Vector3.BACK * 0.001, 0.014, 0.012, lamp(SILVER, 0.7))
	_needle.mesh = shape.mesh()
	_dial = at
	_needle.position = at
	_needle.rotation = Vector3.ZERO


## A folded dash from door to passenger side: each station is the shelf and everything under it, given as
## [x, [y, z], [y, z], ...] from the eye, far edge first, every station with as many folds; `surfaces` has one
## finish per fold. The first and last stations end inside the doors by themselves.
func fascia(s: Models.Shape, stations: Array, surfaces: Array, shelf_folds := 2) -> void:
	var previous: Array[Vector3] = []
	for i in stations.size():
		var station: Array = stations[i]
		# Past the door's beam a scrap of shelf and trim hung in the side window over a low door.
		var x := clampf(station[0], sills[0][0].x + 0.02 - eye.x - DOOR_WIDTH * 0.5, sills[1][0].x + 0.02 - eye.x)
		var row: Array[Vector3] = []
		for fold: Array in station.slice(1):
			row.append(eye + Vector3(x, fold[0], fold[1]))
		if not previous.is_empty():
			for k in row.size() - 1:
				s.quad_flat(previous[k], row[k], row[k + 1], previous[k + 1], surfaces[k],
						Vector3.UP if k < shelf_folds else Vector3.BACK)
		previous = row


func slats(s: Models.Shape, at: Vector3, width: float, trim: Color) -> void:
	panel(s, at, width, 0.062, finish(INK))
	for i in range(-1, 2):
		panel(s, at + Vector3(0, 0.014 * i, 0.002), width - 0.02, 0.004, finish(trim))
	panel(s, at + Vector3.BACK * 0.004, 0.009, 0.062, finish(INK))


func vent(s: Models.Shape, at: Vector3, trim: Color) -> void:
	pod(s, at, 0.044, trim, finish(INK))
	for i in range(-1, 2):
		panel(s, at + Vector3(0, 0.012 * i, 0.006), 0.054, 0.005, finish(SILVER.darkened(0.42)))


## A continuous folded rim; the back is never seen from the driver's seat. `outline` is the wheel's shape, one unit
## across its radius, clockwise from the top (round() makes one). `marked` sides take `mark`. Returns the crest that
## spoke() ends its bars on.
func rim(w: Models.Shape, outline: Array[Vector3], r: float, grip: float, colour: Color, marked: Array = [], mark := RED) -> PackedVector3Array:
	var crest := PackedVector3Array()
	for a in outline:
		crest.append(a * r + Vector3.BACK * grip * 0.55)
	var n := outline.size()
	for i in n:
		var a := outline[i]
		var b := outline[(i + 1) % n]
		for side: float in [-1.0, 1.0]:
			var outer := r + grip * side * 0.5
			w.quad(a * outer, b * outer, crest[(i + 1) % n], crest[i], finish(mark if i in marked else colour),
					Vector3.BACK + (a + b) * side)
	return crest


## A wheel's outline of `n` sides, cut flat at these limits (left and right, bottom, top).
static func round_rim(n: int, side := 1.0, bottom := 1.0, top := 1.0) -> Array[Vector3]:
	var ring: Array[Vector3] = []
	for i in n:
		var a := circle(TAU * i / n)
		ring.append(Vector3(clampf(a.x, -side, side), clampf(a.y, -bottom, top), 0))
	return ring


## A spoke from the hub at this many degrees, counterclockwise from the right, to the rim's crest.
func spoke(w: Models.Shape, crest: PackedVector3Array, angle: float, thick: float, f: Array, lift := 0.0, reach := 1.0) -> void:
	var from := Vector3.BACK * lift
	beam(w, from, circle(deg_to_rad(90.0 - angle)) * 0.6 + from, thick, f, crest, reach)


## A square bar. Wheel spokes end each corner on the actual rim crest, including between its stations.
## The narrower inlays stop short of that joint to leave the grip visible.
static func beam(s: Models.Shape, a: Vector3, b: Vector3, thick: float, f: Array,
		crest := PackedVector3Array(), reach := 1.0) -> void:
	var way := (b - a).normalized()
	var u := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized() * thick * 0.5
	var v := way.cross(u).normalized() * thick * 0.5
	var ring: Array[Vector3] = [u + v, v - u, -u - v, u - v]
	var ends: Array[Vector3] = []
	for corner: Vector3 in ring:
		ends.append(b + corner if crest.is_empty() else _spoke_end(a + corner, b + corner, crest, reach))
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
	base.box(at + Vector3.UP * 0.006, Vector3(0.089, 0.012, 0.073), finish(Boar.HOOF))
	base.box(at + Vector3.UP * 0.025, Vector3(0.061, 0.028, 0.051), Models.fin(Boar.COAT, INDOOR, TOY_FUR_GLOW))
	base.box(at + Vector3.UP * 0.047, Vector3(0.016, 0.019, 0.016), finish(SILVER))
	if rich:
		for i in 3:
			base.box(at + Vector3.UP * (0.041 + i * 0.005), Vector3(0.024, 0.003, 0.024), finish(Boar.MANE))
	var fur := Models.fin(Boar.COAT_LIGHT, INDOOR, TOY_FUR_GLOW)
	var ivory := Models.fin(Boar.IVORY, INDOOR, TOY_IVORY_GLOW)
	# Wide cheeks narrowing to the pink disc.
	var prev: Array[Vector3] = []
	for ring: Vector4 in [Vector4(0.033, 0.028, 0.031, -0.032), Vector4(0.047, 0.036, 0.035, 0.009),
			Vector4(0.033, 0.026, 0.03, 0.032), Vector4(0.021, 0.015, 0.022, 0.049)]:
		var line: Array[Vector3] = []
		for i in 8:
			var d := circle(TAU * (i + 0.5) / 8.0)
			line.append(Vector3(d.x * ring.x, ring.z + d.y * ring.y, ring.w))
		if not prev.is_empty():
			for i in 8:
				var j := (i + 1) % 8
				head.quad(prev[i], prev[j], line[j], line[i], fur, circle(TAU * (i + 1) / 8.0))
		prev = line
	head.box(Vector3(0, 0.022, 0.05), Vector3(0.048, 0.032, 0.011), Models.fin(Boar.NOSE, INDOOR, TOY_NOSE_GLOW), true)
	for side: float in [-1.0, 1.0]:
		var ear := Vector3(side * 0.048, 0.083, -0.003)
		var tip := Vector3(side * 0.035, 0.034, 0.052)
		_spike(head, ear, Vector3(side * 0.031, 0.052, 0), 0.013, fur)
		_spike(head, tip, Vector3(side * 0.021, 0.01, 0.038), 0.007, ivory)
		head.tri(ear + Vector3(0, -0.005, 0.004), Vector3(side * 0.041, 0.059, 0.012),
				Vector3(side * 0.03, 0.063, 0.012), finish(Boar.EAR_IN), Vector3.BACK)
		var eye_at := Vector3(side * 0.023, 0.047, 0.031)
		head.box(eye_at, Vector3(0.018, 0.018, 0.012), ivory)
		panel(head, eye_at + Vector3(-side * 0.002, 0, 0.007), 0.01, 0.012, finish(Boar.EYE))
		panel(head, Vector3(side * 0.009, 0.023, 0.056), 0.008, 0.012, finish(Boar.NOSTRIL))
		if rich:
			panel(head, eye_at + Vector3(-0.002, 0.003, 0.008), 0.004, 0.004, Models.fin(Color.WHITE, INDOOR, 0.8))
			panel(head, Vector3(side * 0.028, 0.033, 0.036), 0.01, 0.004, finish(Boar.BLUSH))
	for i in 3:
		var crest := Vector3((i - 1) * 0.013, 0.062, 0.005)
		_spike(head, crest + Vector3(-0.005, 0.031 if i == 1 else 0.022, -0.01), crest, 0.009, finish(Boar.MANE))
		if rich:
			panel(head, crest + Vector3(0, 0.01, 0.006), 0.005, 0.004, finish(Boar.MANE_TIP))


static func _spike(s: Models.Shape, tip: Vector3, foot: Vector3, r: float, f: Array) -> void:
	for i in 4:
		var a := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 4)
		var b := Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + 1) / 4)
		s.tri(foot + a * r, foot + b * r, tip, f, a + b)
