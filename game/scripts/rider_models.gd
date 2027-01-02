extends RefCounted
## The low-poly runners, cyclists, bikes, e-scooters and skaters (F 2026-12-23: not boxes, but "detailed
## at the level of low poly"): big flat facets and blocks of colour that read from the driving camera,
## knees and elbows, round wheels, a stride and a pedal stroke. figure_detail.gd puts them into the
## city at the selected detail; film_riders.gd and a reel's rig draw them too: `runner_mesh()` and the others with
## `material()`, INSTANCE_CUSTOM = paint and `alpha(look, still)`.
##
## One mesh is one figure in four key poses, a quarter of a cycle apart, in the slots of a models.gd
## family. `material()` runs through them (two sine waves through the four keys: a point that goes
## round a circle, a pedal or a spoke, stays exactly on it). What differs between people (a cap, a pony
## tail, tights, the kind of bike) is a "look" bit in the instance's alpha, as models.gd PERSON's looks.
##
## Everything faces -z with the ground at y 0.

const Models := preload("res://scripts/models.gd")

## Radians a second of the stride and the pedals, the walkers' own beat (172 steps and 86 turns a
## minute), so a filmed loop closes on the same frames for all of them.
const BEAT := 9.0
## Added to the alpha: the figure holds one pose. Under it are the light mesh's own shapes (0 to 3), so
## one alpha serves both meshes.
const STILL := 4.0

## Look bits (actor.gdshader: UV.y 20 + bit is drawn with it, 40 + bit without).
enum Run { CAP, PONY, TIGHTS, FAIR, BIB, SHADES, VEST, LONG, BAND, TEAL }
enum Ride { AERO, SHADES, FAIR, BAND, LONG, DARK }
enum City { PARKED, STEP, CARGO, PONY, HELMET, BEANIE, COAT, PACK, RED, FAIR }
enum Roll { SCOOTER, BLADER, CYCLIST, SKATER }
## A roller's extras, over those four bits: each belongs to one of them (`roller_alpha`).
enum Extra { SCOOTER_RED = 4, SCOOTER_PACK, BLADER_RED, BLADER_PONY, SKATER_BEANIE }

## The corn mesh uses these bits in every detail tier, including the box fallback.
enum Corn { NO_BIKE, NO_RIDER, CRASH, CAP, BEARD, HAIR, CRASH_CAP, CRASH_BEARD, CRASH_HAIR }


const SKIN := Color("#d9a47b")
const BROWN := Color("#3b2a20")
const BLOND := Color("#b98a4e")
const INK := Color("#17181c")
const WHITE := Color("#f2efe8")
const CORAL := Color("#e2553d")
const MUSTARD := Color("#d9a52e")
const DENIM := Color("#3f5f8a")
const STEEL := Color("#aeb3b9")
const TYRE := Color("#1b1b1e")
const THIGH := 0.43
const SHIN := 0.43
const UPPER := 0.29
const FORE := 0.27
## How much wider than life limbs, shoes and trunks are: big blocks of colour read from a reel's distance.
const BOLD := 1.15

static var _cache := {}


## The models' shader. Loaded where it is drawn: a preloaded one leaves objects behind at exit, because
## the boot scene loads the game's scripts on a thread (tech-debt TD-22, verify step `boot-run`).
static func shader() -> Shader:
	return load("res://shaders/actor.gdshader")


## The moving material of these meshes: the game's own with actor.gdshader's `gait` on.
static func material() -> ShaderMaterial:
	if not _cache.has("material"):
		var m := Models.material().duplicate() as ShaderMaterial
		m.set_shader_parameter("gait", BEAT)
		_cache["material"] = m
	return _cache["material"]


static func runner_mesh() -> ArrayMesh:
	return mesh("runner", keys.bind(_runner))


static func roadie_mesh() -> ArrayMesh:
	return mesh("roadie", keys.bind(_roadie))


static func city_mesh() -> ArrayMesh:
	return mesh("city", keys.bind(_city))


## The e-scooter rider, the rollerblader, the footbridge's cyclist and the skateboarder in one mesh
## (city_life.gd `scooter_mesh`'s four): `roller_alpha` picks one.
static func roller_mesh() -> ArrayMesh:
	return mesh("roller", keys.bind(_roller))


## The mesh called `what` (the same for everyone), built from `shapes`' figures the first time.
static func mesh(what: String, shapes: Callable, offset := Models.MORPH) -> ArrayMesh:
	if not _cache.has(what):
		keep(what, Models.family_tool(shapes.call(), offset))
	return _cache[what]


static func has(what: String, lite := false) -> bool:
	return cached(what, lite) != null


static func cached(what: String, lite: bool) -> ArrayMesh:
	return _cache.get("lite/" + what if lite else what)


## A mesh whose triangles are ready (figure_detail.gd): on the main thread.
static func keep(what: String, triangles: SurfaceTool, lite := false) -> ArrayMesh:
	var model := Models.figure(boxed(triangles.commit()), what)
	model.set_meta("fine", true)
	_cache["lite/" + what if lite else what] = model
	return model


## A figure's four key poses. Touches nothing shared: safe on a worker.
static func keys(build: Callable, lite := false) -> Array:
	var shapes: Array = []
	for k in 4:
		var b := Body.new(lite)
		build.call(b, k)
		shapes.append(b.s)
	return shapes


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
		return alpha(1 << City.PARKED | 1 << City.STEP, true) + shape
	var h := hash(key * 7919 + 5)
	var look := [0, 1 << City.STEP, 1 << City.CARGO][shape] as int
	# A helmet, a beanie or a bare head; brown or fair; a coat or a pack; a commuter's bike red or green.
	look |= [1 << City.HELMET, 1 << City.HELMET, 1 << City.BEANIE, 0, 0, 0][h % 6] as int
	look |= [1 << City.PONY, 1 << City.PONY, 1 << City.FAIR, 0][(h / 100) % 4] as int
	look |= [1 << City.COAT, 1 << City.PACK, 0][(h / 10000) % 3] as int
	if shape == 0 and (h / 1000000) % 2 == 0:
		look |= 1 << City.RED
	return alpha(look, still) + shape


## A roller's alpha, `shape` city_life.gd `scooter_mesh`'s (a Roll), `key` his own number.
static func roller_alpha(shape: int, key: int) -> float:
	var h := hash(key * 7919 + 23)
	var look := 1 << shape
	match shape:
		Roll.SCOOTER: look |= int(h % 2 == 0) << Extra.SCOOTER_RED | int((h / 100) % 2 == 0) << Extra.SCOOTER_PACK
		Roll.BLADER: look |= int(h % 2 == 0) << Extra.BLADER_RED | int((h / 100) % 2 == 0) << Extra.BLADER_PONY
		Roll.SKATER: look |= int(h % 2 == 0) << Extra.SKATER_BEANIE
	return alpha(look) + shape


