extends RefCounted
## The filmed people with a part to play (F 2026-12-23): police officers, a taxi driver, and the crowd
## outside the bars at night. Built from rider_models.gd's limbs in the low-poly style F picked, so they
## stand beside the game's walkers. film_cast.gd puts them in front of a reel's camera; the game itself
## does not use them.
##
## One mesh is one person making one gesture: four key poses a quarter of a cycle apart, run by
## `material(beat)` (actor.gdshader `gait`), begun at a moment of its own (`phase`), so that a group
## never moves in step. CAST says who wears and does what, BEATS how fast.
## Everybody faces -z with the ground at y 0; index 0 is the right hand or foot (+x), 1 the left.

const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const Body := RiderModels.Body

## Radians a second of a gesture that BEATS doesn't name: one every 1.7 s.
const BEAT := 3.7
## The lively ones: a wag of the finger takes 0.75 s, so a reel's 1.5 s shows two.
const BEATS := {"scold": 8.4, "plead": 6.0, "tell": 4.8, "laugh": 5.4, "hail": 7.0, "dance": 6.3,
		"cheer": TAU, "jump": TAU * 1.5, "sparkle": TAU, "toast": TAU * 0.5, "embrace": TAU * 0.5}

const NAVY := Color("#1f2a44")
const NAVY_DARK := Color("#161d30")
const HIVIS := Color("#d8ec2f")
const BAND := Color("#c9d2d8")
const CAP_WHITE := Color("#eef0ee")
const BOOT := Color("#141416")
const BLACK := Color("#1b1c20")
const JEANS := Color("#36486b")
const PALE := Color("#e3b48f")
const TAN := Color("#b97f58")
const DARK_SKIN := Color("#7a4d35")
const FAIR := Color("#b98a4e")
const RED_HAIR := Color("#8a4425")
const GREY_HAIR := Color("#8d8b88")
const GLASS := Color("#4f6b33")
const SCREEN := Color("#bcd6f2")

## Who can be cast. top: [style, colour] with style jacket, coat, hoodie or tee; legs: trousers'
## colour; skirt: a colour (then `legs` are the tights); hat: [kind, colour]; act: a gesture of `_act()`.
const CAST := {
	# The two who stopped the taxi: a traffic officer in a vest and a white cap, and the one who writes.
	"officer_scold": {"act": "scold", "top": ["jacket", NAVY], "legs": NAVY_DARK, "shoes": BOOT, "vest": true, "belt": true, "hat": ["peaked", CAP_WHITE], "size": 1.04},
	"officer_notes": {"act": "notes", "top": ["jacket", NAVY], "legs": NAVY_DARK, "shoes": BOOT, "vest": true, "belt": true, "hat": ["cap", NAVY_DARK], "hair": "pony", "hair_colour": FAIR, "skin": PALE, "size": 0.97},
	"officer_guard": {"act": "guard", "top": ["jacket", NAVY], "legs": NAVY_DARK, "shoes": BOOT, "bands": true, "belt": true, "hat": ["cap", NAVY_DARK], "size": 1.02, "fat": 1.12},
	"taxi_driver": {"act": "plead", "top": ["jacket", Color("#7a4a2c")], "shirt": Color("#d9d2c0"), "legs": JEANS, "shoes": Color("#3a2a20"), "hat": ["flat", Color("#6d6a62")], "hair_colour": GREY_HAIR, "moustache": Color("#5c5a57"), "size": 0.98, "fat": 1.38},
	"passenger": {"act": "watch", "top": ["coat", Color("#b7a988")], "legs": BLACK, "shoes": BLACK, "hair": "long", "scarf": Color("#8a3b3f"), "case": Color("#3f7f86"), "size": 0.95},
	# The night crowd.
	"umbrella_man": {"act": "umbrella", "top": ["coat", Color("#3a3f49")], "legs": BLACK, "shoes": BLACK, "umbrella": Color("#232a3a"), "size": 1.05},
	"umbrella_woman": {"act": "close", "top": ["coat", Color("#b08a5e")], "legs": BLACK, "shoes": BLACK, "hair": "long", "skin": PALE, "size": 0.95},
	"beer_teller": {"act": "tell", "top": ["jacket", Color("#4f6f95")], "shirt": Color("#e6e1d6"), "legs": BLACK, "shoes": RiderModels.WHITE, "bottle": 1, "size": 1.03},
	"beer_laugher": {"act": "laugh", "top": ["hoodie", Color("#7c8a6a")], "legs": Color("#6d6557"), "shoes": RiderModels.WHITE, "bottle": 0, "hat": ["beanie", Color("#b5843a")], "skin": TAN, "size": 0.99, "fat": 1.15},
	"beer_skirt": {"act": "sip", "top": ["jacket", BLACK], "shirt": Color("#c9b7b0"), "legs": Color("#2a2529"), "skirt": Color("#7d3546"), "shoes": BOOT, "bottle": 0, "hair": "bob", "hair_colour": RED_HAIR, "skin": PALE, "size": 0.94},
	"smoker": {"act": "smoke", "top": ["jacket", Color("#5a3f52")], "scarf": Color("#c9b7a0"), "legs": Color("#3d4148"), "shoes": RiderModels.WHITE, "cigarette": true, "hair": "bun", "size": 0.96},
	"texter": {"act": "text", "top": ["jacket", Color("#a8793a")], "shirt": Color("#e6e1d6"), "legs": JEANS, "shoes": RiderModels.WHITE, "phone": true, "skin": DARK_SKIN, "hair_colour": BLACK, "size": 1.0},
	"filmer": {"act": "film", "top": ["hoodie", Color("#8f959c")], "legs": BLACK, "shoes": Color("#b4483a"), "phone": true, "hat": ["cap", Color("#30466b")], "size": 1.0},
	"hailer": {"act": "hail", "top": ["jacket", Color("#2f5d5a")], "shirt": Color("#e6e1d6"), "legs": Color("#6d6557"), "shoes": Color("#3a2a20"), "hair_colour": FAIR, "skin": PALE, "size": 1.05},
	"dancer": {"act": "dance", "top": ["tee", Color("#c7a04a")], "legs": Color("#2a2529"), "skirt": Color("#2b3350"), "shoes": RiderModels.WHITE, "hair": "pony", "size": 0.95},
	# New Year's Eve on the square (film_party.gd): the party of the fireworks reel.
	"cheerer": {"act": "cheer", "top": ["coat", Color("#a83232")], "scarf": Color("#efe6d2"), "legs": BLACK, "shoes": BOOT, "hat": ["beanie", Color("#efe6d2")], "skin": PALE, "size": 1.0},
	"jumper": {"act": "jump", "top": ["jacket", Color("#2f6f8f")], "shirt": Color("#e6e1d6"), "legs": JEANS, "shoes": RiderModels.WHITE, "hat": ["party", Color("#e0b23c")], "size": 1.02},
	"sparkler": {"act": "sparkle", "top": ["coat", Color("#c9a26a")], "scarf": Color("#8a3b3f"), "legs": BLACK, "shoes": BLACK, "hair": "long", "skin": PALE, "stick": true, "size": 0.95},
	"toaster": {"act": "toast", "top": ["coat", Color("#2d3a55")], "scarf": Color("#c9b7a0"), "legs": BLACK, "shoes": BOOT, "flute": true, "size": 1.04},
	"embracer": {"act": "embrace", "top": ["coat", Color("#4d6a56")], "legs": BLACK, "shoes": BOOT, "hat": ["beanie", Color("#8a3b3f")], "size": 1.0},
	"waiter": {"act": "pockets", "top": ["coat", Color("#40566f")], "legs": Color("#2d2f35"), "shoes": BOOT, "hat": ["beanie", Color("#8a3b3f")], "size": 1.02, "fat": 1.1},
}

