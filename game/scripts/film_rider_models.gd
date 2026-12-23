extends RefCounted
## The close-up runners, cyclists, bikes, e-scooters, skaters for filming only (F 2026-12-23: the box
## figures look too square in a reel; "in the reels let them be", but the game keeps its light ones):
## round limbs on a jointed body, real bicycle frames, a stride and a pedal stroke that move.
## film_riders.gd (--film-riders) puts them over the city's own; a reel's rig may also draw them itself:
## `runner_mesh()` and the others with `material()`, INSTANCE_CUSTOM = paint and `alpha(look, still)`.
##
## One mesh is one figure in four key poses, a quarter of a cycle apart, in the slots of a models.gd
## family. `material()` runs through them (two sine waves through the four keys: a point that goes
## round a circle, a pedal or a spoke, stays exactly on it). What differs between people (a cap, a pony
## tail, tights, the kind of bike) is a "look" bit in the instance's alpha, as models.gd PERSON's looks.
##
## Everything faces -z with the ground at y 0. No export carries this file (export_presets.cfg).

const Models := preload("res://scripts/models.gd")
const SHADER := preload("res://shaders/actor.gdshader")

## Radians a second of the stride and the pedals, the walkers' own beat (172 steps and 86 turns a
## minute), so a filmed loop closes on the same frames for all of them.
const BEAT := 9.0
## Alpha 2 (as for models.gd people): the figure holds one pose.
const STILL := 2.0

## Look bits (actor.gdshader: UV.y 20 + bit is drawn with it, 40 + bit without).
enum Run { CAP, PONY, TIGHTS, FAIR, BIB, SHADES, VEST, LONG, BAND, TEAL }
enum Ride { AERO, SHADES, FAIR, BAND, LONG }
enum City { PARKED, STEP, CARGO, PONY, HELMET }
enum Roll { SCOOTER, BLADER, CYCLIST, SKATER }

const SKIN := Color("#d9a47b")
const BROWN := Color("#3b2a20")
const BLOND := Color("#b98a4e")
const INK := Color("#17181c")
const WHITE := Color("#f2efe8")
const STEEL := Color("#aeb3b9")
const TYRE := Color("#1b1b1e")
const THIGH := 0.43
const SHIN := 0.43
const UPPER := 0.29
const FORE := 0.27

## actor.gdshader's lines that `material()` builds on.
const SHADER_UNIFORM := "uniform float walk = 0.0;"
const SHADER_BRANCH := "		if (shape > 0) {"
const GAIT := """		if (gait > 0.0) {
			// The one curve of two harmonics through the four keys. An alpha of 2 or more below its
			// look's 16s holds the pose.
			float at = float(INSTANCE_ID) * 1.7 + (mod(INSTANCE_CUSTOM.a, 16.0) < 2.0 ? TIME * gait : 0.0);
			float c1 = 0.5 * cos(at);
			float s1 = 0.5 * sin(at);
			float c2 = 0.25 * cos(2.0 * at);
			vec4 w = vec4(0.25 + c2 + c1, 0.25 - c2 + s1, 0.25 + c2 - c1, 0.25 - c2 - s1);
			VERTEX = VERTEX * w.x + CUSTOM0.xyz * w.y + CUSTOM1.xyz * w.z + CUSTOM2.xyz * w.w;
			NORMAL = normalize(NORMAL * w.x + unpack_normal(CUSTOM0.w) * w.y + unpack_normal(CUSTOM1.w) * w.z
					+ unpack_normal(CUSTOM2.w) * w.w);
			shape = 0;
		} else if (shape > 0) {"""

static var _cache := {}


## The moving material of these meshes: the game's own (Models.material(), so the lamps, snow and rain
## stay one thing) with the gait added to a copy of its shader.
static func material() -> ShaderMaterial:
	if not _cache.has("material"):
		var code := SHADER.code
		if code.count(SHADER_UNIFORM) != 1 or code.count(SHADER_BRANCH) != 1:
			push_error("film_rider_models: actor.gdshader's lines have changed; the figures will not move")
		var shader := Shader.new()
		shader.code = code.replace(SHADER_UNIFORM, SHADER_UNIFORM + "\nuniform float gait = 0.0;").replace(SHADER_BRANCH, GAIT)
		var m := Models.material().duplicate() as ShaderMaterial
		m.shader = shader
		m.set_shader_parameter("gait", BEAT)
		_cache["material"] = m
	return _cache["material"]


static func runner_mesh() -> ArrayMesh:
	return _built(_runner)


static func roadie_mesh() -> ArrayMesh:
	return _built(_roadie)


static func city_mesh() -> ArrayMesh:
	return _built(_city)


## The e-scooter rider, the rollerblader, the footbridge's cyclist and the skateboarder in one mesh
## (city_life.gd `scooter_mesh`'s four): an instance's look is 1 << its Roll.
static func roller_mesh() -> ArrayMesh:
	return _built(_roller)


static func _built(build: Callable) -> ArrayMesh:
	var key := build.get_method()
	if not _cache.has(key):
		var shapes: Array = []
		for k in 4:
			var b := Body.new()
			build.call(b, k)
			shapes.append(b.s)
		_cache[key] = boxed(Models.family(shapes))
	return _cache[key]


## Every pose and swing is inside this box (a mesh's own holds only the first pose).
static func boxed(m: ArrayMesh) -> ArrayMesh:
	m.custom_aabb = AABB(Vector3(-1.1, -1.0, -1.7), Vector3(2.2, 3.1, 2.9))
	return m


## An instance's alpha from its looks. Add 0 to 0.99 for a runner's shorts (actor.gdshader TROUSERS).
static func alpha(look: int, still := false) -> float:
	return 16.0 * look + (STILL if still else 0.0)


## A runner's look from his own number: a stable mix, no shared random numbers drawn.
static func runner_look(key: int) -> int:
	var h := hash(key * 7919 + 31)
	var look := 0
	if h % 100 < 30:
		look |= 1 << Run.CAP
	if (h / 100) % 100 < 45:
		look |= 1 << Run.PONY
	if (h / 10000) % 100 < 40:
		look |= 1 << Run.TIGHTS
	if (h / 1000000) % 100 < 35:
		look |= 1 << Run.FAIR
	if (h / 1000) % 100 < 25:
		look |= 1 << Run.SHADES
	# What he wears: a vest, a long sleeve or a T-shirt; a pale band across it; coral or teal shoes.
	h = hash(key * 104729 + 17)
	if h % 100 < 30:
		look |= 1 << Run.VEST
	elif h % 100 < 60:
		look |= 1 << Run.LONG
	if (h / 100) % 100 < 35:
		look |= 1 << Run.BAND
	if (h / 10000) % 100 < 50:
		look |= 1 << Run.TEAL
	return look


## A city bike's alpha: `shape` is city_life.gd's COMMUTER, ROWERILO, CARGO or PARKED, `key` the
## rider's own number, `still` while he waits.
static func city_alpha(shape: int, key: int, still: bool) -> float:
	if shape == 3:
		return alpha(1 << City.PARKED | 1 << City.STEP, true)
	var h := hash(key * 7919 + 5)
	var look := [0, 1 << City.STEP, 1 << City.CARGO][shape] as int
	if h % 100 < 45:
		look |= 1 << City.PONY
	if (h / 100) % 100 < 35:
		look |= 1 << City.HELMET
	return alpha(look, still)


## A road rider's look: `aero` the time-trial bike and helmet.
static func roadie_look(key: int, aero: bool) -> int:
	var h := hash(key * 7919 + 11)
	return int(aero) << Ride.AERO | int(h % 100 < 60) << Ride.SHADES | int((h / 100) % 100 < 35) << Ride.FAIR \
			| int((h / 10000) % 100 < 45) << Ride.BAND | int((h / 1000000) % 100 < 40) << Ride.LONG


