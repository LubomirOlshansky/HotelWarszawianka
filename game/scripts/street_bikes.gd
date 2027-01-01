extends RefCounted
## The four ridden bikes for the street lens, facing -Z. Use the traffic palette and rider bits
## directly so the lens family needs neither a material variant nor the generic figure swap.

const Models := preload("res://scripts/models.gd")
const Bikes := preload("res://scripts/bike_riders.gd")
const Moto := preload("res://scripts/moto_models.gd")

## Front and rear axle Z, tyre radius, and the rear tread width. The stance matches the far bodies.
const AXLES := [
	Vector4(-0.62, 0.62, 0.22, 0.13), Vector4(-0.62, 0.62, 0.22, 0.13),
	Vector4(-0.70, 0.70, 0.30, 0.25), Vector4(-0.92, 0.72, 0.30, 0.22),
]
const GRIPS := [
	Vector3(0.29, 1.03, -0.48), Vector3(0.29, 1.03, -0.48),
	Vector3(0.25, 0.96, -0.47), Vector3(0.42, 1.34, -0.51),
]
const FEET := [
	Vector3(0.15, 0.42, -0.19), Vector3(0.15, 0.42, -0.19),
	Vector3(0.23, 0.49, 0.35), Vector3(0.26, 0.47, -0.48),
]


## The street lens draws the road up to 14 cm higher than it lies (ground.gdshader LENS_LIFT): a car's tyre loses its
## foot to that, a moped's small wheel half of itself. These bodies are seen through that lens only, so they stand higher.
const LIFT := 0.1


## Keep the shape order even where frames are shared. The shader handles night and brake lights.
static func shapes(_night: bool) -> Array[Models.Shape]:
	var out: Array[Models.Shape] = []
	for kind in AXLES.size():
		var s := Models.Shape.new()
		var ax: Vector4 = AXLES[kind]
		var grip: Vector3 = GRIPS[kind]
		_wheel(s, ax.x, ax.z, 0.12 if kind != Bikes.CHOPPER else 0.10)
		_wheel(s, ax.y, ax.z, ax.w)
		_running_gear(s, kind, ax, grip)
		match kind:
			Bikes.SCIGACZ: _sport(s)
			Bikes.CHOPPER: _chopper(s)
			_: _step_through(s, kind == Bikes.DOSTAWA)
		_rider(s, kind, grip)
		for i in s.pos.size():
			s.pos[i].y += LIFT
		out.append(s)
	return out


## Most parts use both the colour and the actor tag of the original bikes.
static func _ink(name: String, mark := 0.0) -> Array:
	var pair: Array = Bikes.COLOURS[name]
	return Models.fin(pair[0], pair[1], mark)


## Flat octagonal sidewalls keep the wide rear tread clear from behind. The inset-looking
## hub is a small plate, separated from the sidewall so it remains stable through a lean.
static func _wheel(s: Models.Shape, z: float, r: float, width: float) -> void:
	var tyre := _ink("tyre")
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var centre := Vector3(0, r, z)
	for k in 8:
		var theta := TAU * k / 8.0
		var edge := centre + Vector3(0, cos(theta), sin(theta)) * r
		a.append(edge + Vector3.LEFT * width * 0.5)
		b.append(edge + Vector3.RIGHT * width * 0.5)
	for k in 8:
		var j := (k + 1) % 8
		s.quad(a[k], a[j], b[j], b[k], tyre, (a[k] + b[j]) * 0.5 - centre)
	for k in range(1, 7):
		s.tri(a[0], a[k], a[k + 1], tyre, Vector3.LEFT)
		s.tri(b[0], b[k], b[k + 1], tyre, Vector3.RIGHT)
	for side: float in [-1.0, 1.0]:
		var x := side * (width * 0.5 + 0.014)
		s.side_rect(x, side, r - r * 0.29, r + r * 0.29, z - r * 0.33, z + r * 0.33, _ink("metal"))


