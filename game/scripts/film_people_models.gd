extends RefCounted
## The close-up walkers, crowds, Pędzik couriers and Kukuryźnik scooters for filming only (F
## 2026-12-23), beside film_rider_models.gd, whose limbs they are made of. film_riders.gd puts them over
## the city's own box figures; no export carries this file.
##
## People keep models.gd PERSON's paint, trousers and looks (person_look's bag, pack, long hair, coat
## and phone) and its codes, so whatever the game writes for a box person dresses the round one.

const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/film_rider_models.gd")
const MotoModels := preload("res://scripts/film_moto_models.gd")
const Body := RiderModels.Body

const MAGENTA := Color("#c23a7e")
const CREAM := Color("#fbf7ee")
const INK := Color("#1d1e21")
const METAL := Color("#3a3b3f")
const DARK_CLOTH := Color("#2b2c2f")

## crowds.gd draws a sitter as a standing figure squashed to 0.6: `person_material()` finds him by that
## and gives him a seated pose (CUSTOM0) instead.
const SHADER_START := "	float code = UV.x;"
const SEAT := """	float tall = length(MODEL_MATRIX[1].xyz);
	if (tall < 0.7 && tall > 0.3 && length(MODEL_MATRIX[2].xyz) > 1.1) {
		VERTEX = CUSTOM0.xyz / vec3(1.0, tall, length(MODEL_MATRIX[2].xyz));
		NORMAL = unpack_normal(CUSTOM0.w);
	}
"""

enum Pose { STAND, WALK, LEAP, CATCH, CHAIR }
## The walk at 0, 1/4, 1/2, 3/4 of a cycle: thigh forward, knee bent, foot pitched down (degrees).
const STEP := [[19.0, 4.0, -12.0], [-1.0, 7.0, 0.0], [-19.0, 20.0, 24.0], [14.0, 52.0, 6.0]]

static var _cache := {}
static var _shader: Shader


## The walkers' stride (RiderModels.material()).
static func walker_mesh() -> ArrayMesh:
	if not _cache.has("walker"):
		var shapes: Array = []
		for k in 4:
			shapes.append(_shape(Pose.WALK, k))
		_cache["walker"] = RiderModels.boxed(Models.family(shapes))
	return _cache["walker"]


## The same people standing, leaping and catching a fall: models.gd walker_family's four shapes.
static func poses_mesh() -> ArrayMesh:
	if not _cache.has("poses"):
		_cache["poses"] = RiderModels.boxed(Models.family([_shape(Pose.STAND), _shape(Pose.STAND), _shape(Pose.LEAP), _shape(Pose.CATCH)]))
	return _cache["poses"]


## In place of models.gd person_mesh() (crowds, clubs, stations): standing, with the seats that
## `person_material()` knows.
static func person_mesh() -> ArrayMesh:
	if not _cache.has("person"):
		_cache["person"] = RiderModels.boxed(Models.family([_shape(Pose.STAND), _shape(Pose.CHAIR)], 0))
	return _cache["person"]


## A copy of `from` (one of the game's materials on actor.gdshader) that seats the sitters.
static func person_material(from: ShaderMaterial) -> ShaderMaterial:
	if _shader == null:
		var code := RiderModels.SHADER.code
		if code.count(SHADER_START) != 1:
			push_error("film_people_models: actor.gdshader's lines have changed; the sitters stay squashed")
		_shader = Shader.new()
		_shader.code = code.replace(SHADER_START, SEAT + SHADER_START)
	var m := from.duplicate() as ShaderMaterial
	m.shader = _shader
	return m


static func _shape(pose: int, k := 0) -> Models.Shape:
	var b := Body.new()
	_person(b, pose, k)
	return b.s