## Round solids into a models.gd Shape, smooth-shaded.
class Body:
	extends RefCounted
	var s := Models.Shape.new()
	## Stands everything that follows somewhere else.
	var root := Transform3D.IDENTITY
	## Over 0: this UV.y mark on everything that follows, and what a look would add is left out.
	var only := -1.0

	func _tri(xf: Transform3D, p: Array[Vector3], n: Array[Vector3], f: Array, sorted := false) -> void:
		var part: Vector2 = f[1]
		if only >= 0.0:
			if part.y > Models.LOOK - 0.5 and part.y < Models.NOT_LOOK - 0.5:
				return
			part.y = only
		xf = root * xf
		var order := [0, 1, 2]
		# Godot's front faces are clockwise. Decided before `xf`, so every pose winds the same way.
		if not sorted and (p[1] - p[0]).cross(p[2] - p[0]).dot(n[0] + n[1] + n[2]) > 0.0:
			order = [0, 2, 1]
		for k: int in order:
			s.pos.append(xf * p[k])
			s.nrm.append((xf.basis * n[k]).normalized())
			s.col.append(f[0])
			s.uv.append(part)
		s.flip.append(0)
		s.solid.append(1)

	## A solid of ellipses across the local y axis: rings [y, half x, half z, z shift]. A ring of
	## no size closes the end; an open end is hidden inside its neighbour. The rings go round the outside
	## from the low end to the high one: that says which side faces out, also where they fold back.
	func turned(xf: Transform3D, rings: Array, n: int, f: Array) -> void:
		var m := n
		var pos: Array = []
		var nrm: Array = []
		for i in rings.size():
			var r: Array = rings[i]
			var a: Array = rings[maxi(i - 1, 0)]
			var b: Array = rings[mini(i + 1, rings.size() - 1)]
			var tip: bool = float(r[1]) < 0.0005
			var row_p: Array[Vector3] = []
			var row_n: Array[Vector3] = []
			for k in m:
				var u := TAU * (k + 0.5) / m
				var at := func(q: Array) -> Vector3: return Vector3(cos(u) * float(q[1]), q[0], sin(u) * float(q[2]) + (float(q[3]) if q.size() > 3 else 0.0))
				row_p.append(at.call(r))
				if tip:
					row_n.append(Vector3(0, 1.0 if i > 0 and float(r[0]) > float(a[0]) or i == 0 and float(r[0]) > float(b[0]) else -1.0, 0))
					continue
				var along: Vector3 = at.call(b) - at.call(a)
				var round_ := Vector3(-sin(u) * float(r[1]), 0, cos(u) * float(r[2]))
				var nn := along.cross(round_).normalized()
				row_n.append(nn)
			pos.append(row_p)
			nrm.append(row_n)
		for i in rings.size() - 1:
			for k in m:
				var j := (k + 1) % m
				if float(rings[i][1]) >= 0.0005:
					_tri(xf, [pos[i][k], pos[i][j], pos[i + 1][k]], [nrm[i][k], nrm[i][j], nrm[i + 1][k]], f, true)
				if float(rings[i + 1][1]) >= 0.0005:
					_tri(xf, [pos[i][j], pos[i + 1][j], pos[i + 1][k]], [nrm[i][j], nrm[i + 1][j], nrm[i + 1][k]], f, true)

	func ball(xf: Transform3D, r: Vector3, n: int, f: Array, from := -90.0, to := 90.0) -> void:
		var m := maxi(n / 2, 3)
		var rings: Array = []
		for i in m + 1:
			var a := deg_to_rad(lerpf(from, to, float(i) / m))
			var c := cos(a) if absf(cos(a)) > 0.001 else 0.0
			rings.append([sin(a) * r.y, c * r.x, c * r.z])
		turned(xf, rings, n, f)

	## A straight round tube from a to b.
	func tube(a: Vector3, b: Vector3, r: float, f: Array, n := 6, r2 := -1.0) -> void:
		var l := a.distance_to(b)
		turned(along(a, b), [[0.0, r, r], [l, r if r2 < 0.0 else r2, r if r2 < 0.0 else r2]], n, f)

	func pipe(pts: Array, r: float, f: Array, n := 6) -> void:
		for i in pts.size() - 1:
			tube(pts[i], pts[i + 1], r, f, n)

	## Local y from a towards b, local z as near to the figure's z as it can be.
	static func along(a: Vector3, b: Vector3) -> Transform3D:
		var y := (b - a).normalized()
		var x := y.cross(Vector3.BACK)
		x = Vector3.RIGHT if x.length() < 0.05 else x.normalized()
		if absf(y.x) < 0.7:
			x = (Vector3.RIGHT - y * y.x).normalized()
		return Transform3D(Basis(x, y, x.cross(y)), a)

	## A box with its edges cut is not worth its triangles here: a plain one, flat-shaded.
	func block(xf: Transform3D, c: Vector3, size: Vector3, f: Array) -> void:
		var h := size * 0.5
		for axis in 3:
			for sgn: float in [-1.0, 1.0]:
				var n := Vector3.ZERO
				n[axis] = sgn
				var u := Vector3.ZERO
				u[(axis + 1) % 3] = h[(axis + 1) % 3]
				var v := Vector3.ZERO
				v[(axis + 2) % 3] = h[(axis + 2) % 3]
				var o := c + n * h[axis]
				_tri(xf, [o - u - v, o + u - v, o + u + v], [n, n, n], f)
				_tri(xf, [o - u - v, o + u + v, o - u + v], [n, n, n], f)

	## A bicycle wheel turned by `turn`: the tyre, a bright rim, spokes and a hub.
	func wheel(at: Vector3, r: float, thick: float, turn: float, y := 0.0, disc := false) -> void:
		var m := 24
		var spin := Transform3D(Basis(Vector3.RIGHT, -turn), at)
		for part in 2:
			var sec: Array = [[thick, 0.0], [0.0, thick], [-thick, 0.0], [0.0, -thick]] if part == 0 else \
					[[thick * 0.6, 0.004], [thick * 0.6, -0.012], [-thick * 0.6, -0.012], [-thick * 0.6, 0.004]]
			var rr := r - thick if part == 0 else r - thick * 1.9
			var f := Models.fin(TYRE if part == 0 else Color("#6f757c"), Models.FIXED, y)
			for k in m:
				for q in 4:
					var p: Array[Vector3] = []
					var n: Array[Vector3] = []
					for c: Array in [[k, q], [k + 1, q], [k + 1, q + 1], [k, q + 1]]:
						var a := TAU * float(c[0] % m) / m
						var e: Array = sec[int(c[1]) % 4]
						var dir := Vector3(0, cos(a), sin(a))
						p.append(dir * (rr + float(e[1])) + Vector3(e[0], 0, 0))
						n.append((dir * float(e[1]) + Vector3(e[0], 0, 0)).normalized())
					_tri(spin, [p[0], p[1], p[2]], [n[0], n[1], n[2]], f)
					_tri(spin, [p[0], p[2], p[3]], [n[0], n[2], n[3]], f)
		var hub := Models.fin(STEEL, Models.FIXED, y)
		tube(at - Vector3(0.045, 0, 0), at + Vector3(0.045, 0, 0), 0.022, hub, 6)
		var inner := r - thick * 2.0
		if disc:
			for k in m:
				for sgn: float in [-1.0, 1.0]:
					var a0 := TAU * k / m
					var a1 := TAU * ((k + 1) % m) / m
					var n := Vector3(sgn, 0, 0)
					_tri(spin, [n * 0.03, n * 0.008 + Vector3(0, cos(a0), sin(a0)) * inner, n * 0.008 + Vector3(0, cos(a1), sin(a1)) * inner],
							[n, n, n], Models.fin(INK if k % 6 != 0 else WHITE, Models.FIXED, y))
			return
		for k in 16:
			var a := TAU * k / 16
			var dir := Vector3(0, cos(a), sin(a))
			var w := Vector3(0, -sin(a), cos(a)) * 0.0035
			for sgn: float in [-1.0, 1.0]:
				var n := Vector3(sgn, 0, 0)
				var o := n * (0.03 if (k % 2 == 0) == (sgn > 0.0) else -0.03)
				_tri(spin, [o + dir * 0.02 - w, o + dir * 0.02 + w, dir * inner + w], [n, n, n], hub)
				_tri(spin, [o + dir * 0.02 - w, dir * inner + w, dir * inner - w], [n, n, n], hub)


