extends RefCounted
## The low-poly mopeds and motorbikes (F 2026-12-23), beside rider_models.gd: the four bikes of
## bike_riders.gd `shapes()` with round wheels, forks, tanks and pipes, and jointed riders. Same places,
## sizes and paint as the boxes, so the traffic, the crash and the lamps' halos fit both, and the same
## alpha (the shape and its lamps). `material()` also turns the wheels (film_riders.gd only).
##
## Three meshes, each a models.gd family of four: the bikes with their riders, the bikes alone (a
## crash's) and the thrown rider in bike_riders.gd's POSES. The four bikes have different parts; the
## triangles of each finish are paired up and the shorter bike's rest fold to a point.

const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const BikeRiders := preload("res://scripts/bike_riders.gd")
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

## A rider's looks, UV.y marks for the bits traffic.gd's lamps leave free in a bike's alpha (`rider_bits`).
const GOLD := RiderModels.MUSTARD
const DARK_HELMET := Models.LOOK + 6.0
const GOLD_HELMET := Models.LOOK + 7.0
const OTHER_COAT := Models.LOOK + 8.0
const OWN_COAT := Models.NOT_LOOK + 8.0
## The second jacket: burgundy, on whichever bike (a clear red is the player's car).
const COAT := Color("#7d3140")
const COAT_BIT := 16 << 8

static var _cache := {}


## The bikes' material: the game's own, with the wheels turned by the instance colour's alpha (in
## turns; film_riders.gd gives it). Without instance colours they stand still.
static func material() -> ShaderMaterial:
	if not _cache.has("material"):
		var code := RiderModels.shader().code
		if code.count(SHADER_AFTER) != 1:
			push_error("moto_models: actor.gdshader's lines have changed; the wheels will not turn")
		var shader := Shader.new()
		shader.code = code.replace(SHADER_AFTER, SPIN + SHADER_AFTER)
		var m := Models.material().duplicate() as ShaderMaterial
		m.shader = shader
		_cache["material"] = m
	return _cache["material"]


## The bikes with their riders, or alone (a crash's).
static func bike_mesh(rider := true) -> ArrayMesh:
	return RiderModels.mesh("moto" if rider else "bare_moto", bike_shapes.bind(rider))


static func bike_shapes(rider: bool, lite := false) -> Array:
	var shapes: Array = []
	for kind in 4:
		var b := Body.new(lite)
		match kind:
			SCIGACZ: _sport(b)
			CHOPPER: _cruiser(b)
			_: _moped(b, kind == DOSTAWA)
		if rider:
			_rider(b, kind)
		shapes.append(b.s)
	return _paired(shapes)


## A rider's looks from `key`, his own number, as bits of his bike's alpha: a white, dark or mustard helmet
## (a third each) and the bike's own jacket or a burgundy one.
static func rider_bits(key: int) -> int:
	var h := hash(key * 7919 + 13)
	return ([0, 16 << 6, 16 << 7][h % 3] as int) | (COAT_BIT if (h / 100) % 100 < 45 else 0)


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
static func _hull(b: Body, at: Vector3, rings: Array, f: Array, cut := 0.0, pitch := 0.0) -> void:
	var xf := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(pitch)) * Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), at)
	if b.lite and rings.size() > 4:
		# Keep the broadest part of the bodywork, and the taper at both ends.
		var broad: Array = rings[2]
		for i in range(1, rings.size() - 1):
			var ring: Array = rings[i]
			if float(ring[1]) * float(ring[2]) > float(broad[1]) * float(broad[2]):
				broad = ring
		b.prism(xf, [rings[0], rings[1], broad if broad != rings[1] else rings[-2], rings[-1]], f, cut)
	else:
		b.prism(xf, rings, f, cut)


## Local y across the bike, to its right.
static func _across(at: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.BACK, -PI * 0.5), at)


## A fat ten-sided tyre with a bright plate in it; the dark bar across the plate shows it turning.
static func _wheel(b: Body, at: Vector3, r: float, w: float, rim: Color, mark := 0.0) -> void:
	var h := w * 0.5
	if b.lite:
		RiderModels._drum(b, at, r, h, Models.fin(Models.TYRE, Models.FIXED, mark), true)
		return
	b.turned(_across(at), [[-h, 0.0, 0.0], [-h, r, r], [h, r, r], [h, 0.0, 0.0]], 10, Models.fin(Models.TYRE, Models.FIXED, mark))
	b.turned(_across(at), [[-h * 1.15, 0.0, 0.0], [-h * 1.15, r * 0.55, r * 0.55], [h * 1.15, r * 0.55, r * 0.55], [h * 1.15, 0.0, 0.0]], 6, Models.fin(rim, Models.FIXED, mark))
	b.block(Transform3D(Basis.IDENTITY, at), Vector3.ZERO, Vector3(h * 2.5, r * 0.9, r * 0.2), Models.fin(INK, Models.FIXED, mark))