## Hexagonal sections [z, half width, bottom, top] give each body panel broad sides and shoulders.
static func _hull(s: Models.Shape, rows: Array[Vector4], f: Array) -> void:
	var rings: Array[PackedVector3Array] = []
	for row: Vector4 in rows:
		var w := row.y
		var shoulder := lerpf(row.z, row.w, 0.65)
		rings.append(PackedVector3Array([
			Vector3(-w, row.z, row.x), Vector3(w, row.z, row.x), Vector3(w, shoulder, row.x),
			Vector3(w * 0.63, row.w, row.x), Vector3(-w * 0.63, row.w, row.x), Vector3(-w, shoulder, row.x),
		]))
	for j in rings.size() - 1:
		var a := rings[j]
		var b := rings[j + 1]
		var centre := Vector3(0, (rows[j].z + rows[j].w + rows[j + 1].z + rows[j + 1].w) * 0.25, 0)
		for k in 6:
			var next := (k + 1) % 6
			var outward := (a[k] + a[next] + b[k] + b[next]) * 0.25 - centre
			outward.z = 0.0
			s.quad(a[k], a[next], b[next], b[k], f, outward)
	for j: int in [0, rings.size() - 1]:
		var ring := rings[j]
		var end := Vector3.FORWARD if j == 0 else Vector3.BACK
		for k in range(1, 5):
			s.tri(ring[0], ring[k], ring[k + 1], f, end)


## A tapered square section at each station keeps bends continuous at knees, elbows and pipes.
static func _joint(s: Models.Shape, points: Array[Vector3], radii: Vector3, f: Array, tip: Array = [],
		covered_root := false) -> void:
	var rings: Array[PackedVector3Array] = []
	var axis := (points[-1] - points[0]).normalized()
	var guide := Vector3.RIGHT if absf(axis.x) < 0.70 else Vector3.UP
	for i in points.size():
		var a := points[maxi(0, i - 1)]
		var b := points[mini(points.size() - 1, i + 1)]
		var along := (b - a).normalized()
		var u := (guide - along * guide.dot(along)).normalized() * radii[i]
		var v := along.cross(u)
		var p := points[i]
		rings.append(PackedVector3Array([p - u - v, p + u - v, p + u + v, p - u + v]))
	for i in rings.size() - 1:
		var a := rings[i]
		var b := rings[i + 1]
		var mid := (points[i] + points[i + 1]) * 0.5
		for k in 4:
			var j := (k + 1) % 4
			s.quad(a[k], a[j], b[j], b[k], f, (a[k] + a[j] + b[k] + b[j]) * 0.25 - mid)
	for i: int in [0, rings.size() - 1]:
		if i == 0 and covered_root:
			continue
		var r := rings[i]
		var n := points[0] - points[1] if i == 0 else points[-1] - points[-2]
		s.quad(r[0], r[1], r[2], r[3], tip if i > 0 and not tip.is_empty() else f, n)


## A three-facet mudguard with a shallow folded underside, clear of the tread at the crown.
static func _guard(s: Models.Shape, z: float, r: float, w: float, rear: bool, f: Array) -> void:
	var points := PackedVector3Array()
	for k in 4:
		var angle := lerpf(-0.65, 1.10, k / 3.0) * (1.0 if rear else -1.0)
		points.append(Vector3(0, r + cos(angle) * (r + 0.062), z + sin(angle) * (r + 0.062)))
	var x := Vector3.RIGHT * w
	var down := Vector3.DOWN * 0.025
	for k in 3:
		var a := points[k]
		var b := points[k + 1]
		s.quad(a - x, a + x, b + x, b - x, f, Vector3.UP)
		s.quad(a - x, b - x, b + down, a + down, f, Vector3.DOWN + Vector3.LEFT)
		s.quad(a + x, b + x, b + down, a + down, f, Vector3.DOWN + Vector3.RIGHT)
	for k: int in [0, 3]:
		var p := points[k]
		s.tri(p - x, p + x, p + down, f, Vector3(0, 0, p.z - z))


