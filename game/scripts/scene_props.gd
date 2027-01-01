extends RefCounted
## The meshes of the place scenes (place_scenes.gd): the people's poses and each scene's own things. A scene
## draws two MultiMeshes, one of people and one of things; each mesh is a family of four shapes
## (models.gd `family`), so a bride, a photographer and a bunch of balloons are one draw call.
## The figures are the street's own simple ones: the detailed people are for reels only (F, 23 Dec).

const PixelFont := preload("res://scripts/pixel_font.gd")
const Models := preload("res://scripts/models.gd")

## What a person of a scene does (the family's shape). "walk" swings the legs.
const POSES := {"walk": 0, "stand": 0, "up": 1, "leap": 2, "down": 3}
const SKIT_POSES := {"walk": 0, "stand": 0, "up": 1, "point": 2, "sit": 3, "run": 8}
## Both arms up: a wave, a cheer, pointing at the sky.
const ARMS_UP := SKIT_ARMS_UP
const SKIT_ARMS_UP := {"upper_l": Vector3(8, 0, -155), "upper_r": Vector3(8, 0, 155)}
const SKIT_POINT := {"upper_r": Vector3(78, 0, 5), "fore_r": Vector3(-62, 0, 0)}

const WHITE := "#f8f8f4"
const SKIN := "#e2b48c"
const DARK := "#26282e"
const DUST := "#e2d6bd"
const STEEL := "#5b616b"
const YELLOW := "#f2c230"
## The photographer's jacket: apart from the wedding's guests and from the street's walkers.
const GREEN := "#3fae5a"
const IVORY := "#f6f3ea"

## Each scene's things: [name, boxes of centre, size, colour], four at most.
const SETS := {
	"wedding": ["bride", "photographer", "balloons", "balloon"],
	"wedding_photo": ["bride", "veil", "pigeon", "hat"],
	"piano": ["piano", "hoist", "sheet", "puff"],
	"brama": ["rope", "sweets"],
	"queue_club": ["post", "boar", "trolley", "phone"],
	"queue_day": ["board", "croissant", "tower", "kebab"],
	"skit_food": ["pizza", "kebab", "pierog", "bag"],
	"skit_market": ["block", "locker", "canopy", "melon"],
	"skit_set": ["block", "sofa", "camera", "scooter"],
}
const BALLOONS := [[Vector3(0, 3.7, 0), "#2fb5c4"], [Vector3(0.62, 3.3, 0.1), "#ff7fa8"], [Vector3(-0.56, 3.35, 0.28), "#ffd23f"],
		[Vector3(0.1, 3.15, -0.62), "#ff7fa8"], [Vector3(-0.15, 2.95, 0.66), "#2fb5c4"], [Vector3(0.45, 2.7, -0.3), "#ffd23f"]]

## The rope's length (m): over Podwale from one neighbour's hands to the other's.
const ROPE_WIDE := 6.4

static var _people: ArrayMesh
static var _skit_people: ArrayMesh
static var _sets := {}


static func people(skit := false) -> ArrayMesh:
	if skit:
		if _skit_people == null:
			_skit_people = Models.family([Models.person_shape(), Models.person_shape(SKIT_ARMS_UP),
					Models.person_shape(SKIT_POINT), Models.person_shape(Models.PERSON_SIT)])
		return _skit_people
	if _people == null:
		_people = Models.family([Models.person_shape(), Models.person_shape(ARMS_UP),
				Models.person_shape(Models.PERSON_LEAP), Models.person_shape(Models.PERSON_CATCH)])
	return _people


## The family mesh of SETS[`id`]. A family's shapes share their colours (models.gd `family`), so each thing has
## boxes of its own, and they shrink to a point in the other three.
static func things(id: String) -> ArrayMesh:
	if not _sets.has(id):
		var names: Array = SETS[id]
		var shapes: Array = []
		for one: String in names:
			var s := Models.Shape.new()
			for other: String in names:
				s.keep_if(one == other, Vector3(0, 0.5, 0))
				if other == "locker":
					_locker_sign(s)
				if other == "phone":
					# The screen shines on its owner's face at night.
					s.box(Vector3(0, 0, 0.02), Vector3(0.13, 0.22, 0.02), Models.fin(Color("#bfe6ff"), Models.LIT_SIGN), true)
				for row: Array in boxes(other):
					s.box(row[0], row[1], Models.fin(Color.WHITE, Models.PAINT) if row[2] == "" else Models.fin(Color(str(row[2]))), true)
			shapes.append(s)
		_sets[id] = Models.family(shapes)
	return _sets[id]


