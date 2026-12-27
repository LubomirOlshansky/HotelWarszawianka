extends "res://scripts/place.gd"
## The Palace of Culture's south front and the flower carpets below it (the route pass of F's first quests, 2026-12-25),
## from the 3D view and street photos: the slatted vents that fill the two hedge rings before the entrance, the
## red slabs of the court between them and laid down both side drives, the blue bays for disabled drivers along the road,
## and in the long lawns of the park the carpets of dark red and yellow, two solid ones beside the square and a yellow
## frame round the outer two. The lawns, the hedges and the two round rosettes are the map's and the Palace's own.
## Everything is poured, in map metres.

const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")
const Kit := preload("res://scripts/place_kit.gd")

const ANCHOR := Vector2(-1140.0, 400.0)
const LIFT := 0.19

const RED_SLAB := Color("#b8776a")
const BLUE_BAY := Color("#3f97cf")
const WHITE := Color("#eceae3")
const VENT_DARK := Color("#34373b")
const VENT_SLAT := Color("#8f9492")
const DARK_RED := Color("#6a2f43")
const DARK_LEAF := Color("#4c3a3f")
const YELLOW := Color("#e6b92f")
const EDGE_GREEN := Color("#4f8238")

## Corners north-west, north-east, south-east, south-west.
const VENTS: Array[Array] = [
	[Vector2(-1202.6, 347.2), Vector2(-1192.2, 343.4), Vector2(-1185.6, 360.6), Vector2(-1198.2, 364.9)],
	[Vector2(-1171.2, 335.8), Vector2(-1157.6, 334.6), Vector2(-1152.2, 348.2), Vector2(-1164.6, 352.4)],
]
## [from, to, width]
const RED_STRIPS: Array[Array] = [
	[Vector2(-1218.2, 344.5), Vector2(-1206.4, 376.6), 3.2], [Vector2(-1147.0, 336.4), Vector2(-1140.6, 354.0), 3.0],
	[Vector2(-1180.6, 368.9), Vector2(-1178.8, 368.2), 1.8], [Vector2(-1173.8, 366.3), Vector2(-1172.0, 365.6), 1.8],
	[Vector2(-1166.9, 363.7), Vector2(-1165.1, 363.0), 1.8],
]
## The court between the hedge rings: red slabs with pale lines, [from, to, width of a strip, strips, gap].
const COURT: Array = [Vector2(-1182.4, 337.7), Vector2(-1174.9, 358.3), 2.3, 5, 0.5]
## [first corner on the kerb side, along, bays, depth direction]: each bay is 3.6 x 4.8 m.
const BLUE_BAYS: Array[Array] = [
	[Vector2(-1216.0, 397.2), Vector2(0.937, -0.349), 3, Vector2(-0.349, -0.937)],
	[Vector2(-1130.6, 366.6), Vector2(0.937, -0.349), 4, Vector2(-0.349, -0.937)],
	[Vector2(-1290.6, 344.0), Vector2(0.342, 0.94), 3, Vector2(-0.94, 0.342)],
]
## The solid carpets and the framed ones, corners as above (inside the map's lawns).
const CARPETS: Array[Array] = [
	[Vector2(-1102.6, 458.9), Vector2(-1074.0, 448.9), Vector2(-1070.6, 457.8), Vector2(-1099.2, 468.0)],
	[Vector2(-1192.6, 490.2), Vector2(-1165.6, 480.2), Vector2(-1161.6, 488.8), Vector2(-1189.0, 498.8)],
]
const FRAMES: Array[Array] = [
	[Vector2(-1066.4, 446.0), Vector2(-1027.4, 433.0), Vector2(-1023.4, 442.0), Vector2(-1062.6, 455.4)],
	[Vector2(-1238.6, 505.4), Vector2(-1201.4, 492.4), Vector2(-1197.8, 501.8), Vector2(-1235.0, 514.6)],
]


func build() -> void:
	var flat := Kit.tool()
	var st := Kit.tool()
	var summer := Kit.tool()
	for v in VENTS:
		_vent(st, v)
	for r in RED_STRIPS:
		_strip(flat, r[0], r[1], r[2])
	var along: Vector2 = (COURT[1] - COURT[0]).normalized()
	for k: int in COURT[3]:
		var off: Vector2 = Vector2(-along.y, along.x) * (k - (COURT[3] - 1) * 0.5) * (COURT[2] + COURT[4])
		_strip(flat, COURT[0] + off, COURT[1] + off, COURT[2])
	for b in BLUE_BAYS:
		_bays(flat, b[0], b[1], b[2], b[3])
	for c in CARPETS:
		_carpet(summer, c, false)
	for c in FRAMES:
		_carpet(summer, c, true)
	pour(flat, false, "PalaceForecourtGround", ANCHOR)
	pour(st, false, "PalaceForecourt", ANCHOR)
	pour_summer(summer, false, "PalaceFlowerCarpets", ANCHOR)