# --- the body ----------------------------------------------------------------------------------

## The middle joint of a two-bone limb from a to b, bent towards `to`.
static func _joint(a: Vector3, b: Vector3, la: float, lb: float, to: Vector3) -> Vector3:
	var d := clampf(a.distance_to(b), 0.05, la + lb - 0.002)
	var dir := (b - a).normalized()
	var x := (la * la - lb * lb + d * d) / (2.0 * d)
	var side := (to - dir * to.dot(dir)).normalized()
	return a + dir * x + side * sqrt(maxf(la * la - x * x, 0.0))


static func _look(colour: Color, bit: int, with := true, part := Models.FIXED) -> Array:
	return Models.fin(colour, part, (Models.LOOK if with else Models.NOT_LOOK) + bit)


## A leg by its joints: the bare or covered thigh and the calf.
static func _leg(b: Body, hip: Vector3, knee: Vector3, ankle: Vector3, thigh: Array, calf: Array, fat := 1.0) -> void:
	fat *= 1.12
	var l := hip.distance_to(knee)
	b.turned(Body.along(hip, knee), [[-0.03, 0.05 * fat, 0.055 * fat], [0.05, 0.08 * fat, 0.086 * fat], [l * 0.45, 0.075 * fat, 0.082 * fat],
			[l * 0.85, 0.054 * fat, 0.06 * fat], [l + 0.015, 0.05 * fat, 0.055 * fat], [l + 0.05, 0.0, 0.0]], 9, thigh)
	l = knee.distance_to(ankle)
	b.turned(Body.along(knee, ankle), [[-0.04, 0.0, 0.0], [-0.01, 0.045 * fat, 0.05 * fat], [l * 0.3, 0.054 * fat, 0.062 * fat, 0.014],
			[l * 0.65, 0.041 * fat, 0.046 * fat, 0.006], [l, 0.031 * fat, 0.035 * fat]], 9, calf)


## A shoe at the ankle, its toe pitched `pitch` down (radians): the upper, a pale sole, the sock.
static func _shoe(b: Body, ankle: Vector3, pitch: float, colour: Array, sole: Array, sock: Array) -> void:
	var xf := Transform3D(Basis(Vector3.RIGHT, -pitch), ankle)
	b.turned(xf * Transform3D(Basis.IDENTITY, Vector3(0, -0.05, 0)), [[0.0, 0.04, 0.047], [0.1, 0.044, 0.05], [0.103, 0.03, 0.03]], 7, sock)
	# Along the foot: local y runs from the heel to the toe.
	var foot := xf * Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), Vector3(0, -0.055, 0.075))
	b.turned(foot, [[-0.012, 0.0, 0.0], [0.0, 0.034, 0.036], [0.07, 0.042, 0.05, 0.012], [0.16, 0.048, 0.036, -0.004], [0.235, 0.036, 0.024, -0.012], [0.262, 0.0, 0.0, -0.012]], 7, colour)
	b.turned(foot, [[-0.02, 0.0, 0.0, -0.038], [0.0, 0.038, 0.014, -0.038], [0.16, 0.052, 0.014, -0.038], [0.24, 0.036, 0.014, -0.034], [0.27, 0.0, 0.0, -0.03]], 7, sole)


## An arm by its joints: a sleeve over the shoulder down to `sleeve` of the upper arm, skin below.
static func _arm(b: Body, sh: Vector3, el: Vector3, wr: Vector3, sleeve: Array, share: float, skin: Array, glove: Array, fat := 1.0) -> void:
	fat *= 1.12
	var l := sh.distance_to(el)
	var xf := Body.along(sh, el)
	var cuff := 0.056 if share < 0.9 else 0.047
	b.turned(xf, [[-0.055, 0.0, 0.0], [-0.03, 0.045 * fat, 0.045 * fat], [0.02, 0.06 * fat, 0.06 * fat], [l * share, cuff * fat, cuff * fat], [l * share + 0.003, 0.03, 0.03]], 8, sleeve)
	if share > 0.9:
		# A long sleeve goes on to the wrist.
		var fl := el.distance_to(wr)
		b.turned(Body.along(el, wr), [[-0.055, 0.0, 0.0], [-0.03, 0.042 * fat, 0.042 * fat], [0.02, 0.05 * fat, 0.05 * fat], [fl * 0.92, 0.037 * fat, 0.037 * fat], [fl * 0.92 + 0.003, 0.02, 0.02]], 8, sleeve)
	b.turned(xf, [[l * share * 0.8, 0.043 * fat, 0.045 * fat], [l * 0.6, 0.043 * fat, 0.045 * fat], [l, 0.036 * fat, 0.037 * fat], [l + 0.034, 0.0, 0.0]], 8, skin)
	l = el.distance_to(wr)
	xf = Body.along(el, wr)
	b.turned(xf, [[-0.03, 0.0, 0.0], [-0.005, 0.034 * fat, 0.036 * fat], [l * 0.3, 0.039 * fat, 0.041 * fat], [l, 0.025 * fat, 0.027 * fat]], 8, skin)
	b.turned(xf, [[l - 0.01, 0.024, 0.026], [l + 0.035, 0.026, 0.042], [l + 0.075, 0.022, 0.038], [l + 0.1, 0.0, 0.0]], 7, glove)


## A long sleeve over a bare arm, elbow to wrist and shoulder to elbow.
static func _sleeve(b: Body, sh: Vector3, el: Vector3, wr: Vector3, f: Array) -> void:
	var l := sh.distance_to(el)
	b.turned(Body.along(sh, el), [[l * 0.3, 0.05, 0.05], [l * 0.45, 0.058, 0.058], [l, 0.05, 0.05], [l + 0.03, 0.0, 0.0]], 8, f)
	l = el.distance_to(wr)
	b.turned(Body.along(el, wr), [[-0.03, 0.0, 0.0], [0.0, 0.048, 0.049], [l * 0.3, 0.05, 0.052], [l * 0.95, 0.036, 0.038], [l * 0.95 + 0.003, 0.02, 0.02]], 8, f)


## The head sits a little down into the neck and is drawn a tenth larger than life, as the game's
## small people are: it reads from the driving camera.
static func skull(neck: Transform3D) -> Transform3D:
	return neck * Transform3D(Basis.from_scale(Vector3.ONE * 1.1), Vector3(0, -0.05, 0))


## A head on its neck: the skull and jaw, nose, ears. `xf` stands on the base of the neck.
static func _head(b: Body, xf: Transform3D, skin: Array) -> void:
	b.turned(xf, [[-0.05, 0.075, 0.07], [0.0, 0.06, 0.06], [0.1, 0.056, 0.058]], 8, skin)
	xf = skull(xf)
	b.turned(xf, [[0.075, 0.0, 0.0, -0.035], [0.085, 0.036, 0.04, -0.035], [0.12, 0.062, 0.078, -0.018], [0.175, 0.076, 0.095, -0.008],
			[0.23, 0.08, 0.1, -0.002], [0.28, 0.066, 0.084, 0.0], [0.315, 0.03, 0.04, 0.0], [0.322, 0.0, 0.0, 0.0]], 12, skin)
	b.block(xf, Vector3(0, 0.172, -0.108), Vector3(0.022, 0.04, 0.03), skin)
	for x: float in [-0.033, 0.033]:
		b.block(xf, Vector3(x, 0.197, -0.094), Vector3(0.02, 0.016, 0.014), [INK, skin[1]])
	for x: float in [-0.08, 0.08]:
		b.block(xf, Vector3(x, 0.19, 0.004), Vector3(0.018, 0.05, 0.03), skin)