## From the hand that holds a sparkler to its burning end.
const STICK := Vector3(0.05, 0.30, -0.07)

static var _materials := {}


## Where the burning end is, on the figure, at `at` radians into the gesture: the shader's own curve.
static func spark_at(who: String, change: Dictionary, phase: float, at: float) -> Vector3:
	var act: String = change.get("act", CAST[who]["act"])
	var w := [0.25 + 0.25 * cos(2.0 * at) + 0.5 * cos(at), 0.25 - 0.25 * cos(2.0 * at) + 0.5 * sin(at),
			0.25 + 0.25 * cos(2.0 * at) - 0.5 * cos(at), 0.25 - 0.25 * cos(2.0 * at) - 0.5 * sin(at)]
	var hand := Vector3.ZERO
	for k in 4:
		hand += (_act(act, k + 4.0 * phase)["hands"][0] as Vector3) * float(w[k])
	return (hand + STICK) * float(change.get("size", CAST[who]["size"]))


## The moving material of a gesture at `beat` radians a second (`beat_of()`).
static func material(beat := BEAT) -> ShaderMaterial:
	if not _materials.has(beat):
		var m := Models.material().duplicate() as ShaderMaterial
		m.set_shader_parameter("gait", beat)
		_materials[beat] = m
	return _materials[beat]


static func beat_of(who: String, change := {}) -> float:
	return BEATS.get(change.get("act", CAST[who]["act"]), BEAT)


## `change`: what this one wears or does otherwise than CAST says, with colours as "#rrggbb"
## (film_cast.json). `phase`: how far into the gesture they begin, 0 to 1.
static func mesh(who: String, change := {}, phase := 0.0) -> ArrayMesh:
	var w: Dictionary = (CAST[who] as Dictionary).duplicate()
	for key: String in change:
		w[key] = _colours(change[key])
	return RiderModels.mesh("cast_%s_%d_%.3f" % [who, hash(change), phase], func() -> Array:
		return RiderModels.keys(func(b: Body, k: int) -> void: _figure(b, w, k + 4.0 * phase)))


