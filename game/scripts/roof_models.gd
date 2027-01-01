extends RefCounted
## What people carry on the roofs of their cars (roof_cargo.gd): a grand piano with its pianist, a sofa with
## the man still on it, a bath that is in use. Low-poly solids and people from rider_models.gd's kit, each in
## four key poses that actor.gdshader's `gait` runs through, so a thing that plays, paddles or sways costs the
## main thread nothing and is one draw call.
##
## The origin is the middle of the car's roof, y 0 on the metal, and whoever looks at the player faces +z
## (the car behind). `build` touches nothing shared, so a worker may run it; only the cargo on the road is kept.

const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const CastModels := preload("res://scripts/cast_models.gd")
const Body := RiderModels.Body

## Radians a second of each one's movement.
const BEATS := {&"piano": 5.2, &"sofa": 4.2, &"bath": 6.0, &"kayak": 4.6, &"bed": 2.4, &"tree": 3.4, &"pigeon": 5.0,
		&"syrenka": 2.2, &"wall_unit": 2.8}
## Every pose lies in this box.
const BOUNDS := AABB(Vector3(-2.6, -0.4, -4.0), Vector3(5.2, 3.8, 8.0))

const INK := Color("#15161a")
const WOOD := Color("#8a5a34")
const WOOD_DARK := Color("#5f3b22")
const BRASS := Color("#c9a24a")
const STEEL := Color("#aeb3b9")
const IVORY := Color("#f4f0e4")
const RED := Color("#d8432f")
const SKIN := Color("#e3b48f")

const PIANIST := {"top": ["jacket", INK], "shirt": IVORY, "legs": INK, "shoes": INK, "hair_colour": Color("#6b4a2e"), "hair": "bob", "skin": SKIN}
const COUCH := {"top": ["tee", IVORY], "legs": Color("#5d7fb8"), "shoes": Color("#b4483a"), "hair_colour": Color("#8d8b88"),
		"moustache": Color("#6d6a62"), "skin": SKIN, "fat": 1.4}
const BATHER := {"top": ["tee", SKIN], "legs": SKIN, "shoes": SKIN, "hat": ["beanie", Color("#ff8fb4")], "skin": SKIN, "fat": 1.25}
const PADDLER := {"top": ["jacket", Color("#ffb52e")], "legs": INK, "shoes": INK, "hat": ["beanie", Color("#2f6fd0")], "skin": SKIN}
const SLEEPER := {"top": ["hoodie", Color("#8fb7e6")], "legs": Color("#8fb7e6"), "shoes": IVORY, "hat": ["beanie", Color("#e9e6dc")], "skin": SKIN}


static func kinds() -> Array:
	return BEATS.keys()


static func material(kind: StringName) -> ShaderMaterial:
	return CastModels.material(BEATS[kind])


## The triangles of `kind`, ready for `commit()` on the main thread.
static func build(kind: StringName) -> SurfaceTool:
	return Models.family_tool(RiderModels.keys(func(b: Body, k: int) -> void: _draw(kind, b, TAU * k / 4.0)))


static func mesh(triangles: SurfaceTool) -> ArrayMesh:
	var m := triangles.commit()
	m.custom_aabb = BOUNDS
	return m


static func _draw(kind: StringName, b: Body, a: float) -> void:
	_rack(b)
	match kind:
		&"piano": _piano(b, a)
		&"sofa": _sofa(b, a)
		&"bath": _bath(b, a)
		&"kayak": _kayak(b, a)
		&"bed": _bed(b, a)
		&"tree": _tree(b, a)
		&"pigeon": _pigeon(b, a)
		&"syrenka": _syrenka(b, a)
		&"wall_unit": _wall_unit(b, a)


# --- parts -------------------------------------------------------------------------------------

## Two bars across the roof. They reach down into it, since not every roof is flat.
static func _rack(b: Body) -> void:
	for z: float in [-0.5, 0.5]:
		_box(b, Vector3(0, 0.05, z), Vector3(1.5, 0.05, 0.07), STEEL)
		for x: float in [-0.66, 0.66]:
			_box(b, Vector3(x, -0.04, z), Vector3(0.07, 0.18, 0.09), INK)


static func _box(b: Body, at: Vector3, size: Vector3, colour: Color, part := Models.FIXED) -> void:
	b.block(Transform3D.IDENTITY, at, size, Models.fin(colour, part))


