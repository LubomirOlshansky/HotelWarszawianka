extends RefCounted
## The low-poly walkers, crowds, Pędzik couriers and Kukuryźnik scooters (F 2026-12-23), made of
## rider_models.gd's limbs. FigureDetail selects their detail for the street.
##
## People keep models.gd PERSON's paint, trousers and looks (person_look's bag, pack, long hair, coat
## and phone) and its codes, so whatever the game writes for a box person dresses this one.

const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const MotoModels := preload("res://scripts/moto_models.gd")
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

enum Pose { STAND, WALK, LEAP, CATCH, CHAIR, FIST }
## A fist shaken over the head, as models.gd person_shape reads a pose.
const FIST := {"upper_r": Vector3(0, 0, 162), "fore_r": Vector3(-20, 0, 12)}
## The walk at 0, 1/4, 1/2, 3/4 of a cycle: thigh forward, knee bent, foot pitched down (degrees).
const STEP := [[19.0, 4.0, -12.0], [-1.0, 7.0, 0.0], [-19.0, 20.0, 24.0], [14.0, 52.0, 6.0]]

static var _shader: Shader


## The walkers' stride (RiderModels.material()): reels only.
static func walker_mesh() -> ArrayMesh:
	return RiderModels.mesh("walker_stride", func() -> Array: return [0, 1, 2, 3].map(func(k: int) -> Models.Shape: return _shape(Pose.WALK, k)))


## models.gd walker_family's four shapes: standing (the walkers' material swings the legs) twice,
## leaping and catching a fall.
static func poses_mesh() -> ArrayMesh:
	return RiderModels.mesh("walker", walker_shapes)


static func walker_shapes() -> Array:
	return [_shape(Pose.STAND), _shape(Pose.STAND), _shape(Pose.LEAP), _shape(Pose.CATCH)]


## In place of models.gd person_mesh() (crowds, clubs, stations): standing, with the seats that
## `person_material()` knows.
static func person_mesh() -> ArrayMesh:
	return RiderModels.mesh("person", person_shapes, 0)


## bench_folk.gd's four shapes: on foot, a fist in the air, seated, in mid-leap.
static func bench_shapes() -> Array:
	return [_shape(Pose.STAND), _shape(Pose.FIST), _shape(Pose.CHAIR), _shape(Pose.LEAP)]


static func person_shapes() -> Array:
	return [_shape(Pose.STAND, 0, false), _shape(Pose.CHAIR, 0, false)]


## A copy of `from` (one of the game's materials on actor.gdshader) that seats the sitters.
static func person_material(from: ShaderMaterial) -> ShaderMaterial:
	if _shader == null:
		var code := RiderModels.shader().code
		if code.count(SHADER_START) != 1:
			push_error("people_models: actor.gdshader's lines have changed; the sitters stay squashed")
		_shader = Shader.new()
		_shader.code = code.replace(SHADER_START, SEAT + SHADER_START)
	var m := from.duplicate() as ShaderMaterial
	m.shader = _shader
	return m


static func _shape(pose: int, k := 0, extras := true) -> Models.Shape:
	var b := Body.new()
	_person(b, pose, k, extras)
	return b.s