## A lamp looking along -z (`back`: +z), half `r` wide and high.
static func _lamp(b: Body, at: Vector3, r: Vector2, f: Array, back := false) -> void:
	if b.lite:
		var facing := 1.0 if back else -1.0
		b.panel(Transform3D.IDENTITY, at + Vector3(0, 0, facing * 0.02), Vector3.RIGHT * r.x * facing, Vector3.UP * r.y, f)
		# Seen from straight above, the lamp is this.
		b.panel(Transform3D.IDENTITY, at + Vector3(0, r.y, facing * -0.03), Vector3.RIGHT * r.x, Vector3.FORWARD * 0.05, f)
	else:
		b.block(Transform3D.IDENTITY, at + Vector3(0, 0, 0.02 if not back else -0.02), Vector3(r.x * 2.0, r.y * 2.0, 0.08), f)


## The handlebar with its grips, `x` out from the middle to each side; mirrors `up` above it.
static func _bars(b: Body, x: float, at: Vector3, up: float) -> void:
	b.tube(at - Vector3(x, 0, 0), at + Vector3(x, 0, 0), 0.026, Models.fin(INK))
	if up > 0.0:
		for s: float in [-1.0, 1.0]:
			var mirror := at + Vector3(s * x * 0.85, up, -0.02)
			if b.lite:
				b.panel(Transform3D.IDENTITY, mirror, Vector3.RIGHT * 0.06, Vector3.UP * 0.04, Models.fin(INK))
			else:
				b.block(Transform3D.IDENTITY, mirror, Vector3(0.12, 0.08, 0.03), Models.fin(INK))


# --- the bikes ---------------------------------------------------------------------------------

## The step-through moped: a tall leg shield, a flat floor, a fat tail. `delivery`: the food box.
static func _moped(b: Body, delivery: bool) -> void:
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var dark := Models.fin(INK)
	var cream := Models.fin(CREAM)
	var id := Transform3D.IDENTITY
	var front := Vector3(0, 0.22, -0.62)
	var rear := Vector3(0, 0.22, 0.62)
	_wheel(b, front, 0.22, 0.11, CHROME, FRONT)
	_wheel(b, rear, 0.22, 0.13, CHROME, REAR)
	# The front mudguard, the leg shield leaning back, its pale edge, the floor.
	_hull(b, front + Vector3(0, 0.2, 0.26), [[0.0, 0.0, 0.0], [0.0, 0.09, 0.07], [0.24, 0.1, 0.09, 0.02], [0.5, 0.06, 0.05, -0.06], [0.5, 0.0, 0.0, -0.06]], paint)
	var shield := Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0.28, -0.4))
	b.prism(shield, [[0.0, 0.0, 0.0], [0.0, 0.2, 0.05, 0.03], [0.34, 0.29, 0.06], [0.72, 0.13, 0.07, -0.02], [0.72, 0.0, 0.0]], paint)
	if not b.lite:
		b.prism(shield, [[0.03, 0.225, 0.03, 0.03], [0.34, 0.31, 0.03, 0.0], [0.7, 0.155, 0.03, -0.02]], cream)
	b.block(id, Vector3(0, 0.29, -0.1), Vector3(0.42, 0.07, 0.6), dark)
	# The tail and its pale side panels, the seat.
	_hull(b, Vector3(0, 0.55, 0.88), [[0.0, 0.0, 0.0, 0.04], [0.0, 0.1, 0.09, 0.04], [0.3, 0.27, 0.21], [0.56, 0.23, 0.2], [0.75, 0.13, 0.2], [0.75, 0.0, 0.0]], paint, 0.3)
	b.block(id, Vector3(0, 0.55, 0.55), Vector3(0.56, 0.17, 0.26), cream)
	var length := 0.5 if delivery else 0.68
	_hull(b, Vector3(0, 0.79, length), [[0.0, 0.0, 0.0], [0.0, 0.13, 0.05], [length * 0.5, 0.17, 0.065], [length, 0.12, 0.05], [length, 0.0, 0.0]], dark)
	if not b.lite:
		b.tube(Vector3(-0.19, 0.2, 0.3), Vector3(-0.2, 0.25, 0.84), 0.06, Models.fin(CHROME))
	# The bars in their cowl, the lamps.
	b.prism(Transform3D(Basis.IDENTITY, Vector3(0, 0.9, -0.5)), [[0.0, 0.07, 0.07], [0.12, 0.15, 0.1], [0.21, 0.11, 0.07], [0.21, 0.0, 0.0]], paint)
	_bars(b, 0.34, Vector3(0, 1.04, -0.48), 0.0 if delivery else 0.17)
	_lamp(b, Vector3(0, 1.02, -0.6), Vector2(0.08, 0.07), Models.fin(Models.HEADLIGHT, Models.HEAD_LAMP))
	_lamp(b, Vector3(0, 0.62, 0.89), Vector2(0.08, 0.045), Models.fin(Models.TAIL, Models.TAIL_LAMP), true)
	if delivery:
		b.block(id, Vector3(0, 1.09, 0.65), Vector3(0.62, 0.52, 0.54), Models.fin(TEAL))
		b.block(id, Vector3(0, 1.1, 0.65), Vector3(0.64, 0.13, 0.56), cream, b.lite)
		b.block(id, Vector3(0, 1.36, 0.65), Vector3(0.66, 0.07, 0.58), Models.fin(TEAL_DARK))