static func _lit(b: Body, at: Vector3, size: Vector3, colour: Color) -> void:
	_box(b, at, size, colour, Models.LIT_SIGN)


## A strap over the load, from one side of the roof to the other.
static func _strap(b: Body, z: float, half: float, top: float, colour := Color("#e8742c")) -> void:
	_box(b, Vector3(0, top, z), Vector3(half * 2.0 + 0.04, 0.03, 0.09), colour)
	for x: float in [-half - 0.02, half + 0.02]:
		_box(b, Vector3(x, top * 0.5, z), Vector3(0.03, top, 0.09), colour)


## Somebody at `at` (facing its -z). `pose`: hips, lean, turn, yaw, nod, feet, hands, elbows, knees, as cast_models.gd.
static func _person(b: Body, at: Transform3D, w: Dictionary, pose: Dictionary) -> void:
	var before := b.root
	b.root = before * at
	var hips: Vector3 = pose["hips"]
	var skin := Models.fin(w["skin"])
	var cloth := Models.fin(w["top"][1])
	var legs := Models.fin(w["legs"])
	var fat: float = w.get("fat", 1.0)
	var pelvis := Transform3D(Basis.IDENTITY, hips)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var foot: Vector3 = pose["feet"][i]
		var hip := pelvis * Vector3(side * 0.09, -0.02, 0)
		var knee := RiderModels._joint(hip, foot, RiderModels.THIGH, RiderModels.SHIN, (pose.get("knees", Vector3(0, 1, -0.4)) as Vector3) + Vector3(side * 0.14, 0, 0))
		RiderModels._leg(b, hip, knee, foot, legs, legs, 1.1)
		RiderModels._shoe(b, foot, pose.get("toes", 0.0), Models.fin(w["shoes"]))
	b.prism(pelvis, [[-0.1, 0.0, 0.0], [-0.1, 0.156 * sqrt(fat), 0.115 * fat], [0.04, 0.166 * sqrt(fat), 0.122 * fat]], legs)
	var turn: float = pose.get("turn", 0.0)
	var chest := Transform3D(Basis(Vector3.UP, deg_to_rad(turn)) * Basis(Vector3.RIGHT, deg_to_rad(pose.get("lean", 0.0))), hips)
	CastModels._top(b, chest, hips, w["top"][0], cloth, fat, w)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var sh := chest * Vector3(side * 0.215, 0.405, 0.0)
		var bend: Vector3 = pose.get("elbows", Vector3(0.6, -0.8, 0.4))
		var hand: Vector3 = pose["hands"][i]
		var el := RiderModels._joint(sh, hand, RiderModels.UPPER, RiderModels.FORE, Vector3(side * bend.x, bend.y, bend.z))
		CastModels._arm(b, sh, el, hand, cloth, skin, w["top"][0] == "tee")
	var neck := Transform3D(Basis(Vector3.UP, deg_to_rad(turn + float(pose.get("yaw", 0.0)))) * Basis(Vector3.RIGHT, deg_to_rad(-float(pose.get("nod", 0.0)))),
			chest * Vector3(0, 0.52, 0.0))
	RiderModels._head(b, neck, skin)
	CastModels._headwear(b, neck, w)
	b.root = before


static func _turned(yaw: float, at: Vector3, size := 1.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * size), at)


## The load leans from side to side by `degrees` at most.
static func _swaying(b: Body, a: float, degrees: float) -> void:
	b.root = Transform3D(Basis(Vector3.BACK, deg_to_rad(degrees) * sin(a)), Vector3.ZERO)


# --- the loads ---------------------------------------------------------------------------------