## Forks, grips and mirrors meet the rider's hands. The long cruiser fork and forward pegs
## leave daylight below the tank, unlike the moped's low floor and full leg shield.
static func _running_gear(s: Models.Shape, kind: int, ax: Vector4, grip: Vector3) -> void:
	var metal := _ink("metal")
	var chrome := _ink("chrome")
	var seat := _ink("seat")
	var paint := _ink("paint")
	var custom := kind == Bikes.CHOPPER
	var sport := kind == Bikes.SCIGACZ
	var foot: Vector3 = FEET[kind]
	var stem := Vector3(0, 1.01 if custom else grip.y - 0.045, -0.60 if custom else -0.52)
	var mirror_y := grip.y + (0.13 if sport or custom else 0.18)
	_guard(s, ax.x, ax.z, 0.092 if ax.z < 0.3 else 0.085, false, paint)
	for sign_x: float in [-1.0, 1.0]:
		var hand := grip * Vector3(sign_x, 1, 1)
		var fork := Vector3(sign_x * 0.074, ax.z, ax.x)
		_joint(s, [fork, stem + Vector3(sign_x * 0.074, 0.0, 0.0)], Vector3(0.027, 0.025, 0), chrome)
		_joint(s, [stem, Vector3(sign_x * grip.x * 0.53, grip.y - 0.035, grip.z - 0.04), hand],
				Vector3(0.021, 0.018, 0.021), metal)
		var mirror := Vector3(sign_x * (grip.x + 0.015), mirror_y, grip.z - 0.07)
		_joint(s, [hand + Vector3(-sign_x * 0.05, 0, 0), mirror], Vector3(0.014, 0.012, 0), metal)
		s.box(mirror, Vector3(0.11, 0.059, 0.045), metal)
		_rect(s, mirror.z + 0.036, mirror.y - 0.019, mirror.y + 0.019, mirror.x - 0.041, mirror.x + 0.041, chrome, 1.0)
		if custom or sport:
			s.box(Vector3(sign_x * (foot.x - 0.055), foot.y - 0.065, foot.z), Vector3(0.18, 0.045, 0.06), metal, true)
		if sport:
			_joint(s, [Vector3(sign_x * (ax.w * 0.5 + 0.026), ax.z, ax.y),
					Vector3(sign_x * 0.137, 0.44, 0.03)], Vector3(0.026, 0.036, 0), seat)


## Light and amber share the same shaped opening. The outer panels turn into the corner and have
## the same tags as traffic's other road lamps, so packed brake and indicator bits still apply.
static func _cluster(s: Models.Shape, y: float, z: float, w: float, h: float, end: float) -> void:
	var rear := end > 0.0
	var lens := _ink("tail" if rear else "lamp", Models.ROAD_LAMP_FACE)
	var dark := _ink("seat")
	var plan := PackedVector2Array([Vector2(-w * 0.62, z + end * 0.05), Vector2(w * 0.62, z + end * 0.05),
			Vector2(w, z + end * 0.02), Vector2(w * 0.93, z - end * 0.069),
			Vector2(-w * 0.93, z - end * 0.069), Vector2(-w, z + end * 0.02)])
	var low := PackedVector3Array()
	var high := PackedVector3Array()
	for v: Vector2 in plan:
		low.append(Vector3(v.x, y - h * 0.5, v.y))
		high.append(Vector3(v.x, y + h * 0.5, v.y))
	for k in 6:
		var j := (k + 1) % 6
		var f := lens if k == 0 else dark
		if k == 1 or k == 5:
			var id := (1.0 if k == 5 else 2.0) + (2.0 if rear else 0.0)
			f = Models.fin(Models.HAZARD.darkened(0.30), Models.TRAFFIC_SIGNAL, id)
		var out := (low[k] + low[j]) * 0.5 - Vector3(0, y - h * 0.5, z)
		s.quad(low[k], low[j], high[j], high[k], f, out)
	for k in range(1, 5):
		s.tri(low[0], low[k], low[k + 1], dark, Vector3.DOWN)
		s.tri(high[0], high[k], high[k + 1], dark, Vector3.UP)