static func _colours(v: Variant) -> Variant:
	if v is Array:
		return (v as Array).map(_colours)
	return Color(v) if v is String and (v as String).begins_with("#") else v


## The gesture `act` at `k` quarters of its cycle: hips, lean and turn of the trunk (degrees), feet, hands, the
## ways the elbows point, the head's yaw (left) and nod (down), degrees.
static func _act(act: String, k: float) -> Dictionary:
	var a := TAU * k / 4.0
	var c := cos(a)
	var s := sin(a)
	var down := Vector3(0.25, -0.8, 0.5)
	var p := {"hips": Vector3(0.012 * s, 0.965, 0), "lean": 0.0, "turn": 2.0 * s, "yaw": 0.0, "nod": 0.0,
			"feet": [Vector3(0.13, 0.105, 0.02), Vector3(-0.13, 0.105, -0.03)],
			"hands": [Vector3(0.3, 0.9, -0.06), Vector3(-0.3, 0.9, -0.06)], "elbows": [down, down], "knees": Vector3(0, 0, -1)}
	var hip_hand := Vector3(0.235, 1.03, -0.05)
	var out := Vector3(0.7, -0.5, 0.5)
	match act:
		"scold":  # leaning in, the finger going up and down under the driver's nose, a fist on the hip
			p.merge({"lean": -9.0 - 3.0 * c, "nod": 6.0, "hands": [Vector3(0.12, 1.37 + 0.17 * c, -0.49 + 0.05 * c), hip_hand * Vector3(-1, 1, 1)],
					"elbows": [Vector3(0.7, -0.8, 0.1), out], "feet": [Vector3(0.15, 0.105, 0.14), Vector3(-0.15, 0.105, -0.16)]}, true)
		"notes":  # writing it all down, a look up at the driver once a cycle
			p.merge({"nod": 24.0 - 14.0 * maxf(c, 0.0), "hands": [Vector3(0.06 + 0.02 * s, 1.21, -0.31 + 0.015 * c), Vector3(-0.07, 1.16, -0.33)],
					"elbows": [Vector3(0.8, -0.8, 0.2), Vector3(0.8, -0.8, 0.2)]}, true)
		"guard":  # thumbs in the belt, rocking on the heels
			p.merge({"hips": Vector3(0.0, 0.965, 0.018 * c), "lean": 3.0, "yaw": 16.0 * s, "hands": [Vector3(0.17, 0.94, -0.2), Vector3(-0.17, 0.94, -0.2)],
					"elbows": [out, out], "feet": [Vector3(0.19, 0.105, 0), Vector3(-0.19, 0.105, 0)]}, true)
		"plead":  # both palms out, up and down, shaking his head
			p.merge({"lean": -2.0 + 3.0 * c, "yaw": 13.0 * s, "hands": [Vector3(0.45, 1.22 + 0.15 * c, -0.29), Vector3(-0.45, 1.22 + 0.15 * c, -0.29)],
					"elbows": [Vector3(0.45, -0.9, 0.3), Vector3(0.45, -0.9, 0.3)]}, true)
		"watch":  # the arms folded, a foot tapping
			p.merge({"lean": 2.0, "yaw": 10.0 * s, "hands": [Vector3(-0.1, 1.23, -0.23), Vector3(0.1, 1.17, -0.21)],
					"elbows": [Vector3(0.9, -0.7, -0.1), Vector3(0.9, -0.7, -0.1)]}, true)
		"umbrella":
			p.merge({"yaw": -14.0 + 6.0 * s, "nod": 5.0, "hands": [Vector3(0.12, 1.24 + 0.01 * c, -0.24), Vector3(-0.2, 1.05, -0.24)],
					"elbows": [Vector3(0.6, -0.9, 0.1), down]}, true)
		"close":  # her hands on his chest, looking up
			p.merge({"lean": -5.0, "nod": -12.0, "yaw": 5.0 * s, "hands": [Vector3(0.12, 1.3, -0.33), Vector3(-0.13, 1.3, -0.33)]}, true)
		"tell":  # a story that needs both arms
			p.merge({"lean": -3.0 * c, "turn": 12.0 * s, "yaw": 10.0 * c, "hands": [Vector3(0.44 + 0.08 * c, 1.36 + 0.16 * s, -0.3), Vector3(-0.3, 1.18 + 0.05 * c, -0.28)],
					"elbows": [Vector3(0.6, -0.9, 0.2), down]}, true)
		"laugh":  # bent double, a hand on the stomach
			p.merge({"lean": -13.0 - 11.0 * c, "nod": 10.0 * c, "hands": [Vector3(0.26, 1.12, -0.3), Vector3(-0.02, 1.08, -0.2 - 0.05 * c)],
					"elbows": [down, Vector3(0.9, -0.5, 0.2)]}, true)
		"sip":
			p.merge({"nod": -10.0 * maxf(c, 0.0), "hips": Vector3(0.03, 0.965, 0), "hands": [Vector3(0.1, 1.3 + 0.14 * c, -0.27 + 0.03 * c), Vector3(-0.17, 1.12, -0.2)],
					"elbows": [Vector3(0.8, -0.8, 0.1), Vector3(0.9, -0.5, 0.1)]}, true)
		"smoke":  # her weight on one leg, the other arm across
			p.merge({"hips": Vector3(0.05, 0.96, 0.0), "lean": 3.0, "yaw": 20.0 + 6.0 * s, "feet": [Vector3(0.1, 0.105, 0.02), Vector3(-0.17, 0.105, -0.16)],
					"hands": [Vector3(0.12 + 0.12 * (1.0 - c) * 0.5, 1.5 - 0.3 * (1.0 - c) * 0.5, -0.22), Vector3(0.06, 1.1, -0.19)],
					"elbows": [Vector3(0.6, -1.0, 0.0), Vector3(0.9, -0.5, 0.0)]}, true)
		"text":
			p.merge({"nod": 27.0, "hands": [Vector3(0.05, 1.2 + 0.006 * c, -0.31), Vector3(-0.05, 1.19, -0.31)]}, true)
		"film":  # the phone held up at the car, following it
			p.merge({"turn": 7.0 * s, "nod": -2.0, "hands": [Vector3(0.09, 1.56, -0.38), Vector3(-0.09, 1.55, -0.38)],
					"elbows": [Vector3(0.6, -0.9, -0.1), Vector3(0.6, -0.9, -0.1)]}, true)
		"hail":  # on his toes at the kerb, the arm waving over his head
			p.merge({"lean": -5.0, "hips": Vector3(0, 0.985, -0.02), "hands": [Vector3(0.36 + 0.13 * s, 1.88 + 0.03 * c, -0.14), Vector3(-0.3, 0.92, 0.02)],
					"elbows": [Vector3(1.0, 0.1, -0.1), down]}, true)
		"dance":
			p.merge({"hips": Vector3(0.05 * s, 0.935 + 0.02 * cos(2.0 * a), 0), "turn": 14.0 * s, "yaw": -10.0 * s, "hands": [Vector3(0.36, 1.66 + 0.13 * s, -0.18), Vector3(-0.36, 1.66 - 0.13 * s, -0.18)],
					"elbows": [Vector3(1.0, -0.4, 0.0), Vector3(1.0, -0.4, 0.0)], "feet": [Vector3(0.16, 0.105 + 0.05 * maxf(s, 0.0), 0), Vector3(-0.16, 0.105 + 0.05 * maxf(-s, 0.0), 0)]}, true)
		"cheer":  # both arms up, bouncing on the toes, looking at the sky
			p.merge({"hips": Vector3(0.02 * s, 0.955 + 0.03 * c, 0), "lean": 5.0, "nod": -20.0, "yaw": 6.0 * s, "hands": [Vector3(0.40 + 0.05 * s, 1.80 + 0.07 * c, -0.10), Vector3(-0.40 + 0.05 * s, 1.80 + 0.07 * c, -0.10)],
					"elbows": [Vector3(1.0, -0.1, -0.1), Vector3(1.0, -0.1, -0.1)]}, true)
		"jump":  # off the ground for half of it, fists in the air
			var up := maxf(c, 0.0) * 0.30
			p.merge({"hips": Vector3(0, 0.93 + up + 0.05 * c, 0), "lean": 4.0, "nod": -16.0, "hands": [Vector3(0.36, 1.62 + up + 0.22 * c, -0.12), Vector3(-0.36, 1.62 + up + 0.22 * c, -0.12)],
					"elbows": [Vector3(1.0, -0.2, 0.0), Vector3(1.0, -0.2, 0.0)], "feet": [Vector3(0.15, 0.105 + up, 0.03 + 0.4 * up), Vector3(-0.15, 0.105 + up, -0.02 + 0.6 * up)]}, true)
		"sparkle":  # a sparkler drawing circles over her head
			p.merge({"hips": Vector3(0.03 * s, 0.955 + 0.015 * c, 0), "turn": 8.0 * s, "nod": -8.0, "hands": [Vector3(0.36 + 0.17 * s, 1.68 + 0.15 * c, -0.26), Vector3(-0.38, 1.18 + 0.05 * s, -0.16)],
					"elbows": [Vector3(1.0, -0.5, 0.0), down]}, true)
		"toast":  # the glass up to the sky, and down again
			p.merge({"lean": 3.0, "nod": -10.0 - 6.0 * c, "hands": [Vector3(0.28, 1.58 + 0.16 * c, -0.32), Vector3(-0.26, 1.08, -0.14)],
					"elbows": [Vector3(0.8, -0.8, 0.0), Vector3(0.9, -0.4, 0.4)]}, true)
		"embrace":  # arms round whoever stands in front, swaying together
			p.merge({"hips": Vector3(0.03 * s, 0.965, -0.02), "lean": -4.0, "yaw": 14.0, "nod": 4.0, "hands": [Vector3(0.13, 1.30, -0.42), Vector3(-0.13, 1.16, -0.42)],
					"elbows": [Vector3(1.0, -0.3, 0.0), Vector3(1.0, -0.3, 0.0)]}, true)
		"pockets":  # hands in the pockets, shoulders up, stepping from foot to foot
			p.merge({"hips": Vector3(0.035 * s, 0.965, 0), "yaw": 15.0 * c, "hands": [Vector3(0.15, 0.97, 0.0), Vector3(-0.15, 0.97, 0.0)],
					"elbows": [Vector3(0.9, -0.3, 0.6), Vector3(0.9, -0.3, 0.6)]}, true)
	return p