## A concert in motion. Sideways, so from in front and from behind it is the picture everybody knows.
static func _piano(b: Body, a: float) -> void:
	_box(b, Vector3(0, 0.1, 0), Vector3(2.5, 0.05, 1.5), WOOD)
	for leg: Vector3 in [Vector3(-0.05, 0.38, -0.5), Vector3(-0.05, 0.38, 0.5), Vector3(1.05, 0.38, 0)]:
		_box(b, leg, Vector3(0.1, 0.55, 0.1), INK)
	# The case, its tail towards +x and narrower there.
	b.prism(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(-0.1, 0.78, 0)), [[0.0, 0.0, 0.0], [0.0, 0.14, 0.72], [0.7, 0.14, 0.7], [1.35, 0.14, 0.34], [1.35, 0.0, 0.0]], Models.fin(INK))
	_box(b, Vector3(-0.22, 0.72, 0), Vector3(0.3, 0.1, 1.44), INK)
	_box(b, Vector3(-0.26, 0.785, 0), Vector3(0.2, 0.03, 1.3), IVORY)
	for z: float in [-0.5, -0.36, -0.14, 0.0, 0.14, 0.36, 0.5]:
		_box(b, Vector3(-0.21, 0.805, z), Vector3(0.1, 0.03, 0.05), INK)
	# The lid up on its stick, the gold frame inside.
	_box(b, Vector3(0.5, 0.925, 0), Vector3(0.9, 0.01, 0.9), BRASS)
	b.prism(Transform3D(Basis(Vector3.BACK, 0.62), Vector3(-0.02, 0.95, 0)) * Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO),
			[[0.0, 0.0, 0.0], [0.0, 0.02, 0.72], [0.7, 0.02, 0.7], [1.4, 0.02, 0.36], [1.4, 0.0, 0.0]], Models.fin(INK))
	b.tube(Vector3(0.62, 0.9, 0.3), Vector3(0.62, 1.36, 0.3), 0.018, Models.fin(BRASS))
	_box(b, Vector3(-0.02, 1.06, 0), Vector3(0.03, 0.26, 0.5), IVORY)
	_box(b, Vector3(-0.9, 0.48, 0), Vector3(0.36, 0.09, 0.6), RED)
	_box(b, Vector3(-0.9, 0.28, 0), Vector3(0.26, 0.34, 0.46), INK)
	# He plays towards the tail, so his -z is the car's +x.
	var s := sin(a)
	var c := cos(a)
	_person(b, _turned(-PI * 0.5, Vector3(-0.88, 0.13, 0), 1.08), PIANIST, {"hips": Vector3(0, 0.44, 0.02), "lean": -10.0 - 9.0 * c, "turn": 7.0 * s,
			"yaw": 10.0 * s, "nod": 8.0 + 14.0 * c, "feet": [Vector3(0.11, 0.09, -0.42), Vector3(-0.11, 0.09, -0.4)],
			"hands": [Vector3(0.2 + 0.16 * s, 0.74 + 0.1 * maxf(c, 0.0), -0.5), Vector3(-0.2 + 0.16 * s, 0.74 + 0.1 * maxf(-c, 0.0), -0.5)]})


## The flat is moving and he would rather not. His lamp is on.
static func _sofa(b: Body, a: float) -> void:
	var cloth := Color("#3f8f7b")
	var dark := cloth.darkened(0.25)
	_box(b, Vector3(0, 0.22, 0), Vector3(1.9, 0.26, 0.85), dark)
	for x: float in [-0.4, 0.4]:
		_box(b, Vector3(x, 0.42, 0.06), Vector3(0.78, 0.17, 0.76), cloth)
		_box(b, Vector3(x, 0.78, -0.33), Vector3(0.78, 0.6, 0.2), cloth)
	_box(b, Vector3(0, 0.66, -0.45), Vector3(1.9, 0.86, 0.12), dark)
	for x: float in [-0.92, 0.92]:
		_box(b, Vector3(x, 0.5, 0), Vector3(0.24, 0.5, 0.9), dark)
	_strap(b, -0.2, 0.96, 0.36)
	# The lamp of every grandmother's flat.
	var tip := Vector3(0.95 + 0.08 * sin(a), 1.72, -0.3)
	b.tube(Vector3(0.92, 0.7, -0.3), tip, 0.022, Models.fin(BRASS))
	b.turned(Transform3D(Basis.IDENTITY, tip), [[-0.16, 0.27, 0.27], [0.14, 0.15, 0.15], [0.14, 0.0, 0.0]], 8, Models.fin(Color("#f6c667"), Models.LIT_SIGN))
	var c := cos(a)
	var s := sin(a)
	# A wave with one hand; the crisps stay in the other.
	_person(b, _turned(PI, Vector3(0.3, 0.12, 0.05), 1.14), COUCH, {"hips": Vector3(0, 0.42, 0.05), "lean": 10.0, "yaw": 8.0 * s,
			"feet": [Vector3(0.16, 0.1, -0.56), Vector3(-0.16, 0.1, -0.54)], "elbows": Vector3(0.8, -0.5, 0.1),
			"hands": [Vector3(0.42 + 0.14 * s, 1.24 + 0.03 * c, -0.1), Vector3(-0.1, 0.72, -0.27)]})
	_box(b, Vector3(0.42, 0.98, 0.42), Vector3(0.2, 0.26, 0.13), RED)
	_box(b, Vector3(0.42, 1.12, 0.42), Vector3(0.16, 0.05, 0.1), Color("#f2cf5b"))


