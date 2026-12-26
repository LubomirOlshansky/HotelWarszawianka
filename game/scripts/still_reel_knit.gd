extends RefCounted
## The props of Zamek Ujazdowski's winter reel (still_reel.gd): the art centre dresses its castle for the cold. A knitted
## hat for each corner tower, the last one flown in by helicopter, and one scarf carried round the walls by two teams.
## Real habit behind it: crochet and knitting put on street things (Kawęczyńska Street's posts, 2021). Videos only.
##
## The stitches are giant on purpose: one is 0.7 m, 5 px in the reel's frame. A scarf piece runs along z, its foot at y 0.

const Models := preload("res://scripts/models.gd")
const HeliBody := preload("res://scripts/heli_body.gd")
const IDS := ["tower_hat", "scarf", "scarf_knot", "scarf_fringe", "scarf_pole", "sling", "sling_hook", "heli_hull", "heli_blades"]

const RED := Color("#c8202a")
const RED_DEEP := Color("#8f141d")
const GOLD := Color("#eeb02a")
const GOLD_DEEP := Color("#b97f14")
## A piece of scarf: its length, its height, and how many stitches lie over each other.
const PIECE := 1.5
const WIDE := 4.6
const ROWS := 6
## The hat from the brim up: [radius, height]. It goes over a bell of 3.95 m with a 9.4 m point (ujazdowski.gd UJ_HELM).
const CROWN := [[4.5, 1.7], [4.75, 2.6], [4.65, 4.0], [4.2, 5.4], [3.4, 6.8], [2.3, 8.0], [0.9, 8.9], [0.3, 9.2]]
const RIBS := 18


static func mesh(id: String) -> ArrayMesh:
	var s := Models.Shape.new()
	match id:
		"tower_hat": _hat(s)
		"scarf": _knit(s)
		"scarf_knot": _knot(s)
		"scarf_fringe": _fringe(s, Transform3D.IDENTITY, WIDE, 7, 1.7)
		"scarf_pole":
			s.box(Vector3(0.0, 3.4, 0.0), Vector3(0.16, 6.8, 0.16), Models.fin(Color("#d9b27a")))
		"sling":  # stretched between the helicopter and the hat's bobble
			s.box(Vector3.ZERO, Vector3(0.3, 0.3, 1.0), Models.fin(Color("#22252b")), true)
		"sling_hook":
			s.box(Vector3(0.0, 1.0, 0.0), Vector3(0.9, 1.1, 0.9), Models.fin(Color("#ffd21f")), true)
		"heli_hull":
			return HeliBody.meshes()[0]
		"heli_blades":
			return HeliBody.meshes()[1]
	return s.mesh()


## Only the helicopter has a material of its own.
static func material(id: String) -> Material:
	return HeliBody.material() if id.begins_with("heli_") else null


static func _round(k: float, r: float, y: float) -> Vector3:
	return Vector3(cos(TAU * k / RIBS) * r, y, sin(TAU * k / RIBS) * r)


## Fat ribs with a dark groove between them, a turned-up brim, two stripes and a bobble.
static func _hat(s: Models.Shape) -> void:
	for k in RIBS:
		var mid := _round(k + 0.5, 1.0, 0.0)
		# the brim, turned up: a fat ring of its own
		for ring: Array in [[4.55, 0.0, 5.15, 0.35], [5.15, 0.35, 5.15, 1.6], [5.15, 1.6, 4.5, 1.95]]:
			_rib(s, k, ring, GOLD, GOLD_DEEP, mid)
		for i in CROWN.size() - 1:
			var a: Array = CROWN[i]
			var b: Array = CROWN[i + 1]
			var gold := i == 2
			_rib(s, k, [a[0], a[1], b[0], b[1]], GOLD if gold else RED, GOLD_DEEP if gold else RED_DEEP, mid)
	# the bobble: a ball of wool with tufts standing out
	for i in 7:
		var lat := -PI * 0.5 + PI * (i + 0.5) / 7.0
		var n := maxi(4, roundi(11.0 * cos(lat)))
		for k in n:
			var way := Vector3(cos(lat) * cos(TAU * k / n + i), sin(lat), cos(lat) * sin(TAU * k / n + i))
			s.box(Vector3(0.0, 10.3, 0.0) + way * 1.25, Vector3.ONE * 0.95, Models.fin(GOLD if (i + k) % 3 > 0 else GOLD.lightened(0.25)), true)