## A road rider's look: `aero` the time-trial bike and helmet.
static func roadie_look(key: int, aero: bool) -> int:
	var h := hash(key * 7919 + 11)
	return int(aero) << Ride.AERO | int(h % 100 < 60) << Ride.SHADES | int((h / 100) % 100 < 35) << Ride.FAIR \
			| int((h / 10000) % 100 < 45) << Ride.BAND | int((h / 1000000) % 100 < 40) << Ride.LONG | int((h / 1000) % 100 < 45) << Ride.DARK


## Solids into a models.gd Shape, flat-shaded.
class Body:
	extends RefCounted
	var s := Models.Shape.new()
	var lite: bool
	## Stands everything that follows somewhere else.
	var root := Transform3D.IDENTITY
	## Over 0: this UV.y mark on everything that follows, and what a look would add is left out.
	var only := -1.0

	func _init(use_lite := false) -> void:
		lite = use_lite

	func _tri(xf: Transform3D, p: Array[Vector3], n: Array[Vector3], f: Array, sorted := false) -> void:
		var part: Vector2 = f[1]
		if only >= 0.0:
			if part.y > Models.LOOK - 0.5 and part.y < Models.NOT_LOOK - 0.5:
				return
			part.y = only
		xf = root * xf
		if sorted:
			# A facet of its own: the whole look is flat planes of colour.
			var flat := (p[2] - p[0]).cross(p[1] - p[0])
			if flat.length_squared() > 1e-14:
				n = [flat, flat, flat]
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
	func turned(xf: Transform3D, rings: Array, n: int, f: Array, start := 0.5) -> void:
		var outline := PackedVector2Array()
		for k in n:
			outline.append(Vector2.from_angle(TAU * (k + start) / n))
		_rings(xf, rings, outline, f)

	## The same on a rectangle, its corners cut by the share `cut` (0: plain, four sides). Light figures
	## keep the four sides unless `always`.
	func prism(xf: Transform3D, rings: Array, f: Array, cut := 0.0, always := false) -> void:
		var outline := PackedVector2Array([Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)])
		if cut > 0.0 and (always or not lite):
			var c := 1.0 - cut
			outline = PackedVector2Array([Vector2(1, c), Vector2(c, 1), Vector2(-c, 1), Vector2(-1, c), Vector2(-1, -c), Vector2(-c, -1), Vector2(c, -1), Vector2(1, -c)])
		_rings(xf, rings, outline, f)

	func _rings(xf: Transform3D, rings: Array, outline: PackedVector2Array, f: Array) -> void:
		var m := outline.size()
		var pos: Array = []
		for r: Array in rings:
			var row: Array[Vector3] = []
			for q in outline:
				row.append(Vector3(q.x * float(r[1]), r[0], q.y * float(r[2]) + (float(r[3]) if r.size() > 3 else 0.0)))
			pos.append(row)
		var up: Array[Vector3] = [Vector3.UP, Vector3.UP, Vector3.UP]
		for i in rings.size() - 1:
			if lite and rings[i][0] == rings[i + 1][0]:
				# A flat end needs only a fan from a corner.
				if float(rings[i][1]) < 0.0005:
					for k in range(1, m - 1):
						_tri(xf, [pos[i + 1][0], pos[i + 1][k + 1], pos[i + 1][k]], up, f, true)
					continue
				if float(rings[i + 1][1]) < 0.0005:
					for k in range(1, m - 1):
						_tri(xf, [pos[i][0], pos[i][k], pos[i][k + 1]], up, f, true)
					continue
			for k in m:
				var j := (k + 1) % m
				if float(rings[i][1]) >= 0.0005:
					_tri(xf, [pos[i][k], pos[i][j], pos[i + 1][k]], up, f, true)
				if float(rings[i + 1][1]) >= 0.0005:
					_tri(xf, [pos[i][j], pos[i + 1][j], pos[i + 1][k]], up, f, true)

	## A limb from `a` over its joint `j` to `c`: two square blocks that share one mitred ring at the joint,
	## so a bent knee or elbow neither gapes nor crosses itself. `from` and `to` are [how far on along the
	## bone, half x, half z], `mid` the joint's halves; `cap` closes the start.
	func limb(a: Vector3, j: Vector3, c: Vector3, from: Array, mid: Array, to: Array, upper: Array, lower: Array, cap := false) -> void:
		var d1 := (j - a).normalized()
		var d2 := (c - j).normalized()
		var frame := along(a, j).basis
		var bend := Basis(Quaternion(d1, d2)) * frame
		var m := (d1 + d2).normalized()
		var rows: Array = [[], [], []]
		for q: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]:
			rows[0].append(a + d1 * float(from[0]) + frame.x * q.x * float(from[1]) + frame.z * q.y * float(from[2]))
			var off := frame.x * q.x * float(mid[0]) + frame.z * q.y * float(mid[1])
			rows[1].append(j + off - d1 * (off.dot(m) / maxf(d1.dot(m), 0.66)))
			rows[2].append(c + d2 * float(to[0]) + bend.x * q.x * float(to[1]) + bend.z * q.y * float(to[2]))
		var up: Array[Vector3] = [Vector3.UP, Vector3.UP, Vector3.UP]
		if cap:
			_tri(Transform3D.IDENTITY, [rows[0][1], rows[0][0], rows[0][3]], up, upper, true)
			_tri(Transform3D.IDENTITY, [rows[0][1], rows[0][3], rows[0][2]], up, upper, true)
		for i in 2:
			for k in 4:
				var n := (k + 1) % 4
				var f := upper if i == 0 else lower
				_tri(Transform3D.IDENTITY, [rows[i][k], rows[i][n], rows[i + 1][k]], up, f, true)
				_tri(Transform3D.IDENTITY, [rows[i][n], rows[i + 1][n], rows[i + 1][k]], up, f, true)

	func ball(xf: Transform3D, r: Vector3, n: int, f: Array, from := -90.0, to := 90.0) -> void:
		var m := maxi(n / 2, 3)
		var rings: Array = []
		for i in m + 1:
			var a := deg_to_rad(lerpf(from, to, float(i) / m))
			var c := cos(a) if absf(cos(a)) > 0.001 else 0.0
			rings.append([sin(a) * r.y, c * r.x, c * r.z])
		turned(xf, rings, n, f)

	## A straight tube from a to b.
	func tube(a: Vector3, b: Vector3, r: float, f: Array, n := 4, r2 := -1.0) -> void:
		var l := a.distance_to(b)
		turned(along(a, b), [[0.0, r, r], [l, r if r2 < 0.0 else r2, r if r2 < 0.0 else r2]], n, f)

	func pipe(pts: Array, r: float, f: Array, n := 4) -> void:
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
	func block(xf: Transform3D, c: Vector3, size: Vector3, f: Array, open_y := false) -> void:
		var h := size * 0.5
		for axis in 3:
			if open_y and axis == 1:
				continue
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

	## An outward-facing panel where the solid behind it supplies the other faces.
	func panel(xf: Transform3D, c: Vector3, u: Vector3, v: Vector3, f: Array, both := false) -> void:
		var n := u.cross(v).normalized()
		_tri(xf, [c - u - v, c + u - v, c + u + v], [n, n, n], f)
		_tri(xf, [c - u - v, c + u + v, c - u + v], [n, n, n], f)
		if both:
			_tri(xf, [c - u - v, c + u - v, c + u + v], [-n, -n, -n], f)
			_tri(xf, [c - u - v, c + u + v, c - u + v], [-n, -n, -n], f)

	## A bicycle wheel: a bold twelve-sided tyre with nothing thin inside it (spokes turn to noise at a
	## reel's distance), or, `disc`, a closed one.
	func wheel(at: Vector3, r: float, thick: float, turn: float, y := 0.0, disc := false) -> void:
		if lite:
			# Eight sides preserve the contact patch in all four keys. Leave the inside open.
			# The tyre is bolder than the detailed one: a thinner one breaks into dashes at a phone's low
			# render scale.
			var side := maxf(thick * 0.8, 0.024)
			var inner := r - maxf(thick * 2.2, 0.075)
			var xf := Transform3D(Basis(Vector3.BACK, -PI * 0.5), at)
			turned(xf, [[-side, inner, inner], [0.0, r, r], [side, inner, inner]], 8, Models.fin(TYRE, Models.FIXED, y), 0.0)
			return
		const M := 12
		var spin := Transform3D(Basis(Vector3.RIGHT, -turn), at)
		var section := [Vector2(thick, r - thick * 2.2), Vector2(0.0, r), Vector2(-thick, r - thick * 2.2)]
		var f := Models.fin(TYRE, Models.FIXED, y)
		for k in M:
			var a := Vector3(0, cos(TAU * k / M), sin(TAU * k / M))
			var b := Vector3(0, cos(TAU * (k + 1) / M), sin(TAU * (k + 1) / M))
			for q in 3:
				var u: Vector2 = section[q]
				var v: Vector2 = section[(q + 1) % 3]
				var x := Vector3.RIGHT
				var p: Array[Vector3] = [a * u.y + x * u.x, b * u.y + x * u.x, b * v.y + x * v.x, a * v.y + x * v.x]
				var out := (p[1] - p[0]).cross(p[2] - p[0]).normalized()
				# Away from the middle of the tyre's section.
				var middle := (a + b).normalized() * (r - thick * 1.4)
				if out.dot((p[0] + p[2]) * 0.5 - middle) < 0.0:
					out = -out
				_tri(spin, [p[0], p[1], p[2]], [out, out, out], f)
				_tri(spin, [p[0], p[2], p[3]], [out, out, out], f)
			if disc:
				for sgn: float in [-1.0, 1.0]:
					var n := Vector3(sgn, 0, 0)
					_tri(spin, [n * thick, a * (r - thick) + n * thick * 0.6, b * (r - thick) + n * thick * 0.6], [n, n, n], Models.fin(WHITE, Models.FIXED, y))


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