## The bunch of balloons by itself, for a car's roof (wedding.gd).
static func balloons() -> ArrayMesh:
	var s := Models.Shape.new()
	for row: Array in boxes("balloons"):
		s.box(row[0], row[1], Models.fin(Color(str(row[2]))), true)
	return s.mesh()


## A thing's boxes; a colour of "" takes the instance's paint. Everything faces -Z.
static func boxes(id: String) -> Array:
	match id:
		"block":
			return [[Vector3(0, 0.5, 0), Vector3.ONE, ""]]
		"pizza", "kebab", "pierog", "bag":
			return _food_boxes(id)
		"locker", "canopy", "melon":
			return _market_boxes(id)
		"post", "boar", "trolley", "phone", "board", "croissant", "tower":
			return _queue_boxes(id)
		"sofa", "camera", "scooter":
			return _set_boxes(id)
		"bride":
			return [
				[Vector3(0, 0.12, 0.06), Vector3(1.02, 0.24, 1.02), WHITE], [Vector3(0, 0.36, 0.05), Vector3(0.84, 0.24, 0.84), WHITE],
				[Vector3(0, 0.6, 0.03), Vector3(0.64, 0.24, 0.64), WHITE], [Vector3(0, 0.84, 0), Vector3(0.44, 0.24, 0.42), WHITE],
				[Vector3(0, 1.2, 0), Vector3(0.38, 0.5, 0.25), WHITE], [Vector3(0, 1.58, 0), Vector3(0.25, 0.26, 0.25), SKIN],
				[Vector3(0, 1.73, 0.02), Vector3(0.28, 0.1, 0.3), "#5a3a22"], [Vector3(0, 1.3, 0.21), Vector3(0.46, 0.9, 0.06), "#ffffff"],
				[Vector3(-0.23, 1.18, -0.12), Vector3(0.09, 0.1, 0.36), SKIN], [Vector3(0.23, 1.18, -0.12), Vector3(0.09, 0.1, 0.36), SKIN],
				[Vector3(0, 1.18, -0.36), Vector3(0.3, 0.24, 0.24), "#e8476a"],
				[Vector3(0, 0.07, 0.86), Vector3(0.8, 0.12, 0.8), "#ffffff"]]
		"photographer":
			return [
				[Vector3(-0.11, 0.43, -0.12), Vector3(0.17, 0.86, 0.22), "#3d4b5c"], [Vector3(0.11, 0.43, 0.12), Vector3(0.17, 0.86, 0.22), "#3d4b5c"],
				[Vector3(0, 1.15, 0), Vector3(0.46, 0.62, 0.28), GREEN], [Vector3(-0.25, 1.42, -0.2), Vector3(0.12, 0.13, 0.46), GREEN],
				[Vector3(0.25, 1.42, -0.2), Vector3(0.12, 0.13, 0.46), GREEN], [Vector3(0, 1.58, 0), Vector3(0.26, 0.26, 0.26), SKIN],
				[Vector3(0, 1.72, 0.02), Vector3(0.28, 0.08, 0.3), "#2a211b"], [Vector3(0, 1.56, -0.3), Vector3(0.26, 0.18, 0.2), "#121214"],
				[Vector3(0, 1.56, -0.46), Vector3(0.14, 0.14, 0.16), "#e8e4d8"], [Vector3(0.3, 0.86, 0.08), Vector3(0.16, 0.26, 0.34), "#c96b2c"]]
		"balloons":
			var list := [[Vector3(0, 1.95, 0), Vector3(0.03, 1.7, 0.03), WHITE]]
			for row: Array in BALLOONS:
				list.append([row[0], Vector3(0.5, 0.64, 0.5), row[1]])
				list.append([row[0], Vector3(0.64, 0.42, 0.42), row[1]])
				list.append([row[0], Vector3(0.42, 0.42, 0.64), row[1]])
			return list
		"balloon":
			return [[Vector3(0, 1.75, 0), Vector3(0.03, 1.2, 0.03), WHITE], [Vector3(0, 2.55, 0), Vector3(0.44, 0.58, 0.44), ""],
				[Vector3(0, 2.55, 0), Vector3(0.56, 0.38, 0.38), ""], [Vector3(0, 2.55, 0), Vector3(0.38, 0.38, 0.56), ""]]
		"veil":
			# The bride's veil in the wind, streaming out behind her head.
			return [[Vector3(0, 1.72, 0.45), Vector3(0.5, 0.05, 0.8), "#ffffff"], [Vector3(0.06, 1.84, 1.15), Vector3(0.6, 0.05, 0.75), "#ffffff"],
				[Vector3(-0.06, 1.74, 1.85), Vector3(0.7, 0.05, 0.75), "#ffffff"], [Vector3(0.05, 1.88, 2.5), Vector3(0.56, 0.05, 0.6), "#ffffff"]]
		"pigeon":
			# A Warsaw pigeon, half as big again as a real one to be seen in the picture.
			return [[Vector3(0, 0.16, 0), Vector3(0.24, 0.22, 0.44), "#7d8594"], [Vector3(0, 0.36, -0.2), Vector3(0.16, 0.2, 0.17), "#4f6f73"],
				[Vector3(0, 0.36, -0.32), Vector3(0.06, 0.05, 0.1), "#e8a53a"], [Vector3(0, 0.24, 0.02), Vector3(0.84, 0.05, 0.28), "#aab1bd"],
				[Vector3(0, 0.18, 0.32), Vector3(0.18, 0.05, 0.26), "#3d434e"]]
		"hat":
			# Aunt Bożenka's hat, at the height of her head.
			return [[Vector3(0, 1.76, 0), Vector3(1.0, 0.06, 0.7), "#2fb5c4"], [Vector3(0, 1.76, 0), Vector3(0.7, 0.06, 1.0), "#2fb5c4"],
				[Vector3(0, 1.88, 0), Vector3(0.36, 0.22, 0.36), "#2fb5c4"], [Vector3(0.24, 1.88, -0.2), Vector3(0.26, 0.2, 0.26), "#ffd23f"]]
		"rope":
			# The brama weselna's rope across the street, along X, with ribbons and flowers to be seen from above.
			var list := [[Vector3(0, 0, 0), Vector3(ROPE_WIDE, 0.12, 0.12), "#ffffff"]]
			for i in 9:
				var x := (i - 4) * ROPE_WIDE / 9.0
				list.append([Vector3(x, -0.24, 0), Vector3(0.34, 0.44, 0.06), ["#e8476a", "#ffd23f", "#2fb5c4"][i % 3]])
				if i % 2 == 0:
					list.append([Vector3(x, 0.1, 0), Vector3(0.42, 0.26, 0.42), "#ff7fa8"])
			return list
		"sweets":
			# The neighbours' small table, laid for the toll.
			return [[Vector3(0, 0.38, 0), Vector3(1.0, 0.76, 0.6), "#ffffff"], [Vector3(0, 0.8, 0), Vector3(1.1, 0.06, 0.7), "#e8476a"],
				[Vector3(-0.25, 0.92, 0), Vector3(0.4, 0.2, 0.34), "#ffd23f"], [Vector3(0.28, 0.98, 0.05), Vector3(0.24, 0.34, 0.24), "#3fae5a"]]
		"piano":
			# Ivory: a black one is lost before a shaded wall (the reel's finding). Open, no lid: from a car it is
			# seen from above, where the lid was a white crate's side. The hoist's platform is under it.
			return [
				[Vector3(0, -0.08, 0), Vector3(2.3, 0.14, 1.9), STEEL], [Vector3(0, 0.35, 0.98), Vector3(2.3, 0.8, 0.08), STEEL],
				[Vector3(-0.8, 0.4, -0.5), Vector3(0.14, 0.8, 0.14), IVORY], [Vector3(0.8, 0.4, -0.5), Vector3(0.14, 0.8, 0.14), IVORY],
				[Vector3(0, 0.4, 0.6), Vector3(0.14, 0.8, 0.14), IVORY], [Vector3(0, 0.95, -0.2), Vector3(1.9, 0.36, 1.0), IVORY],
				[Vector3(-0.3, 0.95, 0.55), Vector3(1.2, 0.36, 0.7), IVORY], [Vector3(0, 1.14, -0.15), Vector3(1.6, 0.04, 0.7), "#3a1f14"],
				[Vector3(-0.3, 1.14, 0.5), Vector3(0.9, 0.04, 0.6), "#3a1f14"], [Vector3(0, 0.88, -0.92), Vector3(1.8, 0.14, 0.5), "#1a1a1c"],
				[Vector3(0, 0.98, -1.02), Vector3(1.6, 0.06, 0.24), "#ffffff"]]
		"hoist":
			var list := [[Vector3(-0.5, 8.5, 0), Vector3(0.16, 17.0, 0.2), YELLOW], [Vector3(0.5, 8.5, 0), Vector3(0.16, 17.0, 0.2), YELLOW]]
			for i in 17:
				list.append([Vector3(0, i + 0.5, 0), Vector3(1.0, 0.1, 0.1), "#c79a1c"])
			# The winch at its foot, towards the road.
			list.append_array([[Vector3(0, 0.56, -0.55), Vector3(1.5, 0.5, 1.0), YELLOW], [Vector3(0, 0.99, -0.45), Vector3(0.7, 0.4, 0.6), DARK],
				[Vector3(-0.78, 0.24, -0.55), Vector3(0.16, 0.6, 0.6), DARK], [Vector3(0.78, 0.24, -0.55), Vector3(0.16, 0.6, 0.6), DARK],
				[Vector3(0, 0.56, -1.07), Vector3(1.5, 0.16, 0.05), "#2fb5c4"], [Vector3(0.6, 0.94, -0.85), Vector3(0.14, 0.26, 0.14), "#ff8a1c"]])
			return list
		"puff":
			# The dust under what falls: the driver sees a landing by it, more than by the thing itself.
			return [[Vector3(0, 0.4, 0), Vector3(1.0, 0.7, 0.7), DUST], [Vector3(0, 0.4, 0), Vector3(0.7, 0.7, 1.0), DUST],
				[Vector3(0, 0.45, 0), Vector3(0.7, 1.0, 0.7), "#f2ead8"]]
		"sheet":
			# A page of music, twice life size to be seen from the car.
			return [[Vector3.ZERO, Vector3(0.62, 0.03, 0.86), "#fff0b0"], [Vector3(0, 0.02, -0.16), Vector3(0.44, 0.03, 0.08), DARK],
				[Vector3(0, 0.02, 0.14), Vector3(0.44, 0.03, 0.08), DARK]]
	push_error("scene props: no thing called %s" % id)
	return []