## A cap of hair over the skull, down to the neck behind.
static func _hair(b: Body, xf: Transform3D, f: Array) -> void:
	b.ball(xf * Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 0.222, 0.005)), Vector3(0.093, 0.117, 0.118), 12, f, -14.0, 90.0)


static func _pony(b: Body, xf: Transform3D, f: Array, swing: float) -> void:
	var a := xf * Vector3(0, 0.27, 0.1)
	var c := xf * Vector3(swing * 0.05, 0.2, 0.19)
	b.turned(Body.along(a, c), [[-0.01, 0.0, 0.0], [0.02, 0.028, 0.028], [0.1, 0.034, 0.034], [0.19, 0.022, 0.022], [0.25, 0.0, 0.0]], 7, f)


static func _shades(b: Body, xf: Transform3D, f: Array) -> void:
	b.turned(xf * Transform3D(Basis.IDENTITY, Vector3(0, 0.185, -0.012)), [[0.0, 0.074, 0.088], [0.006, 0.083, 0.1], [0.034, 0.084, 0.102], [0.04, 0.074, 0.088]], 12, f)


## Trunk rings from the hips (y 0) to the neck (y `l`), `fat` times as deep.
static func _trunk(l: float, fat := 1.0, hem := -0.04) -> Array:
	return [[hem - 0.02, 0.15, 0.12], [hem - 0.016, 0.204, 0.162 * fat], [0.08, 0.158, 0.117 * fat], [l * 0.38, 0.14, 0.1 * fat], [l * 0.65, 0.172, 0.118 * fat, -0.006],
			[l * 0.85, 0.188, 0.11 * fat, 0.0], [l * 0.94, 0.158, 0.09, 0.002], [l, 0.078, 0.07, 0.0], [l + 0.004, 0.04, 0.04]]


# --- the runner --------------------------------------------------------------------------------

## The leg through the stride at 0, 1/4, 1/2, 3/4: thigh forward, knee bent, foot pitched down (degrees).
const STRIDE := [[33.0, 16.0, -8.0], [-10.0, 22.0, 14.0], [-20.0, 82.0, 38.0], [36.0, 92.0, 12.0]]
## The hips' height at those moments: low as a foot lands, up in the air between.
const HIPS := [0.96, 1.0, 0.96, 1.0]


static func _runner(b: Body, k: int) -> void:
	var skin := Models.fin(SKIN)
	var phase := TAU * k / 4.0
	var twist := cos(phase)
	var hips := Vector3(0, HIPS[k], 0.02)
	var pelvis := Transform3D(Basis(Vector3.UP, 0.12 * twist), hips)
	var lean := deg_to_rad(-9.0)
	var chest := Transform3D(Basis(Vector3.UP, -0.16 * twist) * Basis(Vector3.RIGHT, lean), hips)
	for side: float in [-1.0, 1.0]:
		var q: Array = STRIDE[k if side > 0.0 else (k + 2) % 4]
		var th := deg_to_rad(q[0])
		var kn := th - deg_to_rad(q[1])
		var hip := pelvis * Vector3(side * 0.088, -0.02, 0)
		var knee := hip + Vector3(side * -0.012, -cos(th), -sin(th)) * THIGH
		var ankle := knee + Vector3(side * -0.01, -cos(kn), -sin(kn)) * SHIN
		_leg(b, hip, knee, ankle, skin, _look(SKIN, Run.TIGHTS, false))
		# Tights to the ankle, or loose shorts to the middle of the thigh.
		_leg(b, hip, knee, ankle, _look(INK, Run.TIGHTS), _look(INK, Run.TIGHTS), 1.06)
		b.turned(Body.along(hip, knee), [[-0.03, 0.05, 0.06], [0.03, 0.096, 0.104], [0.1, 0.108, 0.12], [0.2, 0.112, 0.124], [0.202, 0.07, 0.08]], 9, Models.fin(Color.WHITE, Models.TROUSERS))
		_shoe(b, ankle, deg_to_rad(q[2]) - kn * 0.75, _look(Color("#ff5a3c"), Run.TEAL, false), Models.fin(WHITE), Models.fin(WHITE))
		_shoe(b, ankle, deg_to_rad(q[2]) - kn * 0.75, _look(Color("#2fa8a0"), Run.TEAL), Models.fin(WHITE), Models.fin(WHITE))
		# The arm swings against its own leg, the elbow bent square.
		var sw := deg_to_rad(-14.0 - 38.0 * cos(phase + (0.0 if side > 0.0 else PI)))
		var sh := chest * Vector3(side * 0.168, 0.425, 0.0)
		var el := sh + chest.basis * (Vector3(side * 0.2, -cos(sw), -sin(sw)).normalized() * UPPER)
		var fw := sw + deg_to_rad(98.0)
		var wr := el + chest.basis * (Vector3(side * -0.3, -cos(fw), -sin(fw)).normalized() * FORE)
		_arm(b, sh, el, wr, _look(Color.WHITE, Run.VEST, false, Models.PAINT), 0.52, skin, skin)
		_sleeve(b, sh, el, wr, _look(Color.WHITE, Run.LONG, true, Models.PAINT))
		# A vest's bare shoulder.
		b.ball(Transform3D(Basis.IDENTITY, sh - chest.basis.x * side * 0.016), Vector3(0.062, 0.058, 0.057), 8, _look(SKIN, Run.VEST))
	b.turned(pelvis, [[-0.12, 0.08, 0.07], [-0.08, 0.15, 0.115], [0.0, 0.156, 0.116], [0.04, 0.13, 0.09]], 12, Models.fin(Color.WHITE, Models.TROUSERS))
	b.turned(chest, _trunk(0.5), 14, Models.fin(Color.WHITE, Models.PAINT))
	b.turned(chest, [[0.295, 0.13, 0.09], [0.3, 0.176, 0.126], [0.35, 0.186, 0.132], [0.355, 0.14, 0.1]], 14, _look(WHITE, Run.BAND))
	# A race number on the chest.
	b.block(chest, Vector3(0, 0.27, -0.112), Vector3(0.17, 0.13, 0.012), _look(WHITE, Run.BIB))
	b.block(chest, Vector3(0, 0.275, -0.12), Vector3(0.11, 0.05, 0.004), _look(INK, Run.BIB))
	var head := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-3.0)), chest * Vector3(0, 0.5, 0.0))
	_head(b, head, skin)
	var top := skull(head)
	_hair(b, top, _look(BROWN, Run.FAIR, false))
	_hair(b, top * Transform3D(Basis.from_scale(Vector3.ONE * 1.004), Vector3.ZERO), _look(BLOND, Run.FAIR))
	_pony(b, top, _look(BROWN, Run.PONY), sin(phase))
	_shades(b, top, _look(INK, Run.SHADES))
	# The cap, its peak forward.
	b.ball(top * Transform3D(Basis(Vector3.RIGHT, 0.1), Vector3(0, 0.232, 0.004)), Vector3(0.1, 0.116, 0.126), 12, _look(WHITE, Run.CAP), 0.0, 90.0)
	b.turned(top * Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3(0, 0.232, -0.1)), [[0.0, 0.0, 0.0], [0.002, 0.07, 0.085], [0.012, 0.068, 0.082], [0.014, 0.0, 0.0]], 10, _look(WHITE, Run.CAP))


# --- the bicycles ------------------------------------------------------------------------------