## A person in `pose` (key `k` of the walk).
static func _person(b: Body, pose: int, k: int, extras := true) -> void:
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var phase := TAU * k / 4.0
	var hips := Vector3(0, 0.975, 0)
	var turn := Vector3.ZERO
	var lean := 0.0
	var feet := [Vector3(0.1, 0.105, 0.03), Vector3(-0.1, 0.105, 0.03)]
	var pitch := [0.0, 0.0]
	var hands := [Vector3(0.275, 0.89, -0.05), Vector3(-0.275, 0.89, -0.05)]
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
				hands[i] = Vector3(side * 0.28, 0.9, -0.05 + 0.2 * side * cos(phase))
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
		Pose.FIST:
			hands[0] = Vector3(0.36, 1.92, -0.12)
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
		RiderModels._shoe(b, feet[i], pitch[i], Models.fin(Models.SHOE, Models.FIXED, side))
	RiderModels._pelvis(b, pelvis, Models.fin(Color.WHITE, Models.TROUSERS))
	var skin := Models.fin(RiderModels.SKIN)
	var chest := Transform3D(Basis.from_euler(turn) * Basis(Vector3.RIGHT, deg_to_rad(lean)), hips)
	b.prism(chest, RiderModels._trunk(0.52, 1.08, -0.08), paint, 0.3)
	var head := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(lean * 0.3)), chest * Vector3(0, 0.52, 0.0))
	var top := RiderModels.skull(head)
	RiderModels._head(b, head, skin)
	RiderModels._hair(b, top, Models.fin(RiderModels.BROWN))
	# The arms; the right one also up at the ear with a phone, the look's choice.
	for i in 3:
		var side := -1.0 if i == 1 else 1.0
		var hand: Vector3 = hands[i] if i < 2 else chest * Vector3(0.15, 0.56, -0.17)
		var y := 0.0 if i == 1 else (Models.NOT_LOOK if i == 0 else Models.LOOK) + Models.LOOK_PHONE
		var sh := chest * Vector3(side * 0.24, 0.42, 0.0)
		var bend := Vector3(side * 0.12, -0.8, 0.5) if i < 2 else Vector3(0.5, -1.0, -0.3)
		var el := RiderModels._joint(sh, hand, RiderModels.UPPER, RiderModels.FORE, bend)
		var sleeve := Models.fin(Color.WHITE, Models.PAINT, y)
		RiderModels._arm(b, sh, el, hand, sleeve, 0.98, sleeve, Models.fin(RiderModels.SKIN, Models.FIXED, y))
	b.block(top, Vector3(0.115, 0.17, -0.03), Vector3(0.03, 0.15, 0.08), Models.fin(INK, Models.FIXED, Models.LOOK + Models.LOOK_PHONE))
	# A tote in the right hand, a rounded pack on the back.
	var tote := Models.fin(Color("#b8563a"), Models.FIXED, Models.LOOK + Models.LOOK_BAG)
	var grip: Vector3 = hands[0] + Vector3(0.0, -0.06, 0.0)
	b.prism(Transform3D(Basis.IDENTITY, grip + Vector3(0.015, -0.36, 0)), [[0.0, 0.0, 0.0], [0.0, 0.06, 0.15], [0.32, 0.045, 0.17], [0.34, 0.0, 0.0]], tote)
	RiderModels._pack(b, chest, Models.fin(Color("#3f5f6b"), Models.FIXED, Models.LOOK + Models.LOOK_PACK))
	# Long hair down the back.
	var hair := Models.fin(RiderModels.BROWN, Models.FIXED, Models.LOOK + Models.LOOK_LONG_HAIR)
	b.prism(top * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, -0.05, 0.08)), [[0.0, 0.0, 0.0], [0.0, 0.075, 0.035], [0.31, 0.098, 0.06]], hair)
	if extras:
		_extras(b, chest, top)
	# A coat's skirt to the knees; over the lap it is only a hem.
	var coat := Models.fin(Color.WHITE, Models.PAINT, Models.LOOK + Models.LOOK_COAT)
	var low := pose == Pose.STAND or pose == Pose.WALK or pose == Pose.FIST
	var drop := 0.4 if low else 0.1
	var swing: float = [0.1, 0.03, 0.1, 0.03][k] if pose == Pose.WALK else 0.0
	b.prism(Transform3D(Basis.IDENTITY, hips), [[-drop, 0.0, 0.0], [-drop, 0.24, 0.18 + swing], [0.06, 0.216, 0.17]], coat, 0.3)