## The bath was supposed to be delivered empty.
static func _bath(b: Body, a: float) -> void:
	var c := cos(a)
	var s := sin(a)
	for x: float in [-0.6, 0.6]:
		for z: float in [-0.3, 0.3]:
			b.ball(Transform3D(Basis.IDENTITY, Vector3(x, 0.15, z)), Vector3.ONE * 0.09, 6, Models.fin(BRASS))
	b.prism(Transform3D(Basis.IDENTITY, Vector3(0, 0.2, 0)), [[0.0, 0.0, 0.0], [0.0, 0.72, 0.34], [0.5, 0.98, 0.5], [0.58, 1.04, 0.55], [0.58, 0.9, 0.42]], Models.fin(IVORY), 0.45)
	b.prism(Transform3D(Basis.IDENTITY, Vector3(0, 0.7, 0)), [[0.0, 0.94, 0.46], [0.03, 0.9, 0.43], [0.03, 0.0, 0.0]], Models.fin(Color("#8fd3ec")), 0.45)
	var foam := Models.fin(Color("#ffffff"))
	for q: Array in [[-0.6, 0.12, 0.2, 0.0], [-0.35, 0.3, 0.16, 1.5], [0.0, 0.32, 0.19, 3.0], [0.68, 0.15, 0.2, 2.0], [0.5, 0.33, 0.15, 4.0], [-0.7, -0.2, 0.17, 5.0], [0.72, -0.2, 0.15, 1.0]]:
		b.ball(Transform3D(Basis.IDENTITY, Vector3(q[0], 0.78 + 0.03 * sin(a + float(q[3])), q[1])), Vector3.ONE * float(q[2]), 6, foam)
	# The tap end, and a duck.
	b.pipe([Vector3(0.95, 0.75, 0), Vector3(0.95, 1.05, 0), Vector3(0.78, 1.05, 0)], 0.035, Models.fin(BRASS))
	var duck := Vector3(0.38, 0.8 + 0.03 * s, 0.12)
	b.ball(Transform3D(Basis.IDENTITY, duck), Vector3(0.13, 0.1, 0.11), 6, Models.fin(Color("#ffd32e")))
	b.ball(Transform3D(Basis.IDENTITY, duck + Vector3(0.08, 0.14, 0)), Vector3.ONE * 0.075, 6, Models.fin(Color("#ffd32e")))
	_box(b, duck + Vector3(0.17, 0.13, 0), Vector3(0.07, 0.03, 0.06), Color("#f07f1e"))
	# He scrubs his back.
	var hand := Vector3(0.24, 1.3 + 0.13 * c, 0.1)
	_person(b, _turned(PI, Vector3(-0.2, 0.1, 0.0), 1.16), BATHER, {"hips": Vector3(0, 0.38, 0), "lean": 6.0, "turn": 9.0 * s, "yaw": -6.0 * s,
			"feet": [Vector3(0.14, 0.44, -0.2), Vector3(-0.14, 0.44, -0.2)], "elbows": Vector3(1.0, 0.5, 0.0),
			"hands": [hand, Vector3(-0.44, 1.02 + 0.06 * s, -0.16)]})
	var at := _turned(PI, Vector3(-0.2, 0.1, 0.0), 1.16)
	b.tube(at * (hand + Vector3(0.03, 0.14, -0.02)), at * (hand + Vector3(-0.16, -0.5, 0.17)), 0.025, Models.fin(WOOD))