const CRANK := 0.17
const WHEEL := 0.34

## The pedals at key pose k: the right foot's ball, then the left's.
static func _pedals(bb: Vector3, k: int) -> Array[Vector3]:
	var a := TAU * k / 4.0
	var d := Vector3(0, cos(a), -sin(a)) * CRANK
	return [bb + d + Vector3(0.115, 0, 0), bb - d + Vector3(-0.115, 0, 0)]


## Cranks, chainring, chain and pedals.
static func _drive(b: Body, bb: Vector3, rear: Vector3, k: int, y := 0.0) -> void:
	var dark := Models.fin(INK, Models.FIXED, y)
	var steel := Models.fin(STEEL, Models.FIXED, y)
	var spin := Transform3D(Basis(Vector3.RIGHT, -TAU * k / 4.0) * Basis(Vector3.BACK, -PI * 0.5), bb + Vector3(0.05, 0, 0))
	b.turned(spin, [[0.0, 0.0, 0.0], [0.002, 0.095, 0.095], [0.01, 0.095, 0.095], [0.012, 0.07, 0.07], [0.013, 0.0, 0.0]], 12, steel)
	for r: float in [0.09, -0.09]:
		b.tube(bb + Vector3(0.055, r, 0.0), rear + Vector3(0.05, signf(r) * 0.035, 0.0), 0.006, dark, 4)
	var p := _pedals(bb, k)
	for i in 2:
		var x := 0.075 if i == 0 else -0.075
		b.tube(Vector3(x, bb.y, bb.z), Vector3(x, p[i].y, p[i].z), 0.013, steel, 5, 0.01)
		b.block(Transform3D(Basis.IDENTITY, p[i]), Vector3.ZERO, Vector3(0.085, 0.02, 0.075), dark)


static func _saddle(b: Body, at: Vector3, f: Array, wide := 1.0) -> void:
	b.turned(Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), at + Vector3(0, 0, 0.11)),
			[[-0.01, 0.0, 0.0], [0.0, 0.05 * wide, 0.018], [0.07, 0.068 * wide, 0.024], [0.16, 0.03, 0.018], [0.26, 0.018, 0.014], [0.27, 0.0, 0.0]], 8, f)


## A rider's legs down to the pedals.
static func _pedalling(b: Body, hips: Transform3D, bb: Vector3, k: int, thigh: Array, calf: Array, fat: float, shoe: Array, sole: Array, sock: Array, cuff: Array) -> void:
	var p := _pedals(bb, k)
	var a := TAU * k / 4.0
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		# The heel drops a little over the top and lifts at the bottom.
		var pitch := 0.28 - 0.16 * cos(a + (0.0 if i == 0 else PI))
		var ankle := p[i] + Vector3(-side * 0.012, 0, 0) + Basis(Vector3.RIGHT, -pitch) * Vector3(0, 0.105, 0.085)
		var hip := hips * Vector3(side * 0.09, 0, 0)
		var knee := _joint(hip, ankle, THIGH, SHIN, Vector3(side * 0.06, 0.2, -1.0))
		_leg(b, hip, knee, ankle, thigh, calf, fat)
		if not cuff.is_empty():
			b.turned(Body.along(hip, knee), [[-0.03, 0.05, 0.06], [0.04, 0.094, 0.1], [0.15, 0.096, 0.104], [0.29, 0.078, 0.084], [0.292, 0.05, 0.05]], 9, cuff)
		_shoe(b, ankle, pitch, shoe, sole, sock)


# --- the club cyclist --------------------------------------------------------------------------

## The middle of the road bike's bottom bracket.
const ROAD_BB := Vector3(0, 0.27, 0.09)


## The drop-bar road bike, its cranks at key pose `k`, the frame in `paint`.
static func _road_bike(b: Body, k: int, paint: Array) -> void:
	var carbon := Models.fin(INK)
	var bb := ROAD_BB
	var rear := Vector3(0, WHEEL, 0.5)
	var front := Vector3(0, WHEEL, -0.5)
	var turn := TAU * k / 4.0
	b.wheel(front, WHEEL, 0.017, turn)
	b.wheel(rear, WHEEL, 0.017, turn, Models.NOT_LOOK + Ride.AERO)
	b.wheel(rear, WHEEL, 0.017, turn, Models.LOOK + Ride.AERO, true)
	# The frame: head tube, top tube, down tube, seat tube and post, stays, fork.
	var seat := Vector3(0, 0.96, 0.3)
	var lug := Vector3(0, 0.78, 0.245)
	var low := Vector3(0, 0.7, -0.4)
	var crown := Vector3(0, 0.83, -0.365)
	b.tube(low, crown, 0.024, paint)
	b.tube(Vector3(0, 0.8, -0.372), lug, 0.019, paint)
	b.tube(Vector3(0, 0.725, -0.392), bb, 0.027, paint)
	b.tube(bb, lug, 0.019, paint)
	b.tube(lug, seat, 0.014, carbon)
	b.tube(bb + Vector3(-0.045, 0, 0), bb + Vector3(0.045, 0, 0), 0.026, carbon)
	for x: float in [-1.0, 1.0]:
		b.tube(bb + Vector3(x * 0.02, 0, 0), rear + Vector3(x * 0.055, 0, 0), 0.011, carbon, 5)
		b.tube(lug + Vector3(x * 0.012, -0.05, 0), rear + Vector3(x * 0.055, 0, 0), 0.009, carbon, 5)
		b.tube(low + Vector3(x * 0.022, 0, 0), front + Vector3(x * 0.05, 0, 0), 0.014, carbon, 5, 0.009)
	_drive(b, bb, rear, k)
	_saddle(b, seat + Vector3(0, 0.02, -0.0), carbon)
	b.tube(crown, Vector3(0, 0.865, -0.36), 0.018, carbon)
	b.tube(Vector3(0, 0.86, -0.36), Vector3(0, 0.875, -0.45), 0.016, carbon)
	b.tube(Vector3(-0.2, 0.875, -0.45), Vector3(0.2, 0.875, -0.45), 0.013, carbon)
	for x: float in [-0.2, 0.2]:
		b.pipe([Vector3(x, 0.875, -0.45), Vector3(x, 0.87, -0.535), Vector3(x, 0.82, -0.57), Vector3(x, 0.765, -0.54), Vector3(x, 0.745, -0.46)], 0.013, carbon, 5)
		b.tube(Vector3(x, 0.875, -0.52), Vector3(x, 0.93, -0.575), 0.016, carbon, 5, 0.012)
	for q: Array in [[Vector3(0, 0.45, -0.08), Vector3(0, 0.61, -0.24)]]:
		b.tube(q[0] + Vector3(0, 0.045, 0.045), q[1] + Vector3(0, 0.045, 0.045), 0.033, Models.fin(WHITE), 7)