## What only walkers wear: fair hair, a cap or a beanie, a scarf (models.gd person_look; a crowd has no looks).
static func _extras(b: Body, chest: Transform3D, top: Transform3D) -> void:
	var blond := Models.fin(RiderModels.BLOND, Models.FIXED, Models.LOOK + Models.LOOK_FAIR_LONG)
	b.prism(top * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, -0.055, 0.082)), [[0.0, 0.0, 0.0], [0.0, 0.082, 0.042], [0.32, 0.105, 0.067]], blond)
	RiderModels._hair(b, RiderModels.over(top, 0.0), blond)
	RiderModels._hair(b, RiderModels.over(top, 0.0), Models.fin(RiderModels.BLOND, Models.FIXED, Models.LOOK + Models.LOOK_FAIR))
	RiderModels._cap(b, RiderModels.over(top, 0.0), Models.fin(RiderModels.DENIM, Models.FIXED, Models.LOOK + Models.LOOK_CAP))
	RiderModels._beanie(b, RiderModels.over(top, 0.0), Models.fin(RiderModels.MUSTARD, Models.FIXED, Models.LOOK + Models.LOOK_BEANIE))
	# A scarf, one end down the front.
	var scarf := Models.fin(RiderModels.CORAL, Models.FIXED, Models.LOOK + Models.LOOK_SCARF)
	b.prism(chest, [[0.45, 0.0, 0.0], [0.45, 0.15, 0.13], [0.56, 0.11, 0.105], [0.56, 0.0, 0.0]], scarf, 0.3)
	b.block(chest, Vector3(0.07, 0.34, -0.15), Vector3(0.08, 0.26, 0.03), scarf)


# --- the Pędzik courier ------------------------------------------------------------------------

## The courier pedalling (RiderModels.material()): reels only.
static func courier_mesh() -> ArrayMesh:
	return RiderModels.mesh("courier_ride", func() -> Array: return [0, 1, 2, 3].map(func(k: int) -> Models.Shape: return _courier(0, k)))


## props.gd pedzik_rider's four shapes: riding, waiting by the bike, stepping off it, crouched by it.
static func courier_poses_mesh() -> ArrayMesh:
	return RiderModels.mesh("courier", courier_shapes)


static func courier_shapes(lite := false) -> Array:
	return MotoModels._paired([_courier(0, 1, lite), _courier(1, 1, lite), _courier(2, 1, lite), _courier(3, 1, lite)])


static func _courier(pose: int, k: int, lite := false) -> Models.Shape:
	var b := Body.new(lite)
	# The bike tips about its tyres' contact line, as the box one does.
	if pose == 2:
		b.root = Transform3D(Basis(Vector3.BACK, 0.7), Vector3.ZERO)
	elif pose == 3:
		b.root = Transform3D(Basis(Vector3.BACK, 1.33), Vector3(0.0, 0.03, 0.0))
	RiderModels._road_bike(b, k, Models.fin(METAL), false)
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
			RiderModels._pedalling(b, hips, RiderModels.ROAD_BB, k, legs, legs, 1.08, shoe, [])
			RiderModels._pelvis(b, hips, legs)
			q = RiderModels._torso(b, hips.origin, Vector3.ZERO, -38.0, [Vector3(0.2, 0.93, -0.46), Vector3(-0.2, 0.93, -0.46)], jacket)
		1:
			var at := Vector3(0.5, 0.975, -0.2)
			RiderModels._legs(b, at, Vector3.ZERO, [at + Vector3(0.11, -0.87, 0.03), at + Vector3(-0.11, -0.87, 0.0)], Vector3.FORWARD, legs, shoe)
			q = RiderModels._torso(b, at, Vector3.ZERO, 0.0, [at + Vector3(0.26, -0.08, -0.05), Vector3(0.22, 0.95, -0.47)], jacket)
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
	RiderModels._dome(b, top * Transform3D(Basis.IDENTITY, Vector3(0, 0.215, 0.004)), Models.fin(CREAM))
	# The big food box on his back: magenta, a cream band and a dark lid.
	var box := chest * Transform3D(Basis(Vector3.RIGHT, 0.1), Vector3(0, 0.22, 0.375))
	b.block(box, Vector3.ZERO, Vector3(0.5, 0.48, 0.44), jacket)
	b.block(box, Vector3(0, 0.255, 0), Vector3(0.53, 0.05, 0.47), Models.fin(Color("#8f2a5d")))
	b.block(box, Vector3(0, -0.02, 0), Vector3(0.52, 0.13, 0.46), Models.fin(CREAM), b.lite)
	# Our mark over the band, on both sides and towards the car behind: a wheel and three speed lines.
	for face: Array in [[Vector3(-0.254, 0.14, 0), Vector3.BACK], [Vector3(0.254, 0.14, 0), Vector3.FORWARD], [Vector3(0, 0.14, 0.224), Vector3.RIGHT]]:
		var right: Vector3 = face[1]
		var spot: Vector3 = face[0]
		var out := right.cross(Vector3.UP)
		b.panel(box, spot - right * 0.06, right * 0.055, Vector3.UP * 0.055, Models.fin(CREAM))
		b.panel(box, spot - right * 0.06 + out * 0.004, right * 0.025, Vector3.UP * 0.025, jacket)
		for j in 3:
			b.panel(box, spot + right * (0.07 - j * 0.012) + Vector3.UP * (0.042 - j * 0.042), right * 0.05, Vector3.UP * 0.011, Models.fin(CREAM))
	return b.s


