extends RefCounted
## The meshes of the scenes (place_scenes.gd, street_skits.gd): the people's poses and each scene's own things. A
## scene draws two MultiMeshes, one of people and one of things; each mesh is a family of four shapes
## (models.gd `family`), so a bride, a photographer and a bunch of balloons are one draw call. The shapes
## themselves are in scene_people.gd, place_models.gd and skit_models.gd.

const PixelFont := preload("res://scripts/pixel_font.gd")
const Models := preload("res://scripts/models.gd")
const ScenePeople := preload("res://scripts/scene_people.gd")
const SkitModels := preload("res://scripts/skit_models.gd")
const PlaceModels := preload("res://scripts/place_models.gd")

## What a person of a scene does (the family's shape). "walk" swings the legs.
const POSES := {"walk": 0, "stand": 0, "up": 1, "leap": 2, "down": 3}
const SKIT_POSES := {"walk": 0, "stand": 0, "up": 1, "point": 2, "sit": 3, "run": 8}
## Both arms up: a wave, a cheer, pointing at the sky.
const ARMS_UP := {"upper_l": Vector3(8, 0, -155), "upper_r": Vector3(8, 0, 155)}

const WHITE := "#f8f8f4"
const DARK := "#26282e"

## Each scene's things, in the order their alpha selects them. Four at most.
const SETS := {
	"wedding": ["bride", "photographer", "balloons", "balloon"],
	"wedding_photo": ["bride", "veil", "pigeon", "hat"],
	"piano": ["piano", "hoist", "sheet", "puff"],
	"brama": ["rope", "sweets"],
	"queue_club": ["post", "boar", "granny_trolley", "phone"],
	"queue_day": ["board", "croissant", "tower", "kebab"],
	"skit_food": ["pizza", "kebab", "pierog"],
	"skit_couriers": ["bag", "phone"],
	"skit_trolley": ["trolley", "parcel"],
	"skit_market": ["block", "locker"],
	"skit_melons": ["canopy", "crate", "melon", "half_melon"],
	"skit_set": ["block", "sofa", "arch", "scooter"],
	"skit_inspector": ["block", "works_stage", "spade", "broom"],
	"skit_tow": ["kebab", "tow_deck"],
	"skit_film": ["camera", "reflector", "director_chair", "megaphone"],
}

static var _people: ArrayMesh
static var _sets := {}


static func people(skit := false, remodel := true) -> ArrayMesh:
	if remodel:
		return ScenePeople.mesh(ScenePeople.Family.SKIT if skit else ScenePeople.Family.PLACE)
	if _people == null:
		_people = Models.family([Models.person_shape(), Models.person_shape(ARMS_UP),
				Models.person_shape(Models.PERSON_LEAP), Models.person_shape(Models.PERSON_CATCH)])
	return _people


## The family mesh of SETS[`id`], built once when a cast asks for it.
static func things(id: String) -> ArrayMesh:
	if not _sets.has(id):
		var names: Array = SETS[id]
		if id.begins_with("skit_") or id.begins_with("queue_"):
			var parts: Array[Models.Shape] = []
			for name: String in names:
				parts.append(_thing_shape(name))
			_sets[id] = SkitModels.family(parts)
		else:
			_sets[id] = PlaceModels.family(names)
	return _sets[id]


## A skit thing's actual points and samples on panels facing the requested direction.
static func skit_geometry(id: String, face := Vector3.ZERO) -> Array[PackedVector3Array]:
	var shape := _thing_shape(id)
	var panels := PackedVector3Array()
	if face != Vector3.ZERO:
		for i in range(0, shape.pos.size(), 3):
			# The worn bag's straps are on the body side of the pack.
			var strap_side := id == "bag" and face.z > 0.0 and shape.pos[i].z <= 0.0
			if shape.nrm[i].dot(face) > .45 and not strap_side:
				var a := shape.pos[i]
				var b := shape.pos[i + 1]
				var c := shape.pos[i + 2]
				var centre := (a + b + c) / 3.0
				panels.append(centre)
				for p: Vector3 in [a, b, c]:
					panels.append(centre.lerp(p, .8))
	return [shape.pos, panels]


static func _thing_shape(id: String) -> Models.Shape:
	var rows := boxes(id)
	if rows.is_empty():
		return SkitModels.shape(id)
	var s := Models.Shape.new()
	if id == "locker":
		_locker_sign(s)
	for row: Array in rows:
		var finish := Models.fin(Color.WHITE, Models.PAINT) if row[2] == "" else Models.fin(Color(str(row[2])))
		s.box(row[0], row[1], finish, true)
	return s


## The bunch of balloons by itself, for a car's roof (wedding.gd).
static func balloons() -> ArrayMesh:
	return PlaceModels.balloons()


## The box-built things; a colour of "" takes the instance's paint. Everything faces -Z.
static func boxes(id: String) -> Array:
	match id:
		"block":
			return [[Vector3(0, 0.5, 0), Vector3.ONE, ""]]
		"locker":
			return _locker_boxes()
		"scooter":
			return [[Vector3(0, 0.12, 0), Vector3(0.19, 0.13, 0.89), ""],
				[Vector3(0, 0.13, -0.47), Vector3(0.13, 0.26, 0.27), DARK],
				[Vector3(0, 0.13, 0.47), Vector3(0.13, 0.26, 0.27), DARK],
				[Vector3(0, 0.56, -0.43), Vector3(0.09, 0.96, 0.09), ""],
				[Vector3(0, 1.04, -0.43), Vector3(0.48, 0.08, 0.09), DARK]]
	return _queue_boxes(id)


## The queues' things (queue_cast.gd).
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
		"granny_trolley":
			# A granny's shopping trolley, tartan, a leek out of its top.
			return [[Vector3(0, 0.5, 0), Vector3(0.42, 0.7, 0.32), "#b5343c"], [Vector3(0, 0.5, 0), Vector3(0.44, 0.1, 0.34), "#f0e2c0"],
				[Vector3(0, 0.5, 0), Vector3(0.1, 0.72, 0.34), "#f0e2c0"], [Vector3(0, 0.95, -0.14), Vector3(0.34, 0.5, 0.05), "#5b616b"],
				[Vector3(-0.19, 0.1, 0), Vector3(0.06, 0.2, 0.2), DARK], [Vector3(0.19, 0.1, 0), Vector3(0.06, 0.2, 0.2), DARK],
				[Vector3(0.06, 0.98, 0.04), Vector3(0.1, 0.34, 0.1), "#eef2d8"], [Vector3(0.06, 1.22, 0.04), Vector3(0.24, 0.24, 0.1), "#4c9a45"]]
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


static func _locker_boxes() -> Array:
	var rows := [[Vector3(0, 1.05, 0), Vector3(2.2, 2.1, 0.76), "#36784d"],
		[Vector3(0, 0.92, -0.38), Vector3(2.03, 1.54, 0.008), "#25343b"]]
	for x: float in [-0.75, -0.25, 0.25, 0.75]:
		for y: float in [0.43, 0.92, 1.41]:
			rows.append([Vector3(x + 0.13, y, -0.39), Vector3(0.06, 0.11, 0.015), "#c8ac56"])
	return rows