## Upright silhouettes with a finished face towards the car. The thin base stays on the roof.
static func _food_boxes(id: String) -> Array:
	match id:
		"pizza":
			var rows := [[Vector3(0, .075, 0), Vector3(.62, .15, .38), "#d99348"]]
			# A stepped round crust. The cheese and toppings sit on its approaching face.
			var widths := [0.92, 1.48, 1.84, 2.06, 2.12, 2.06, 1.84, 1.48, 0.92]
			for i in widths.size():
				var y := 0.2 + i * 0.21
				rows.append([Vector3(0, y, 0), Vector3(widths[i], .21, .16), "#e7a347"])
				var face := float(widths[i]) - (0.27 if i in [0, 8] else 0.17)
				rows.append([Vector3(0, y, -.09), Vector3(face, .21, .04),
						"#f44e2c" if i in [0, 8] else "#ffdb55"])
			for p: Vector2 in [Vector2(-.49, .75), Vector2(.51, .83), Vector2(-.35, 1.41),
					Vector2(.36, 1.58), Vector2(.02, 1.08)]:
				rows.append([Vector3(p.x, p.y, -.127), Vector3(.30, .40, .044), "#ce352a"])
				rows.append([Vector3(p.x, p.y, -.128), Vector3(.40, .30, .047), "#ce352a"])
				rows.append([Vector3(p.x + .043, p.y + .05, -.153), Vector3(.065, .068, .018), "#fff3d5"])
			for p: Vector2 in [Vector2(-.69, 1.08), Vector2(.02, 1.72), Vector2(.22, .57)]:
				rows.append([Vector3(p.x, p.y, -.123), Vector3(.18, .13, .032), "#fff7de"])
			return rows
		"kebab":
			return [[Vector3(0, .08, 0), Vector3(.48, .16, .37), "#b8c5cc"],
				[Vector3(0, .37, 0), Vector3(.61, .57, .43), "#d2dee1"],
				[Vector3(0, .85, 0), Vector3(.82, .56, .48), "#e1e8e5"],
				[Vector3(0, 1.30, .015), Vector3(1.01, .48, .52), "#e6bb79"],
				[Vector3(-.29, 1.51, -.10), Vector3(.42, .58, .36), "#f4cf92"],
				[Vector3(.34, 1.52, -.07), Vector3(.37, .59, .39), "#fad89f"],
				[Vector3(.02, 1.70, -.012), Vector3(.71, .47, .43), "#864632"],
				[Vector3(.01, 1.90, -.12), Vector3(.90, .31, .40), "#83bc43"],
				[Vector3(-.28, 2.05, -.04), Vector3(.38, .19, .31), "#53a747"],
				[Vector3(.30, 2.09, -.05), Vector3(.36, .22, .30), "#f35b3c"],
				[Vector3(-.12, 1.84, -.341), Vector3(.11, .58, .045), "#fff5db"],
				[Vector3(.14, 1.88, -.342), Vector3(.12, .37, .05), "#fff5db"],
				[Vector3(.13, 1.71, -.335), Vector3(.32, .12, .06), "#ad6b44"]]
		"pierog":
			var rows := [[Vector3(0, .2, 0), Vector3(.57, .40, .39), "#d38c44"],
				[Vector3(0, .54, 0), Vector3(2.02, .30, .52), "#e2a969"],
				[Vector3(0, .82, 0), Vector3(1.91, .46, .54), "#f4c780"],
				[Vector3(0, 1.10, .015), Vector3(1.65, .40, .55), "#ffdb9f"],
				[Vector3(0, 1.35, .019), Vector3(1.27, .34, .54), "#ffde9f"],
				[Vector3(0, 1.53, .028), Vector3(.75, .26, .50), "#ffe4b5"]]
			for j in 9:
				var x := (j - 4) * .212
				var y := .51 + absf(x) * .26
				rows.append([Vector3(x, y, -.275), Vector3(.185, .17, .12), "#fff0c6"])
			return rows
	return [[Vector3(0, 0.35, 0), Vector3(0.7, 0.7, 0.49), ""],
			[Vector3(0, 0.39, 0), Vector3(0.72, 0.13, 0.51), "#eee5cc"]]