# --- the Kukuryźnik ----------------------------------------------------------------------------

## city_life.gd kukuryznik_mesh's four shapes: alone, two on a deck, the wipeout, the stop.
static func corn_scooter_mesh() -> ArrayMesh:
	return RiderModels.mesh("corn", corn_shapes)


static func corn_shapes(lite := false) -> Array:
	return MotoModels._paired([0, 1, 2, 3].map(func(n: int) -> Models.Shape: return _corn(n, lite)))


static func _corn(shape: int, lite := false) -> Models.Shape:
	var b := Body.new(lite)
	b.only = Models.NOT_LOOK + RiderModels.Corn.NO_BIKE
	var legs := Models.fin(DARK_CLOTH)
	var shoe := Models.fin(CREAM)
	var hoodie := Models.fin(Color.WHITE, Models.PAINT)
	var speaker := Models.fin(Color("#ff3df0"), Models.LIT_SIGN)
	if shape == 2:
		# A fallen deck rests on its edge.
		b.root = Transform3D(Basis(Vector3.BACK, PI * 0.5 - 0.06), Vector3(0.42, 0.224, 0.0))
	_fat_scooter(b)
	if shape == 0:
		_speaker(b, Vector3(0.13, 1.28, -0.5), speaker)
	b.only = Models.NOT_LOOK + RiderModels.Corn.NO_RIDER
	b.root = Transform3D.IDENTITY
	match shape:
		0, 1:
			var hips := Vector3(0, 1.31, 0.04)
			var top := _corn_adult(b, hips, [Vector3(0.075, 0.395, -0.1), Vector3(-0.075, 0.395, 0.24)],
					[Vector3(0.24, 1.22, -0.4), Vector3(-0.24, 1.22, -0.4)], Vector3.FORWARD, -12.0, legs, shoe, hoodie)
			_corn_head(b, top, false)
			if shape == 1:
				var tee := Models.fin(Color("#e8e4d8"))
				var back := Vector3(0, 1.34, 0.42)
				var passenger := _corn_adult(b, back, [Vector3(0.09, 0.395, 0.42), Vector3(-0.06, 0.395, 0.46)],
						[Vector3(0.52, 1.86, 0.36), Vector3(-0.17, 1.42, 0.12)], Vector3.FORWARD, -2.0, legs, shoe, tee)
				RiderModels._hair(b, passenger, Models.fin(RiderModels.BROWN))
				_speaker(b, Vector3(0.54, 2.0, 0.36), speaker)
		2:
			# Sitting on the kerb by it, filming.
			var hips := Vector3(-0.45, 0.17, 0.5)
			var ankle := 0.118
			var top := _corn_adult(b, hips, [Vector3(-0.32, ankle, -0.12), Vector3(-0.58, ankle, -0.22)],
					[Vector3(-0.36, 0.72, 0.06), Vector3(-0.54, 0.7, 0.06)], Vector3(0, 1, -0.3), -6.0, legs, shoe, hoodie, -0.3)
			_corn_head(b, top, false)
			b.block(Transform3D.IDENTITY, Vector3(-0.45, 0.78, 0.0), Vector3(0.11, 0.19, 0.03), speaker)
		_:
			var hips := Vector3(0.55, 0.975, -0.1)
			var top := _corn_adult(b, hips, [Vector3(0.66, 0.105, -0.07), Vector3(0.44, 0.105, -0.1)],
					[Vector3(0.7, 1.52, -0.27), Vector3(0.27, 1.2, -0.42)], Vector3.FORWARD, 0.0, legs, shoe, hoodie)
			_corn_head(b, top, false)
			b.block(Transform3D.IDENTITY, Vector3(0.71, 1.64, -0.17), Vector3(0.035, 0.17, 0.09), speaker)
	_corn_crash_body(b, shape, legs, shoe, hoodie)
	return b.s