static func _figure(b: Body, w: Dictionary, k: float) -> void:
	b.root = Transform3D(Basis.from_scale(Vector3.ONE * float(w.get("size", 1.0))), Vector3.ZERO)
	var p := _act(w["act"], k)
	var skin := Models.fin(w.get("skin", RiderModels.SKIN))
	var style: String = w["top"][0]
	var cloth := Models.fin(w["top"][1])
	var fat: float = w.get("fat", 1.0)
	var legs := Models.fin(w["legs"])
	var hips: Vector3 = p["hips"]
	var slim := 0.88 if w.has("skirt") else 1.12
	var pelvis := Transform3D(Basis.IDENTITY, hips)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var foot: Vector3 = p["feet"][i]
		var hip := pelvis * Vector3(side * 0.09, -0.02, 0)
		var knee := RiderModels._joint(hip, foot, RiderModels.THIGH, RiderModels.SHIN, (p["knees"] as Vector3) + Vector3(side * 0.14, 0, 0))
		RiderModels._leg(b, hip, knee, foot, legs, legs, slim)
		RiderModels._shoe(b, foot, 0.0, Models.fin(w["shoes"]))
	b.prism(pelvis, [[-0.1, 0.0, 0.0], [-0.1, 0.156 * sqrt(fat), 0.115 * fat], [0.04, 0.166 * sqrt(fat), 0.122 * fat]], legs)
	if w.has("skirt"):
		b.prism(pelvis, [[-0.33, 0.0, 0.0], [-0.33, 0.22, 0.17], [0.06, 0.17, 0.125]], Models.fin(w["skirt"]), 0.3)
	var chest := Transform3D(Basis(Vector3.UP, deg_to_rad(p["turn"])) * Basis(Vector3.RIGHT, deg_to_rad(p["lean"])), hips)
	_top(b, chest, hips, style, cloth, fat, w)
	var hands: Array = p["hands"]
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var sh := chest * Vector3(side * 0.215, 0.405, 0.0)
		var bend: Vector3 = p["elbows"][i]
		var el := RiderModels._joint(sh, hands[i], RiderModels.UPPER, RiderModels.FORE, Vector3(side * bend.x, bend.y, bend.z))
		var bare := style == "tee"
		_arm(b, sh, el, hands[i], cloth, skin, bare)
		if w.get("vest", false) or w.get("bands", false):
			var l := el.distance_to(hands[i])
			b.prism(Body.along(el, hands[i]), [[l * 0.45, 0.056, 0.06], [l * 0.45 + 0.05, 0.055, 0.058]], _shine(BAND))
	var neck := Transform3D(Basis(Vector3.UP, deg_to_rad(float(p["turn"]) + float(p["yaw"]))) * Basis(Vector3.RIGHT, deg_to_rad(-float(p["nod"]))), chest * Vector3(0, 0.52, 0.0))
	RiderModels._head(b, neck, skin)
	_headwear(b, neck, w)
	_props(b, chest, hands, w)