static func _roadie(b: Body, k: int) -> void:
	var skin := Models.fin(SKIN)
	var carbon := Models.fin(INK)
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var bb := ROAD_BB
	_road_bike(b, k, paint)
	# The rider: long and low, a flat back, hands on the hoods.
	var hips := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-20.0)), Vector3(0, 1.0, 0.245))
	var chest := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-50.0)), Vector3(0, 1.015, 0.235))
	_pedalling(b, hips, bb, k, skin, skin, 1.0, Models.fin(WHITE), carbon, Models.fin(WHITE), carbon)
	b.turned(hips, [[-0.09, 0.05, 0.06], [-0.06, 0.125, 0.105], [0.03, 0.155, 0.12], [0.1, 0.13, 0.09]], 12, carbon)
	b.turned(chest, _trunk(0.52, 0.94, -0.01), 14, paint)
	# The jersey's pale band and the three pockets low on the back.
	b.turned(chest, [[0.295, 0.13, 0.09], [0.3, 0.172, 0.126], [0.35, 0.187, 0.134, -0.006], [0.355, 0.14, 0.1]], 14, _look(WHITE, Ride.BAND))
	b.turned(chest * Transform3D(Basis.IDENTITY, Vector3(0, 0.03, 0.094)), [[0.0, 0.08, 0.02], [0.01, 0.11, 0.036], [0.1, 0.108, 0.036], [0.105, 0.09, 0.02]], 9, paint)
	for side: float in [-1.0, 1.0]:
		var sh := chest * Vector3(side * 0.17, 0.455, -0.01)
		var wr := Vector3(side * 0.2, 0.945, -0.5)
		var el := _joint(sh, wr, UPPER, FORE, Vector3(side * 0.6, -0.6, 0.5))
		_arm(b, sh, el, wr, paint, 0.6, skin, carbon)
		_sleeve(b, sh, el, wr, _look(Color.WHITE, Ride.LONG, true, Models.PAINT))
	var head := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-16.0)), chest * Vector3(0, 0.52, 0.01))
	_head(b, head, skin)
	var top := skull(head)
	_hair(b, top, _look(BROWN, Ride.FAIR, false))
	_hair(b, top, _look(BLOND, Ride.FAIR))
	_shades(b, top, _look(INK, Ride.SHADES))
	_helmet(b, top, Ride.AERO)


## A road helmet: a shell with dark vents front to back; with the look `aero`, a smooth long one.
static func _helmet(b: Body, head: Transform3D, aero: int) -> void:
	var at := head * Transform3D(Basis(Vector3.RIGHT, -0.06), Vector3(0, 0.236, 0.006))
	b.ball(at, Vector3(0.105, 0.115, 0.14), 14, _look(WHITE, aero, false), 0.0, 90.0)
	b.turned(at, [[-0.012, 0.09, 0.125], [-0.01, 0.107, 0.142], [0.012, 0.107, 0.142], [0.014, 0.09, 0.12]], 14, _look(INK, aero, false))
	for x: float in [-0.062, -0.022, 0.022, 0.062]:
		var h := 0.115 * sqrt(1.0 - pow(x / 0.105, 2.0))
		for z: float in [-0.055, 0.045]:
			b.ball(at * Transform3D(Basis(Vector3.RIGHT, z * 7.5), Vector3(x, h * sqrt(1.0 - pow(z / 0.14, 2.0)) - 0.006, z)), Vector3(0.011, 0.009, 0.034), 6, _look(INK, aero, false))
	var shell := _look(WHITE, aero)
	b.turned(at * Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(0, 0.03, -0.145)), [[0.0, 0.0, 0.0], [0.012, 0.055, 0.045], [0.06, 0.098, 0.08], [0.13, 0.111, 0.096, -0.004],
			[0.2, 0.104, 0.09, 0.004], [0.29, 0.07, 0.062, 0.026], [0.37, 0.022, 0.026, 0.05], [0.38, 0.0, 0.0, 0.05]], 12, shell)


# --- the city bikes ----------------------------------------------------------------------------

static func _city(b: Body, k: int) -> void:
	var skin := _look(SKIN, City.PARKED, false)
	var paint := _look(Color.WHITE, City.PARKED, false, Models.PAINT)
	var jeans := _look(Color("#33415c"), City.PARKED, false)
	var dark := Models.fin(INK)
	var steel := Models.fin(STEEL)
	var bb := Vector3(0, 0.29, 0.07)
	var rear := Vector3(0, WHEEL, 0.53)
	var front := Vector3(0, WHEEL, -0.55)
	var turn := TAU * k / 4.0
	var town := Models.NOT_LOOK + City.CARGO
	b.wheel(front, WHEEL, 0.022, turn, town)
	b.wheel(rear, WHEEL, 0.022, turn)
	var seat := Vector3(0, 0.9, 0.28)
	var lug := Vector3(0, 0.68, 0.2)
	var low := Vector3(0, 0.72, -0.42)
	var crown := Vector3(0, 0.9, -0.36)
	# Two frames: the hire bike's cream swan neck, the commuter's dark green diamond.
	var cream := _look(Color("#efe6cf"), City.STEP)
	var green := _look(Color("#2f5d4c"), City.STEP, false)
	b.pipe([Vector3(0, 0.78, -0.4), Vector3(0, 0.55, -0.27), Vector3(0, 0.38, -0.1), bb + Vector3(0, 0.02, 0)], 0.036, cream, 8)
	b.tube(low, crown, 0.026, cream)
	b.tube(bb, lug, 0.024, cream)
	b.tube(low, crown, 0.022, green)
	b.tube(Vector3(0, 0.83, -0.385), lug + Vector3(0, 0.03, 0.01), 0.018, green)
	b.tube(Vector3(0, 0.75, -0.41), bb, 0.022, green)
	b.tube(bb, lug, 0.019, green)
	b.tube(lug, seat, 0.015, steel)
	for x: float in [-1.0, 1.0]:
		for f: Array in [cream, green]:
			b.tube(bb + Vector3(x * 0.025, 0, 0), rear + Vector3(x * 0.06, 0, 0), 0.012, f, 5)
			b.tube(lug + Vector3(x * 0.015, -0.03, 0), rear + Vector3(x * 0.06, 0, 0), 0.01, f, 5)
		b.tube(low + Vector3(x * 0.028, 0, 0), front + Vector3(x * 0.055, 0, 0), 0.015, Models.fin(STEEL, Models.FIXED, town), 5, 0.011)
		# The carrier's legs, the bars swept back to the grips.
		b.tube(Vector3(x * 0.06, 0.74, 0.62), rear + Vector3(x * 0.065, 0, 0), 0.007, dark, 4)
		b.tube(Vector3(x * 0.06, 0.74, 0.34), Vector3(x * 0.06, 0.74, 0.82), 0.008, dark, 4)
		b.pipe([Vector3(0, 1.03, -0.4), Vector3(x * 0.14, 1.06, -0.43), Vector3(x * 0.26, 1.06, -0.34)], 0.012, steel, 6)
		b.tube(Vector3(x * 0.26, 1.06, -0.34), Vector3(x * 0.29, 1.055, -0.22), 0.018, dark, 6)
	for z: float in [0.36, 0.52, 0.68, 0.81]:
		b.tube(Vector3(-0.06, 0.74, z), Vector3(0.06, 0.74, z), 0.007, dark, 4)
	b.tube(crown, Vector3(0, 1.03, -0.4), 0.014, steel)
	_mudguard(b, front, -30.0, 75.0, town)
	_mudguard(b, rear, -95.0, 40.0)
	_drive(b, bb, rear, k)
	b.tube(bb + Vector3(-0.03, 0, 0.06), Vector3(-0.17, 0.0, 0.2), 0.011, _look(STEEL, City.PARKED), 5)
	_saddle(b, seat + Vector3(0, 0.025, 0), dark, 1.35)
	b.ball(Transform3D(Basis.IDENTITY, Vector3(0, 0.86, -0.46)), Vector3(0.035, 0.035, 0.04), 8, steel)
	b.block(Transform3D(Basis.IDENTITY, Vector3(0, 0.71, 0.835)), Vector3.ZERO, Vector3(0.08, 0.04, 0.025), Models.fin(Color("#c43228")))
	_basket(b, Vector3(0, 0.98, -0.6), _look(Color("#777c82"), City.STEP))
	for x: float in [-0.08, 0.08]:
		b.tube(Vector3(x, 0.94, -0.48), Vector3(x * 0.4, 0.88, -0.37), 0.009, _look(STEEL, City.STEP), 5)
	_cargo(b, bb, low, turn)
	# The rider sits up, elbows soft.
	var hips := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-4.0)), Vector3(0, 0.985, 0.25))
	var chest := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-14.0)), Vector3(0, 0.99, 0.245))
	_pedalling(b, hips, bb, k, jeans, jeans, 1.12, _look(WHITE, City.PARKED, false), _look(Color("#c9c2b4"), City.PARKED, false), jeans, [])
	b.turned(hips, [[-0.08, 0.05, 0.06], [-0.055, 0.14, 0.12], [0.0, 0.16, 0.122], [0.05, 0.12, 0.09]], 12, jeans)
	b.turned(chest, _trunk(0.52, 1.1, -0.05), 14, paint)
	for side: float in [-1.0, 1.0]:
		var sh := chest * Vector3(side * 0.18, 0.45, 0.0)
		var wr := Vector3(side * 0.285, 1.085, -0.19)
		var el := _joint(sh, wr, UPPER, FORE, Vector3(side * 0.5, -0.8, 0.5))
		_arm(b, sh, el, wr, paint, 0.98, paint, skin, 1.12)
	var head := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-2.0)), chest * Vector3(0, 0.52, 0.0))
	_head(b, head, skin)
	var top := skull(head)
	_hair(b, top, _look(BROWN, City.PARKED, false))
	_pony(b, top, _look(BROWN, City.PONY), sin(turn) * 0.4)
	b.ball(top * Transform3D(Basis(Vector3.RIGHT, 0.04), Vector3(0, 0.226, 0.004)), Vector3(0.104, 0.122, 0.126), 12, _look(Color("#e8c33a"), City.HELMET), 0.0, 90.0)


