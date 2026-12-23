extends RefCounted
## The close-up mopeds and motorbikes for filming only (F 2026-12-23), beside film_rider_models.gd: the
## four bikes of bike_riders.gd `shapes()` with real wheels, forks, tanks and pipes, and round riders.
## Same places, sizes and paint as the boxes, so the traffic, the crash and the lamps' halos fit both,
## and the same alpha (the shape and its lamps); `material()` also turns the wheels.
##
## Three meshes, each a models.gd family of four: the bikes with their riders, the bikes alone (a
## crash's) and the thrown rider in bike_riders.gd's POSES. The four bikes have different parts; the
## triangles of each finish are paired up and the shorter bike's rest fold to a point.

const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/film_rider_models.gd")
const Body := RiderModels.Body

const SKUTER := 0
const DOSTAWA := 1
const SCIGACZ := 2
const CHOPPER := 3

const INK := Color("#1d1e21")
const METAL := Color("#3a3b3f")
const CHROME := Color("#c9ccd1")
const CREAM := Color("#efe6cf")
const TEAL := Color("#20b2a0")
const TEAL_DARK := Color("#137a6e")
const JEANS := Color("#2b3442")
const LEATHER := Color("#1f1f22")
const HELMET := Color("#e9e9e6")


## UV.y of the wheels' triangles: material() turns them about their axles (over the looks' marks, which
## the shader passes by).
const FRONT := 60.0
const REAR := 61.0
const SHADER_AFTER := "	vec3 c = srgb_to_linear(parked ? parked_paint : COLOR.rgb);"
## x the radius (the axle's height), y and z the front and rear axles' z, by shape.
const SPIN := """	if (UV.y > 59.5) {
		const vec3 AXLES[4] = vec3[](vec3(0.22, -0.62, 0.62), vec3(0.22, -0.62, 0.62), vec3(0.3, -0.7, 0.7), vec3(0.3, -0.92, 0.72));
		vec2 axle = vec2(AXLES[shape].x, UV.y < 60.5 ? AXLES[shape].y : AXLES[shape].z);
		float turn = -COLOR.a * 6.2831853;
		mat2 roll = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
		VERTEX.yz = roll * (VERTEX.yz - axle) + axle;
		NORMAL.yz = roll * NORMAL.yz;
	}
"""

static var _cache := {}


## The bikes' material: the game's own, with the wheels turned by the instance colour's alpha (in
## turns; film_riders.gd gives it). Without instance colours they stand still.
static func material() -> ShaderMaterial:
	if not _cache.has("material"):
		var code := RiderModels.SHADER.code
		if code.count(SHADER_AFTER) != 1:
			push_error("film_moto_models: actor.gdshader's lines have changed; the wheels will not turn")
		var shader := Shader.new()
		shader.code = code.replace(SHADER_AFTER, SPIN + SHADER_AFTER)
		var m := Models.material().duplicate() as ShaderMaterial
		m.shader = shader
		_cache["material"] = m
	return _cache["material"]


## The bikes with their riders, or alone (a crash's).
static func bike_mesh(rider := true) -> ArrayMesh:
	if not _cache.has(rider):
		var shapes: Array = []
		for kind in 4:
			var b := Body.new()
			match kind:
				SCIGACZ: _sport(b)
				CHOPPER: _cruiser(b)
				_: _moped(b, kind == DOSTAWA)
			if rider:
				_rider(b, kind)
			shapes.append(b.s)
		_cache[rider] = RiderModels.boxed(Models.family(_paired(shapes)))
	return _cache[rider]


## The shapes with the same triangles in the same order: those of one finish (colour and code) share
## slots, and a shape with fewer fills its rest with triangles of no size.
static func _paired(shapes: Array) -> Array:
	var slots: Array = []
	var most := {}
	for s: Models.Shape in shapes:
		var by := {}
		for i in range(0, s.pos.size(), 3):
			var key := [s.col[i], s.uv[i]]
			if not by.has(key):
				by[key] = PackedInt32Array()
			by[key].append(i)
		for key: Array in by:
			most[key] = maxi(int(most.get(key, 0)), (by[key] as PackedInt32Array).size())
		slots.append(by)
	var out: Array = []
	for n in shapes.size():
		var from: Models.Shape = shapes[n]
		var to := Models.Shape.new()
		for key: Array in most:
			var tris: PackedInt32Array = slots[n].get(key, PackedInt32Array())
			for t in int(most[key]):
				for k in 3:
					to.pos.append(from.pos[tris[t] + k] if t < tris.size() else Vector3(0, 0.5, 0))
					to.nrm.append(from.nrm[tris[t] + k] if t < tris.size() else Vector3.UP)
					to.col.append(key[0])
					to.uv.append(key[1])
				to.flip.append(0)
				to.solid.append(1 if t < tris.size() else 0)
		out.append(to)
	return out