## An arm for a folded or propped pose: a rounded shoulder and an elbow cut in two, where
## rider_models.gd's single mitred ring ends in a point. `bare`: a short sleeve over skin.
static func _arm(b: Body, sh: Vector3, el: Vector3, wr: Vector3, cloth: Array, skin: Array, bare: bool) -> void:
	var fat := RiderModels.BOLD * (0.8 if bare else 1.0)
	var d1 := (el - sh).normalized()
	var d2 := (wr - el).normalized()
	var half := (d1 + d2).normalized()
	var cut := 0.05 * clampf(d1.angle_to(d2), 0.2, 1.0)
	var at := [sh - d1 * 0.05, sh + d1 * 0.02, el - d1 * cut, el + d2 * cut, wr]
	var ways := [d1, d1, (d1 + half).normalized(), (half + d2).normalized(), d2]
	var sizes := [0.036, 0.056, 0.053, 0.052, 0.042]
	# Off one fixed axis: Body.along() may turn its corners between two key poses, and the arm in
	# between would be as thin as a ribbon.
	var x := d1.cross(Vector3.BACK).normalized()
	var frame := Basis(x, d1, x.cross(d1))
	var rows: Array = []
	for i in at.size():
		if i > 0:
			frame = Basis(Quaternion(ways[i - 1], ways[i])) * frame
		var row: Array[Vector3] = []
		for q: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]:
			row.append((at[i] as Vector3) + (frame.x * q.x + frame.z * q.y * 1.07) * float(sizes[i]) * fat)
		rows.append(row)
	var f := skin if bare else cloth
	var up: Array[Vector3] = [Vector3.UP, Vector3.UP, Vector3.UP]
	var id := Transform3D.IDENTITY
	b._tri(id, [rows[0][1], rows[0][0], rows[0][3]], up, f, true)
	b._tri(id, [rows[0][1], rows[0][3], rows[0][2]], up, f, true)
	for i in at.size() - 1:
		for k in 4:
			var n := (k + 1) % 4
			b._tri(id, [rows[i][k], rows[i][n], rows[i + 1][k]], up, f, true)
			b._tri(id, [rows[i][n], rows[i + 1][n], rows[i + 1][k]], up, f, true)
	if bare:
		b.prism(Body.along(sh, el), [[-0.05, 0.0, 0.0], [-0.05, 0.042, 0.045], [0.02, 0.064, 0.068], [0.16, 0.062, 0.066]], cloth)
	var l := el.distance_to(wr)
	b.prism(Body.along(el, wr), [[l - 0.02, 0.036, 0.048], [l + 0.09, 0.034, 0.044], [l + 0.09, 0.0, 0.0]], skin)