## A leg by its joints: a block for the thigh, one for the calf, one knee between them.
static func _leg(b: Body, hip: Vector3, knee: Vector3, ankle: Vector3, thigh: Array, calf: Array, fat := 1.0) -> void:
	fat *= BOLD
	b.limb(hip, knee, ankle, [0.02, 0.074 * fat, 0.086 * fat], [0.058 * fat, 0.066 * fat], [0.03, 0.044 * fat, 0.05 * fat], thigh, calf)


## A big shoe at the ankle, its toe pitched `pitch` down (radians).
static func _shoe(b: Body, ankle: Vector3, pitch: float, colour: Array) -> void:
	var foot := Transform3D(Basis(Vector3.RIGHT, -pitch), ankle) * Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), Vector3(0, -0.05, 0.085))
	if b.lite:
		b._rings(foot, [[0.0, 0.0, 0.0], [0.0, 0.072, 0.055], [0.3, 0.058, 0.03, -0.025], [0.3, 0.0, 0.0, -0.025]],
				PackedVector2Array([Vector2(0, 1), Vector2(-1, -1), Vector2(1, -1)]), colour)
		return
	b.prism(foot, [[0.0, 0.0, 0.0], [0.0, 0.064, 0.055], [0.15, 0.072, 0.052, -0.003], [0.3, 0.058, 0.03, -0.025], [0.3, 0.0, 0.0, -0.025]], colour)


## An arm by its joints: a sleeve down to `share` of the upper arm (over 0.9: to the wrist), and a hand.
static func _arm(b: Body, sh: Vector3, el: Vector3, wr: Vector3, sleeve: Array, share: float, skin: Array, glove: Array, fat := 1.0) -> void:
	fat *= BOLD
	var long := share > 0.9
	if long:
		b.limb(sh, el, wr, [-0.04, 0.056 * fat, 0.06 * fat], [0.053 * fat, 0.057 * fat], [0.0, 0.042 * fat, 0.046 * fat], sleeve, sleeve, true)
	else:
		b.prism(Body.along(sh, el), [[-0.04, 0.0, 0.0], [-0.04, 0.056 * fat, 0.06 * fat], [sh.distance_to(el) * share, 0.054 * fat, 0.058 * fat]], sleeve)
		b.limb(sh, el, wr, [0.0, 0.042 * fat, 0.045 * fat], [0.042 * fat, 0.045 * fat], [0.0, 0.036 * fat, 0.039 * fat], skin, skin)
	if not glove.is_empty():
		var l := el.distance_to(wr)
		b.prism(Body.along(el, wr), [[l - 0.02, 0.036, 0.048], [l + 0.09, 0.034, 0.044], [l + 0.09, 0.0, 0.0]], glove)


## A long sleeve over a bare arm.
static func _sleeve(b: Body, sh: Vector3, el: Vector3, wr: Vector3, f: Array) -> void:
	b.limb(sh, el, wr, [sh.distance_to(el) * 0.4, 0.06, 0.064], [0.058, 0.062], [-0.01, 0.05, 0.053], f, f)


## The head sits a little down into the neck and is drawn a quarter larger than life, as the game's
## small people are: it reads from a reel's distance.
static func skull(neck: Transform3D) -> Transform3D:
	return neck * Transform3D(Basis.from_scale(Vector3.ONE * 1.25), Vector3(0, -0.055, 0))


## A head on its neck, faceless as the game's people are. `xf` stands on the base of the neck.
static func _head(b: Body, xf: Transform3D, skin: Array) -> void:
	if b.lite:
		b.prism(skull(xf), [[0.025, 0.045, 0.05, -0.012], [0.15, 0.082, 0.096], [0.255, 0.08, 0.094]], skin)
		return
	b.prism(xf, [[-0.05, 0.06, 0.06], [0.1, 0.055, 0.055]], skin)
	b.prism(skull(xf), [[0.075, 0.0, 0.0, -0.015], [0.075, 0.058, 0.066, -0.015], [0.15, 0.082, 0.096], [0.255, 0.08, 0.094], [0.255, 0.0, 0.0]], skin, 0.35)