## A person in `pose` (key `k` of the walk).
static func _person(b: Body, pose: int, k: int) -> void:
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var phase := TAU * k / 4.0
	var hips := Vector3(0, 0.975, 0)
	var turn := Vector3.ZERO
	var lean := 0.0
	var feet := [Vector3(0.1, 0.105, 0.03), Vector3(-0.1, 0.105, 0.03)]
	var pitch := [0.0, 0.0]
	var hands := [Vector3(0.26, 0.89, -0.05), Vector3(-0.26, 0.89, -0.05)]
	var knees := Vector3(0, 0, -1)
	match pose:
		Pose.WALK:
			hips.y = [0.945, 0.98, 0.945, 0.98][k]
			lean = -3.0
			turn = Vector3(0, -0.1 * cos(phase), 0)
			for i in 2:
				var side := 1.0 if i == 0 else -1.0
				var q: Array = STEP[(k + i * 2) % 4]
				var th := deg_to_rad(q[0])
				var kn := th - deg_to_rad(q[1])
				feet[i] = hips + Vector3(side * 0.085, -0.02 - cos(th) * RiderModels.THIGH - cos(kn) * RiderModels.SHIN, -sin(th) * RiderModels.THIGH - sin(kn) * RiderModels.SHIN)
				pitch[i] = deg_to_rad(q[2])
				hands[i] = Vector3(side * 0.265, 0.9, -0.05 + 0.2 * side * cos(phase))
		Pose.LEAP:
			lean = -18.0
			feet = [Vector3(0.12, 0.72, -0.72), Vector3(-0.12, 0.42, 0.6)]
			hands = [Vector3(0.55, 1.62, -0.2), Vector3(-0.6, 1.5, -0.1)]
			pitch = [0.0, 0.9]
		Pose.CATCH:
			hips.y = 0.17
			lean = 10.0
			feet = [Vector3(0.14, 0.11, -0.62), Vector3(-0.13, 0.11, -0.74)]
			hands = [Vector3(0.42, 0.72, -0.3), Vector3(-0.38, 0.08, 0.3)]
			pitch = [-0.5, -0.5]
			knees = Vector3(0, 1, -0.3)
		Pose.CHAIR:
			hips.y = 0.56
			hips.z = 0.12
			feet = [Vector3(0.12, 0.105, -0.3), Vector3(-0.12, 0.105, -0.24)]
			hands = [Vector3(0.13, 0.68, -0.22), Vector3(-0.14, 0.68, -0.2)]
			knees = Vector3(0, 1, -1)
	var pelvis := Transform3D(Basis.from_euler(turn * -0.6), hips)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var cloth := Models.fin(Color.WHITE, Models.TROUSERS, side)
		var hip := pelvis * Vector3(side * 0.09, -0.02, 0)
		var out := Vector3(side * 0.08, 0, 0)
		var knee := RiderModels._joint(hip, feet[i], RiderModels.THIGH, RiderModels.SHIN, knees + out)
		RiderModels._leg(b, hip, knee, feet[i], cloth, cloth, 1.12)
		RiderModels._shoe(b, feet[i], pitch[i], Models.fin(Models.SHOE, Models.FIXED, side), Models.fin(Color("#d8d2c4"), Models.FIXED, side), cloth)
	b.turned(pelvis, [[-0.11, 0.06, 0.06], [-0.07, 0.15, 0.12], [0.0, 0.162, 0.122], [0.05, 0.12, 0.09]], 12, Models.fin(Color.WHITE, Models.TROUSERS))
	var skin := Models.fin(RiderModels.SKIN)
	var chest := Transform3D(Basis.from_euler(turn) * Basis(Vector3.RIGHT, deg_to_rad(lean)), hips)
	b.turned(chest, RiderModels._trunk(0.52, 1.08, -0.05), 14, paint)
	var head := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(lean * 0.3)), chest * Vector3(0, 0.52, 0.0))
	var top := RiderModels.skull(head)
	RiderModels._head(b, head, skin)
	RiderModels._hair(b, top, Models.fin(RiderModels.BROWN))
	# The arms; the right one also up at the ear with a phone, the look's choice.
	for i in 3:
		var side := -1.0 if i == 1 else 1.0
		var hand: Vector3 = hands[i] if i < 2 else top * Vector3(0.115, 0.17, -0.02)
		var y := 0.0 if i == 1 else (Models.NOT_LOOK if i == 0 else Models.LOOK) + Models.LOOK_PHONE
		var sh := chest * Vector3(side * 0.176, 0.44, 0.0)
		var bend := Vector3(side * 0.5, -0.8, 0.5) if i < 2 else Vector3(0.6, -1.0, -0.3)
		var el := RiderModels._joint(sh, hand, RiderModels.UPPER, RiderModels.FORE, bend)
		var sleeve := Models.fin(Color.WHITE, Models.PAINT, y)
		RiderModels._arm(b, sh, el, hand, sleeve, 0.98, sleeve, Models.fin(RiderModels.SKIN, Models.FIXED, y), 1.1)
	b.block(top, Vector3(0.105, 0.19, -0.02), Vector3(0.014, 0.13, 0.065), Models.fin(INK, Models.FIXED, Models.LOOK + Models.LOOK_PHONE))
	# A tote in the right hand, a rounded pack on the back.
	var tote := Models.fin(Color("#b8563a"), Models.FIXED, Models.LOOK + Models.LOOK_BAG)
	var grip: Vector3 = hands[0] + Vector3(0.0, -0.06, 0.0)
	b.turned(Transform3D(Basis.IDENTITY, grip + Vector3(0.015, -0.42, 0)), [[0.0, 0.0, 0.0], [0.01, 0.05, 0.13], [0.2, 0.05, 0.15], [0.3, 0.025, 0.155], [0.302, 0.0, 0.0]], 10, tote)
	for z: float in [-0.07, 0.07]:
		b.tube(grip + Vector3(0.015, -0.13, z), grip, 0.008, tote, 4)
	var pack := Models.fin(Color("#3f5f6b"), Models.FIXED, Models.LOOK + Models.LOOK_PACK)
	b.turned(chest * Transform3D(Basis.IDENTITY, Vector3(0, 0.06, 0.185)), [[0.0, 0.0, 0.0], [0.02, 0.13, 0.075], [0.16, 0.155, 0.1], [0.34, 0.14, 0.08, -0.012], [0.42, 0.09, 0.05, -0.02], [0.44, 0.0, 0.0, -0.02]], 12, pack)
	b.turned(chest * Transform3D(Basis.IDENTITY, Vector3(0, 0.1, 0.275)), [[0.0, 0.0, 0.0], [0.01, 0.1, 0.03], [0.14, 0.1, 0.034], [0.15, 0.0, 0.0]], 9, pack)
	for x: float in [-0.1, 0.1]:
		b.pipe([chest * Vector3(x, 0.47, 0.09), chest * Vector3(x, 0.5, 0.0), chest * Vector3(x * 1.05, 0.36, -0.13), chest * Vector3(x * 1.2, 0.14, -0.11)], 0.018, pack, 5)
	# Long hair down the back.
	var hair := Models.fin(RiderModels.BROWN, Models.FIXED, Models.LOOK + Models.LOOK_LONG_HAIR)
	b.turned(top * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, -0.06, 0.055)), [[0.0, 0.0, 0.0], [0.02, 0.07, 0.03], [0.14, 0.092, 0.05], [0.28, 0.092, 0.066], [0.36, 0.05, 0.04], [0.37, 0.0, 0.0]], 12, hair)
	# A coat's skirt to the knees; over the lap it is only a hem.
	var coat := Models.fin(Color.WHITE, Models.PAINT, Models.LOOK + Models.LOOK_COAT)
	var low := pose == Pose.STAND or pose == Pose.WALK
	var drop := 0.42 if low else 0.1
	var swing: float = [0.085, 0.01, 0.085, 0.01][k] if pose == Pose.WALK else 0.0
	b.turned(Transform3D(Basis.IDENTITY, hips), [[-drop, 0.15, 0.12], [-drop + 0.004, 0.225, 0.2 + swing], [-drop * 0.5, 0.215, 0.18 + swing * 0.6], [0.04, 0.178, 0.138], [0.1, 0.12, 0.09]], 16, coat)