static func _mudguard(b: Body, axle: Vector3, from: float, to: float, y := 0.0) -> void:
	var n := 7
	var pts: Array = []
	for i in n + 1:
		var a := deg_to_rad(lerpf(from, to, float(i) / n))
		pts.append(axle + Vector3(0, cos(a), -sin(a)) * (WHEEL + 0.022))
	for i in n:
		var xf := Body.along(pts[i], pts[i + 1])
		b.block(xf, Vector3(0, (pts[i] as Vector3).distance_to(pts[i + 1]) * 0.5, 0), Vector3(0.055, (pts[i] as Vector3).distance_to(pts[i + 1]) + 0.01, 0.008), Models.fin(Color("#d9d4c6"), Models.FIXED, y))


## The cargo bike's front: a small wheel far ahead, the long beam to it, a wooden box and the child in it.
static func _cargo(b: Body, bb: Vector3, low: Vector3, turn: float) -> void:
	var y := Models.LOOK + City.CARGO
	var wood := Models.fin(Color("#a9814f"), Models.FIXED, y)
	var beam := Models.fin(Color("#2f5d4c"), Models.FIXED, y)
	var axle := Vector3(0, 0.25, -1.3)
	b.wheel(axle, 0.25, 0.022, turn, y)
	b.pipe([bb, Vector3(0, 0.3, -0.35), Vector3(0, 0.3, -0.98), Vector3(0, 0.62, -1.16)], 0.026, beam, 6)
	b.tube(low, Vector3(0, 0.3, -0.38), 0.022, beam)
	for x: float in [-1.0, 1.0]:
		b.tube(Vector3(x * 0.03, 0.6, -1.16), axle + Vector3(x * 0.05, 0, 0), 0.014, beam, 5)
	var id := Transform3D.IDENTITY
	b.block(id, Vector3(0, 0.36, -0.74), Vector3(0.5, 0.03, 0.56), wood)
	for x: float in [-0.26, 0.26]:
		b.block(id * Transform3D(Basis(Vector3.BACK, -x * 0.35), Vector3(x, 0.54, -0.74)), Vector3.ZERO, Vector3(0.025, 0.36, 0.6), wood)
	b.block(id, Vector3(0, 0.5, -0.45), Vector3(0.52, 0.3, 0.025), wood)
	b.block(id, Vector3(0, 0.54, -1.03), Vector3(0.52, 0.36, 0.025), wood)
	# The child looks ahead over the rim, in a red coat and a helmet.
	var coat := Models.fin(Color("#c8443a"), Models.FIXED, y)
	var neck := Transform3D(Basis.from_scale(Vector3.ONE * 0.82), Vector3(0, 0.79, -0.66))
	b.turned(Transform3D(Basis.IDENTITY, Vector3(0, 0.4, -0.66)), [[0.0, 0.12, 0.1], [0.2, 0.13, 0.1], [0.33, 0.12, 0.085], [0.39, 0.05, 0.05], [0.4, 0.0, 0.0]], 10, coat)
	_head(b, neck, Models.fin(SKIN, Models.FIXED, y))
	b.ball(skull(neck) * Transform3D(Basis.IDENTITY, Vector3(0, 0.226, 0.004)), Vector3(0.106, 0.122, 0.128), 10, Models.fin(Color("#3a86c8"), Models.FIXED, y), 0.0, 90.0)


## A wire basket: rims, uprights and a floor.
static func _basket(b: Body, at: Vector3, f: Array) -> void:
	var hi := Vector3(0.18, 0.12, 0.13)
	var lo := Vector3(0.14, -0.12, 0.1)
	for r: Vector3 in [hi, Vector3(0.16, 0.0, 0.115), lo]:
		var c := [Vector3(-r.x, r.y, -r.z), Vector3(r.x, r.y, -r.z), Vector3(r.x, r.y, r.z), Vector3(-r.x, r.y, r.z), Vector3(-r.x, r.y, -r.z)]
		for i in 4:
			b.tube(at + c[i], at + c[i + 1], 0.009 if r == hi else 0.005, f, 4)
	for i in 5:
		var u := i / 2.0 - 1.0
		for z: float in [-1.0, 1.0]:
			b.tube(at + Vector3(lo.x * u, lo.y, lo.z * z), at + Vector3(hi.x * u, hi.y, hi.z * z), 0.005, f, 4)
		for x: float in [-1.0, 1.0]:
			b.tube(at + Vector3(lo.x * x, lo.y, lo.z * u), at + Vector3(hi.x * x, hi.y, hi.z * u), 0.005, f, 4)
	b.block(Transform3D(Basis.IDENTITY, at), Vector3(0, lo.y, 0), Vector3(0.28, 0.01, 0.2), f)


# --- on small wheels ----------------------------------------------------------------------------