# --- the parts ---------------------------------------------------------------------------------

## Rings [forward, half width, half height, up] along the bike, forward from `at`, `pitch` degrees up.
static func _hull(b: Body, at: Vector3, rings: Array, n: int, f: Array, pitch := 0.0) -> void:
	b.turned(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(pitch)) * Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), at), rings, n, f)


## Local y across the bike, to its right.
static func _across(at: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.BACK, -PI * 0.5), at)


## A cast wheel: a fat tyre, a rim and `spokes` flat spokes (0: a closed disc).
static func _wheel(b: Body, at: Vector3, r: float, w: float, rim: Color, spokes: int, mark := 0.0) -> void:
	var h := w * 0.5
	b.turned(_across(at), [[-h * 0.8, r * 0.6, r * 0.6], [-h, r * 0.82, r * 0.82], [-h * 0.55, r * 0.98, r * 0.98], [h * 0.55, r * 0.98, r * 0.98],
			[h, r * 0.82, r * 0.82], [h * 0.8, r * 0.6, r * 0.6]], 24, Models.fin(Models.TYRE, Models.FIXED, mark))
	var f := Models.fin(rim, Models.FIXED, mark)
	b.turned(_across(at), [[-h * 0.45, r * 0.5, r * 0.5], [-h * 0.68, r * 0.57, r * 0.57], [-h * 0.68, r * 0.7, r * 0.7], [h * 0.68, r * 0.7, r * 0.7], [h * 0.68, r * 0.57, r * 0.57], [h * 0.45, r * 0.5, r * 0.5]], 24, f)
	b.turned(_across(at), [[-h * 0.9, 0.0, 0.0], [-h * 0.88, r * 0.17, r * 0.17], [h * 0.88, r * 0.17, r * 0.17], [h * 0.9, 0.0, 0.0]], 12, f)
	if spokes == 0:
		b.turned(_across(at), [[-h * 0.7, 0.0, 0.0], [-h * 0.4, r * 0.58, r * 0.58], [h * 0.4, r * 0.58, r * 0.58], [h * 0.7, 0.0, 0.0]], 18, f)
	for i in spokes:
		b.block(Transform3D(Basis(Vector3.RIGHT, TAU * i / spokes), at), Vector3(0, r * 0.34, 0), Vector3(h * 0.9, r * 0.5, r * 0.13), f)


## A round lamp looking along -z (`back`: +z), its rim behind it.
static func _lamp(b: Body, at: Vector3, r: Vector2, f: Array, rim: Array, back := false) -> void:
	var d := Vector3.BACK if back else Vector3.FORWARD
	var xf := Transform3D(Basis(Vector3.RIGHT, d, Vector3.UP if not back else Vector3.DOWN), at)
	b.turned(xf, [[-0.05, r.x * 0.6, r.y * 0.6], [-0.01, r.x * 1.18, r.y * 1.18], [0.004, r.x * 1.18, r.y * 1.18], [0.005, r.x * 0.9, r.y * 0.9]], 14, rim)
	b.turned(xf, [[0.0, r.x, r.y], [0.012, r.x * 0.75, r.y * 0.75], [0.018, 0.0, 0.0]], 14, f)


## Handlebar grips and mirrors about the bar's ends (`x` out, at `at`), the mirrors `up` above.
static func _bar_ends(b: Body, x: float, at: Vector3, up: float, mirror: Array) -> void:
	var dark := Models.fin(INK)
	for s: float in [-1.0, 1.0]:
		var e := Vector3(s * x, at.y, at.z)
		b.tube(e, e + Vector3(s * 0.11, 0, 0.03), 0.02, dark, 7)
		b.tube(e + Vector3(s * 0.01, 0, -0.045), e + Vector3(s * 0.11, 0, -0.035), 0.007, Models.fin(CHROME), 4)
		if up > 0.0:
			var m := e + Vector3(s * 0.04, up, -0.03)
			b.tube(e + Vector3(-s * 0.02, 0, 0), m, 0.007, Models.fin(METAL), 4)
			b.ball(Transform3D(Basis.IDENTITY, m), Vector3(0.062, 0.042, 0.018), 9, mirror)


static func _plate(b: Body, at: Vector3) -> void:
	b.block(Transform3D(Basis(Vector3.RIGHT, 0.2), at), Vector3.ZERO, Vector3(0.17, 0.12, 0.012), Models.fin(CREAM))


# --- the bikes ---------------------------------------------------------------------------------