# --- the Pędzik courier ------------------------------------------------------------------------

## The courier pedalling (RiderModels.material()).
static func courier_mesh() -> ArrayMesh:
	if not _cache.has("courier"):
		var shapes: Array = []
		for k in 4:
			shapes.append(_courier(0, k))
		_cache["courier"] = RiderModels.boxed(Models.family(shapes))
	return _cache["courier"]


## props.gd pedzik_rider's four shapes: riding, waiting by the bike, stepping off it, crouched by it.
static func courier_poses_mesh() -> ArrayMesh:
	if not _cache.has("courier_poses"):
		_cache["courier_poses"] = RiderModels.boxed(Models.family(MotoModels._paired([_courier(0, 1), _courier(1, 1), _courier(2, 1), _courier(3, 1)])))
	return _cache["courier_poses"]


static func _courier(pose: int, k: int) -> Models.Shape:
	var b := Body.new()
	# The bike tips about its tyres' contact line, as the box one does.
	if pose == 2:
		b.root = Transform3D(Basis(Vector3.BACK, 0.7), Vector3.ZERO)
	elif pose == 3:
		b.root = Transform3D(Basis(Vector3.BACK, 1.33), Vector3(0.0, 0.03, 0.0))
	RiderModels._road_bike(b, k, Models.fin(METAL))
	b.root = Transform3D.IDENTITY
	var legs := Models.fin(Color("#2d3442"))
	var shoe := Models.fin(CREAM)
	var jacket := Models.fin(MAGENTA)
	var chest: Transform3D
	var top: Transform3D
	var q: Array
	match pose:
		0:
			var hips := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-12.0)), Vector3(0, 1.0, 0.25))
			RiderModels._pedalling(b, hips, RiderModels.ROAD_BB, k, legs, legs, 1.08, shoe, shoe, legs, [])
			b.turned(hips, [[-0.08, 0.05, 0.06], [-0.055, 0.14, 0.12], [0.0, 0.16, 0.122], [0.05, 0.12, 0.09]], 12, legs)
			q = RiderModels._torso(b, hips.origin, Vector3.ZERO, -38.0, [Vector3(0.2, 0.93, -0.46), Vector3(-0.2, 0.93, -0.46)], jacket)
		1:
			var at := Vector3(0.62, 0.975, 0.12)
			RiderModels._legs(b, at, Vector3.ZERO, [at + Vector3(0.11, -0.87, 0.03), at + Vector3(-0.11, -0.87, 0.0)], Vector3.FORWARD, legs, shoe)
			q = RiderModels._torso(b, at, Vector3.ZERO, 0.0, [at + Vector3(0.27, -0.08, -0.08), at + Vector3(-0.24, 0.1, -0.24)], jacket)
		2:
			var at := Vector3(0.38, 0.93, 0.05)
			RiderModels._legs(b, at, Vector3(0, 0, -0.1), [at + Vector3(0.14, -0.83, 0.0), at + Vector3(-0.2, -0.5, -0.12)], Vector3.FORWARD, legs, shoe)
			q = RiderModels._torso(b, at, Vector3(0, 0, -0.14), -8.0, [at + Vector3(0.45, 0.35, -0.15), at + Vector3(-0.42, 0.2, -0.25)], jacket)
		_:
			var at := Vector3(0.45, 0.42, 0.14)
			RiderModels._legs(b, at, Vector3.ZERO, [at + Vector3(0.12, -0.32, -0.16), at + Vector3(-0.12, -0.32, -0.06)], Vector3(0, 0.6, -1.0), legs, shoe)
			q = RiderModels._torso(b, at, Vector3.ZERO, -20.0, [at + Vector3(0.12, 0.38, -0.32), at + Vector3(-0.12, 0.38, -0.32)], jacket)
	chest = q[0]
	top = q[1]
	RiderModels._hair(b, top, Models.fin(RiderModels.BROWN))
	b.ball(top * Transform3D(Basis(Vector3.RIGHT, 0.04), Vector3(0, 0.226, 0.004)), Vector3(0.104, 0.122, 0.126), 12, Models.fin(CREAM), 0.0, 90.0)
	# The food box on his back: its band, its straps and Pędzik's mark (a wheel, three speed lines).
	var box := chest * Transform3D(Basis(Vector3.RIGHT, 0.1), Vector3(0, 0.33, 0.33))
	b.block(box, Vector3.ZERO, Vector3(0.43, 0.43, 0.4), jacket)
	b.block(box, Vector3(0, 0.225, 0), Vector3(0.45, 0.03, 0.42), Models.fin(Color("#8f2a5d")))
	b.block(box, Vector3(0, -0.1, 0), Vector3(0.442, 0.06, 0.412), Models.fin(CREAM))
	var cream := Models.fin(CREAM)
	for side: float in [-1.0, 1.0]:
		b.pipe([chest * Vector3(side * 0.1, 0.47, 0.1), chest * Vector3(side * 0.1, 0.5, 0.0), chest * Vector3(side * 0.11, 0.34, -0.135), chest * Vector3(side * 0.13, 0.12, -0.12)], 0.017, Models.fin(INK), 5)
		_mark(b, box * Transform3D(Basis(Vector3.UP, side * PI * 0.5), Vector3(side * 0.217, 0.06, 0)), cream)
	_mark(b, box * Transform3D(Basis.IDENTITY, Vector3(0, 0.06, 0.202)), cream)
	return b.s