## A block of hair over the skull, lower behind.
static func _hair(b: Body, xf: Transform3D, f: Array) -> void:
	var at := xf * Transform3D(Basis(Vector3.RIGHT, 0.32), Vector3(0, 0.206, 0.009))
	if b.lite:
		b.prism(at, [[-0.03, 0.1, 0.116], [0.105, 0.074, 0.088], [0.105, 0.0, 0.0]], f, 0.3)
		return
	b.prism(at, [[-0.03, 0.0, 0.0], [-0.03, 0.1, 0.116], [0.055, 0.1, 0.114], [0.105, 0.074, 0.088], [0.105, 0.0, 0.0]], f, 0.3)


## A knitted hat, a rolled edge round it.
static func _beanie(b: Body, xf: Transform3D, f: Array) -> void:
	var at := xf * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0.2, 0.006))
	if b.lite:
		b.prism(at, [[-0.02, 0.108, 0.124], [0.12, 0.094, 0.108], [0.175, 0.045, 0.055], [0.175, 0.0, 0.0]], f, 0.3)
	else:
		b.prism(at, [[-0.02, 0.0, 0.0], [-0.02, 0.108, 0.124], [0.04, 0.11, 0.126], [0.12, 0.094, 0.108], [0.175, 0.045, 0.055], [0.175, 0.0, 0.0]], f, 0.3)


## A cap, its peak forward.
static func _cap(b: Body, xf: Transform3D, f: Array) -> void:
	_dome(b, xf * Transform3D(Basis(Vector3.RIGHT, 0.1), Vector3(0, 0.215, 0.004)), f)
	var peak := xf * Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3(0, 0.22, -0.16))
	if b.lite:
		var n: Array[Vector3] = [Vector3.UP, Vector3.UP, Vector3.UP]
		b._tri(peak, [Vector3(-0.09, 0, 0.06), Vector3(0.09, 0, 0.06), Vector3(0, 0, -0.065)], n, f)
	else:
		b.block(peak, Vector3.ZERO, Vector3(0.15, 0.02, 0.12), f)


## A pack on the back of the chest.
static func _pack(b: Body, chest: Transform3D, f: Array) -> void:
	var rings := [[0.0, 0.17, 0.09, 0.01], [0.3, 0.16, 0.085], [0.42, 0.1, 0.05, -0.02], [0.42, 0.0, 0.0, -0.02]]
	if not b.lite:
		rings.push_front([0.0, 0.0, 0.0])
	b.prism(chest * Transform3D(Basis.IDENTITY, Vector3(0, 0.05, 0.2)), rings, f)


## A place on the skull `y` up, a little larger: a second colour drawn over the first.
static func over(xf: Transform3D, y: float) -> Transform3D:
	return xf * Transform3D(Basis.from_scale(Vector3.ONE * 1.05), Vector3(0, y - 0.004, 0.004))


static func _pony(b: Body, xf: Transform3D, f: Array, swing: float) -> void:
	var a := xf * Vector3(0, 0.27, 0.09)
	var c := xf * Vector3(swing * 0.06, 0.19, 0.2)
	b.prism(Body.along(a, c), [[0.0, 0.026, 0.026], [0.1, 0.045, 0.045], [0.26, 0.02, 0.02], [0.26, 0.0, 0.0]], f)


static func _shades(b: Body, xf: Transform3D, f: Array) -> void:
	if b.lite:
		return
	b.block(xf, Vector3(0, 0.205, -0.075), Vector3(0.176, 0.045, 0.06), f)


## Trunk rings from the hips (y 0) to the neck (y `l`), `fat` times as deep: broad shoulders, a waist.
static func _trunk(l: float, fat := 1.0, hem := -0.06, lite := false) -> Array:
	if lite:
		return [[hem, 0.212, 0.155 * fat], [l * 0.84, 0.226, 0.136 * fat], [l, 0.1, 0.075], [l, 0.0, 0.0]]
	return [[hem, 0.0, 0.0], [hem, 0.212, 0.155 * fat], [l * 0.4, 0.176, 0.128 * fat], [l * 0.84, 0.226, 0.136 * fat], [l, 0.1, 0.075], [l, 0.0, 0.0]]


# --- the runner --------------------------------------------------------------------------------

## The leg through the stride at 0, 1/4, 1/2, 3/4: thigh forward, knee bent, foot pitched down (degrees).
const STRIDE := [[33.0, 16.0, -8.0], [-10.0, 22.0, 14.0], [-20.0, 82.0, 38.0], [36.0, 92.0, 12.0]]
## The hips' height at those moments: low as a foot lands, up in the air between.
const HIPS := [0.96, 1.0, 0.96, 1.0]