## The part of a colour that shines at night: a reflective band, a phone's light on a palm.
static func _shine(c: Color, k := 0.42) -> Array:
	return Models.fin(Color(c.r * k, c.g * k, c.b * k), Models.LIT_SIGN)


static func _top(b: Body, chest: Transform3D, hips: Vector3, style: String, cloth: Array, fat: float, w: Dictionary) -> void:
	var rings := RiderModels._trunk(0.52, 1.08 * fat, -0.08)
	for r: Array in rings.slice(0, 3):
		r[1] = float(r[1]) * sqrt(fat)
	b.prism(chest, rings, cloth, 0.3)
	if w.has("shirt"):
		# The jacket hangs open over it.
		b.prism(chest * Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.012)), [[-0.05, 0.075, 0.158 * fat], [0.21, 0.062, 0.139 * fat], [0.44, 0.055, 0.147 * fat], [0.5, 0.03, 0.1]], Models.fin(w["shirt"]))
	if style == "coat":
		b.prism(Transform3D(Basis.IDENTITY, hips), [[-0.42, 0.0, 0.0], [-0.42, 0.235, 0.185], [0.06, 0.212, 0.168]], cloth, 0.3)
		b.block(chest, Vector3(0, 0.02, 0), Vector3(0.41, 0.05, 0.3), Models.fin((w["top"][1] as Color).darkened(0.35)))
	if style == "hoodie":
		b.prism(chest * Transform3D(Basis(Vector3.RIGHT, 0.5), Vector3(0, 0.44, 0.09)), [[0.0, 0.0, 0.0], [0.0, 0.13, 0.05], [0.13, 0.12, 0.06], [0.13, 0.0, 0.0]], Models.fin((w["top"][1] as Color).darkened(0.15)), 0.3)
	if w.has("scarf"):
		b.prism(chest, [[0.45, 0.0, 0.0], [0.45, 0.15, 0.13], [0.56, 0.11, 0.105], [0.56, 0.0, 0.0]], Models.fin(w["scarf"]), 0.3)
		b.block(chest, Vector3(0.07, 0.34, -0.15), Vector3(0.08, 0.26, 0.03), Models.fin(w["scarf"]))
	if w.get("vest", false):
		# Over the jacket, its two bands shining.
		var over := func(y: float) -> Array:
			var t := clampf(y / 0.44, 0.0, 1.0)
			return [y, lerpf(0.215 * sqrt(fat), 0.236, t), lerpf(0.168, 0.158, t) * fat]
		b.prism(chest, [over.call(-0.03), over.call(0.2), over.call(0.44), [0.5, 0.13, 0.1]], _shine(HIVIS, 0.78), 0.3)
		for y: float in [0.06, 0.24]:
			var r1: Array = over.call(y)
			var r2: Array = over.call(y + 0.06)
			b.prism(chest, [[r1[0], r1[1] + 0.008, r1[2] + 0.008], [r2[0], r2[1] + 0.008, r2[2] + 0.008]], _shine(BAND, 0.55), 0.3)
	elif w.get("bands", false):
		b.prism(chest, [[0.25, 0.21, 0.152 * fat], [0.31, 0.22, 0.156 * fat]], _shine(BAND, 0.55), 0.3)
	if w.get("belt", false):
		b.prism(chest, [[-0.09, 0.225 * sqrt(fat), 0.172 * fat], [-0.03, 0.225 * sqrt(fat), 0.172 * fat]], Models.fin(BOOT), 0.3)
		b.block(chest, Vector3(0.235, -0.12, 0.02), Vector3(0.06, 0.17, 0.11), Models.fin(BOOT))
		b.block(chest, Vector3(-0.23, -0.09, 0.03), Vector3(0.05, 0.1, 0.08), Models.fin(BOOT))
		# The radio on the shoulder and its aerial.
		b.block(chest, Vector3(-0.13, 0.36, -0.17), Vector3(0.055, 0.1, 0.045), Models.fin(BOOT))
		b.block(chest, Vector3(-0.115, 0.46, -0.165), Vector3(0.014, 0.12, 0.014), Models.fin(BOOT))