## The sport bike: a wedge nose, a full fairing, a fat tank and a tail kicked up.
static func _sport(b: Body) -> void:
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var dark := Models.fin(INK)
	var metal := Models.fin(METAL)
	var front := Vector3(0, 0.3, -0.7)
	var rear := Vector3(0, 0.3, 0.7)
	_wheel(b, front, 0.3, 0.13, CHROME, FRONT)
	_wheel(b, rear, 0.3, 0.2, CHROME, REAR)
	for x: float in [-0.1, 0.1]:
		b.tube(front + Vector3(x, 0, 0), Vector3(x, 0.92, -0.5), 0.03, Models.fin(Color("#b98a4e")))
		if not b.lite:
			b.tube(Vector3(x * 0.9, 0.42, 0.18), rear + Vector3(x * 1.35, 0, 0), 0.045, metal)
	_hull(b, front + Vector3(0, 0.3, 0.2), [[0.0, 0.0, 0.0], [0.0, 0.08, 0.04], [0.24, 0.08, 0.05, 0.02], [0.42, 0.05, 0.03, -0.05], [0.42, 0.0, 0.0, -0.05]], paint)
	if b.lite:
		b.tube(Vector3(0, 0.42, 0.18), rear, 0.055, metal, 3)
	# The nose with its dark screen, the side fairing down to the belly.
	_hull(b, Vector3(0, 0.84, -0.32), [[0.0, 0.0, 0.0], [0.0, 0.21, 0.18], [0.3, 0.22, 0.15, -0.02], [0.64, 0.06, 0.04, -0.1], [0.64, 0.0, 0.0, -0.1]], paint, 0.25)
	_hull(b, Vector3(0, 0.99, -0.42), [[0.0, 0.0, 0.0], [0.0, 0.15, 0.14], [0.34, 0.08, 0.03, -0.09], [0.34, 0.0, 0.0, -0.09]], Models.fin(Models.GLASS))
	b.prism(Transform3D(Basis.IDENTITY, Vector3(0, 0.24, -0.16)), [[0.0, 0.0, 0.0], [0.0, 0.14, 0.24, 0.08], [0.26, 0.24, 0.36, 0.0], [0.6, 0.2, 0.22, -0.12], [0.6, 0.0, 0.0]], paint)
	if not b.lite:
		b.block(Transform3D(Basis(Vector3.RIGHT, 0.5), Vector3(0, 0.55, -0.16)), Vector3.ZERO, Vector3(0.49, 0.09, 0.3), dark)
	if not b.lite:
		b.block(Transform3D.IDENTITY, Vector3(0, 0.5, 0.24), Vector3(0.24, 0.36, 0.4), metal)
	# The tank, the seat, the tail.
	_hull(b, Vector3(0, 0.88, 0.22), [[0.0, 0.0, 0.0], [0.0, 0.12, 0.08, -0.01], [0.34, 0.2, 0.15, 0.01], [0.58, 0.12, 0.08, -0.03], [0.58, 0.0, 0.0]], paint, 0.3)
	b.block(Transform3D(Basis(Vector3.RIGHT, -0.14), Vector3(0, 0.87, 0.34)), Vector3.ZERO, Vector3(0.26, 0.1, 0.32), dark)
	_hull(b, Vector3(0, 1.06, 0.95), [[0.0, 0.0, 0.0], [0.0, 0.05, 0.03], [0.4, 0.15, 0.1], [0.6, 0.13, 0.1], [0.6, 0.0, 0.0]], paint, 0.0, -14.0)
	b.prism(Body.along(Vector3(0.2, 0.46, 0.36), Vector3(0.23, 0.66, 0.84)), [[0.0, 0.0, 0.0], [0.0, 0.05, 0.05], [0.12, 0.068, 0.068], [0.5, 0.068, 0.068], [0.5, 0.0, 0.0]], Models.fin(CHROME))
	_bars(b, 0.27, Vector3(0, 0.93, -0.44), 0.13)
	_lamp(b, Vector3(0, 0.76, -0.9), Vector2(0.09, 0.035), Models.fin(Models.HEADLIGHT, Models.HEAD_LAMP))
	_lamp(b, Vector3(0, 1.0, 0.92), Vector2(0.08, 0.03), Models.fin(Models.TAIL, Models.TAIL_LAMP), true)