## What stands in a queue at a door (queue_cast.gd).
static func _queue_boxes(id: String) -> Array:
	match id:
		"post":
			# A brass post and half a red rope to each side: in a row they join.
			return [[Vector3(0, 0.03, 0), Vector3(0.34, 0.06, 0.34), "#8f6f2a"], [Vector3(0, 0.5, 0), Vector3(0.08, 0.95, 0.08), "#e0b64a"],
				[Vector3(0, 1.0, 0), Vector3(0.14, 0.12, 0.14), "#f2cf6b"], [Vector3(-0.22, 0.83, 0), Vector3(0.38, 0.09, 0.08), "#c22a3a"],
				[Vector3(0.22, 0.83, 0), Vector3(0.38, 0.09, 0.08), "#c22a3a"], [Vector3(-0.6, 0.72, 0), Vector3(0.4, 0.09, 0.08), "#c22a3a"],
				[Vector3(0.6, 0.72, 0), Vector3(0.4, 0.09, 0.08), "#c22a3a"]]
		"boar":
			return [[Vector3(0, 0.56, 0.06), Vector3(0.5, 0.52, 0.98), "#5a4636"], [Vector3(0, 0.68, -0.28), Vector3(0.54, 0.56, 0.44), "#4b3a2d"],
				[Vector3(0, 0.96, -0.12), Vector3(0.14, 0.2, 0.84), "#2c2320"], [Vector3(0, 0.56, -0.62), Vector3(0.36, 0.38, 0.36), "#5a4636"],
				[Vector3(0, 0.47, -0.88), Vector3(0.22, 0.22, 0.28), "#8a6a5a"], [Vector3(0, 0.47, -1.03), Vector3(0.2, 0.18, 0.05), "#c98a86"],
				[Vector3(-0.15, 0.82, -0.56), Vector3(0.12, 0.18, 0.08), "#2c2320"], [Vector3(0.15, 0.82, -0.56), Vector3(0.12, 0.18, 0.08), "#2c2320"],
				[Vector3(-0.13, 0.42, -0.94), Vector3(0.05, 0.14, 0.05), "#fff7e0"], [Vector3(0.13, 0.42, -0.94), Vector3(0.05, 0.14, 0.05), "#fff7e0"],
				[Vector3(-0.17, 0.16, -0.3), Vector3(0.13, 0.34, 0.14), "#2c2320"], [Vector3(0.17, 0.16, -0.3), Vector3(0.13, 0.34, 0.14), "#2c2320"],
				[Vector3(-0.17, 0.16, 0.4), Vector3(0.13, 0.34, 0.14), "#2c2320"], [Vector3(0.17, 0.16, 0.4), Vector3(0.13, 0.34, 0.14), "#2c2320"],
				[Vector3(0, 0.66, 0.6), Vector3(0.05, 0.26, 0.07), "#2c2320"],
				# A red bow tie: dressed for the night.
				[Vector3(0, 0.4, -0.52), Vector3(0.4, 0.16, 0.06), "#e23b3b"]]
		"trolley":
			# A granny's shopping trolley, tartan, a leek out of its top.
			return [[Vector3(0, 0.5, 0), Vector3(0.42, 0.7, 0.32), "#b5343c"], [Vector3(0, 0.5, 0), Vector3(0.44, 0.1, 0.34), "#f0e2c0"],
				[Vector3(0, 0.5, 0), Vector3(0.1, 0.72, 0.34), "#f0e2c0"], [Vector3(0, 0.95, -0.14), Vector3(0.34, 0.5, 0.05), STEEL],
				[Vector3(-0.19, 0.1, 0), Vector3(0.06, 0.2, 0.2), DARK], [Vector3(0.19, 0.1, 0), Vector3(0.06, 0.2, 0.2), DARK],
				[Vector3(0.06, 0.98, 0.04), Vector3(0.1, 0.34, 0.1), "#eef2d8"], [Vector3(0.06, 1.22, 0.04), Vector3(0.24, 0.24, 0.1), "#4c9a45"]]
		"phone":
			return [[Vector3(0, 0, 0), Vector3(0.15, 0.25, 0.03), DARK]]
		"board":
			# The board on the pavement: two leaves, chalk on both.
			var list := [[Vector3(0, 0.95, 0), Vector3(0.66, 0.08, 0.14), "#b98a55"], [Vector3(0, 0.5, -0.14), Vector3(0.66, 0.92, 0.05), "#b98a55"],
				[Vector3(0, 0.5, 0.14), Vector3(0.66, 0.92, 0.05), "#b98a55"], [Vector3(0, 0.54, -0.17), Vector3(0.54, 0.72, 0.03), "#2b3330"],
				[Vector3(0, 0.54, 0.17), Vector3(0.54, 0.72, 0.03), "#2b3330"]]
			for z: float in [-0.19, 0.19]:
				list.append_array([[Vector3(0, 0.78, z), Vector3(0.4, 0.09, 0.02), "#ffe08a"], [Vector3(-0.05, 0.6, z), Vector3(0.3, 0.05, 0.02), WHITE],
					[Vector3(0.03, 0.48, z), Vector3(0.34, 0.05, 0.02), WHITE], [Vector3(-0.07, 0.36, z), Vector3(0.24, 0.05, 0.02), WHITE]])
			return list
		"croissant":
			# As wide as the door, held overhead: a stepped crescent with its ridges.
			var list := []
			var widths := [0.2, 0.32, 0.44, 0.54, 0.6, 0.54, 0.44, 0.32, 0.2]
			for i in 9:
				var x := (i - 4) * 0.23
				list.append([Vector3(x, widths[i] * 0.5, absf(i - 4.0) * absf(i - 4.0) * -0.03), Vector3(0.25, widths[i], widths[i] * 0.95),
						"#e8a548" if i % 2 == 0 else "#c67a2b"])
			return list
		"tower":
			# Boxes of doughnuts up to over the head, tied with a string.
			var list := []
			for i in 7:
				list.append([Vector3((i % 3 - 1) * 0.04, 0.12 + i * 0.24, 0), Vector3(0.56, 0.22, 0.56), "#fbf3e6" if i % 2 == 0 else "#f2a7b8"])
				list.append([Vector3((i % 3 - 1) * 0.04, 0.12 + i * 0.24, 0), Vector3(0.58, 0.08, 0.12), "#8a4a2b"])
			return list
	return []