## The step-through moped: a curved leg shield, a flat floor, round flanks. `delivery`: the food box.
static func _moped(b: Body, delivery: bool) -> void:
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var dark := Models.fin(INK)
	var metal := Models.fin(METAL)
	var chrome := Models.fin(CHROME)
	var cream := Models.fin(CREAM)
	var front := Vector3(0, 0.22, -0.62)
	var rear := Vector3(0, 0.22, 0.62)
	_wheel(b, front, 0.22, 0.1, CHROME, 4, FRONT)
	_wheel(b, rear, 0.22, 0.12, CHROME, 4, REAR)
	# The front mudguard over its wheel, the fork's leg beside it.
	b.ball(Transform3D(Basis(Vector3.RIGHT, 0.12), front + Vector3(0, 0.02, 0)), Vector3(0.095, 0.27, 0.3), 14, paint, 12.0, 90.0)
	for x: float in [-0.08, 0.08]:
		b.tube(front + Vector3(x, 0, 0), Vector3(x * 0.5, 0.62, -0.5), 0.018, metal, 6)
	# The leg shield, its pale piping, and the steering column's cover.
	var shield := Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0.3, -0.4))
	b.turned(shield, [[0.0, 0.16, 0.03, 0.05], [0.06, 0.23, 0.04, 0.02], [0.3, 0.27, 0.05], [0.5, 0.25, 0.055, -0.01], [0.62, 0.17, 0.06, -0.02], [0.68, 0.08, 0.05, -0.02], [0.7, 0.0, 0.0, -0.02]], 16, paint)
	for s: float in [-1.0, 1.0]:
		b.pipe([shield * Vector3(s * 0.2, 0.02, 0.03), shield * Vector3(s * 0.262, 0.16, 0.012), shield * Vector3(s * 0.272, 0.32, 0.0), shield * Vector3(s * 0.25, 0.51, -0.01), shield * Vector3(s * 0.15, 0.64, -0.02)], 0.013, cream, 5)
	_hull(b, Vector3(0, 0.66, -0.4), [[0.0, 0.03, 0.2], [0.05, 0.07, 0.24], [0.1, 0.055, 0.2], [0.13, 0.0, 0.0]], 10, cream)
	# The floor between the shield and the seat.
	b.block(Transform3D.IDENTITY, Vector3(0, 0.29, -0.1), Vector3(0.4, 0.05, 0.58), paint)
	b.block(Transform3D.IDENTITY, Vector3(0, 0.32, -0.1), Vector3(0.34, 0.012, 0.54), dark)
	# The tail: round flanks, narrow under the seat.
	_hull(b, Vector3(0, 0.55, 0.86), [[0.0, 0.0, 0.0, 0.04], [0.03, 0.1, 0.08, 0.04], [0.14, 0.2, 0.15, 0.02], [0.32, 0.265, 0.2], [0.5, 0.25, 0.2, 0.0], [0.64, 0.18, 0.19, 0.0], [0.72, 0.13, 0.17], [0.73, 0.0, 0.0]], 16, paint)
	b.block(Transform3D.IDENTITY, Vector3(0, 0.44, 0.17), Vector3(0.24, 0.3, 0.08), paint)
	for s: float in [-1.0, 1.0]:
		b.turned(Transform3D(Basis(Vector3.BACK, -s * PI * 0.5), Vector3(s * 0.235, 0.55, 0.5)), [[0.0, 0.1, 0.16], [0.03, 0.09, 0.15], [0.036, 0.0, 0.0]], 14, cream)
	var length := 0.5 if delivery else 0.66
	_hull(b, Vector3(0, 0.79, 0.0 + length), [[-0.02, 0.0, 0.0], [0.0, 0.11, 0.035], [0.1, 0.16, 0.055, 0.01], [length * 0.6, 0.15, 0.05, 0.0], [length - 0.05, 0.11, 0.045, -0.005], [length, 0.0, 0.0]], 12, dark)
	# The engine and the silencer.
	b.turned(_across(Vector3(0.07, 0.25, 0.5)), [[0.0, 0.1, 0.12], [0.1, 0.1, 0.12], [0.12, 0.07, 0.09], [0.125, 0.0, 0.0]], 12, metal)
	b.turned(Body.along(Vector3(-0.17, 0.2, 0.3), Vector3(-0.18, 0.24, 0.82)), [[0.0, 0.0, 0.0], [0.03, 0.035, 0.035], [0.12, 0.055, 0.055], [0.44, 0.055, 0.055], [0.5, 0.03, 0.03], [0.51, 0.0, 0.0]], 10, chrome)
	# The bars in their cowl, the lamp in front.
	b.tube(Vector3(0, 0.9, -0.47), Vector3(0, 1.02, -0.5), 0.045, metal, 8)
	b.ball(Transform3D(Basis.IDENTITY, Vector3(0, 1.03, -0.52)), Vector3(0.15, 0.085, 0.1), 12, paint)
	b.tube(Vector3(-0.24, 1.04, -0.5), Vector3(0.24, 1.04, -0.5), 0.018, metal, 7)
	_bar_ends(b, 0.23, Vector3(0, 1.04, -0.5), 0.0 if delivery else 0.17, chrome)
	_lamp(b, Vector3(0, 1.02, -0.615), Vector2(0.075, 0.065), Models.fin(Models.HEADLIGHT, Models.HEAD_LAMP), chrome)
	_lamp(b, Vector3(0, 0.63, 0.85), Vector2(0.06, 0.035), Models.fin(Models.TAIL, Models.TAIL_LAMP), chrome, true)
	_plate(b, Vector3(0, 0.45, 0.86))
	for x: float in [-0.12, 0.12]:
		b.pipe([Vector3(x, 0.72, 0.5), Vector3(x, 0.81, 0.68), Vector3(x, 0.81, 0.9)], 0.011, chrome, 5)
	if delivery:
		var id := Transform3D.IDENTITY
		b.block(id, Vector3(0, 1.08, 0.65), Vector3(0.6, 0.5, 0.52), Models.fin(TEAL))
		b.block(id, Vector3(0, 1.11, 0.65), Vector3(0.612, 0.1, 0.532), cream)
		b.block(id, Vector3(0, 1.36, 0.65), Vector3(0.64, 0.07, 0.56), Models.fin(TEAL_DARK))
		b.block(id, Vector3(0, 0.825, 0.65), Vector3(0.62, 0.03, 0.54), Models.fin(TEAL_DARK))
		for x: float in [-0.27, 0.27]:
			for z: float in [0.41, 0.89]:
				b.tube(Vector3(x * 1.08, 0.83, z), Vector3(x * 1.08, 1.34, z), 0.03, Models.fin(TEAL_DARK), 7)
		b.block(id, Vector3(0, 1.31, 0.375), Vector3(0.12, 0.07, 0.02), dark)