## The cruiser: a raked fork, a teardrop tank, a big bright V-twin, high bars and fat mudguards.
static func _cruiser(b: Body) -> void:
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var dark := Models.fin(INK)
	var chrome := Models.fin(CHROME)
	var front := Vector3(0, 0.3, -0.92)
	var rear := Vector3(0, 0.3, 0.72)
	_wheel(b, front, 0.3, 0.1, CHROME, FRONT)
	_wheel(b, rear, 0.3, 0.2, CHROME, REAR)
	for x: float in [-0.095, 0.095]:
		b.tube(front + Vector3(x, 0, 0), Vector3(x, 1.08, -0.575), 0.032, chrome)
		b.pipe([Vector3(x, 1.08, -0.57), Vector3(x * 3.0, 1.36, -0.6), Vector3(x * 4.2, 1.36, -0.32)], 0.024, dark)
	b.pipe([Vector3(0, 0.95, -0.56), Vector3(0, 0.3, -0.42), Vector3(0, 0.28, 0.14), rear], 0.045, dark)
	# Fat mudguards, the tank, the long saddle and the pad behind it.
	_hull(b, front + Vector3(0, 0.29, 0.3), [[0.0, 0.0, 0.0], [0.0, 0.07, 0.05, -0.08], [0.24, 0.08, 0.07, 0.02], [0.48, 0.06, 0.04, -0.06], [0.48, 0.0, 0.0]], paint)
	_hull(b, rear + Vector3(0, 0.24, 0.42), [[0.0, 0.0, 0.0], [0.0, 0.13, 0.08, -0.16], [0.3, 0.15, 0.12, 0.04], [0.62, 0.13, 0.1, 0.02], [0.62, 0.0, 0.0]], paint)
	_hull(b, Vector3(0, 0.84, 0.0), [[0.0, 0.0, 0.0], [0.0, 0.06, 0.04, -0.03], [0.36, 0.18, 0.13, 0.02], [0.58, 0.09, 0.08, 0.02], [0.58, 0.0, 0.0]], paint, 0.3)
	_hull(b, Vector3(0, 0.72, 0.5), [[0.0, 0.0, 0.0], [0.0, 0.17, 0.07, 0.04], [0.28, 0.19, 0.06], [0.5, 0.09, 0.05, 0.02], [0.5, 0.0, 0.0]], dark)
	b.block(Transform3D.IDENTITY, Vector3(0, 1.0, 0.56), Vector3(0.2, 0.34, 0.07), dark)
	# The V-twin as two blocks leaning apart on a dark case; two pipes in one low on the right.
	if not b.lite:
		b.block(Transform3D.IDENTITY, Vector3(0, 0.41, -0.12), Vector3(0.3, 0.26, 0.36), Models.fin(METAL))
	for z: float in [-1.0, 1.0]:
		var engine := Transform3D(Basis(Vector3.RIGHT, z * 0.45), Vector3(0, 0.63, -0.12 + z * 0.13))
		b.block(engine, Vector3.ZERO, Vector3(0.24, 0.24, 0.17), chrome, b.lite)
	b.tube(Vector3(0.22, 0.38, -0.3), Vector3(0.25, 0.42, 0.92), 0.07, chrome)
	_lamp(b, Vector3(0, 0.98, -0.8), Vector2(0.1, 0.1), Models.fin(Models.HEADLIGHT, Models.HEAD_LAMP))
	_lamp(b, Vector3(0, 0.6, 1.13), Vector2(0.07, 0.045), Models.fin(Models.TAIL, Models.TAIL_LAMP), true)