static func _runner(b: Body, k: int) -> void:
	var skin := Models.fin(SKIN)
	var phase := TAU * k / 4.0
	if b.lite:
		b.root.origin.y = 0.04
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
		if b.lite:
			var tights := _look(INK, Run.TIGHTS)
			b.limb(hip, knee, ankle, [0.22, 0.087, 0.104], [0.071, 0.08], [0.03, 0.053, 0.061], tights, tights)
			b.prism(Body.along(hip, knee), [[0.03, 0.09, 0.075, 0.02], [0.24, 0.112, 0.13]], Models.fin(Color.WHITE, Models.TROUSERS))
		else:
			_leg(b, hip, knee, ankle, _look(INK, Run.TIGHTS), _look(INK, Run.TIGHTS), 1.06)
			b.prism(Body.along(hip, knee), [[0.03, 0.09, 0.075, 0.02], [0.12, 0.1, 0.115, 0.0], [0.24, 0.112, 0.13]], Models.fin(Color.WHITE, Models.TROUSERS))
		_shoe(b, ankle, deg_to_rad(q[2]) - kn * 0.75, _look(Color("#ff5a3c"), Run.TEAL, false))
		_shoe(b, ankle, deg_to_rad(q[2]) - kn * 0.75, _look(Color("#2fa8a0"), Run.TEAL))
		# The arm swings against its own leg, the elbow bent square.
		var sw := deg_to_rad(-14.0 - 38.0 * cos(phase + (0.0 if side > 0.0 else PI)))
		var sh := chest * Vector3(side * 0.24, 0.41, 0.0)
		var el := sh + chest.basis * (Vector3(side * 0.2, -cos(sw), -sin(sw)).normalized() * UPPER)
		var fw := sw + deg_to_rad(98.0)
		var wr := el + chest.basis * (Vector3(side * -0.3, -cos(fw), -sin(fw)).normalized() * FORE)
		if b.lite:
			var short := _look(Color.WHITE, Run.VEST, false, Models.PAINT)
			var bare := _look(SKIN, Run.LONG, false)
			var long := _look(Color.WHITE, Run.LONG, true, Models.PAINT)
			b.limb(sh, el, wr, [0.0, 0.044, 0.052], [0.042, 0.049], [0.04, 0.033, 0.037], skin, bare)
			b.prism(Body.along(sh, el), [[-0.04, 0.0, 0.0], [-0.04, 0.064, 0.069], [0.2, 0.06, 0.065]], short)
			b.tube(el, wr, 0.062, long, 4, 0.054)
			b.prism(Body.along(el, wr), [[0.27, 0.032, 0.039], [0.36, 0.03, 0.036], [0.36, 0.0, 0.0]], skin)
		else:
			_arm(b, sh, el, wr, _look(Color.WHITE, Run.VEST, false, Models.PAINT), 0.52, skin, skin)
			_sleeve(b, sh, el, wr, _look(Color.WHITE, Run.LONG, true, Models.PAINT))
	b.prism(pelvis, [[-0.1, 0.0, 0.0], [-0.1, 0.15, 0.11], [0.03, 0.16, 0.118]], Models.fin(Color.WHITE, Models.TROUSERS))
	# Light: a loose shirt that narrows to the hips, its corners cut; a plain box reads as a backpack from behind.
	if b.lite:
		b.prism(chest, [[-0.14, 0.186, 0.172], [0.3, 0.214, 0.168], [0.45, 0.2, 0.14], [0.5, 0.1, 0.075], [0.5, 0.0, 0.0]],
				Models.fin(Color.WHITE, Models.PAINT), 0.45, true)
	else:
		b.prism(chest, _trunk(0.5, 1.22), Models.fin(Color.WHITE, Models.PAINT), 0.3)
	if not b.lite:
		b.prism(chest, [[0.22, 0.186, 0.163], [0.34, 0.212, 0.17]], _look(WHITE, Run.BAND), 0.3)
		b.block(chest, Vector3(0, 0.27, -0.162), Vector3(0.22, 0.16, 0.02), _look(WHITE, Run.BIB))
	var head := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-3.0)), chest * Vector3(0, 0.5, 0.0))
	_head(b, head, skin)
	var top := skull(head)
	_hair(b, top, _look(BROWN, Run.FAIR, false))
	_hair(b, top * Transform3D(Basis.from_scale(Vector3.ONE * 1.004), Vector3.ZERO), _look(BLOND, Run.FAIR))
	_pony(b, top, _look(BROWN, Run.PONY), sin(phase))
	_shades(b, top, _look(INK, Run.SHADES))
	_cap(b, top, _look(WHITE, Run.CAP))


# --- the bicycles ------------------------------------------------------------------------------

const CRANK := 0.17
const WHEEL := 0.34

## The pedals at key pose k: the right foot's ball, then the left's.
static func _pedals(bb: Vector3, k: int) -> Array[Vector3]:
	var a := TAU * k / 4.0
	var d := Vector3(0, cos(a), -sin(a)) * CRANK
	return [bb + d + Vector3(0.115, 0, 0), bb - d + Vector3(-0.115, 0, 0)]


## The two cranks.
static func _drive(b: Body, bb: Vector3, k: int, y := 0.0) -> void:
	if b.lite:
		return
	var p := _pedals(bb, k)
	for i in 2:
		var x := 0.075 if i == 0 else -0.075
		b.tube(Vector3(x, bb.y, bb.z), Vector3(x, p[i].y, p[i].z), 0.02, Models.fin(STEEL, Models.FIXED, y))


static func _saddle(b: Body, at: Vector3, f: Array, wide := 1.0) -> void:
	b.prism(Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), at + Vector3(0, 0, 0.11)),
			[[0.0, 0.0, 0.0], [0.0, 0.075 * wide, 0.028], [0.26, 0.026, 0.02], [0.26, 0.0, 0.0]], f)


## A rider's legs down to the pedals.
static func _pedalling(b: Body, hips: Transform3D, bb: Vector3, k: int, thigh: Array, calf: Array, fat: float, shoe: Array, cuff: Array) -> void:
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
			b.prism(Body.along(hip, knee), [[0.02, 0.094, 0.108], [0.3, 0.09, 0.104]], cuff)
		_shoe(b, ankle, pitch, shoe)


# --- the club cyclist --------------------------------------------------------------------------

## The middle of the road bike's bottom bracket.
const ROAD_BB := Vector3(0, 0.27, 0.09)


## The drop-bar road bike, its cranks at key pose `k`, the frame in `paint`.
static func _road_bike(b: Body, k: int, paint: Array, aero := true) -> void:
	var carbon := Models.fin(INK)
	var bb := ROAD_BB
	var rear := Vector3(0, WHEEL, 0.5)
	var front := Vector3(0, WHEEL, -0.5)
	var turn := TAU * k / 4.0
	b.wheel(front, WHEEL, 0.026, turn)
	if b.lite:
		b.wheel(rear, WHEEL, 0.026, turn)
		if aero and b.only < 0.0:
			var axle := Transform3D(Basis(Vector3.BACK, -PI * 0.5), rear)
			var r := WHEEL - 0.03
			var disc := _look(WHITE, Ride.AERO)
			b.turned(axle, [[-0.007, 0.0, 0.0], [-0.007, r, r]], 8, disc, 0.0)
			b.turned(axle, [[0.007, r, r], [0.007, 0.0, 0.0]], 8, disc, 0.0)
	else:
		b.wheel(rear, WHEEL, 0.026, turn, Models.NOT_LOOK + Ride.AERO)
		b.wheel(rear, WHEEL, 0.026, turn, Models.LOOK + Ride.AERO, true)
	# A bold frame in the rider's colour; dark stays, fork, post and bars.
	var seat := Vector3(0, 0.96, 0.3)
	var lug := Vector3(0, 0.78, 0.245)
	var low := Vector3(0, 0.7, -0.4)
	var crown := Vector3(0, 0.84, -0.362)
	b.tube(low, crown, 0.042, paint)
	b.tube(Vector3(0, 0.79, -0.372), lug, 0.034, paint)
	b.tube(Vector3(0, 0.72, -0.392), bb, 0.044, paint)
	b.tube(bb, lug, 0.034, paint)
	b.tube(lug, seat, 0.022, carbon)
	var stays := [0.0] if b.lite and b.only >= 0.0 else [-1.0, 1.0]
	for x: float in stays:
		b.tube(bb + Vector3(x * 0.03, 0, 0), rear + Vector3(x * 0.05, 0, 0), 0.018, carbon, 3)
		b.tube(lug + Vector3(x * 0.02, -0.04, 0), rear + Vector3(x * 0.05, 0, 0), 0.016, carbon, 3)
		b.tube(low + Vector3(x * 0.03, 0, 0), front + Vector3(x * 0.05, 0, 0), 0.022, carbon, 3)
		# The drops.
		if not b.lite:
			b.pipe([Vector3(x * 0.2, 0.875, -0.44), Vector3(x * 0.2, 0.88, -0.57), Vector3(x * 0.2, 0.75, -0.53)], 0.022, carbon, 3)
	_drive(b, bb, k)
	_saddle(b, seat + Vector3(0, 0.02, 0), carbon)
	b.tube(crown, Vector3(0, 0.875, -0.45), 0.026, carbon)
	b.tube(Vector3(-0.21, 0.875, -0.45), Vector3(0.21, 0.875, -0.45), 0.02, carbon)