## One rib of a ring [radius, height, radius, height]: its back stands out, its edges fall into the groove.
static func _rib(s: Models.Shape, k: int, ring: Array, ink: Color, deep: Color, out: Vector3) -> void:
	for part: Array in [[0.0, 0.14, 0.94, 1.0, deep], [0.14, 0.86, 1.0, 1.0, ink], [0.86, 1.0, 1.0, 0.94, deep]]:
		s.quad(_round(k + part[0], ring[0] * part[2], ring[1]), _round(k + part[1], ring[0] * part[3], ring[1]),
				_round(k + part[1], ring[2] * part[3], ring[3]), _round(k + part[0], ring[2] * part[2], ring[3]), Models.fin(part[4]), out + Vector3.UP * (0.6 if ring[2] < ring[0] else 0.0))


## Stocking stitch: columns of V on both faces, in the piece's own paint over a darker ground.
static func _knit(s: Models.Shape) -> void:
	s.box(Vector3(0.0, WIDE * 0.5, 0.0), Vector3(0.3, WIDE, PIECE + 0.1), Models.fin(Color(0.55, 0.55, 0.55), Models.PAINT), true)
	var high := WIDE / ROWS
	for face: float in [-1.0, 1.0]:
		var x := face * 0.22
		for col in 2:
			var z := (col - 0.5) * PIECE * 0.5
			for row in ROWS:
				var y := row * high
				for arm: float in [-1.0, 1.0]:
					var far := z + arm * PIECE * 0.235
					var near := z + arm * 0.02
					s.quad(Vector3(x, y + high * 0.02, near), Vector3(x, y + high * 0.5, far), Vector3(x, y + high * 1.15, far), Vector3(x, y + high * 0.72, near),
							Models.fin(Color.WHITE if arm < 0.0 else Color(0.86, 0.86, 0.86), Models.PAINT), Vector3(face, 0.0, 0.0))


static func _fringe(s: Models.Shape, xf: Transform3D, wide: float, n: int, long: float) -> void:
	for k in n:
		var gold := k % 2 == 0
		s.box(xf * Vector3(0.0, wide * (k + 0.5) / n, -long * 0.5), Vector3(0.3, wide / n * 0.62, long), Models.fin(GOLD if gold else RED), true)


## Where the two ends are tied: a big gold bow, its loops wider away from the red knot, two tails down to the snow.
static func _knot(s: Models.Shape) -> void:
	for side: float in [-1.0, 1.0]:
		for k: Array in [[0.95, 1.3], [1.6, 2.2], [2.3, 3.1], [3.05, 3.5], [3.7, 2.7]]:  # metres from the knot, how tall the loop is there
			var y := 2.9 + 0.12 * float(k[0])
			s.box(Vector3(0.0, y, side * float(k[0])), Vector3(1.5, k[1], 0.78), Models.fin(GOLD), true)
			for face: float in [-1.0, 1.0]:  # the hollow of the loop
				if float(k[1]) > 2.0 and float(k[0]) < 3.5:
					s.box(Vector3(face * 0.72, y, side * float(k[0])), Vector3(0.14, float(k[1]) * 0.42, 0.79), Models.fin(GOLD_DEEP), true)
		for k in 5:
			s.box(Vector3(-0.35, 1.9 - 0.8 * k, side * (0.75 + 0.36 * k)), Vector3(1.0, 0.84, 1.25), Models.fin(RED if k == 3 else GOLD), true)
			s.box(Vector3(0.35, 1.9 - 0.8 * k, side * (0.75 + 0.36 * k)), Vector3(1.0, 0.84, 1.25), Models.fin(RED if k == 3 else GOLD), true)
	s.box(Vector3(0.0, 2.9, 0.0), Vector3(2.0, 1.9, 1.5), Models.fin(RED), true)