## The sport bike: a pointed nose, a full fairing, a fat tank and a tail kicked up.
static func _sport(b: Body) -> void:
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var dark := Models.fin(INK)
	var metal := Models.fin(METAL)
	var chrome := Models.fin(CHROME)
	var front := Vector3(0, 0.3, -0.7)
	var rear := Vector3(0, 0.3, 0.7)
	_wheel(b, front, 0.3, 0.12, METAL, 5, FRONT)
	_wheel(b, rear, 0.3, 0.19, METAL, 5, REAR)
	for x: float in [-0.1, 0.1]:
		b.tube(front + Vector3(x, 0, 0), Vector3(x, 0.62, -0.6), 0.028, Models.fin(Color("#b98a4e")), 8)
		b.tube(Vector3(x, 0.6, -0.605), Vector3(x, 0.92, -0.5), 0.022, metal, 7)
		b.turned(_across(front + Vector3(x * 0.68, 0, 0)), [[-0.006, 0.0, 0.0], [-0.005, 0.15, 0.15], [0.005, 0.15, 0.15], [0.006, 0.0, 0.0]], 14, chrome)
		b.tube(Vector3(x * 0.9, 0.42, 0.18), rear + Vector3(x * 1.25, 0, 0), 0.035, metal, 7, 0.026)
	b.ball(Transform3D(Basis(Vector3.RIGHT, 0.25), front), Vector3(0.085, 0.335, 0.34), 14, paint, 38.0, 90.0)
	# The nose and the screen on it.
	_hull(b, Vector3(0, 0.84, -0.34), [[0.0, 0.16, 0.17], [0.12, 0.235, 0.18, 0.0], [0.3, 0.22, 0.15, -0.015], [0.48, 0.14, 0.09, -0.05], [0.6, 0.05, 0.035, -0.09], [0.63, 0.0, 0.0, -0.095]], 14, paint)
	_hull(b, Vector3(0, 0.96, -0.4), [[0.0, 0.1, 0.17], [0.02, 0.135, 0.18], [0.16, 0.12, 0.11], [0.34, 0.06, 0.02, -0.04], [0.35, 0.0, 0.0, -0.05]], 12, Models.fin(Models.GLASS))
	for s: float in [-1.0, 1.0]:
		_lamp(b, Vector3(s * 0.075, 0.795, -0.845), Vector2(0.05, 0.022), Models.fin(Models.HEADLIGHT, Models.HEAD_LAMP), dark)
		# The side panels down to the belly, a dark gill in each.
		b.turned(Transform3D(Basis(Vector3.UP, -s * 0.06), Vector3(s * 0.17, 0.3, -0.2)), [[0.0, 0.03, 0.2, 0.1], [0.03, 0.055, 0.28, 0.08], [0.25, 0.075, 0.34, 0.02], [0.45, 0.07, 0.3, -0.06], [0.56, 0.05, 0.2, -0.12], [0.57, 0.0, 0.0, -0.12]], 12, paint)
		b.block(Transform3D(Basis(Vector3.RIGHT, 0.5), Vector3(s * 0.235, 0.6, -0.24)), Vector3.ZERO, Vector3(0.025, 0.06, 0.26), dark)
		b.block(Transform3D(Basis(Vector3.RIGHT, 0.5), Vector3(s * 0.235, 0.5, -0.2)), Vector3.ZERO, Vector3(0.025, 0.035, 0.22), dark)
		b.tube(Vector3(s * 0.1, 0.4, 0.3), Vector3(s * 0.24, 0.44, 0.34), 0.012, chrome, 5)
	# The engine shows between the panels and the wheel.
	_hull(b, Vector3(0, 0.5, 0.3), [[0.0, 0.1, 0.14], [0.04, 0.14, 0.18], [0.5, 0.14, 0.2], [0.55, 0.0, 0.0]], 10, metal)
	# The tank, high in front, waisted for the knees; the seat; the tail.
	_hull(b, Vector3(0, 0.88, 0.2), [[0.0, 0.1, 0.06, -0.02], [0.1, 0.125, 0.09], [0.3, 0.185, 0.13, 0.015], [0.46, 0.18, 0.12, 0.0], [0.56, 0.12, 0.08, -0.03], [0.58, 0.0, 0.0, -0.03]], 14, paint)
	_hull(b, Vector3(0, 0.87, 0.46), [[0.0, 0.12, 0.05, 0.03], [0.1, 0.145, 0.05, 0.01], [0.28, 0.1, 0.045, 0.0], [0.3, 0.0, 0.0]], 12, dark, -8.0)
	_hull(b, Vector3(0, 1.05, 0.92), [[0.0, 0.0, 0.0], [0.02, 0.05, 0.025], [0.2, 0.11, 0.06, 0.0], [0.42, 0.14, 0.09, 0.0], [0.56, 0.13, 0.1, 0.0], [0.6, 0.0, 0.0]], 14, paint, -14.0)
	_lamp(b, Vector3(0, 1.035, 0.9), Vector2(0.07, 0.02), Models.fin(Models.TAIL, Models.TAIL_LAMP), dark, true)
	_plate(b, Vector3(0, 0.82, 0.88))
	b.tube(Vector3(0, 0.96, 0.8), Vector3(0, 0.84, 0.88), 0.014, dark, 5)
	b.turned(Body.along(Vector3(0.15, 0.42, 0.3), Vector3(0.2, 0.68, 0.82)), [[0.0, 0.03, 0.03], [0.16, 0.035, 0.035], [0.22, 0.062, 0.062], [0.54, 0.062, 0.062], [0.57, 0.045, 0.045], [0.572, 0.0, 0.0]], 10, chrome)
	b.tube(Vector3(-0.17, 0.93, -0.45), Vector3(0.17, 0.93, -0.45), 0.016, metal, 6)
	_bar_ends(b, 0.17, Vector3(0, 0.93, -0.44), 0.0, dark)
	for s: float in [-1.0, 1.0]:
		b.tube(Vector3(s * 0.15, 0.95, -0.58), Vector3(s * 0.29, 1.05, -0.56), 0.009, dark, 4)
		b.ball(Transform3D(Basis.IDENTITY, Vector3(s * 0.3, 1.06, -0.56)), Vector3(0.055, 0.032, 0.025), 8, paint)