## He set off for the Vistula and did not want to lose time.
static func _kayak(b: Body, a: float) -> void:
	var c := cos(a)
	var s := sin(a)
	var hull := Transform3D(Basis(Vector3.BACK, 0.06 * c) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.3, 0))
	b.prism(hull, [[-2.35, 0.0, 0.0, 0.14], [-1.9, 0.12, 0.1, 0.08], [-1.0, 0.33, 0.17], [0.0, 0.39, 0.2], [1.0, 0.33, 0.17], [1.9, 0.12, 0.1, -0.08], [2.35, 0.0, 0.0, -0.14]], Models.fin(RED), 0.4)
	_box(b, Vector3(0, 0.5, 0), Vector3(0.52, 0.05, 1.0), INK)
	for z: float in [-1.35, 1.35]:
		_box(b, Vector3(0, 0.46, z), Vector3(0.4, 0.04, 0.3), IVORY)
	_strap(b, -0.5, 0.4, 0.49)
	_strap(b, 0.5, 0.4, 0.49)
	# The paddle: one blade down on the left, then on the right.
	var mid := Vector3(0, 1.1, -0.42)
	var reach := Vector3(cos(0.6 * c) * 1.3, sin(0.6 * c) * 1.3, 0.4 * s)
	b.tube(mid - reach, mid + reach, 0.03, Models.fin(INK))
	for end: float in [-1.0, 1.0]:
		var tip := mid + reach * end
		b.prism(Body.along(tip - reach.normalized() * end * 0.12, tip + reach.normalized() * end), [[0.0, 0.0, 0.0], [0.0, 0.05, 0.02], [0.12, 0.15, 0.025], [0.48, 0.14, 0.025], [0.48, 0.0, 0.0]], Models.fin(Color("#ffe14a")))
	var grip := reach.normalized() * 0.42
	_person(b, _turned(0.0, Vector3(0, 0.0, 0.05), 1.12), PADDLER, {"hips": Vector3(0, 0.44, 0.08), "lean": -6.0, "turn": 16.0 * s, "yaw": -10.0 * s,
			"feet": [Vector3(0.12, 0.42, -0.6), Vector3(-0.12, 0.42, -0.6)],
			"hands": [(mid + grip - Vector3(0, 0, 0.05)) / 1.12, (mid - grip - Vector3(0, 0, 0.05)) / 1.12]})


## Seven more minutes. The bed goes to work with him.
static func _bed(b: Body, a: float) -> void:
	var c := cos(a)
	var s := sin(a)
	_box(b, Vector3(0, 0.2, 0), Vector3(1.66, 0.2, 2.1), WOOD)
	_box(b, Vector3(0, 0.42, 0), Vector3(1.6, 0.24, 2.04), IVORY)
	_box(b, Vector3(0, 0.72, -1.05), Vector3(1.72, 1.0, 0.1), WOOD)
	_box(b, Vector3(0, 0.45, 1.06), Vector3(1.72, 0.5, 0.1), WOOD)
	for x: float in [-0.84, 0.84]:
		b.ball(Transform3D(Basis.IDENTITY, Vector3(x, 1.28, -1.05)), Vector3.ONE * 0.09, 6, Models.fin(BRASS))
		b.ball(Transform3D(Basis.IDENTITY, Vector3(x, 0.77, 1.06)), Vector3.ONE * 0.08, 6, Models.fin(BRASS))
	_box(b, Vector3(0.38, 0.62, -0.74), Vector3(0.66, 0.17, 0.42), Color("#ffffff"))
	# The quilt in squares, over his legs.
	for i in 3:
		for j in 3:
			var z := 0.04 + 0.4 * j
			_box(b, Vector3(-0.54 + 0.54 * i, 0.62 + (0.14 if i == 1 and j < 2 else 0.0), z - 0.06), Vector3(0.54, 0.24, 0.4),
					Color("#5f79c9") if (i + j) % 2 == 0 else Color("#f0b94d"))
	# A long stretch, arms up and out, then hands down again.
	var up := 0.5 + 0.5 * c
	_person(b, _turned(PI, Vector3(-0.05, 0.1, -0.36), 1.14), SLEEPER, {"hips": Vector3(0, 0.42, 0), "knees": Vector3(0, 0.25, -1), "lean": 2.0 + 12.0 * up, "yaw": 8.0 * s, "nod": -12.0 * up,
			"feet": [Vector3(0.12, 0.4, -0.62), Vector3(-0.12, 0.4, -0.62)], "elbows": Vector3(1.0, 0.2, 0.2),
			"hands": [Vector3(0.34 + 0.22 * up, 0.86 + 0.66 * up, -0.26 + 0.2 * up), Vector3(-0.34 - 0.22 * up, 0.86 + 0.66 * up, -0.26 + 0.2 * up)]})
	# The alarm clock on the headboard.
	b.ball(Transform3D(Basis.IDENTITY, Vector3(0.55, 1.34, -1.05)), Vector3(0.14, 0.14, 0.07), 8, Models.fin(RED))
	_lit(b, Vector3(0.55, 1.34, -0.97), Vector3(0.15, 0.15, 0.02), IVORY)