## The plate is inside a dark holder under the tail, with a separate blue strip and two reflectors.
static func _plate(s: Models.Shape, y: float, z: float, mount := 0.08) -> void:
	var dark := _ink("seat")
	var back := [Vector3(-0.12, y - 0.052, z - 0.057), Vector3(0.12, y - 0.052, z - 0.057),
			Vector3(0.12, y + 2.0 * mount, z - 0.057), Vector3(-0.12, y + 2.0 * mount, z - 0.057)]
	var inset := [Vector3(-0.089, y - 0.023, z + 0.018), Vector3(0.089, y - 0.023, z + 0.018),
			Vector3(0.089, y + 0.055, z + 0.018), Vector3(-0.089, y + 0.055, z + 0.018)]
	var depth := Vector3.BACK * 0.098
	var outward := [Vector3.DOWN, Vector3.RIGHT, Vector3.UP, Vector3.LEFT]
	for k in 4:
		var j := (k + 1) % 4
		s.quad(back[k], back[j], back[j] + depth, back[k] + depth, dark, outward[k])
		s.quad(back[k] + depth, back[j] + depth, inset[j], inset[k], dark, Vector3.BACK)
	s.quad(back[0], back[1], back[2], back[3], dark, Vector3.FORWARD)
	_rect(s, z + 0.018, y - 0.023, y + 0.055, -0.067, 0.089, Models.fin(Models.PLATE), 1.0)
	_rect(s, z + 0.018, y - 0.023, y + 0.055, -0.089, -0.067, Models.fin(Models.L_BLUE), 1.0)
	for side: float in [-1.0, 1.0]:
		var x := side * 0.095
		_rect(s, z + 0.056, y + 0.068, y + 0.093, x - 0.018, x + 0.018, Models.fin(Models.TAIL), 1.0)


## A flat nose or tail panel, in the same coordinates as the surrounding shell.
static func _rect(s: Models.Shape, z: float, y0: float, y1: float, x0: float, x1: float, f: Array, end: float) -> void:
	s.quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), f, Vector3(0, 0, end))


## Low floor, tapered leg shield and a broad rear cowl with a narrowing tail under the seat.
static func _step_through(s: Models.Shape, delivery: bool) -> void:
	var paint := _ink("paint")
	var seat := _ink("seat")
	_hull(s, [Vector4(-0.41, 0.17, 0.30, 0.39), Vector4(0.19, 0.22, 0.30, 0.39)], seat)
	_hull(s, [Vector4(-0.60, 0.12, 0.53, 1.035), Vector4(-0.48, 0.25, 0.37, 1.065),
			Vector4(-0.32, 0.205, 0.33, 0.86)], paint)
	for sign_x: float in [-1.0, 1.0]:
		s.quad(Vector3(sign_x * 0.260, 0.45, -0.465), Vector3(sign_x * 0.227, 0.43, -0.345),
				Vector3(sign_x * 0.227, 0.67, -0.345), Vector3(sign_x * 0.260, 0.73, -0.465),
				_ink("cream"), Vector3.RIGHT * sign_x)
	_hull(s, [Vector4(-0.04, 0.15, 0.34, 0.68), Vector4(0.35, 0.268, 0.33, 0.755),
			Vector4(0.63, 0.234, 0.39, 0.735), Vector4(0.78, 0.14, 0.48, 0.69)], paint)
	_hull(s, [Vector4(-0.08, 0.125, 0.69, 0.79), Vector4(0.32, 0.168, 0.73, 0.827),
			Vector4(0.61 if not delivery else 0.47, 0.122, 0.72, 0.81)], seat)
	_cluster(s, 1.006, -0.615, 0.124, 0.105, -1.0)
	_cluster(s, 0.624, 0.795, 0.124, 0.075, 1.0)
	_plate(s, 0.407, 0.79)
	_joint(s, [Vector3(-0.17, 0.22, 0.28), Vector3(-0.17, 0.22, 0.72)], Vector3(0.045, 0.037, 0), _ink("metal"), seat)
	if delivery:
		var teal := _ink("teal")
		var lid := _ink("teal_dark")
		_hull(s, [Vector4(0.39, 0.28, 0.81, 1.35), Vector4(0.89, 0.31, 0.83, 1.35),
				Vector4(0.955, 0.27, 0.87, 1.35)], teal)
		_hull(s, [Vector4(0.37, 0.29, 1.32, 1.407), Vector4(0.95, 0.32, 1.32, 1.407)], lid)
		_rect(s, 0.971, 1.045, 1.14, -0.25, 0.25, _ink("cream"), 1.0)
		for side: float in [-1.0, 1.0]:
			s.quad(Vector3(side * 0.296, 1.045, 0.42), Vector3(side * 0.323, 1.045, 0.88),
					Vector3(side * 0.323, 1.14, 0.88), Vector3(side * 0.296, 1.14, 0.42),
					_ink("cream"), Vector3.RIGHT * side)
	_guard(s, 0.62, 0.22, 0.088, true, seat)