## The cruiser: a raked fork, a teardrop tank, a chrome V-twin, high bars and a sissy bar.
static func _cruiser(b: Body) -> void:
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var dark := Models.fin(INK)
	var metal := Models.fin(METAL)
	var chrome := Models.fin(CHROME)
	var front := Vector3(0, 0.3, -0.92)
	var rear := Vector3(0, 0.3, 0.72)
	b.wheel(front, 0.3, 0.042, 0.0, FRONT)
	_wheel(b, rear, 0.3, 0.2, CHROME, 9, REAR)
	for x: float in [-0.095, 0.095]:
		b.tube(front + Vector3(x, 0, 0), Vector3(x, 0.66, -0.76), 0.03, chrome, 8)
		b.tube(Vector3(x, 0.64, -0.77), Vector3(x, 1.08, -0.575), 0.022, chrome, 7)
		# The frame's cradle and the swinging arm.
		b.pipe([Vector3(x * 0.4, 0.95, -0.56), Vector3(x, 0.32, -0.42), Vector3(x, 0.27, 0.14), Vector3(x, 0.62, 0.34)], 0.018, dark, 6)
		b.tube(Vector3(x, 0.3, 0.16), rear + Vector3(x * 1.3, 0, 0), 0.026, dark, 6)
		b.tube(Vector3(x * 1.35, 0.33, 0.68), Vector3(x * 1.35, 0.62, 0.52), 0.022, chrome, 7)
	b.tube(Vector3(0, 0.88, -0.6), Vector3(0, 1.08, -0.55), 0.04, metal, 8)
	b.block(Transform3D(Basis(Vector3.RIGHT, 0.4), Vector3(0, 1.08, -0.575)), Vector3.ZERO, Vector3(0.24, 0.03, 0.08), chrome)
	b.ball(Transform3D(Basis(Vector3.RIGHT, -0.15), front), Vector3(0.075, 0.345, 0.35), 14, paint, 40.0, 90.0)
	b.ball(Transform3D(Basis(Vector3.RIGHT, -0.3), rear + Vector3(0, 0.02, 0)), Vector3(0.135, 0.36, 0.38), 16, paint, 20.0, 90.0)
	# The tank and its chrome cap, the long saddle.
	_hull(b, Vector3(0, 0.84, -0.02), [[0.0, 0.0, 0.0, -0.03], [0.02, 0.045, 0.03, -0.03], [0.18, 0.115, 0.08], [0.36, 0.165, 0.12, 0.02], [0.48, 0.15, 0.115, 0.025], [0.56, 0.08, 0.07, 0.02], [0.58, 0.0, 0.0, 0.02]], 14, paint)
	b.turned(Transform3D(Basis.IDENTITY, Vector3(0, 0.965, -0.36)), [[0.0, 0.03, 0.03], [0.02, 0.03, 0.03], [0.024, 0.0, 0.0]], 10, chrome)
	_hull(b, Vector3(0, 0.72, 0.46), [[-0.02, 0.0, 0.0, 0.06], [0.0, 0.14, 0.05, 0.05], [0.1, 0.19, 0.055, 0.02], [0.3, 0.18, 0.05, 0.0], [0.46, 0.08, 0.04, 0.03], [0.48, 0.0, 0.0, 0.03]], 12, dark)
	# The V-twin: a round case, two finned pots leaning apart, the air cleaner.
	b.turned(_across(Vector3(0, 0.42, -0.1)), [[-0.17, 0.0, 0.0], [-0.165, 0.12, 0.12], [-0.12, 0.15, 0.17], [0.12, 0.15, 0.17], [0.165, 0.12, 0.12], [0.17, 0.0, 0.0]], 14, metal)
	for z: float in [-1.0, 1.0]:
		var foot := Vector3(0, 0.5, -0.12 + z * 0.06)
		var top := Vector3(0, 0.76, -0.12 + z * 0.19)
		var rings: Array = []
		for i in 5:
			rings.append_array([[i * 0.045, 0.07, 0.07], [i * 0.045 + 0.01, 0.092, 0.092], [i * 0.045 + 0.024, 0.092, 0.092], [i * 0.045 + 0.034, 0.07, 0.07]])
		b.turned(Body.along(foot, top), rings, 10, metal)
		b.turned(Body.along(foot, top), [[0.21, 0.08, 0.08], [0.22, 0.095, 0.095], [0.27, 0.085, 0.085], [0.29, 0.0, 0.0]], 10, chrome)
	b.turned(_across(Vector3(0.1, 0.62, -0.12)), [[0.0, 0.08, 0.08], [0.07, 0.085, 0.085], [0.085, 0.07, 0.07], [0.09, 0.0, 0.0]], 12, chrome)
	# Two long pipes low on the right.
	for q: Array in [[-0.31, 0.68, 0.35], [0.05, 0.7, 0.45]]:
		b.pipe([Vector3(0.09, q[1], q[0]), Vector3(0.21, q[1] - 0.08, q[0] - 0.02), Vector3(0.24, q[2] + 0.06, q[0] + 0.06), Vector3(0.25, q[2], q[0] + 0.2), Vector3(0.25, q[2], 0.35)], 0.028, chrome, 7)
		b.turned(Body.along(Vector3(0.25, q[2], 0.33), Vector3(0.25, q[2] + 0.02, 0.9)), [[0.0, 0.028, 0.028], [0.06, 0.047, 0.047], [0.56, 0.047, 0.047], [0.561, 0.0, 0.0]], 9, chrome)
	# High bars, the lamp on the fork, the sissy bar with its pad.
	for s: float in [-1.0, 1.0]:
		b.pipe([Vector3(0, 1.1, -0.57), Vector3(s * 0.13, 1.12, -0.57), Vector3(s * 0.26, 1.36, -0.6), Vector3(s * 0.34, 1.35, -0.37)], 0.014, chrome, 6)
		b.pipe([Vector3(s * 0.14, 0.62, 0.62), Vector3(s * 0.13, 1.1, 0.52), Vector3(s * 0.07, 1.26, 0.5), Vector3(0, 1.28, 0.5)], 0.012, chrome, 5)
		b.tube(Vector3(s * 0.1, 0.36, -0.46), Vector3(s * 0.25, 0.38, -0.5), 0.016, chrome, 6)
	_bar_ends(b, 0.34, Vector3(0, 1.35, -0.36), 0.14, chrome)
	_hull(b, Vector3(0, 1.06, 0.51), [[0.0, 0.1, 0.13], [0.05, 0.1, 0.13], [0.06, 0.0, 0.0]], 10, dark)
	b.ball(Transform3D(Basis.IDENTITY, Vector3(0, 0.98, -0.78)), Vector3(0.095, 0.095, 0.11), 12, chrome)
	_lamp(b, Vector3(0, 0.98, -0.865), Vector2(0.085, 0.085), Models.fin(Models.HEADLIGHT, Models.HEAD_LAMP), chrome)
	_lamp(b, Vector3(0, 0.62, 1.05), Vector2(0.05, 0.035), Models.fin(Models.TAIL, Models.TAIL_LAMP), chrome, true)
	_plate(b, Vector3(0, 0.5, 1.06))