static func _roadie(b: Body, k: int) -> void:
	var skin := Models.fin(SKIN)
	var carbon := Models.fin(INK)
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var bb := ROAD_BB
	_road_bike(b, k, paint)
	# The rider: long and low, a flat back, hands on the hoods.
	var hips := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-20.0)), Vector3(0, 1.0, 0.245))
	var chest := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-50.0)), Vector3(0, 1.015, 0.235))
	_pedalling(b, hips, bb, k, skin, skin, 0.98, Models.fin(WHITE), carbon)
	b.prism(hips, [[-0.08, 0.0, 0.0], [-0.08, 0.13, 0.11], [0.06, 0.155, 0.12]], carbon)
	b.prism(chest, _trunk(0.52, 0.94, -0.04, b.lite), paint, 0.3)
	# The jersey's pale band.
	if not b.lite:
		b.prism(chest, [[0.23, 0.186, 0.126], [0.35, 0.212, 0.132]], _look(WHITE, Ride.BAND), 0.3)
	for side: float in [-1.0, 1.0]:
		var sh := chest * Vector3(side * 0.232, 0.43, -0.01)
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
	_dome(b, over(top, 0.215), _look(INK, Ride.DARK))


## A helmet's shell on the skull.
static func _dome(b: Body, at: Transform3D, f: Array) -> void:
	if b.lite:
		# Without the middle ring the crown is wider, or the hair under it comes through the slope.
		b.prism(at, [[-0.01, 0.114, 0.14], [0.14, 0.086, 0.112], [0.14, 0.0, 0.0]], f, 0.35)
		return
	b.prism(at, [[-0.01, 0.0, 0.0], [-0.01, 0.112, 0.138], [0.065, 0.106, 0.13], [0.135, 0.06, 0.08], [0.135, 0.0, 0.0]], f, 0.35)


## A road helmet, wide and pale; with the look `aero`, a long one drawn out behind.
static func _helmet(b: Body, head: Transform3D, aero: int) -> void:
	var at := head * Transform3D(Basis(Vector3.RIGHT, -0.06), Vector3(0, 0.215, 0.006))
	_dome(b, at, _look(WHITE, aero, false))
	b.prism(at * Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(0, 0.05, -0.13)), [[0.0, 0.0, 0.0], [0.0, 0.07, 0.055], [0.1, 0.112, 0.085], [0.24, 0.095, 0.07], [0.42, 0.02, 0.02, 0.05], [0.42, 0.0, 0.0, 0.05]], _look(WHITE, aero), 0.35)


# --- the city bikes ----------------------------------------------------------------------------

static func _city(b: Body, k: int) -> void:
	var skin := _look(SKIN, City.PARKED, false)
	var paint := _look(Color.WHITE, City.PARKED, false, Models.PAINT)
	var jeans := _look(Color("#2f4360"), City.PARKED, false)
	var dark := Models.fin(INK)
	var bb := Vector3(0, 0.29, 0.07)
	var rear := Vector3(0, WHEEL, 0.53)
	var front := Vector3(0, WHEEL, -0.55)
	var turn := TAU * k / 4.0
	var town := Models.NOT_LOOK + City.CARGO
	b.wheel(front, WHEEL, 0.034, turn, town)
	b.wheel(rear, WHEEL, 0.034, turn)
	var seat := Vector3(0, 0.9, 0.28)
	var lug := Vector3(0, 0.68, 0.2)
	var low := Vector3(0, 0.72, -0.42)
	var crown := Vector3(0, 0.9, -0.36)
	# Two frames: the hire bike's cream swan neck, the commuter's dark green diamond.
	var cream := _look(Color("#efe6cf"), City.STEP)
	var green := _look(Color("#2f5d4c"), City.STEP, false)
	b.pipe([Vector3(0, 0.78, -0.4), Vector3(0, 0.42, -0.16), bb], 0.052, cream)
	b.tube(Vector3(0, 0.81, -0.385), lug + Vector3(0, 0.03, 0.01), 0.032, green)
	b.tube(Vector3(0, 0.74, -0.41), bb, 0.04, green)
	var red := _look(Color("#c23b2e"), City.RED)
	b.tube(Vector3(0, 0.81, -0.385), lug + Vector3(0, 0.03, 0.01), 0.037, red)
	b.tube(Vector3(0, 0.74, -0.41), bb, 0.045, red)
	b.tube(low, Vector3(0, 1.04, -0.4), 0.034, dark)
	b.tube(bb, seat, 0.032, dark)
	for x: float in [-1.0, 1.0]:
		b.tube(bb + Vector3(x * 0.03, 0, 0), rear + Vector3(x * 0.06, 0, 0), 0.02, dark, 3)
		b.tube(low + Vector3(x * 0.03, 0, 0), front + Vector3(x * 0.055, 0, 0), 0.024, Models.fin(INK, Models.FIXED, town), 3)
		# The bars swept back to the grips.
		b.pipe([Vector3(0, 1.04, -0.4), Vector3(x * 0.24, 1.06, -0.4), Vector3(x * 0.29, 1.055, -0.2)], 0.022, dark, 3)
	# The carrier, the lamps and the hire bike's basket as plain blocks.
	b.block(Transform3D.IDENTITY, Vector3(0, 0.74, 0.58), Vector3(0.15, 0.03, 0.46), dark)
	if not b.lite:
		b.block(Transform3D.IDENTITY, Vector3(0, 0.72, 0.83), Vector3(0.1, 0.06, 0.04), Models.fin(Color("#c43228")))
	b.prism(Transform3D(Basis.IDENTITY, Vector3(0, 0.98, -0.6)), [[-0.12, 0.0, 0.0], [-0.12, 0.13, 0.09], [0.12, 0.19, 0.14], [0.12, 0.17, 0.12], [-0.06, 0.0, 0.0]], _look(Color("#8a7a5c"), City.STEP))
	_drive(b, bb, k)
	_saddle(b, seat + Vector3(0, 0.025, 0), dark, 1.35)
	# The carrier's stays down to the hub.
	if not b.lite:
		b.block(Transform3D.IDENTITY, rear, Vector3(0.13, 0.07, 0.07), dark)
	for x: float in [-1.0, 1.0]:
		if not b.lite:
			b.tube(Vector3(x * 0.065, 0.74, 0.72), rear + Vector3(x * 0.065, 0, 0), 0.018, dark, 3)
	_cargo(b, bb, low, turn)
	# The rider sits up, elbows soft.
	var hips := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-4.0)), Vector3(0, 0.985, 0.25))
	var chest := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-14.0)), Vector3(0, 0.99, 0.245))
	_pedalling(b, hips, bb, k, jeans, jeans, 1.12, _look(WHITE, City.PARKED, false), [])
	_pelvis(b, hips, jeans)
	b.prism(chest, _trunk(0.52, 1.1, -0.08, b.lite), paint, 0.3)
	for side: float in [-1.0, 1.0]:
		var sh := chest * Vector3(side * 0.24, 0.42, 0.0)
		var wr := Vector3(side * 0.285, 1.085, -0.19)
		var el := _joint(sh, wr, UPPER, FORE, Vector3(side * 0.4, -0.8, 0.5))
		_arm(b, sh, el, wr, paint, 0.98, paint, skin)
	var head := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-2.0)), chest * Vector3(0, 0.52, 0.0))
	_head(b, head, skin)
	var top := skull(head)
	_hair(b, top, _look(BROWN, City.PARKED, false))
	_pony(b, top, _look(BROWN, City.PONY), sin(turn) * 0.4)
	_hair(b, over(top, 0.0), _look(BLOND, City.FAIR))
	_dome(b, top * Transform3D(Basis.IDENTITY, Vector3(0, 0.215, 0.004)), _look(Color("#e8c33a"), City.HELMET))
	_beanie(b, top, _look(CORAL, City.BEANIE))
	_pack(b, chest, _look(Color("#2f7f78"), City.PACK))
	# A coat's skirt over the saddle.
	b.prism(chest, [[-0.26, 0.0, 0.0], [-0.26, 0.235, 0.21, 0.04], [0.0, 0.2, 0.155]], _look(Color.WHITE, City.COAT, true, Models.PAINT), 0.3)