static func _locker_sign(s: Models.Shape) -> void:
	# Three big letters: a longer name was a smear from behind the car. Wide ones, since the scene narrows it by half.
	const LOCKER_SIGN := "BOX"
	const WIDE := 0.115
	const HIGH := 0.052
	var ink := Models.fin(Color(WHITE))
	var x0 := float(PixelFont.width(LOCKER_SIGN)) * WIDE * 0.5
	PixelFont.each_pixel(LOCKER_SIGN, 0, func(x: int, y: int) -> void:
		# The front looks to -z, so whoever reads it has +x on the left.
		var a := Vector3(x0 - (x + 1) * WIDE, 2.17 - y * HIGH, -0.386)
		var b := a + Vector3.RIGHT * WIDE
		var c := b + Vector3.DOWN * HIGH
		s.quad(a, b, c, c - Vector3.RIGHT * WIDE, ink, Vector3.FORWARD))


static func _market_boxes(id: String) -> Array:
	match id:
		"locker":
			var rows := [[Vector3(0, 1.05, 0), Vector3(2.2, 2.1, 0.76), "#36784d"],
				[Vector3(0, 0.92, -0.38), Vector3(2.03, 1.54, 0.008), "#25343b"]]
			for x: float in [-0.75, -0.25, 0.25, 0.75]:
				for y: float in [0.43, 0.92, 1.41]:
					rows.append([Vector3(x + 0.13, y, -0.39), Vector3(0.06, 0.11, 0.015), "#c8ac56"])
			return rows
		"canopy":
			var rows := [[Vector3(0, 0.46, 0.16), Vector3(2.3, 0.92, 0.91), "#ae6c3c"],
				[Vector3(0, 0.94, 0.1), Vector3(2.4, 0.12, 1.14), "#e5b173"]]
			for x: float in [-1.05, 1.05]:
				rows.append([Vector3(x, 1.65, 0.47), Vector3(0.08, 1.46, 0.08), IVORY])
			for i in 7:
				rows.append([Vector3((i - 3) * 0.36, 2.39, 0.03), Vector3(0.36, 0.16, 1.48),
						"#fa6849" if i % 2 == 0 else "#fff0bd"])
			return rows
	return [[Vector3(0, 0.25, 0), Vector3(0.4, 0.5, 0.4), ""],
			[Vector3(0, 0.25, 0), Vector3(0.5, 0.35, 0.49), "#739d38"],
			[Vector3(0, 0.25, 0), Vector3(0.14, 0.47, 0.5), "#395a33"]]