## The same adult's cap, beard or haircut stays with them when the deck leaves.
static func _corn_head(b: Body, top: Transform3D, crash: bool) -> void:
	var saved := b.only
	b.only = -1.0
	var cap := RiderModels.Corn.CRASH_CAP if crash else RiderModels.Corn.CAP
	RiderModels._cap(b, top, RiderModels._look(Color("#596d55"), cap))
	b.block(top, Vector3(0, 0.075, -0.078), Vector3(0.137, 0.105, 0.064),
			RiderModels._look(RiderModels.BROWN, cap + 1))
	RiderModels._hair(b, top, RiderModels._look(RiderModels.BROWN, cap + 2))
	b.only = saved


## A planted seat, one running stride and a raised fist share the flying person's mesh.
static func _corn_crash_body(b: Body, shape: int, legs: Array, shoe: Array, coat: Array) -> void:
	b.only = Models.LOOK + RiderModels.Corn.CRASH
	var hips := Vector3(0, 0.98, 0)
	var feet := [Vector3(0.13, 0.11, 0.10), Vector3(-0.13, 0.11, 0.0)]
	var hands := [Vector3(0.33, 1.21, -0.16), Vector3(-0.33, 1.19, -0.08)]
	var knee := Vector3.FORWARD
	var lean := 0.0
	match shape:
		0:
			feet = [Vector3(0.41, 0.21, 0.04), Vector3(-0.40, 0.22, 0.01)]
			hands = [Vector3(0.69, 1.46, -0.02), Vector3(-0.69, 1.43, -0.03)]
		1:
			hips = Vector3(0, 0.19, 0.10)
			# The light figure's straight legs show their whole length, or he looks sunk to the waist.
			var reach := 0.74 if b.lite else 0.65
			feet = [Vector3(0.19, 0.112, -reach), Vector3(-0.17, 0.112, 0.03 - reach)]
			hands = [Vector3(0.33, 0.28, -0.15), Vector3(-0.31, 0.30, -0.14)]
			knee = Vector3.UP
		2:
			hips.y = 0.88
			feet = [Vector3(0.13, 0.12, -0.31), Vector3(-0.13, 0.25, 0.45)]
			hands = [Vector3(0.28, 1.29, 0.24), Vector3(-0.26, 1.34, -0.36)]
			lean = -9.0
		_:
			hands[0] = Vector3(0.39, 1.63, -0.29)
	_corn_head(b, _corn_adult(b, hips, feet, hands, knee, lean, legs, shoe, coat), true)