## The Christmas tree is longer than the car, and still dressed.
static func _tree(b: Body, a: float) -> void:
	var s := sin(a)
	var c := cos(a)
	b.tube(Vector3(0, 0.5, -2.1), Vector3(0, 0.5, -1.3), 0.11, Models.fin(WOOD_DARK), 6)
	var tiers := [[-1.35, 0.86, 1.25], [-0.5, 0.74, 1.15], [0.35, 0.6, 1.1], [1.2, 0.45, 1.0], [1.95, 0.3, 0.95]]
	for i in tiers.size():
		var z: float = tiers[i][0]
		var r: float = tiers[i][1]
		# The thin end nods up and down behind the car.
		var nod := 0.03 * i * i * 0.4
		var at := Vector3(nod * c * 0.7, 0.55 + nod * s, z)
		b.turned(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), at), [[0.0, 0.0, 0.0], [0.0, r, r * 0.68], [tiers[i][2], 0.03, 0.03], [tiers[i][2], 0.0, 0.0]], 9,
				Models.fin(Color("#1f6b3c") if i % 2 == 0 else Color("#2a8049")))
		for j in 5:
			var turn := TAU * (j + 0.5 * (i % 2)) / 5.0 + 0.3
			var p := at + Vector3(cos(turn) * r * 0.9, sin(turn) * r * 0.62, 0.14)
			var ball: Color = [RED, BRASS, Color("#3f7fd6")][(i + j) % 3]
			if (i + j) % 2 == 0:
				_lit(b, p, Vector3.ONE * 0.11, Color("#ffe08a"))
			else:
				b.ball(Transform3D(Basis.IDENTITY, p), Vector3.ONE * 0.1, 6, Models.fin(ball))
	var star := Vector3(0.3 * c * 0.5, 0.55 + 0.24 * s, 3.0)
	_lit(b, star, Vector3(0.42, 0.13, 0.08), Color("#ffd23f"))
	_lit(b, star, Vector3(0.13, 0.42, 0.08), Color("#ffd23f"))
	_strap(b, -0.5, 0.56, 0.98, RED)
	_strap(b, 0.5, 0.42, 0.86, RED)


## He navigates.
static func _pigeon(b: Body, a: float) -> void:
	var s := sin(a)
	var c := cos(a)
	var grey := Models.fin(Color("#8b95a3"))
	var dark := Models.fin(Color("#4c5563"))
	var feet := Models.fin(Color("#e0584a"))
	_box(b, Vector3(0, 0.1, 0), Vector3(1.2, 0.06, 1.2), WOOD)
	for x: float in [-0.22, 0.22]:
		b.tube(Vector3(x, 0.12, 0), Vector3(x * 0.9, 0.55, 0), 0.05, feet, 5)
		for t: float in [-0.13, 0.0, 0.13]:
			_box(b, Vector3(x + t, 0.15, 0.14), Vector3(0.05, 0.05, 0.3), Color("#e0584a"))
	# Breast towards the player, the tail over the windscreen.
	b.ball(Transform3D(Basis(Vector3.RIGHT, 0.45), Vector3(0, 0.95, 0.0)), Vector3(0.52, 0.5, 0.78), 9, grey)
	b.prism(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.3), Vector3(0, 0.75, -0.55)), [[0.0, 0.0, 0.0], [0.0, 0.25, 0.1], [0.8, 0.34, 0.04], [0.8, 0.0, 0.0]], dark)
	for x: float in [-1.0, 1.0]:
		var lift := 0.1 * maxf(s, 0.0)
		b.ball(Transform3D(Basis(Vector3.RIGHT, 0.4) * Basis(Vector3.BACK, x * lift), Vector3(x * 0.48, 1.0 + lift * 0.5, -0.12)), Vector3(0.12, 0.34, 0.62), 7, Models.fin(Color("#6d7787")))
		for z: float in [-0.35, -0.12]:
			_box(b, Vector3(x * (0.59 + lift * 0.3), 0.92 + lift * 0.5, z), Vector3(0.05, 0.36, 0.09), Color("#353c47"))
	# The head goes forward and back, as theirs do.
	var head := Vector3(0, 1.9 + 0.03 * s, 0.5 + 0.17 * c)
	b.tube(Vector3(0, 1.2, 0.36), head - Vector3(0, 0.1, 0.03), 0.31, Models.fin(Color("#2f9a7d")), 8, 0.21)
	b.turned(Transform3D(Basis.IDENTITY, Vector3(0, 1.36, 0.4)), [[-0.07, 0.3, 0.3], [0.0, 0.32, 0.32], [0.07, 0.29, 0.29]], 8, Models.fin(Color("#a34fb5")))
	b.ball(Transform3D(Basis.IDENTITY, head), Vector3(0.24, 0.25, 0.26), 8, grey)
	b.prism(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 + 0.2), head + Vector3(0, -0.03, 0.2)), [[0.0, 0.0, 0.0], [0.0, 0.08, 0.06], [0.24, 0.02, 0.02], [0.24, 0.0, 0.0]], dark)
	_box(b, head + Vector3(0, 0.05, 0.25), Vector3(0.16, 0.07, 0.06), IVORY)
	for x: float in [-1.0, 1.0]:
		b.ball(Transform3D(Basis.IDENTITY, head + Vector3(x * 0.17, 0.07, 0.17)), Vector3.ONE * 0.085, 6, Models.fin(Color("#ff8a1e")))
		_box(b, head + Vector3(x * 0.2, 0.07, 0.235), Vector3.ONE * 0.06, INK)


