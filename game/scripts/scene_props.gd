extends RefCounted
## The meshes of the place scenes (place_scenes.gd): the people's poses and each scene's own things. A scene
## draws two MultiMeshes, one of people and one of things; each mesh is a family of four shapes
## (models.gd `family`), so a bride, a photographer and a bunch of balloons are one draw call.
## The figures are the street's own simple ones: the detailed people are for reels only (F, 23 Dec).

const Models := preload("res://scripts/models.gd")

## What a person of a scene does (the family's shape). "walk" swings the legs.
const POSES := {"walk": 0, "stand": 0, "up": 1, "leap": 2, "down": 3}
## Both arms up: a wave, a cheer, pointing at the sky.
const ARMS_UP := {"arm_l": Vector3(-8, 0, 158), "arm_r": Vector3(-8, 0, -158)}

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
	"works": ["yellow_arm", "red_arm", "carried_rail"],
}
const BALLOONS := [[Vector3(0, 3.7, 0), "#2fb5c4"], [Vector3(0.62, 3.3, 0.1), "#ff7fa8"], [Vector3(-0.56, 3.35, 0.28), "#ffd23f"],
		[Vector3(0.1, 3.15, -0.62), "#ff7fa8"], [Vector3(-0.15, 2.95, 0.66), "#2fb5c4"], [Vector3(0.45, 2.7, -0.3), "#ffd23f"]]

## The rope's length (m): over Podwale from one neighbour's hands to the other's.
const ROPE_WIDE := 6.4

static var _people: ArrayMesh
static var _sets := {}


static func people() -> ArrayMesh:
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
				for row: Array in boxes(other):
					s.xform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(float(row[3]))), row[0]) if row.size() > 3 else Transform3D(Basis.IDENTITY, row[0])
					s.box(Vector3.ZERO, row[1], Models.fin(Color.WHITE, Models.PAINT) if row[2] == "" else Models.fin(Color(str(row[2]))), true)
				s.xform = Transform3D.IDENTITY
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
		"carried_rail":
			return [[Vector3(0, 0, -1.50), Vector3(0.07, 0.14, 3.3), "#83503c"],
				[Vector3(0, 0.065, -1.50), Vector3(0.16, 0.04, 3.3), "#a46a4b"],
				[Vector3(0, -0.066, -1.50), Vector3(0.20, 0.04, 3.3), "#83503c"]]
		"yellow_arm", "red_arm":
			var paint := "#d8262b" if id == "red_arm" else "#f0b41c"
			var parts := [
				[Vector3(0, 0.65, -0.81), Vector3(0.39, 0.38, 2.11), paint, 39.0],
				[Vector3(0, 0.20, -2.21), Vector3(0.30, 2.49, 0.34), paint, 27.0],
				[Vector3(0, 0.27, -0.80), Vector3(0.17, 0.17, 1.51), STEEL, 27.0],
				[Vector3(0, -1.05, -2.80), Vector3(0.80, 0.14, 0.68), DARK],
				[Vector3(0, -0.86, -2.56), Vector3(0.80, 0.40, 0.13), DARK],
				[Vector3(-0.38, -0.87, -2.80), Vector3(0.09, 0.28, 0.65), DARK],
				[Vector3(0.38, -0.87, -2.80), Vector3(0.09, 0.28, 0.65), DARK],
			]
			if id == "red_arm":
				parts.append_array([[Vector3(0, -0.82, -2.86), Vector3(0.29, 0.35, 0.30), "#e6d1a7"],
					[Vector3(0, -0.63, -2.86), Vector3(0.33, 0.055, 0.34), WHITE],
					[Vector3(0, -0.82, -2.86), Vector3(0.304, 0.12, 0.31), "#9a5f36"]])
			return parts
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