## The mark on a face looking along local +z.
static func _mark(b: Body, xf: Transform3D, f: Array) -> void:
	for i in 10:
		var a := TAU * i / 10.0
		b.block(xf * Transform3D(Basis(Vector3.BACK, a), Vector3(0.05, 0, 0)), Vector3(0.06, 0, 0), Vector3(0.014, 0.042, 0.006), f)
	for i in 3:
		b.block(xf, Vector3(-0.1 - 0.012 * i, 0.045 - i * 0.045, 0), Vector3(0.1, 0.016, 0.006), f)


# --- the Kukuryźnik ----------------------------------------------------------------------------

## city_life.gd kukuryznik_mesh's four shapes: alone, two on a deck, the wipeout, the stop.
static func corn_scooter_mesh() -> ArrayMesh:
	if not _cache.has("corn"):
		var shapes: Array = []
		for n in 4:
			shapes.append(_corn(n))
		_cache["corn"] = RiderModels.boxed(Models.family(MotoModels._paired(shapes)))
	return _cache["corn"]


static func _corn(shape: int) -> Models.Shape:
	var b := Body.new()
	var legs := Models.fin(DARK_CLOTH)
	var shoe := Models.fin(CREAM)
	var hoodie := Models.fin(Color.WHITE, Models.PAINT)
	var speaker := Models.fin(Color("#ff3df0"), Models.LIT_SIGN)
	if shape == 2:
		b.root = Transform3D(Basis(Vector3.BACK, PI * 0.5 - 0.06), Vector3(0.42, 0.1, 0.0))
	_fat_scooter(b)
	b.root = Transform3D.IDENTITY
	var q: Array
	match shape:
		0, 1:
			var hips := Vector3(0, 1.2, 0.04)
			RiderModels._legs(b, hips, Vector3.ZERO, [Vector3(0.075, 0.395, -0.1), Vector3(-0.075, 0.395, 0.24)], Vector3.FORWARD, legs, shoe)
			q = RiderModels._torso(b, hips, Vector3.ZERO, -12.0, [Vector3(0.24, 1.22, -0.4), Vector3(-0.24, 1.22, -0.4)], hoodie)
			_hood(b, q, hoodie)
			if shape == 0:
				_speaker(b, Vector3(0.13, 1.28, -0.5), speaker)
			else:
				var tee := Models.fin(Color("#e8e4d8"))
				var back := Vector3(0, 1.21, 0.42)
				RiderModels._legs(b, back, Vector3.ZERO, [Vector3(0.09, 0.395, 0.42), Vector3(-0.06, 0.395, 0.46)], Vector3.FORWARD, legs, shoe)
				q = RiderModels._torso(b, back, Vector3.ZERO, -2.0, [Vector3(0.33, 1.98, 0.36), Vector3(-0.17, 1.42, 0.12)], tee)
				RiderModels._hair(b, q[1], Models.fin(RiderModels.BROWN))
				_speaker(b, Vector3(0.35, 2.1, 0.34), speaker)
		2:
			# Sitting on the kerb by it, filming.
			var hips := Vector3(-0.45, 0.17, 0.26)
			RiderModels._legs(b, hips, Vector3.ZERO, [Vector3(-0.32, 0.11, -0.36), Vector3(-0.58, 0.11, -0.46)], Vector3(0, 1, -0.3), legs, shoe, -0.3)
			q = RiderModels._torso(b, hips, Vector3.ZERO, -6.0, [Vector3(-0.36, 0.72, -0.18), Vector3(-0.54, 0.7, -0.18)], hoodie)
			_hood(b, q, hoodie)
			b.block(Transform3D.IDENTITY, Vector3(-0.45, 0.78, -0.24), Vector3(0.08, 0.16, 0.014), speaker)
		_:
			var hips := Vector3(0.6, 0.975, 0.1)
			RiderModels._legs(b, hips, Vector3.ZERO, [Vector3(0.71, 0.105, 0.13), Vector3(0.49, 0.105, 0.1)], Vector3.FORWARD, legs, shoe)
			q = RiderModels._torso(b, hips, Vector3.ZERO, 0.0, [Vector3(0.735, 1.585, 0.05), Vector3(0.34, 0.95, -0.12)], hoodie)
			_hood(b, q, hoodie)
			b.block(Transform3D.IDENTITY, Vector3(0.745, 1.63, 0.06), Vector3(0.016, 0.14, 0.07), speaker)
	return b.s