## The cargo bike's front: a small wheel far ahead, the long beam to it, a wooden box and the child in it.
static func _cargo(b: Body, bb: Vector3, low: Vector3, turn: float) -> void:
	var y := Models.LOOK + City.CARGO
	var wood := Models.fin(Color("#a9814f"), Models.FIXED, y)
	var beam := Models.fin(Color("#2f5d4c"), Models.FIXED, y)
	var axle := Vector3(0, 0.25, -1.3)
	b.wheel(axle, 0.25, 0.034, turn, y)
	b.pipe([bb, Vector3(0, 0.3, -0.35), Vector3(0, 0.3, -0.98), Vector3(0, 0.62, -1.16)], 0.04, beam)
	b.tube(low, Vector3(0, 0.3, -0.38), 0.032, beam)
	for x: float in [-1.0, 1.0]:
		b.tube(Vector3(x * 0.03, 0.6, -1.16), axle + Vector3(x * 0.05, 0, 0), 0.022, beam, 3)
	var id := Transform3D.IDENTITY
	if not b.lite:
		b.block(id, Vector3(0, 0.36, -0.74), Vector3(0.5, 0.03, 0.56), wood)
	if b.lite:
		for x: float in [-0.26, 0.26]:
			b.panel(id * Transform3D(Basis(Vector3.BACK, -x * 0.35), Vector3(x, 0.54, -0.74)), Vector3.ZERO, Vector3.UP * 0.18, Vector3.BACK * (signf(x) * 0.3), wood, true)
		b.panel(id, Vector3(0, 0.5, -0.45), Vector3.RIGHT * 0.26, Vector3.UP * 0.15, wood, true)
		b.panel(id, Vector3(0, 0.54, -1.03), Vector3.LEFT * 0.26, Vector3.UP * 0.18, wood, true)
		# The open crate shows its floor from the driving camera.
		b.panel(id, Vector3(0, 0.36, -0.74), Vector3.RIGHT * 0.25, Vector3.FORWARD * 0.28, wood)
	else:
		for x: float in [-0.26, 0.26]:
			b.block(id * Transform3D(Basis(Vector3.BACK, -x * 0.35), Vector3(x, 0.54, -0.74)), Vector3.ZERO, Vector3(0.025, 0.36, 0.6), wood)
		b.block(id, Vector3(0, 0.5, -0.45), Vector3(0.52, 0.3, 0.025), wood)
		b.block(id, Vector3(0, 0.54, -1.03), Vector3(0.52, 0.36, 0.025), wood)
	# The child looks ahead over the rim, in a red coat and a helmet.
	var coat := Models.fin(Color("#c8443a"), Models.FIXED, y)
	var neck := Transform3D(Basis.from_scale(Vector3.ONE * 0.82), Vector3(0, 0.79, -0.66))
	b.prism(Transform3D(Basis.IDENTITY, Vector3(0, 0.4, -0.66)), [[0.0, 0.13, 0.1], [0.3, 0.15, 0.1], [0.39, 0.06, 0.06]], coat)
	_head(b, neck, Models.fin(SKIN, Models.FIXED, y))
	_dome(b, skull(neck) * Transform3D(Basis.IDENTITY, Vector3(0, 0.215, 0.004)), Models.fin(Color("#3a86c8"), Models.FIXED, y))


# --- on small wheels ----------------------------------------------------------------------------