# --- the riders --------------------------------------------------------------------------------

## Each bike's rider: hips, lean (degrees), the right foot and hand (mirrored), his coat.
static func _rider(b: Body, kind: int) -> void:
	var hips: Vector3 = [Vector3(0, 0.89, 0.12), Vector3(0, 0.89, 0.13), Vector3(0, 0.98, 0.27), Vector3(0, 0.83, 0.12)][kind]
	var lean: float = [-14.0, -17.0, -58.0, 3.0][kind]
	var foot: Vector3 = [Vector3(0.12, 0.41, -0.2), Vector3(0.12, 0.41, -0.16), Vector3(0.24, 0.47, 0.36), Vector3(0.24, 0.47, -0.52)][kind]
	var hand: Vector3 = [Vector3(0.28, 1.06, -0.45), Vector3(0.28, 1.06, -0.45), Vector3(0.225, 0.95, -0.4), Vector3(0.39, 1.37, -0.3)][kind]
	var coat: Array = [Models.fin(Color("#c9b48f")), Models.fin(TEAL), Models.fin(Color.WHITE, Models.PAINT), Models.fin(LEATHER)][kind]
	var trousers := Models.fin(LEATHER if kind == SCIGACZ else JEANS)
	var boots := Models.fin(Color("#1a1a1c"))
	var gloves := Models.fin(INK)
	var skin := Models.fin(RiderModels.SKIN)
	var pelvis := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(lean * 0.4)), hips)
	var chest := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(lean)), hips)
	# Two jackets, the bike's own and the look's burgundy one. A delivery rider keeps his firm's.
	var coats := [coat] if kind == DOSTAWA else [[coat[0], Vector2(coat[1].x, OWN_COAT)], Models.fin(COAT, Models.FIXED, OTHER_COAT)]
	for s: float in [-1.0, 1.0]:
		var mirror := Vector3(s, 1, 1)
		var hip := pelvis * Vector3(s * 0.09, 0, 0)
		var ankle := foot * mirror
		var knee := RiderModels._joint(hip, ankle, RiderModels.THIGH, RiderModels.SHIN, Vector3(s * (0.75 if kind == SCIGACZ else 0.12), 0.6, -1.0))
		RiderModels._leg(b, hip, knee, ankle, trousers, trousers, 1.14)
		RiderModels._shoe(b, ankle, 0.0 if kind != SCIGACZ else 0.35, boots)
		var sh := chest * Vector3(s * 0.24, 0.43, 0.0)
		var el := RiderModels._joint(sh, hand * mirror, RiderModels.UPPER, RiderModels.FORE, Vector3(s * 0.7, -0.7, 0.3))
		for f: Array in coats:
			RiderModels._arm(b, sh, el, hand * mirror, f, 0.98, f, gloves if f == coats[0] else [], 1.18)
	RiderModels._pelvis(b, pelvis, trousers)
	for f: Array in coats:
		b.prism(chest, RiderModels._trunk(0.53, 1.14, -0.07, b.lite), f, 0.3)
		if kind != SKUTER or b.lite:
			continue
		# The coat's skirts over the thighs.
		b.prism(chest, [[-0.18, 0.0, 0.0], [-0.18, 0.25, 0.2, -0.05], [0.0, 0.21, 0.16]], f, 0.3)
	var up := deg_to_rad([-2.0, -6.0, -22.0, 0.0][kind])
	var head := Transform3D(Basis(Vector3.RIGHT, up), chest * Vector3(0, 0.53, 0.0))
	RiderModels._head(b, head, skin)
	var top := RiderModels.skull(head)
	if kind == SCIGACZ:
		_full_face(b, top, Models.fin(HELMET), Models.fin(Models.GLASS))
		_full_face(b, RiderModels.over(top, 0.0), Models.fin(INK, Models.FIXED, DARK_HELMET), [])
		_full_face(b, RiderModels.over(top, 0.0), Models.fin(GOLD, Models.FIXED, GOLD_HELMET), [])
	else:
		_open_helmets(b, top, kind != CHOPPER)
	if kind == CHOPPER:
		var grey := Models.fin(Color("#8a7a66"))
		if not b.lite:
			b.block(top, Vector3(0, 0.09, -0.08), Vector3(0.13, 0.14, 0.09), grey)
		RiderModels._shades(b, top, Models.fin(INK))