## The sport bike has broad fairings but a pinched, high tail. The tyre reads below the plate.
static func _sport(s: Models.Shape) -> void:
	var paint := _ink("paint")
	var seat := _ink("seat")
	_hull(s, [Vector4(-0.865, 0.164, 0.758, 0.881), Vector4(-0.65, 0.256, 0.49, 1.04),
			Vector4(-0.33, 0.272, 0.39, 1.075), Vector4(0.14, 0.168, 0.50, 0.913)], paint)
	_hull(s, [Vector4(-0.72, 0.143, 0.969, 1.099), Vector4(-0.52, 0.113, 1.013, 1.196)], _ink("glass"))
	_hull(s, [Vector4(0.02, 0.158, 0.76, 0.97), Vector4(0.43, 0.19, 0.83, 1.045),
			Vector4(0.842, 0.104, 0.944, 1.047)], paint)
	_saddle(s, 0.04, 0.43, 0.901, 0.945, 0.134, seat)
	_cluster(s, 0.825, -0.878, 0.143, 0.08, -1.0)
	_cluster(s, 0.994, 0.853, 0.104, 0.062, 1.0)
	_plate(s, 0.804, 0.81, 0.11)
	_guard(s, 0.70, 0.30, 0.146, true, seat)
	_joint(s, [Vector3(0.17, 0.37, 0.02), Vector3(0.19, 0.60, 0.43), Vector3(0.19, 0.66, 0.79)],
			Vector3(0.027, 0.052, 0.042), _ink("chrome"), seat)


## A shallow, tapering saddle without hidden cross-sections under the rider.
static func _saddle(s: Models.Shape, za: float, zb: float, ya: float, yb: float, width: float, f: Array) -> void:
	var side := PackedVector2Array([Vector2(za, ya), Vector2(za + 0.03, ya + 0.087),
			Vector2(zb - 0.035, yb + 0.087), Vector2(zb, yb)])
	s.loft(side, PackedFloat32Array([width * 0.65, width * 0.75, width, width * 0.71]), [f, f, f, f], f)


## Long rake, separate tank and V-twin, low saddle, twin pipes and a rear guard hugging the tyre.
static func _chopper(s: Models.Shape) -> void:
	var paint := _ink("paint")
	var seat := _ink("seat")
	var chrome := _ink("chrome")
	var engine := _ink("engine")
	_hull(s, [Vector4(-0.66, 0.08, 0.80, 0.951), Vector4(-0.44, 0.184, 0.71, 1.005),
			Vector4(0.07, 0.08, 0.70, 0.821)], paint)
	_saddle(s, -0.13, 0.49, 0.65, 0.64, 0.184, seat)
	_joint(s, [Vector3(0, 0.32, -0.41), Vector3(0, 0.29, 0.04), Vector3(0, 0.53, 0.6)],
			Vector3(0.09, 0.104, 0.07), seat)
	for direction: float in [-1.0, 1.0]:
		var a := Vector3(0, 0.38, -0.12)
		var b := Vector3(0, 0.71, -0.12 + direction * 0.19)
		_joint(s, [a, b], Vector3(0.12, 0.13, 0), engine)
	s.box(Vector3(0.004, 0.36, -0.12), Vector3(0.35, 0.19, 0.23), engine)
	for y: float in [0.28, 0.42]:
		_joint(s, [Vector3(0.156, y + 0.018, -0.18), Vector3(0.244, y, 0.88)],
				Vector3(0.044, 0.042, 0), chrome, seat)
	_guard(s, 0.72, 0.30, 0.145, true, paint)
	_cluster(s, 0.988, -0.823, 0.118, 0.124, -1.0)
	s.box(Vector3(0, 0.958, -0.726), Vector3(0.133, 0.121, 0.198), seat)
	_cluster(s, 0.706, 1.025, 0.11, 0.062, 1.0)
	_plate(s, 0.553, 1.01)