static func _roller(b: Body, k: int) -> void:
	var a := TAU * k / 4.0
	var steel := Models.fin(STEEL)
	var dark := Models.fin(INK)
	var id := Transform3D.IDENTITY
	# The e-scooter: a flat deck on two small wheels, a stem, bars and a lamp; the rider rides the bumps.
	b.only = Models.LOOK + Roll.SCOOTER
	for z: float in [-0.52, 0.5]:
		b.tube(Vector3(-0.025, 0.105, z), Vector3(0.025, 0.105, z), 0.105, dark, 14)
		b.tube(Vector3(-0.028, 0.105, z), Vector3(0.028, 0.105, z), 0.055, steel, 10)
		for sgn: float in [-1.0, 1.0]:
			b.turned(Body.along(Vector3(sgn * 0.02, 0.105, z), Vector3(sgn * 0.03, 0.105, z)), [[0.0, 0.103, 0.103], [0.004, 0.103, 0.103], [0.005, 0.0, 0.0]], 14, dark)
			b.turned(Body.along(Vector3(sgn * 0.024, 0.105, z), Vector3(sgn * 0.034, 0.105, z)), [[0.0, 0.055, 0.055], [0.01, 0.05, 0.05], [0.011, 0.0, 0.0]], 10, steel)
	b.block(id, Vector3(0, 0.15, 0.03), Vector3(0.15, 0.05, 0.72), Models.fin(Color("#3f454c")))
	b.block(id, Vector3(0, 0.178, 0.03), Vector3(0.13, 0.008, 0.66), dark)
	b.tube(Vector3(0, 0.15, -0.3), Vector3(0, 0.26, -0.49), 0.026, Models.fin(Color("#3f454c")))
	b.tube(Vector3(0, 0.12, -0.53), Vector3(0, 1.12, -0.42), 0.022, Models.fin(Color("#3f454c")))
	b.tube(Vector3(-0.24, 1.12, -0.42), Vector3(0.24, 1.12, -0.42), 0.014, dark)
	b.block(id, Vector3(0, 0.24, 0.5), Vector3(0.06, 0.012, 0.2), dark)
	b.tube(Vector3(0, 0.16, 0.36), Vector3(0, 0.24, 0.42), 0.014, dark, 5)
	b.block(id, Vector3(0, 0.96, -0.465), Vector3(0.05, 0.05, 0.03), Models.fin(WHITE))
	var dip := 0.012 * cos(a)
	_upright(b, Vector3(0, 1.075 + dip, 0.06), Vector3.ZERO, -7.0, [Vector3(0.055, 0.285, -0.06), Vector3(-0.055, 0.285, 0.26)],
			[Vector3(0.21, 1.14, -0.37), Vector3(-0.21, 1.14, -0.37)], Vector3(0, 0, -1), Color("#2d3442"), Color("#f2efe8"), true)
	# The rollerblader: a long push out to the side and back, the arms across it.
	b.only = Models.LOOK + Roll.BLADER
	var feet: Array = []
	var hands: Array = []
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var q := a + (0.0 if i == 0 else PI)
		var push := 0.5 + 0.5 * cos(q)
		feet.append(Vector3(side * (0.07 + 0.2 * push), 0.185 + 0.05 * maxf(-sin(q), 0.0), -0.12 + 0.42 * push))
		hands.append(Vector3(side * 0.3 - 0.12 * cos(q) * side, 0.96, -0.12 + 0.34 * -cos(q)))
	_upright(b, Vector3(-0.05 * cos(a), 0.9, 0.12), Vector3(0, 0.12 * cos(a), 0), -30.0, feet, hands, Vector3(0, 0, -1), INK, Color("#e8e4da"), false)
	for f: Vector3 in feet:
		b.block(Transform3D(Basis.IDENTITY, f), Vector3(0, -0.125, -0.03), Vector3(0.022, 0.035, 0.24), steel)
		for z: float in [-0.14, -0.065, 0.01, 0.085]:
			b.tube(f + Vector3(-0.013, -0.15, z), f + Vector3(0.013, -0.15, z), 0.034, dark, 8)
			for sgn: float in [-1.0, 1.0]:
				b.turned(Body.along(f + Vector3(sgn * 0.012, -0.15, z), f + Vector3(sgn * 0.02, -0.15, z)), [[0.0, 0.034, 0.034], [0.002, 0.0, 0.0]], 8, steel)
	# The footbridge's cyclist rides the road bike.
	b.only = Models.LOOK + Roll.CYCLIST
	_roadie(b, k)
	# The skateboarder stands side-on, pumping at the knees, his head turned to where he rolls.
	b.only = Models.LOOK + Roll.SKATER
	b.block(id, Vector3(0, 0.105, 0), Vector3(0.21, 0.016, 0.6), Models.fin(Color("#b5793c")))
	for sgn: float in [-1.0, 1.0]:
		b.block(Transform3D(Basis(Vector3.RIGHT, sgn * -0.35), Vector3(0, 0.128, sgn * 0.355)), Vector3.ZERO, Vector3(0.2, 0.016, 0.14), Models.fin(Color("#b5793c")))
		b.block(id, Vector3(0, 0.075, sgn * 0.21), Vector3(0.06, 0.055, 0.07), steel)
		b.tube(Vector3(-0.09, 0.05, sgn * 0.21), Vector3(0.09, 0.05, sgn * 0.21), 0.012, steel)
		for x: float in [-0.09, 0.09]:
			b.tube(Vector3(x - 0.018, 0.03, sgn * 0.21), Vector3(x + 0.018, 0.03, sgn * 0.21), 0.03, Models.fin(WHITE), 8)
			b.turned(Body.along(Vector3(x + signf(x) * 0.017, 0.03, sgn * 0.21), Vector3(x + signf(x) * 0.03, 0.03, sgn * 0.21)), [[0.0, 0.03, 0.03], [0.002, 0.0, 0.0]], 8, Models.fin(WHITE))
	b.root = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO)
	var pump := 0.03 * cos(a)
	_upright(b, Vector3(0, 0.89 + pump, 0.08), Vector3(0, 0.25, 0), -16.0, [Vector3(0.2, 0.215, 0.05), Vector3(-0.22, 0.215, 0.05)],
			[Vector3(0.52, 1.12 - pump, -0.12), Vector3(-0.5, 1.2 + pump, -0.05)], Vector3(0, 0, -1), Color("#5b5a4a"), Color("#c43a32"), false, 65.0)
	b.root = Transform3D.IDENTITY
	b.only = -1.0


## A standing figure by its hips, its feet and its hands (right, then left): `turn` and `lean` (degrees)
## of the upper body, `knees` the way the knees bend, `look` how far the head turns to its left (degrees).
static func _upright(b: Body, hips: Vector3, turn: Vector3, lean: float, feet: Array, hands: Array, knees: Vector3, trousers: Color, shoes: Color,
		helmet: bool, look := 0.0) -> void:
	_legs(b, hips, turn, feet, knees, Models.fin(trousers), Models.fin(shoes))
	var top := _torso(b, hips, turn, lean, hands, Models.fin(Color.WHITE, Models.PAINT), look)[1] as Transform3D
	_hair(b, top, Models.fin(BROWN))
	if helmet:
		b.ball(top * Transform3D(Basis(Vector3.RIGHT, 0.04), Vector3(0, 0.226, 0.004)), Vector3(0.104, 0.122, 0.126), 12, Models.fin(WHITE), 0.0, 90.0)


## Trousers and shoes down to the `feet` (the ankles, right then left), and the pelvis.
static func _legs(b: Body, hips: Vector3, turn: Vector3, feet: Array, knees: Vector3, cloth: Array, shoe: Array, pitch := 0.0) -> void:
	var pelvis := Transform3D(Basis.from_euler(turn * 0.4), hips)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var hip := pelvis * Vector3(side * 0.09, -0.02, 0)
		var knee := _joint(hip, feet[i], THIGH, SHIN, knees + Vector3(side * 0.12, 0, 0))
		_leg(b, hip, knee, feet[i], cloth, cloth, 1.12)
		_shoe(b, feet[i], pitch, shoe, Models.fin(WHITE), cloth)
	b.turned(pelvis, [[-0.11, 0.06, 0.06], [-0.07, 0.15, 0.12], [0.0, 0.162, 0.122], [0.05, 0.12, 0.09]], 12, cloth)


## A long-sleeved upper body and its bare head: [the chest's place, the skull's].
static func _torso(b: Body, hips: Vector3, turn: Vector3, lean: float, hands: Array, coat: Array, look := 0.0) -> Array:
	var skin := Models.fin(SKIN)
	var chest := Transform3D(Basis.from_euler(turn) * Basis(Vector3.RIGHT, deg_to_rad(lean)), hips)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var sh := chest * Vector3(side * 0.176, 0.44, 0.0)
		var el := _joint(sh, hands[i], UPPER, FORE, Vector3(side * 0.6, -0.8, 0.5))
		_arm(b, sh, el, hands[i], coat, 0.98, coat, skin, 1.1)
	b.turned(chest, _trunk(0.52, 1.08, -0.05), 14, coat)
	var head := Transform3D(Basis(Vector3.UP, turn.y + deg_to_rad(look)) * Basis(Vector3.RIGHT, deg_to_rad(lean * 0.25)), chest * Vector3(0, 0.52, 0.0))
	_head(b, head, skin)
	return [chest, skull(head)]