## The Mermaid on her way back from the cleaner's. She is strapped in, as the law says.
static func _syrenka(b: Body, a: float) -> void:
	_swaying(b, a, 3.0)
	var bronze := Models.fin(Color("#5fa38c"))
	var dark := Models.fin(Color("#3e7868"))
	_box(b, Vector3(0, 0.22, 0), Vector3(1.1, 0.3, 1.1), Color("#b9b2a4"))
	_box(b, Vector3(0, 0.42, 0), Vector3(0.9, 0.12, 0.9), Color("#9d9688"))
	# The tail curls round the plinth and its fin stands up at the side.
	b.pipe([Vector3(0, 1.0, 0), Vector3(0.18, 0.72, 0.28), Vector3(0.5, 0.6, 0.2), Vector3(0.72, 0.72, -0.05)], 0.19, bronze, 7)
	b.ball(Transform3D(Basis.IDENTITY, Vector3(0.18, 0.72, 0.28)), Vector3.ONE * 0.22, 7, bronze)
	b.ball(Transform3D(Basis.IDENTITY, Vector3(0.5, 0.6, 0.2)), Vector3.ONE * 0.19, 7, bronze)
	for lean: float in [-0.5, 0.4]:
		b.prism(Transform3D(Basis(Vector3.BACK, lean - 0.25), Vector3(0.74, 0.7, -0.05)), [[0.0, 0.0, 0.0], [0.0, 0.06, 0.05], [0.34, 0.17, 0.04], [0.56, 0.02, 0.02], [0.56, 0.0, 0.0]], dark)
	b.prism(Transform3D(Basis.IDENTITY, Vector3(0, 0.92, 0)), [[0.0, 0.24, 0.2], [0.24, 0.19, 0.15], [0.52, 0.27, 0.18], [0.68, 0.2, 0.14], [0.74, 0.07, 0.07], [0.84, 0.07, 0.07]], bronze, 0.35)
	var face := Transform3D(Basis(Vector3.UP, PI), Vector3(0, 1.68, 0))
	RiderModels._head(b, face, bronze)
	b.prism(Transform3D(Basis.IDENTITY, Vector3(0, 1.66, -0.07)), [[-0.28, 0.0, 0.0], [-0.28, 0.1, 0.05], [0.1, 0.16, 0.1], [0.34, 0.13, 0.14], [0.42, 0.06, 0.08], [0.42, 0.0, 0.0]], dark, 0.3)
	# The sword up, the shield out.
	b.pipe([Vector3(-0.26, 1.56, 0), Vector3(-0.52, 1.66, 0.1), Vector3(-0.56, 1.98, 0.14)], 0.068, bronze, 6)
	b.prism(Transform3D(Basis(Vector3.BACK, 0.12), Vector3(-0.56, 2.0, 0.14)), [[0.0, 0.0, 0.0], [0.0, 0.055, 0.02], [0.82, 0.045, 0.018], [1.0, 0.0, 0.0]], Models.fin(Color("#d5dde0")))
	_box(b, Vector3(-0.56, 2.04, 0.14), Vector3(0.28, 0.05, 0.07), BRASS)
	b.pipe([Vector3(0.26, 1.54, 0), Vector3(0.46, 1.36, 0.14), Vector3(0.42, 1.28, 0.34)], 0.068, bronze, 6)
	b.turned(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.42, 1.3, 0.38)), [[0.0, 0.0, 0.0], [0.0, 0.33, 0.33], [0.05, 0.3, 0.3], [0.1, 0.1, 0.1], [0.1, 0.0, 0.0]], 10, dark)
	# The belt, done up properly.
	b.prism(Transform3D(Basis(Vector3.BACK, 0.35), Vector3(0, 1.2, 0)), [[-0.05, 0.27, 0.22], [0.05, 0.27, 0.22]], Models.fin(Color("#e8742c")), 0.35)