## The seated joints vary with the frame. The jackets use the same complementary fold tags as
## MotoModels so the burgundy look replaces the normal coat without a second visible skin.
static func _rider(s: Models.Shape, kind: int, grip: Vector3) -> void:
	var sport := kind == Bikes.SCIGACZ
	var custom := kind == Bikes.CHOPPER
	var delivery := kind == Bikes.DOSTAWA
	var hip: Vector3 = [Vector3(0, 0.825, 0.24), Vector3(0, 0.825, 0.18),
			Vector3(0, 0.965, 0.28), Vector3(0, 0.744, 0.19)][kind]
	var lean: float = [-10.0, -17.0, -55.0, 4.0][kind]
	var chest := Basis(Vector3.RIGHT, deg_to_rad(lean))
	var coat_name: String = ["coat", "teal", "paint", "leather"][kind]
	var coats: Array[Array] = [_ink(coat_name, 0.0 if delivery else Moto.OWN_COAT)]
	if not delivery:
		coats.append(Models.fin(Moto.COAT, Models.FIXED, Moto.OTHER_COAT))
	var foot: Vector3 = FEET[kind]
	var knee: Vector3 = [Vector3(0.155, 0.715, -0.164), Vector3(0.169, 0.716, -0.203),
			Vector3(0.238, 0.736, -0.157), Vector3(0.199, 0.656, -0.223)][kind]
	for side: float in [-1.0, 1.0]:
		var mir := Vector3(side, 1, 1)
		_joint(s, [hip + Vector3(side * 0.098, 0.035, 0), knee * mir, foot * mir],
				Vector3(0.079, 0.071, 0.047), _ink("legs"))
		_boot(s, foot * mir)
	s.xform = Transform3D(chest, hip)
	for f: Array in coats:
		_torso(s, f)
	if custom:
		_vest_patch(s)
	s.xform = Transform3D.IDENTITY
	for side: float in [-1.0, 1.0]:
		var shoulder := hip + chest * Vector3(side * 0.103, 0.300, -0.004)
		var hand := grip * Vector3(side, 1, 1) + Vector3(0, 0.012, -0.027)
		var elbow := shoulder.lerp(hand, 0.47) + Vector3(side * 0.079, -0.125 if not sport else -0.067, 0.014)
		_joint(s, [shoulder, elbow, hand], Vector3(0.037, 0.059, 0.041), _ink("sleeve"), _ink("boots"), true)
	var head := hip + chest * Vector3(0, 0.44, 0) + Vector3(0, 0.105, -0.045 if sport else 0.0)
	_helmet(s, head, custom)


## These rings are shared by the coat and its patch so the patch follows the back's two facets.
const COAT_HEM := [
	Vector3(-0.151, -0.033, 0.068), Vector3(0, -0.033, 0.126), Vector3(0.151, -0.033, 0.068),
	Vector3(0.134, -0.033, -0.081), Vector3(0, -0.033, -0.112), Vector3(-0.134, -0.033, -0.081),
]
const COAT_SHOULDERS := [
	Vector3(-0.211, 0.349, 0.057), Vector3(0, 0.480, 0.095), Vector3(0.211, 0.349, 0.057),
	Vector3(0.194, 0.348, -0.083), Vector3(0, 0.460, -0.087), Vector3(-0.194, 0.348, -0.083),
]


## Let the shoulder line rise from both arm joints to the neck, using the same six-sided coat.
static func _torso(s: Models.Shape, f: Array) -> void:
	for k in COAT_HEM.size():
		var j := (k + 1) % COAT_HEM.size()
		var a: Vector3 = COAT_HEM[k]
		var b: Vector3 = COAT_HEM[j]
		var c: Vector3 = COAT_SHOULDERS[j]
		var d: Vector3 = COAT_SHOULDERS[k]
		var outward := a + b + c + d
		outward.y = 0.0
		s.quad(a, b, c, d, f, outward)
	for k in range(1, COAT_HEM.size() - 1):
		s.tri(COAT_HEM[0], COAT_HEM[k], COAT_HEM[k + 1], f, Vector3.DOWN)
		s.tri(COAT_SHOULDERS[0], COAT_SHOULDERS[k], COAT_SHOULDERS[k + 1], f, Vector3.UP)