static func _headwear(b: Body, neck: Transform3D, w: Dictionary) -> void:
	var top := RiderModels.skull(neck)
	var hair := Models.fin(w.get("hair_colour", RiderModels.BROWN))
	var cut: String = w.get("hair", "short")
	RiderModels._hair(b, top, hair)
	# Down to the nape and in front of the ears, so the block on top is no fur hat.
	b.prism(top, [[0.1, 0.0, 0.0, 0.032], [0.1, 0.066, 0.062, 0.032], [0.15, 0.088, 0.08, 0.026], [0.21, 0.09, 0.084, 0.022]], hair, 0.3)
	match cut:
		"long":
			b.prism(top * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, -0.05, 0.08)), [[0.0, 0.0, 0.0], [0.0, 0.085, 0.035], [0.31, 0.104, 0.062]], hair)
		"bob":
			b.prism(top * Transform3D(Basis(Vector3.RIGHT, 0.06), Vector3(0, 0.085, 0.035)), [[0.0, 0.0, 0.0], [0.0, 0.115, 0.085], [0.13, 0.108, 0.09]], hair, 0.3)
		"bun":
			b.ball(top * Transform3D(Basis.IDENTITY, Vector3(0, 0.31, 0.06)), Vector3.ONE * 0.055, 6, hair)
		"pony":
			# Hanging: a tail that sticks out behind looks like a second peak under a cap.
			b.prism(top * Transform3D(Basis(Vector3.RIGHT, -0.2), Vector3(0, 0.0, 0.135)), [[-0.04, 0.0, 0.0], [-0.04, 0.02, 0.02], [0.06, 0.046, 0.04], [0.2, 0.03, 0.028], [0.2, 0.0, 0.0]], hair)
	if w.has("moustache"):
		b.block(top, Vector3(0, 0.137, -0.092), Vector3(0.095, 0.022, 0.03), Models.fin(w["moustache"]))
	if not w.has("hat"):
		return
	var f := Models.fin(w["hat"][1])
	match w["hat"][0]:
		"cap":
			RiderModels._cap(b, top, f)
		"beanie":
			RiderModels._beanie(b, top, f)
		"flat":  # low, wider in front, a short peak
			b.prism(top * Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3(0, 0.235, -0.012)), [[-0.02, 0.0, 0.0], [-0.02, 0.108, 0.126], [0.035, 0.118, 0.14, -0.012], [0.065, 0.08, 0.1], [0.065, 0.0, 0.0]], f, 0.3)
			b.block(top * Transform3D(Basis(Vector3.RIGHT, -0.25), Vector3(0, 0.222, -0.145)), Vector3.ZERO, Vector3(0.16, 0.018, 0.07), f)
		"party":  # a paper cone with a ball on top
			b.turned(top * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0.235, 0.0)), [[0.0, 0.0, 0.0], [0.0, 0.088, 0.088], [0.26, 0.006, 0.006], [0.26, 0.0, 0.0]], 8, f)
			b.ball(top * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0.235, 0.0)) * Transform3D(Basis.IDENTITY, Vector3(0, 0.27, 0)), Vector3.ONE * 0.034, 6, Models.fin(Color("#d84a6a")))
		"peaked":  # the white plate of a traffic officer's cap over a dark band and a black peak
			var at := top * Transform3D(Basis(Vector3.RIGHT, 0.07), Vector3(0, 0.225, 0.004))
			b.prism(at, [[-0.02, 0.0, 0.0], [-0.02, 0.105, 0.121], [0.03, 0.107, 0.123]], Models.fin(NAVY_DARK), 0.35)
			b.prism(at, [[0.03, 0.107, 0.123], [0.075, 0.148, 0.165, -0.006], [0.1, 0.12, 0.14, -0.004], [0.1, 0.0, 0.0]], f, 0.35)
			b.block(at * Transform3D(Basis(Vector3.RIGHT, -0.35), Vector3(0, -0.015, -0.145)), Vector3.ZERO, Vector3(0.16, 0.018, 0.08), Models.fin(BOOT))
			b.block(at, Vector3(0, 0.035, -0.135), Vector3(0.035, 0.035, 0.02), Models.fin(Color("#c8a545")))