# --- the riders --------------------------------------------------------------------------------

## Each bike's rider: hips, lean (degrees), the right foot and hand (mirrored), his coat.
static func _rider(b: Body, kind: int) -> void:
	var hips: Vector3 = [Vector3(0, 0.89, 0.12), Vector3(0, 0.89, 0.13), Vector3(0, 0.98, 0.27), Vector3(0, 0.83, 0.12)][kind]
	var lean: float = [-14.0, -17.0, -58.0, 3.0][kind]
	var foot: Vector3 = [Vector3(0.12, 0.41, -0.2), Vector3(0.12, 0.41, -0.16), Vector3(0.2, 0.47, 0.36), Vector3(0.24, 0.47, -0.52)][kind]
	var hand: Vector3 = [Vector3(0.28, 1.06, -0.45), Vector3(0.28, 1.06, -0.45), Vector3(0.225, 0.95, -0.4), Vector3(0.39, 1.37, -0.3)][kind]
	var coat: Array = [Models.fin(Color("#c9b48f")), Models.fin(TEAL), Models.fin(Color.WHITE, Models.PAINT), Models.fin(LEATHER)][kind]
	var trousers := Models.fin(LEATHER if kind == SCIGACZ else JEANS)
	var boots := Models.fin(Color("#1a1a1c"))
	var gloves := Models.fin(INK)
	var skin := Models.fin(RiderModels.SKIN)
	var pelvis := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(lean * 0.4)), hips)
	var chest := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(lean)), hips)
	for s: float in [-1.0, 1.0]:
		var mirror := Vector3(s, 1, 1)
		var hip := pelvis * Vector3(s * 0.09, 0, 0)
		var ankle := foot * mirror
		var knee := RiderModels._joint(hip, ankle, RiderModels.THIGH, RiderModels.SHIN, Vector3(s * 0.12, 0.6, -1.0))
		RiderModels._leg(b, hip, knee, ankle, trousers, trousers, 1.14)
		RiderModels._shoe(b, ankle, 0.0 if kind != SCIGACZ else 0.35, boots, boots, boots)
		var sh := chest * Vector3(s * 0.18, 0.45, 0.0)
		var el := RiderModels._joint(sh, hand * mirror, RiderModels.UPPER, RiderModels.FORE, Vector3(s * 0.7, -0.7, 0.3))
		RiderModels._arm(b, sh, el, hand * mirror, coat, 0.98, coat, gloves, 1.18)
	b.turned(pelvis, [[-0.09, 0.05, 0.06], [-0.06, 0.145, 0.125], [0.0, 0.165, 0.126], [0.05, 0.12, 0.09]], 12, trousers)
	b.turned(chest, RiderModels._trunk(0.53, 1.14, -0.07), 14, coat)
	if kind == SKUTER:
		# The coat's skirts over the thighs.
		b.turned(chest, [[-0.17, 0.17, 0.16, -0.05], [-0.168, 0.2, 0.18, -0.05], [0.0, 0.178, 0.14, -0.01], [0.04, 0.1, 0.08]], 14, coat)
	var up := deg_to_rad([-2.0, -6.0, -22.0, 0.0][kind])
	var head := Transform3D(Basis(Vector3.RIGHT, up), chest * Vector3(0, 0.53, 0.0))
	RiderModels._head(b, head, skin)
	var top := RiderModels.skull(head)
	if kind == SCIGACZ:
		_full_face(b, top, Models.fin(HELMET), Models.fin(Models.GLASS))
	else:
		_open_helmet(b, top, Models.fin(HELMET), kind != CHOPPER)
	if kind == CHOPPER:
		var grey := Models.fin(Color("#8a7a66"))
		b.turned(top * Transform3D(Basis(Vector3.RIGHT, 0.15), Vector3(0, -0.02, -0.075)), [[0.0, 0.0, 0.0], [0.03, 0.03, 0.02], [0.1, 0.062, 0.04], [0.15, 0.066, 0.05, 0.01], [0.16, 0.0, 0.0]], 9, grey)
		RiderModels._shades(b, top, Models.fin(INK))