## A muted cloth panel on the vest in place of the bright upright plate behind the rider.
static func _vest_patch(s: Models.Shape) -> void:
	var rise := Vector3.BACK * 0.015
	var cloth := _ink("metal")
	for k in 2:
		var j := k + 1
		var face := [COAT_HEM[k] + rise, COAT_HEM[j] + rise, COAT_SHOULDERS[j] + rise,
				COAT_SHOULDERS[k] + rise, Vector3.BACK]
		s.pane(face, 0.73 if k == 0 else 0.0, 1.0 if k == 0 else 0.27, 0.60, 0.76, cloth, 0.0)


## Taper the toe and keep the sole in contact with the footrest with a single closed wedge.
static func _boot(s: Models.Shape, foot: Vector3) -> void:
	var f := _ink("boots")
	var profile := PackedVector2Array([Vector2(foot.z - 0.148, foot.y - 0.071),
			Vector2(foot.z + 0.047, foot.y + 0.021), Vector2(foot.z + 0.053, foot.y - 0.071)])
	s.xform = Transform3D(Basis.IDENTITY, Vector3(foot.x, 0, 0))
	s.loft(profile, PackedFloat32Array([0.044, 0.058, 0.061]), [f, f, f], f)
	s.xform = Transform3D.IDENTITY


## The widest octagon covers the ears, with a thin rubber edge below it. An 85% brow
## ring and a smaller flat octagon make the crown rounded without a peak. The lower
## shell and visor are shared by all three crown colours.
static func _helmet(s: Models.Shape, head: Vector3, custom: bool) -> void:
	var lower := PackedVector3Array()
	var edge := PackedVector3Array()
	var brow := PackedVector3Array()
	for k in 8:
		var theta := TAU * (k + 0.5) / 8.0
		var radial := Vector3(cos(theta), 0, sin(theta))
		var rim_y := lerpf(-0.105, -0.056, maxf(0.0, -radial.z))
		var foot := Vector3(radial.x * 0.146, rim_y, radial.z * 0.154)
		lower.append(head + Vector3(foot.x * 0.92, foot.y - 0.017, foot.z * 0.92))
		edge.append(head + foot)
		brow.append(head + Vector3(foot.x * 0.85, 0.056, foot.z * 0.85))
	for k in 8:
		var j := (k + 1) % 8
		var outward := (edge[k] + edge[j]) * 0.5 - head
		outward.y = 0
		s.quad(lower[k], lower[j], edge[j], edge[k], _ink("boots"), outward)
		var visor := k >= 4 and k <= 6
		s.quad(edge[k], edge[j], brow[j], brow[k], _ink("glass" if visor else "metal"), outward)
	for k in range(1, 7):
		s.tri(lower[0], lower[k], lower[k + 1], _ink("boots"), Vector3.DOWN)
	var crowns: Array[Array] = [_ink("helmet"), Models.fin(Moto.INK, Models.FIXED, Moto.DARK_HELMET),
			Models.fin(Moto.GOLD, Models.FIXED, Moto.GOLD_HELMET)]
	for look in crowns.size():
		_crown(s, head, brow, crowns[look], 0.0 if look == 0 else 0.018)
	if custom:
		_hull(s, [Vector4(head.z - 0.15, 0.075, head.y - 0.184, head.y - 0.070),
				Vector4(head.z - 0.061, 0.096, head.y - 0.166, head.y - 0.059)], _ink("beard"))


## The coloured variants overlap the shared brow band, keeping the seam closed in every look.
static func _crown(s: Models.Shape, head: Vector3, brow: PackedVector3Array, f: Array, grow: float) -> void:
	var seam := PackedVector3Array()
	var top := PackedVector3Array()
	for p: Vector3 in brow:
		var delta := p - head
		var radial := Vector3(delta.x, 0, delta.z)
		var spread := radial.normalized() * grow
		seam.append(p + spread - Vector3.UP * grow)
		top.append(head + radial * 0.72 + spread + Vector3.UP * (0.127 + grow))
	for k in 8:
		var j := (k + 1) % 8
		var normal := (top[k] + top[j]) * 0.5 - head
		s.quad(seam[k], seam[j], top[j], top[k], f, normal)
	for k in range(1, 7):
		s.tri(top[0], top[k], top[k + 1], f, Vector3.UP)