## The wall unit, with everything left where it stood.
static func _wall_unit(b: Body, a: float) -> void:
	_swaying(b, a, 4.0)
	var open := 0.5 + 0.5 * cos(a)
	_box(b, Vector3(0, 1.15, -0.18), Vector3(1.9, 2.0, 0.08), WOOD_DARK)
	for x: float in [-0.93, -0.3, 0.33, 0.93]:
		_box(b, Vector3(x, 1.15, 0.0), Vector3(0.05, 2.0, 0.4), WOOD)
	for y: float in [0.17, 0.72, 1.5, 2.13]:
		_box(b, Vector3(0, y, 0), Vector3(1.9, 0.05, 0.42), WOOD)
	# Cupboards below; one door opens and shuts.
	_box(b, Vector3(-0.62, 0.44, 0.2), Vector3(0.58, 0.5, 0.03), WOOD)
	_box(b, Vector3(0.63, 0.44, 0.2), Vector3(0.58, 0.5, 0.03), WOOD)
	b.block(Transform3D(Basis(Vector3.UP, -1.9 * open), Vector3(-0.28, 0.44, 0.21)), Vector3(0.3, 0, 0), Vector3(0.58, 0.5, 0.03), Models.fin(WOOD.lightened(0.12)))
	# The television, on.
	_box(b, Vector3(0.015, 1.04, 0.05), Vector3(0.56, 0.5, 0.36), INK)
	_lit(b, Vector3(0.015, 1.07, 0.24), Vector3(0.46, 0.36, 0.02), Color("#9fd8ff"))
	# Crystal to the left, books to the right, a fern and a bowl on top.
	for q: Array in [[-0.78, 0.13], [-0.6, 0.2], [-0.43, 0.15]]:
		for y: float in [0.75, 1.53]:
			b.turned(Transform3D(Basis.IDENTITY, Vector3(q[0], y, 0.04)), [[0.0, 0.0, 0.0], [0.0, 0.05, 0.05], [0.07, 0.02, 0.02], [float(q[1]) + 0.08, 0.08, 0.08], [float(q[1]) + 0.08, 0.0, 0.0]], 6, Models.fin(Color("#cfe9f2")))
	for i in 6:
		var h := 0.3 + 0.05 * ((i * 5) % 4)
		_box(b, Vector3(0.43 + 0.085 * i, 0.75 + h * 0.5, 0.03), Vector3(0.075, h, 0.24), [RED, Color("#2f6fd0"), Color("#f0b94d"), Color("#3f8f7b")][i % 4])
		_box(b, Vector3(0.43 + 0.085 * i, 1.53 + h * 0.5, 0.03), Vector3(0.075, h, 0.24), [Color("#3f8f7b"), Color("#f0b94d"), RED, IVORY][i % 4])
	b.turned(Transform3D(Basis.IDENTITY, Vector3(0.55, 2.16, 0)), [[0.0, 0.0, 0.0], [0.0, 0.1, 0.1], [0.2, 0.15, 0.15], [0.2, 0.0, 0.0]], 7, Models.fin(Color("#c0653a")))
	for j in 7:
		var turn := TAU * j / 7.0
		var out := Vector3(cos(turn), 0, sin(turn) * 0.7)
		var root := Vector3(0.55, 2.36, 0)
		b.pipe([root, root + out * 0.24 + Vector3(0, 0.22, 0), root + out * (0.46 + 0.05 * sin(a + j)) + Vector3(0, 0.06 + 0.05 * cos(a + j), 0)], 0.045, Models.fin(Color("#3f9a4c")), 4)
	_strap(b, 0.0, 0.98, 2.18)