static func _roller(b: Body, k: int) -> void:
	var a := TAU * k / 4.0
	var steel := Models.fin(STEEL)
	var dark := Models.fin(INK)
	var id := Transform3D.IDENTITY
	# The e-scooter: a flat deck on two small wheels, a stem, bars and a lamp; the rider rides the bumps.
	b.only = Models.LOOK + Roll.SCOOTER
	for z: float in [-0.52, 0.5]:
		_drum(b, Vector3(0, 0.105, z), 0.105, 0.035, dark)
	b.block(id, Vector3(0, 0.15, 0.03), Vector3(0.15, 0.05, 0.72), Models.fin(Color("#3f454c")))
	if not b.lite:
		b.block(id, Vector3(0, 0.178, 0.03), Vector3(0.13, 0.008, 0.66), dark)
	b.tube(Vector3(0, 0.15, -0.3), Vector3(0, 0.26, -0.49), 0.026, Models.fin(Color("#3f454c")))
	b.tube(Vector3(0, 0.12, -0.53), Vector3(0, 1.12, -0.42), 0.032, Models.fin(Color("#3f454c")))
	b.tube(Vector3(-0.24, 1.12, -0.42), Vector3(0.24, 1.12, -0.42), 0.022, dark)
	if not b.lite:
		b.block(id, Vector3(0, 0.24, 0.5), Vector3(0.06, 0.012, 0.2), dark)
	if not b.lite:
		b.tube(Vector3(0, 0.16, 0.36), Vector3(0, 0.24, 0.42), 0.02, dark)
	if not b.lite:
		b.block(id, Vector3(0, 0.96, -0.465), Vector3(0.05, 0.05, 0.03), Models.fin(WHITE))
	var dip := 0.012 * cos(a)
	_upright(b, Vector3(0, 1.075 + dip, 0.06), Vector3.ZERO, -7.0, [Vector3(0.055, 0.285, -0.06), Vector3(-0.055, 0.285, 0.26)],
			[Vector3(0.21, 1.14, -0.37), Vector3(-0.21, 1.14, -0.37)], Vector3(0, 0, -1), Color("#2d3442"), Color("#f2efe8"), true, 0.0, Extra.SCOOTER_RED, Extra.SCOOTER_PACK)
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
	_upright(b, Vector3(-0.05 * cos(a), 0.9, 0.12), Vector3(0, 0.12 * cos(a), 0), -30.0, feet, hands, Vector3(0, 0, -1), INK, Color("#e8e4da"), false, 0.0, Extra.BLADER_RED, -1, Extra.BLADER_PONY)
	for f: Vector3 in feet:
		if not b.lite:
			b.block(Transform3D(Basis.IDENTITY, f), Vector3(0, -0.125, -0.03), Vector3(0.022, 0.035, 0.24), steel)
		for z: float in [-0.12, 0.06]:
			_drum(b, f + Vector3(0, -0.145, z), 0.04, 0.018, dark)
	# The footbridge's cyclist rides the road bike.
	b.only = Models.LOOK + Roll.CYCLIST
	_roadie(b, k)
	# The skateboarder stands side-on, pumping at the knees, his head turned to where he rolls.
	b.only = Models.LOOK + Roll.SKATER
	b.block(id, Vector3(0, 0.105, 0), Vector3(0.21, 0.016, 0.6), Models.fin(Color("#b5793c")))
	for sgn: float in [-1.0, 1.0]:
		b.block(Transform3D(Basis(Vector3.RIGHT, sgn * -0.35), Vector3(0, 0.128, sgn * 0.355)), Vector3.ZERO, Vector3(0.2, 0.016, 0.14), Models.fin(Color("#b5793c")))
		if b.lite:
			b.panel(id, Vector3(0, 0.075, sgn * 0.22), Vector3.RIGHT * 0.03 * sgn, Vector3.UP * 0.0275, steel)
		else:
			b.block(id, Vector3(0, 0.075, sgn * 0.21), Vector3(0.06, 0.055, 0.07), steel)
		_drum(b, Vector3(0, 0.035, sgn * 0.21), 0.035, 0.11, Models.fin(WHITE))
	b.root = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO)
	var pump := 0.03 * cos(a)
	_upright(b, Vector3(0, 0.89 + pump, 0.08), Vector3(0, 0.25, 0), -16.0, [Vector3(0.2, 0.215, 0.05), Vector3(-0.22, 0.215, 0.05)],
			[Vector3(0.52, 1.12 - pump, -0.12), Vector3(-0.5, 1.2 + pump, -0.05)], Vector3(0, 0, -1), Color("#5b5a4a"), Color("#c43a32"), false, 65.0, -1, -1, -1, Extra.SKATER_BEANIE)
	b.root = Transform3D.IDENTITY
	b.only = -1.0


## A standing figure by its hips, its feet and its hands (right, then left): `turn` and `lean` (degrees)
## of the upper body, `knees` the way the knees bend, `look` how far the head turns to its left (degrees).
static func _upright(b: Body, hips: Vector3, turn: Vector3, lean: float, feet: Array, hands: Array, knees: Vector3, trousers: Color, shoes: Color,
		helmet: bool, look := 0.0, red := -1, pack := -1, pony := -1, beanie := -1) -> void:
	_legs(b, hips, turn, feet, knees, Models.fin(trousers), Models.fin(shoes))
	var body := _torso(b, hips, turn, lean, hands, Models.fin(Color.WHITE, Models.PAINT), look)
	var top: Transform3D = body[1]
	_hair(b, top, Models.fin(BROWN))
	if helmet:
		_dome(b, top * Transform3D(Basis.IDENTITY, Vector3(0, 0.215, 0.004)), Models.fin(WHITE))
	# The extras some of them have: a coral helmet, a pack, a pony tail, a beanie.
	var whose := b.only
	for q: Array in [[red, _dome.bind(Models.fin(CORAL)), over(top, 0.215)], [pack, _pack.bind(Models.fin(MUSTARD)), body[0]],
			[pony, _pony.bind(Models.fin(BROWN), 0.0), top], [beanie, _beanie.bind(Models.fin(MUSTARD)), top]]:
		if int(q[0]) >= 0:
			b.only = Models.LOOK + int(q[0])
			(q[1] as Callable).call(b, q[2])
	b.only = whose


static func _pelvis(b: Body, at: Transform3D, f: Array) -> void:
	b.prism(at, [[-0.1, 0.0, 0.0], [-0.1, 0.156, 0.115], [0.04, 0.166, 0.122]], f)


## A small wheel: an eight-sided drum of radius `r`, `half` to each side.
static func _drum(b: Body, at: Vector3, r: float, half: float, f: Array, fat := false) -> void:
	var xf := Transform3D(Basis(Vector3.BACK, -PI * 0.5), at)
	if b.lite and not fat:
		b.turned(xf, [[-half, 0.0, 0.0], [0.0, r, r], [half, 0.0, 0.0]], 8, f, 0.0)
	else:
		b.turned(xf, [[-half, 0.0, 0.0], [-half, r, r], [half, r, r], [half, 0.0, 0.0]], 8, f, 0.0 if b.lite else 0.5)


## Trousers and shoes down to the `feet` (the ankles, right then left), and the pelvis.
static func _legs(b: Body, hips: Vector3, turn: Vector3, feet: Array, knees: Vector3, cloth: Array, shoe: Array, pitch := 0.0) -> void:
	var pelvis := Transform3D(Basis.from_euler(turn * 0.4), hips)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var hip := pelvis * Vector3(side * 0.09, -0.02, 0)
		var knee := _joint(hip, feet[i], THIGH, SHIN, knees + Vector3(side * 0.12, 0, 0))
		_leg(b, hip, knee, feet[i], cloth, cloth, 1.12)
		_shoe(b, feet[i], pitch, shoe)
	_pelvis(b, pelvis, cloth)


## A long-sleeved upper body and its bare head: [the chest's place, the skull's].
static func _torso(b: Body, hips: Vector3, turn: Vector3, lean: float, hands: Array, coat: Array, look := 0.0) -> Array:
	var skin := Models.fin(SKIN)
	var chest := Transform3D(Basis.from_euler(turn) * Basis(Vector3.RIGHT, deg_to_rad(lean)), hips)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var sh := chest * Vector3(side * 0.24, 0.42, 0.0)
		var el := _joint(sh, hands[i], UPPER, FORE, Vector3(side * 0.25, -0.8, 0.5))
		_arm(b, sh, el, hands[i], coat, 0.98, coat, skin)
	b.prism(chest, _trunk(0.52, 1.08, -0.08, b.lite), coat, 0.3)
	var head := Transform3D(Basis(Vector3.UP, turn.y + deg_to_rad(look)) * Basis(Vector3.RIGHT, deg_to_rad(lean * 0.25)), chest * Vector3(0, 0.52, 0.0))
	_head(b, head, skin)
	return [chest, skull(head)]