## An open helmet; `peak`: with a peak and the ears covered (else the cruiser's half shell).
static func _open_helmet(b: Body, top: Transform3D, f: Array, peak: bool) -> void:
	b.ball(top * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0.222, 0.006)), Vector3(0.112, 0.128, 0.134), 14, f, 0.0, 90.0)
	b.turned(top * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0.214, 0.006)), [[0.0, 0.1, 0.12], [0.002, 0.115, 0.137], [0.016, 0.115, 0.137], [0.018, 0.1, 0.12]], 14, Models.fin(INK))
	if peak:
		b.ball(top * Transform3D(Basis.IDENTITY, Vector3(0, 0.2, 0.04)), Vector3(0.108, 0.12, 0.09), 14, f)


static func _full_face(b: Body, top: Transform3D, f: Array, glass: Array) -> void:
	b.ball(top * Transform3D(Basis.IDENTITY, Vector3(0, 0.2, 0.0)), Vector3(0.125, 0.152, 0.15), 16, f)
	b.turned(top * Transform3D(Basis.IDENTITY, Vector3(0, 0.05, -0.05)), [[0.0, 0.05, 0.07], [0.02, 0.075, 0.09], [0.08, 0.09, 0.1], [0.1, 0.07, 0.08]], 12, f)
	b.ball(top * Transform3D(Basis.IDENTITY, Vector3(0, 0.2, -0.016)), Vector3(0.12, 0.062, 0.146), 16, glass)