static func _props(b: Body, chest: Transform3D, hands: Array, w: Dictionary) -> void:
	var id := Transform3D.IDENTITY
	var r: Vector3 = hands[0]
	var l: Vector3 = hands[1]
	match w["act"]:
		"scold":
			b.block(id, r + Vector3(0.0, 0.09, -0.07), Vector3(0.05, 0.17, 0.05), Models.fin(w.get("skin", RiderModels.SKIN)))
		"notes":
			b.block(Transform3D(Basis(Vector3.RIGHT, 0.75), l + Vector3(0.07, 0.03, -0.03)), Vector3.ZERO, Vector3(0.17, 0.018, 0.22), Models.fin(BOOT))
			b.block(Transform3D(Basis(Vector3.RIGHT, 0.75), l + Vector3(0.07, 0.043, -0.024)), Vector3.ZERO, Vector3(0.15, 0.01, 0.2), _shine(Color("#f2efe6"), 0.4))
			b.block(Transform3D(Basis(Vector3.RIGHT, -0.4), r + Vector3(-0.01, 0.05, -0.02)), Vector3.ZERO, Vector3(0.014, 0.13, 0.014), Models.fin(BLACK))
	if w.has("bottle"):
		var at: Vector3 = hands[int(w["bottle"])] + Vector3(0, 0, -0.045)
		b.turned(Transform3D(Basis.IDENTITY, at), [[-0.1, 0.0, 0.0], [-0.1, 0.032, 0.032], [0.05, 0.032, 0.032], [0.09, 0.013, 0.013], [0.15, 0.013, 0.013], [0.15, 0.0, 0.0]], 6, Models.fin(GLASS))
	if w.get("phone", false):
		var up: bool = w["act"] == "film"
		var at := Transform3D(Basis(Vector3.RIGHT, 0.0 if up else 0.9), (r + l) * 0.5 + Vector3(0, 0.05, -0.05))
		var size := Vector3(0.17, 0.085, 0.014) if up else Vector3(0.08, 0.16, 0.014)
		b.block(at, Vector3.ZERO, size, Models.fin(BLACK))
		b.block(at, Vector3(0, 0, 0.01), size * Vector3(0.88, 0.88, 0.6), _shine(SCREEN, 0.75))
	if w.get("stick", false):  # the sparkler's wire; its fire is film_party.gd's
		b.tube(r, r + STICK, 0.006, Models.fin(Color("#8d8b88")))
	if w.get("flute", false):
		b.turned(Transform3D(Basis.IDENTITY, r + Vector3(0, 0.02, -0.03)), [[-0.05, 0.0, 0.0], [-0.05, 0.03, 0.03], [-0.045, 0.006, 0.006], [0.05, 0.006, 0.006], [0.07, 0.024, 0.024], [0.2, 0.03, 0.03], [0.2, 0.0, 0.0]], 8, _shine(Color("#f0d79a"), 0.6))
	if w.get("cigarette", false):
		b.block(id, r + Vector3(-0.03, 0.06, -0.06), Vector3(0.014, 0.014, 0.07), Models.fin(RiderModels.WHITE))
		b.block(id, r + Vector3(-0.03, 0.06, -0.1), Vector3(0.022, 0.022, 0.022), Models.fin(Color("#ff7a2a"), Models.LIT_SIGN))
	if w.has("case"):
		# A suitcase on wheels beside her, its handle up.
		var at := Vector3(0.45, 0, 0.1)
		b.block(id, at + Vector3(0, 0.36, 0), Vector3(0.24, 0.56, 0.38), Models.fin(w["case"]))
		for z: float in [-0.12, 0.12]:
			b.block(id, at + Vector3(0, 0.04, z), Vector3(0.2, 0.07, 0.06), Models.fin(BLACK))
			b.block(id, at + Vector3(0, 0.78, z), Vector3(0.018, 0.3, 0.018), Models.fin(RiderModels.STEEL))
		b.block(id, at + Vector3(0, 0.93, 0), Vector3(0.03, 0.03, 0.28), Models.fin(BLACK))
	if w.has("umbrella"):
		var f := Models.fin(w["umbrella"])
		var grip := r + Vector3(0, -0.06, -0.03)
		var tip := grip + Vector3(-0.1, 1.08, -0.06)
		b.tube(grip, tip, 0.012, Models.fin(BLACK))
		var at := Transform3D(Basis(Vector3.BACK, 0.09), tip)
		# The canopy, seen from above and from under.
		b.turned(at, [[-0.24, 0.68, 0.68], [-0.13, 0.5, 0.5], [-0.03, 0.22, 0.22], [0.0, 0.0, 0.0]], 8, f)
		b.turned(at, [[-0.01, 0.0, 0.0], [-0.04, 0.215, 0.215], [-0.14, 0.49, 0.49], [-0.24, 0.68, 0.68]], 8, Models.fin((w["umbrella"] as Color).darkened(0.3)))
