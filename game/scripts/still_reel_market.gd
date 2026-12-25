extends RefCounted
## The flower market of Hala Mirowska's two still-shot reels (still_reel.gd): stalls of cut flowers, the glazed
## pavilions the florists got in October 2026, bouquets for people and boars, a van's load of tulips. Videos only.
## F 2026-12-25: a reel shows what really happens at its place, and one can tell what each thing is.
##
## A figure faces -z with the ground at y 0. PAINT parts take the mover's own "paint". A boar's flowers are drawn in
## the boar's own space (boar_models.gd: the snout ends 1.06 m ahead, 0.45 m up), so give them its scale and way.

const Models := preload("res://scripts/models.gd")
const IDS := ["flower_stall", "flower_stall_tulips", "flower_stall_sun", "flower_pavilion", "bouquet", "sunflower_bite", "sunflower_bunch", "tulip_load"]
const TULIPS: Array[String] = ["#e8283c", "#ffc72e", "#ff6fa6", "#f6f1ea", "#8f4fb5", "#ff7a2c"]
const LEAF := "#3d8a3a"
const GRAPHITE := "#3b4046"


static func mesh(id: String) -> ArrayMesh:
	var s := Models.Shape.new()
	match id:
		"flower_stall": _stall(s, TULIPS)
		"flower_stall_tulips": _stall(s, ["#e8283c", "#ffc72e", "#ff6fa6"])
		"flower_stall_sun": _stall(s, ["#ffc21a", "#ffb000", "#ffd23c"])
		"flower_pavilion": _pavilion(s)
		"bouquet":  # held before the chest: a white paper cone that opens upwards, nine tulips in "paint" on their leaves
			for k: Array in [[0.98, 0.14], [1.14, 0.24], [1.3, 0.36]]:
				_box(s, Vector3(0.0, k[0], -0.36), Vector3(k[1], 0.17, k[1]), "#f8f6f0")
			_box(s, Vector3(0.0, 1.42, -0.36), Vector3(0.44, 0.1, 0.44), LEAF)
			for i in 9:
				var r := 0.0 if i == 0 else (0.17 if i < 4 else 0.3)
				var a := i * 2.1 if i < 4 else i * TAU / 5.0
				var at := Vector3(cos(a) * r, 1.72 - r * 0.6, -0.36 + sin(a) * r)
				_box(s, at - Vector3(0.0, 0.17, 0.0), Vector3(0.06, 0.2, 0.06), LEAF)
				s.box(at, Vector3(0.17, 0.22, 0.17), Models.fin(Color.WHITE, Models.PAINT))
		"sunflower_bite":
			_box(s, Vector3(0.12, 0.42, -1.0), Vector3(0.95, 0.06, 0.06), LEAF)
			_sunflower(s, Vector3(0.66, 0.5, -0.95), 0.25)
		"sunflower_bunch":
			for k: Array in [[0.5, 0.42, 0.22], [0.8, 0.62, 0.22], [0.86, 0.26, 0.2]]:
				_sunflower(s, Vector3(k[0], k[1], -1.0), k[2])
			_box(s, Vector3(0.25, 0.42, -1.0), Vector3(0.9, 0.12, 0.12), LEAF)
		"tulip_load":  # rows of tulips on a van's roof (models.gd van: the roof is about 2.2 m up)
			_box(s, Vector3(0.0, 2.28, 0.4), Vector3(1.95, 0.22, 3.9), "#8a5a2c")
			for row in 6:
				_box(s, Vector3(0.0, 2.46, -1.2 + row * 0.64), Vector3(1.85, 0.2, 0.6), LEAF)
				for k in 12:
					_box(s, Vector3(-0.8 + 0.32 * (k % 6), 2.68 + 0.08 * ((k + row) % 3), -1.34 + row * 0.64 + 0.28 * (k / 6)), Vector3(0.24, 0.28, 0.22), TULIPS[row])
	return s.mesh()


static func _box(s: Models.Shape, at: Vector3, size: Vector3, colour: String) -> void:
	s.box(at, size, Models.fin(Color(colour)))


## Three steps of buckets, each bucket one colour, the lowest step in front: 3.4 m wide.
static func _stall(s: Models.Shape, colours: Array) -> void:
	for step in 3:
		var y := 0.28 + step * 0.36
		var z := -0.75 + step * 0.62
		_box(s, Vector3(0.0, y * 0.5, z), Vector3(3.4, y, 0.6), "#8a6a48")
		for i in 6:
			var x := -1.42 + i * 0.568
			var c := str(colours[(i / 2 + step * 2) % colours.size()])
			_box(s, Vector3(x, y + 0.14, z), Vector3(0.36, 0.28, 0.36), "#e9ecee")
			_box(s, Vector3(x, y + 0.36, z), Vector3(0.46, 0.16, 0.46), LEAF)
			for k in 4:  # four heads a bucket, not one block: a block reads as a box
				_box(s, Vector3(x + (0.13 if k % 2 == 0 else -0.13), y + 0.52 + 0.09 * ((k + i) % 3), z + (0.13 if k < 2 else -0.13)), Vector3(0.21, 0.24, 0.21), c)


## One of the row of glazed pavilions in front of the hall: a graphite frame, a striped awning, flowers behind the glass.
static func _pavilion(s: Models.Shape) -> void:
	_box(s, Vector3(0.0, 0.2, 0.0), Vector3(4.2, 0.2, 2.6), GRAPHITE)
	_box(s, Vector3(0.0, 2.95, 0.0), Vector3(4.24, 0.3, 2.7), GRAPHITE)
	_box(s, Vector3(0.0, 1.55, 0.05), Vector3(4.0, 2.5, 2.3), "#a9bcc0")
	for x: float in [-2.05, -0.7, 0.7, 2.05]:
		for z: float in [-1.22, 1.22]:
			_box(s, Vector3(x, 1.55, z), Vector3(0.14, 2.6, 0.12), GRAPHITE)
	for i in 6:
		for z: float in [-1.14, 1.14]:
			_box(s, Vector3(-1.7 + i * 0.68, 0.85, z), Vector3(0.52, 0.8, 0.1), TULIPS[i])
	_box(s, Vector3(0.0, 2.72, -1.62), Vector3(4.0, 0.1, 0.8), "#d8d4cb")
	_box(s, Vector3(1.0, 3.35, 0.3), Vector3(1.0, 0.5, 0.8), "#565c62")


## A sunflower's head turned to the sky and ahead: a yellow eight-sided disc, a brown middle.
static func _sunflower(s: Models.Shape, at: Vector3, r: float) -> void:
	var xf := Transform3D(Basis(Vector3.RIGHT, -0.5), at)
	for ring: Array in [[r, 0.0, "#ffc21a"], [r * 0.45, 0.05, "#5a3414"]]:
		var f := Models.fin(Color(str(ring[2])))
		for i in 8:
			var a := TAU * i / 8.0
			var b := TAU * (i + 1) / 8.0
			var p := Vector3(cos(a) * float(ring[0]), float(ring[1]), sin(a) * float(ring[0]))
			var q := Vector3(cos(b) * float(ring[0]), float(ring[1]), sin(b) * float(ring[0]))
			s.tri(xf * Vector3(0.0, float(ring[1]), 0.0), xf * p, xf * q, f, xf.basis.y)
			s.tri(xf * Vector3(0.0, float(ring[1]) - 0.04, 0.0), xf * (p - Vector3(0, 0.04, 0)), xf * (q - Vector3(0, 0.04, 0)), f, -xf.basis.y)