## An open helmet; `peak`: with a peak and a dark band (else the cruiser's half shell).
static func _open_helmet(b: Body, top: Transform3D, f: Array, peak: bool) -> void:
	RiderModels._dome(b, top * Transform3D(Basis.from_scale(Vector3.ONE * 1.08), Vector3(0, 0.2, 0.006)), f)
	if peak:
		b.block(top, Vector3(0, 0.205, -0.155), Vector3(0.18, 0.03, 0.13), Models.fin(INK))


## White, or the look's dark or mustard one over it.
static func _open_helmets(b: Body, top: Transform3D, peak: bool) -> void:
	_open_helmet(b, top, Models.fin(HELMET), peak)
	_open_helmet(b, RiderModels.over(top, 0.0), Models.fin(INK, Models.FIXED, DARK_HELMET), false)
	_open_helmet(b, RiderModels.over(top, 0.0), Models.fin(GOLD, Models.FIXED, GOLD_HELMET), false)


static func _full_face(b: Body, top: Transform3D, f: Array, glass: Array) -> void:
	var at := top * Transform3D(Basis.IDENTITY, Vector3(0, 0.05, 0.0))
	if b.lite:
		b.prism(at, [[0.0, 0.09, 0.11], [0.12, 0.128, 0.15], [0.31, 0.07, 0.09], [0.31, 0.0, 0.0]], f, 0.35)
	else:
		b.prism(at, [[0.0, 0.0, 0.0], [0.0, 0.09, 0.11], [0.12, 0.128, 0.15], [0.23, 0.12, 0.142], [0.31, 0.07, 0.09], [0.31, 0.0, 0.0]], f, 0.35)
	if not glass.is_empty():
		b.block(top, Vector3(0, 0.205, -0.105), Vector3(0.23, 0.085, 0.145), glass)


## A thrown rider (his clothes the instance's colour) in bike_riders.gd's four poses, about his
## pelvis: the joints are found from the middles of its boxes, so the two agree on what he touches.
static func rider_mesh() -> ArrayMesh:
	return RiderModels.mesh("thrown", rider_shapes)


static func rider_shapes(lite := false) -> Array:
	var shapes: Array = []
	var clothes := Models.fin(Color.WHITE, Models.PAINT)
	var jeans := Models.fin(JEANS)
	var boots := Models.fin(Color("#1a1a1c"))
	for k in BikeRiders.POSES.size():
		var pose: Array = BikeRiders.POSES[k]
		var b := Body.new(lite)
		if lite:
			# Match the box contact height when the rider lands on his back or sits up.
			b.root.origin = [Vector3(0, 0, -0.01), Vector3(0, 0.02, -0.05), Vector3(0, 0.094, -0.045), Vector3.ZERO][k]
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
			RiderModels._shoe(b, ankle, -1.3 if flat else 0.0, boots)
			var sh := torso + Vector3(s * 0.24, 0.17, 0.0)
			var upper: Vector3 = pose[9 + i * 2][0]
			var fore: Vector3 = pose[10 + i * 2][0]
			# The elbow is where the two boxes meet, the hand as far past the forearm's middle.
			var mid := (upper + fore) * 0.5
			var el := sh + (mid - sh).normalized() * RiderModels.UPPER
			var wr := el + (mid + (fore - mid) * 2.0 - el).normalized() * RiderModels.FORE
			RiderModels._arm(b, sh, el, wr, clothes, 0.98, clothes, boots, 1.18)
		var hips := Transform3D(Basis.IDENTITY, Vector3.ZERO)
		RiderModels._pelvis(b, hips, jeans)
		var neck := torso + Vector3(0, 0.27, (face.z - torso.z) * 0.6)
		var spine := Body.along(Vector3.ZERO, neck)
		b.prism(spine, RiderModels._trunk(neck.length(), 1.14, -0.05, b.lite), clothes, 0.3)
		var head := Transform3D(Basis.IDENTITY, neck)
		RiderModels._head(b, head, Models.fin(RiderModels.SKIN))
		_open_helmets(b, RiderModels.skull(head), true)
		shapes.append(b.s)
	return shapes