## A thrown rider (his clothes the instance's colour) in bike_riders.gd's four poses, about his
## pelvis: the joints are found from the middles of its boxes, so the two agree on what he touches.
static func rider_mesh(poses: Array) -> ArrayMesh:
	if _cache.has("thrown"):
		return _cache["thrown"]
	var shapes: Array = []
	var clothes := Models.fin(Color.WHITE, Models.PAINT)
	var jeans := Models.fin(JEANS)
	var boots := Models.fin(Color("#1a1a1c"))
	for pose: Array in poses:
		var b := Body.new()
		var torso: Vector3 = pose[6][0]
		var face: Vector3 = pose[7][0]
		for i in 2:
			var s := -1.0 if i == 0 else 1.0
			var hip := Vector3(s * 0.1, 0.0, 0.0)
			# The boot box gives the ankle, the thigh box the way the knee bends.
			var boot: Vector3 = pose[4 + i][0]
			var flat := boot.y > -0.1  # sitting, the legs out ahead: the toes point up
			var ankle := boot + (Vector3(0, 0, 0.09) if flat else Vector3(0, 0.05, 0.05))
			ankle = hip + (ankle - hip).limit_length(RiderModels.THIGH + RiderModels.SHIN - 0.01)
			var bend := (pose[i][0] as Vector3) - hip.lerp(ankle, 0.25)
			var knee := RiderModels._joint(hip, ankle, RiderModels.THIGH, RiderModels.SHIN, bend + Vector3(s * 0.02, 0.0, -0.06))
			RiderModels._leg(b, hip, knee, ankle, jeans, jeans, 1.14)
			RiderModels._shoe(b, ankle, -1.3 if flat else 0.0, boots, boots, boots)
			var sh := torso + Vector3(s * 0.19, 0.19, 0.0)
			var upper: Vector3 = pose[9 + i * 2][0]
			var fore: Vector3 = pose[10 + i * 2][0]
			# The elbow is where the two boxes meet, the hand as far past the forearm's middle.
			var mid := (upper + fore) * 0.5
			var el := sh + (mid - sh).normalized() * RiderModels.UPPER
			var wr := el + (mid + (fore - mid) * 2.0 - el).normalized() * RiderModels.FORE
			RiderModels._arm(b, sh, el, wr, clothes, 0.98, clothes, boots, 1.18)
		var hips := Transform3D(Basis.IDENTITY, Vector3.ZERO)
		b.turned(hips, [[-0.1, 0.05, 0.06], [-0.07, 0.145, 0.125], [0.0, 0.165, 0.126], [0.05, 0.12, 0.09]], 12, jeans)
		var neck := torso + Vector3(0, 0.27, (face.z - torso.z) * 0.6)
		var spine := Body.along(Vector3.ZERO, neck)
		b.turned(spine, RiderModels._trunk(neck.length(), 1.14, -0.05), 14, clothes)
		var head := Transform3D(Basis.IDENTITY, neck)
		RiderModels._head(b, head, Models.fin(RiderModels.SKIN))
		_open_helmet(b, RiderModels.skull(head), Models.fin(HELMET), true)
		shapes.append(b.s)
	_cache["thrown"] = RiderModels.boxed(Models.family(shapes))
	return _cache["thrown"]