## A hood up over the head and lying on the shoulders.
static func _hood(b: Body, q: Array, f: Array) -> void:
	var top: Transform3D = q[1]
	RiderModels._hair(b, top, Models.fin(RiderModels.BROWN))
	b.ball(top * Transform3D(Basis(Vector3.RIGHT, 0.5), Vector3(0, 0.205, 0.036)), Vector3(0.116, 0.142, 0.13), 14, f, -50.0, 90.0)
	b.turned((q[0] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(0, 0.43, 0.015)), [[0.0, 0.1, 0.09], [0.03, 0.135, 0.12], [0.09, 0.105, 0.1], [0.12, 0.07, 0.07]], 12, f)


static func _speaker(b: Body, at: Vector3, f: Array) -> void:
	b.turned(Transform3D(Basis(Vector3.BACK, -PI * 0.5), at + Vector3(-0.09, 0, 0)), [[0.0, 0.0, 0.0], [0.004, 0.045, 0.045], [0.02, 0.055, 0.055], [0.16, 0.055, 0.055], [0.176, 0.045, 0.045], [0.18, 0.0, 0.0]], 12, f)


## The scooter: a wide deck on fat tyres, the glowing strip under it, the lamp on the stem.
static func _fat_scooter(b: Body) -> void:
	var metal := Models.fin(METAL)
	var id := Transform3D.IDENTITY
	MotoModels._wheel(b, Vector3(0, 0.19, -0.52), 0.19, 0.15, METAL, 5)
	MotoModels._wheel(b, Vector3(0, 0.19, 0.56), 0.19, 0.15, METAL, 5)
	b.block(id, Vector3(0, 0.25, 0.03), Vector3(0.24, 0.07, 0.72), Models.fin(Color("#2a2c30")))
	b.block(id, Vector3(0, 0.288, 0.03), Vector3(0.2, 0.008, 0.66), Models.fin(INK))
	b.block(id, Vector3(0, 0.2, 0.03), Vector3(0.25, 0.028, 0.7), Models.fin(Color("#3df0ff"), Models.LIT_SIGN))
	for x: float in [-0.095, 0.095]:
		b.tube(Vector3(x, 0.24, 0.34), Vector3(x, 0.19, 0.56), 0.02, metal, 6)
		b.pipe([Vector3(x, 0.19, -0.52), Vector3(x, 0.38, -0.5), Vector3(0, 0.44, -0.49)], 0.018, metal, 6)
	b.tube(Vector3(0, 0.25, -0.3), Vector3(0, 0.46, -0.48), 0.032, metal, 8)
	b.tube(Vector3(0, 0.42, -0.5), Vector3(0, 1.2, -0.44), 0.026, metal, 8)
	b.tube(Vector3(-0.3, 1.21, -0.44), Vector3(0.3, 1.21, -0.44), 0.015, metal, 7)
	for x: float in [-0.25, 0.25]:
		b.tube(Vector3(x - 0.055, 1.21, -0.44), Vector3(x + 0.055, 1.21, -0.44), 0.021, Models.fin(INK), 7)
	b.ball(Transform3D(Basis.IDENTITY, Vector3(0, 1.03, -0.49)), Vector3(0.05, 0.05, 0.05), 10, metal)
	b.ball(Transform3D(Basis.IDENTITY, Vector3(0, 1.03, -0.515)), Vector3(0.04, 0.04, 0.035), 10, Models.fin(Color("#fff4d6"), Models.LIT_SIGN))
	b.ball(Transform3D(Basis(Vector3.RIGHT, -0.3), Vector3(0, 0.2, 0.56)), Vector3(0.09, 0.215, 0.23), 12, Models.fin(Color("#2a2c30")), 45.0, 90.0)