static func _set_boxes(id: String) -> Array:
	match id:
		"sofa":
			return [[Vector3(0, 0.22, 0), Vector3(2.2, 0.42, 0.84), ""],
				[Vector3(0, 0.68, 0.33), Vector3(2.2, 0.6, 0.24), ""],
				[Vector3(-0.99, 0.55, -0.02), Vector3(0.22, 0.36, 0.84), ""],
				[Vector3(0.99, 0.55, -0.02), Vector3(0.22, 0.36, 0.84), ""],
				[Vector3(-0.45, 0.43, -0.06), Vector3(0.86, 0.15, 0.6), "#f8c776"],
				[Vector3(0.45, 0.43, -0.06), Vector3(0.86, 0.15, 0.6), "#f8c776"]]
		"camera":
			return [[Vector3(0, 1.57, 0), Vector3(0.54, 0.42, 0.66), DARK],
				[Vector3(0, 1.57, -0.4), Vector3(0.33, 0.31, 0.27), STEEL],
				[Vector3(0, 1.57, -0.54), Vector3(0.23, 0.22, 0.03), "#6ab6c1"],
				[Vector3(0, 1.1, 0), Vector3(0.11, 0.59, 0.11), STEEL],
				[Vector3(-0.31, 0.39, 0.16), Vector3(0.09, 0.78, 0.09), STEEL],
				[Vector3(0.31, 0.39, 0.16), Vector3(0.09, 0.78, 0.09), STEEL],
				[Vector3(0, 0.39, -0.34), Vector3(0.09, 0.78, 0.09), STEEL],
				[Vector3(0, 0.8, -0.06), Vector3(0.71, 0.1, 0.52), DARK]]
	return [[Vector3(0, 0.12, 0), Vector3(0.19, 0.13, 0.89), ""],
			[Vector3(0, 0.13, -0.47), Vector3(0.13, 0.26, 0.27), DARK],
			[Vector3(0, 0.13, 0.47), Vector3(0.13, 0.26, 0.27), DARK],
			[Vector3(0, 0.56, -0.43), Vector3(0.09, 0.96, 0.09), ""],
			[Vector3(0, 1.04, -0.43), Vector3(0.48, 0.08, 0.09), DARK]]