func _at(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, map.terrain_height(p.x, p.y) + y, p.y)


## The point (s, t) of a four-cornered field, 0..1 east and south.
static func _in(c: Array, s: float, t: float) -> Vector2:
	return (c[0] as Vector2).lerp(c[1], s).lerp((c[3] as Vector2).lerp(c[2], s), t)


func _quad(st: SurfaceTool, c: Array, s0: float, s1: float, t0: float, t1: float, y: float, colour: Color) -> void:
	Kit.face(st, [_at(_in(c, s0, t0), y), _at(_in(c, s1, t0), y), _at(_in(c, s1, t1), y), _at(_in(c, s0, t1), y)], Vector3.UP, colour)


## A vent field: dark, with rows of light slats that stand in two blocks of four columns.
func _vent(st: SurfaceTool, c: Array) -> void:
	for j in 4:
		_quad(st, c, 0.0, 1.0, j / 4.0, (j + 1) / 4.0, 0.36, VENT_DARK)
	const ROWS := 9
	const COLS := 5
	for j in ROWS:
		for i in COLS:
			var s := (i + 0.5) / COLS
			var t := (j + 0.5) / ROWS
			var a := (_in(c, s + 0.05, t) - _in(c, s - 0.05, t)).normalized()
			var w := _in(c, float(i) / COLS, t).distance_to(_in(c, float(i + 1) / COLS, t)) * 0.8
			Props.obox(st, _at(_in(c, s, t), 0.5), Basis(Vector3(a.x, 0, a.y), Vector3.UP, Vector3(-a.y, 0, a.x)), Vector3(w, 0.34, 0.36), VENT_SLAT)


func _strip(st: SurfaceTool, a: Vector2, b: Vector2, width: float) -> void:
	var along := (b - a).normalized()
	var side := Vector2(-along.y, along.x) * width * 0.5
	var n := maxi(1, roundi(a.distance_to(b) / 5.0))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		Kit.face(st, [_at(p - side, LIFT), _at(q - side, LIFT), _at(q + side, LIFT), _at(p + side, LIFT)], Vector3.UP, RED_SLAB)


func _bays(st: SurfaceTool, o: Vector2, along: Vector2, count: int, deep: Vector2) -> void:
	const W := 3.6
	const D := 4.8
	for k in count:
		var c := [o + along * k * W, o + along * (k + 1) * W, o + along * (k + 1) * W + deep * D, o + along * k * W + deep * D]
		_quad(st, c, 0.0, 1.0, 0.0, 1.0, LIFT, BLUE_BAY)
		_quad(st, c, 0.0, 0.05, 0.0, 1.0, LIFT + 0.03, WHITE)
		if k == count - 1:
			_quad(st, c, 0.95, 1.0, 0.0, 1.0, LIFT + 0.03, WHITE)
		# the badge, read as a white mark from the air
		_quad(st, c, 0.4, 0.6, 0.3, 0.42, LIFT + 0.03, WHITE)
		_quad(st, c, 0.33, 0.7, 0.46, 0.62, LIFT + 0.03, WHITE)


## A carpet of low flowers: blocks a step high. Solid: dark red and dark leaf with two yellow blocks at opposite corners.
## Framed: a yellow line round a green middle, dark plants outside it.
func _carpet(st: SurfaceTool, c: Array, framed: bool) -> void:
	var along: Vector2 = ((c[1] as Vector2) - c[0]).normalized()
	var length: float = (c[0] as Vector2).distance_to(c[1])
	var depth: float = (c[0] as Vector2).distance_to(c[3])
	var nx := roundi(length / 1.7)
	var nz := roundi(depth / 1.3)
	var bs := Basis(Vector3(along.x, 0, along.y), Vector3.UP, Vector3(-along.y, 0, along.x))
	for i in nx:
		for j in nz:
			var s := (i + 0.5) / nx
			var t := (j + 0.5) / nz
			var ring := mini(mini(i, nx - 1 - i), mini(j, nz - 1 - j))
			var colour := DARK_RED if (i * 3 + j * 5) % 4 else DARK_LEAF
			if framed:
				if ring > 1:
					continue
				colour = YELLOW if ring == 1 and (i * 7 + j) % 6 else colour
			elif ring == 0:
				colour = EDGE_GREEN
			elif (s < 0.36 and t > 0.52) or (s > 0.62 and t < 0.5):
				colour = YELLOW
			var h := 0.3 + 0.07 * ((i + j * 2) % 3)
			Props.obox(st, _at(_in(c, s, t), h * 0.5 + 0.05), bs, Vector3(length / nx * 0.98, h, depth / nz * 0.98), colour.lerp(Color.WHITE, 0.04 * ((i * 5 + j) % 3)))