## The lite surface carries three people through the vertex shader. Keep their large facets and
## shoe silhouettes with tapered sleeves and trousers, and leave joints for the detailed tier.
static func _corn_adult(b: Body, hips: Vector3, feet: Array, hands: Array, knees: Vector3, lean: float,
		legs: Array, shoe: Array, coat: Array, pitch := 0.0) -> Transform3D:
	if not b.lite:
		RiderModels._legs(b, hips, Vector3.ZERO, feet, knees, legs, shoe, pitch)
		return RiderModels._torso(b, hips, Vector3.ZERO, lean, hands, coat)[1]
	var chest := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(lean)), hips)
	var skin := Models.fin(RiderModels.SKIN)
	for j in 2:
		var side := 1.0 if j == 0 else -1.0
		var foot: Vector3 = feet[j]
		b.tube(hips + Vector3(side * 0.095, -0.02, 0), foot, 0.104, legs, 3, 0.068)
		RiderModels._shoe(b, foot, pitch, shoe)
		var shoulder := chest * Vector3(side * 0.24, 0.42, 0)
		var hand: Vector3 = hands[j]
		b.tube(shoulder, hand, 0.087, coat, 3, 0.058)
		var fist := Body.along(shoulder, hand)
		fist.origin = hand
		b.turned(fist, [[-0.01, 0.058, 0.060], [0.083, 0.0, 0.0]], 3, skin)
	# Closed at both ends, and the collar meets the head: a tumbling or sitting man is seen from every side.
	b.prism(chest, [[-0.074, 0.0, 0.0], [-0.074, 0.23, 0.158], [0.41, 0.23, 0.15], [0.56, 0.066, 0.07]], coat)
	var neck := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(lean * 0.25)), chest * Vector3(0.0, 0.52, 0.0))
	RiderModels._head(b, neck, skin)
	return RiderModels.skull(neck)


static func _speaker(b: Body, at: Vector3, f: Array) -> void:
	b.turned(Transform3D(Basis(Vector3.BACK, -PI * 0.5), at), [[-0.13, 0.0, 0.0], [-0.13, 0.075, 0.075], [0.13, 0.075, 0.075], [0.13, 0.0, 0.0]], 6, f)


## The scooter: a wide deck on fat tyres, the glowing strip under it, the lamp on the stem.
static func _fat_scooter(b: Body) -> void:
	var metal := Models.fin(METAL)
	var id := Transform3D.IDENTITY
	for z: float in [-0.52, 0.56]:
		RiderModels._drum(b, Vector3(0, 0.19, z), 0.19, 0.075, Models.fin(Models.TYRE), true)
		if not b.lite:
			RiderModels._drum(b, Vector3(0, 0.19, z), 0.09, 0.085, Models.fin(Color("#8c939c")))
	b.block(id, Vector3(0, 0.27, 0.03), Vector3(0.26, 0.08, 0.74), Models.fin(Color("#2a2c30")))
	b.block(id, Vector3(0, 0.2, 0.03), Vector3(0.28, 0.05, 0.7), Models.fin(Color("#3df0ff"), Models.LIT_SIGN))
	b.tube(Vector3(0, 0.27, -0.3), Vector3(0, 0.46, -0.48), 0.045, metal)
	b.tube(Vector3(0, 0.36, -0.5), Vector3(0, 1.2, -0.44), 0.036, metal)
	b.tube(Vector3(-0.3, 1.21, -0.44), Vector3(0.3, 1.21, -0.44), 0.026, metal)
	if b.lite:
		b.tube(Vector3(0, 0.19, -0.52), Vector3(0, 0.46, -0.5), 0.042, metal)
	else:
		for x: float in [-0.09, 0.09]:
			b.tube(Vector3(x, 0.19, -0.52), Vector3(x * 0.4, 0.46, -0.5), 0.026, metal)
	b.block(id, Vector3(0, 1.02, -0.5), Vector3(0.1, 0.1, 0.06), Models.fin(Color("#fff4d6"), Models.LIT_SIGN))
	# Red at the back: in the dark it is what the driver sees of them first.
	b.block(id, Vector3(0, 0.43, 0.62), Vector3(0.18, 0.09, 0.05), Models.fin(Color("#ff2a1f"), Models.LIT_SIGN))
