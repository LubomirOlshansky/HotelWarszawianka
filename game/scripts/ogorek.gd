extends RefCounted
## The sightseeing bus (bus_tour.gd; docs/design/bus-tours.md): the round coach of the sixties everyone in
## Poland calls "ogórek", the cucumber. Cream over bottle green, a split windscreen, two round lamps, small
## roof windows along both edges and the word itself on the roof, where the driving camera reads it. No badge.
## `build` draws it onto three models.gd Shapes (the body, the head lamps, the tail lamps), in the car's own
## frame (the front is -Z), so models.gd `player_meshes` gives it like any car: three draw calls.
## The shapes are untyped: models.gd preloads this script, so they can't be named here.

## Half the bus's width and length (m): the body, and car.gd's collision box while it is driven.
const HALF := Vector2(1.15, 4.0)
## Written on the roof, for the view from above.
const NAME := "OGÓREK"

## models.gd's part codes (check_bus_tours.gd holds them equal).
const FIXED := 1.0
const LIT_WINDOW := 5.0
const LIT_SIGN := 6.0
const HERO := 8.0

const CREAM := Color("#f0e4c4")
const GREEN := Color("#1f5a40")
const CHROME := Color("#c9ccd0")
const DARK := Color("#26282c")
const GLASS := Color("#34404e")
const ROOF_GLASS := Color("#5d7f8c")
const LAMP_RIM := Color("#e6e6e2")

## The body's outline from the sill to the middle of the roof, half of it: (across, up).
const RIB: Array[Vector2] = [Vector2(1.08, 0.36), Vector2(1.15, 0.72), Vector2(1.15, 1.3), Vector2(1.09, 2.2), Vector2(0.92, 2.6),
		Vector2(0.55, 2.84), Vector2(0.0, 2.92)]
## The ribs along the bus, front to back: (z, width share, how far its top leans in, how far its top sinks).
const RIBS: Array[Vector4] = [Vector4(-3.98, 0.72, 0.62, 0.34), Vector4(-3.8, 0.9, 0.5, 0.16), Vector4(-3.42, 0.985, 0.25, 0.04), Vector4(-2.9, 1.0, 0.0, 0.0),
		Vector4(2.9, 1.0, 0.0, 0.0), Vector4(3.5, 0.97, -0.22, 0.06), Vector4(3.84, 0.86, -0.42, 0.2), Vector4(3.98, 0.7, -0.52, 0.36)]
const BELT := 2          # RIB's index of the window line
const EAVE := 3          # ... and of the windows' top
const AXLES := [-2.35, 2.1]
const WHEEL_R := 0.5
## The word on the roof: a pixel of it (m), its middle's height.
const WORD_PX := 0.115
const WORD_Y := 2.945


static func _fin(colour: Color, part := FIXED, y := 0.0) -> Array:
	return [colour, Vector2(part, y)]


## Point `j` of rib `i`, on side `sgn`. The lean grows from the window line up.
static func _at(i: int, j: int, sgn: float) -> Vector3:
	var r := RIBS[i]
	var up := clampf((RIB[j].y - RIB[BELT].y) / (RIB[-1].y - RIB[BELT].y), 0.0, 1.0)
	return Vector3(RIB[j].x * r.y * sgn, RIB[j].y - r.w * up * up, r.x + r.z * up)


## A pane on the side between ribs' z `z0` and `z1` (the straight part), from share `v0` to `v1` of strip `j`.
static func _side_face(j: int, sgn: float, z0: float, z1: float) -> Array:
	var low := RIB[j]
	var high := RIB[j + 1]
	return [Vector3(low.x * sgn, low.y, z0), Vector3(low.x * sgn, low.y, z1), Vector3(high.x * sgn, high.y, z1), Vector3(high.x * sgn, high.y, z0),
			Vector3(sgn, 0.3 if j > EAVE - 1 else 0.05, 0.0)]


## The face across the front (`front`) or the back between RIB rows `j` and `j + 1`.
static func _end_face(front: bool, j: int) -> Array:
	var i := 0 if front else RIBS.size() - 1
	return [_at(i, j, -1.0), _at(i, j, 1.0), _at(i, j + 1, 1.0), _at(i, j + 1, -1.0), Vector3(0.0, 0.2, -1.0 if front else 1.0)]


## `word`: the letters' pixel rectangles (models.gd `_text_rects`), `width` pixels wide; `crowd`: models.gd
## `passengers`, which seats people behind a pane.
static func build(s: RefCounted, heads: RefCounted, tails: RefCounted, word: Array[Rect2i], width: int, crowd: Callable) -> void:
	var cream := _fin(CREAM, HERO, 0.45)
	var green := _fin(GREEN, HERO, 0.75)
	var chrome := _fin(CHROME)
	var dark := _fin(DARK)
	var lit := _fin(GLASS, LIT_WINDOW)
	for i in RIBS.size() - 1:
		for j in RIB.size() - 1:
			for sgn: float in [-1.0, 1.0]:
				var mid := (_at(i, j, sgn) + _at(i + 1, j + 1, sgn)) * 0.5
				s.quad(_at(i, j, sgn), _at(i + 1, j, sgn), _at(i + 1, j + 1, sgn), _at(i, j + 1, sgn), green if j < BELT else cream,
						Vector3(mid.x, (mid.y - 1.3) * (1.0 if j >= EAVE else 0.1), (mid.z - signf(mid.z) * 2.9) if absf(mid.z) > 2.9 else 0.0))
	for front: bool in [true, false]:
		for j in RIB.size() - 1:
			var f := _end_face(front, j)
			s.quad(f[0], f[1], f[2], f[3], green if j < BELT else cream, f[4])
	# The windows: six a side with cream posts between them, and the small ones along the edge of the roof.
	for sgn: float in [-1.0, 1.0]:
		var band := _side_face(BELT, sgn, -2.9, 2.9)
		for k in 6:
			s.pane(band, k / 6.0 + 0.012, (k + 1) / 6.0 - 0.012, 0.1, 0.94, lit)
			crowd.call(s, band, k / 6.0 + 0.02, (k + 1) / 6.0 - 0.02, 0.1, 0.61, 31 + k * 7 + int(sgn))
		var edge := _side_face(EAVE, sgn, -2.7, 2.7)
		for k in 6:
			s.pane(edge, k / 6.0 + 0.025, (k + 1) / 6.0 - 0.025, 0.22, 0.86, _fin(ROOF_GLASS, LIT_WINDOW))
		# The rounded corners' own glass.
		for e in [[1, 2], [2, 3], [4, 5], [5, 6]]:
			var c := [_at(e[0], BELT, sgn), _at(e[1], BELT, sgn), _at(e[1], EAVE, sgn), _at(e[0], EAVE, sgn), Vector3(sgn, 0.0, -0.6 if e[0] < 3 else 0.6)]
			s.pane(c, 0.06, 0.94, 0.12, 0.92, lit)
		# The bright line under the windows, a thin one over the sill.
		s.pane(_side_face(1, sgn, -2.9, 2.9), 0.0, 1.0, 0.9, 1.0, chrome)
		s.pane(_side_face(0, sgn, -1.7, 1.45), 0.0, 1.0, 0.1, 0.22, chrome)
		for z: float in AXLES:
			s.arch(sgn * (HALF.x + 0.008), sgn, z, WHEEL_R - 0.03, WHEEL_R + 0.1, 0.36, dark, 6)
			s.wheel(Vector3(sgn * (HALF.x - 0.13), WHEEL_R * cos(PI / 10.0), z), WHEEL_R, 0.3, 10, sgn, _fin(Color("#2a2a2e")), _fin(CREAM), 0, false, 0.6)
	# The door, behind the front axle on the right: two leaves.
	for z: float in [-1.28, -0.72]:
		s.side_rect(HALF.x + 0.02, 1.0, 0.42, 1.24, z - 0.26, z + 0.26, _fin(GREEN.darkened(0.25)))
		s.side_rect(HALF.x + 0.026, 1.0, 0.72, 1.18, z - 0.19, z + 0.19, lit)
	# The face: the split windscreen, the lit board over it, the round grille, bumper and lamps.
	var screen := _end_face(true, BELT)
	s.pane(screen, 0.03, 0.485, 0.1, 0.95, _fin(GLASS))
	s.pane(screen, 0.515, 0.97, 0.1, 0.95, _fin(GLASS))
	s.pane(_end_face(true, EAVE), 0.2, 0.8, 0.12, 0.9, _fin(Color("#f0c674"), LIT_SIGN))
	var nose := _end_face(true, 1)
	s.pane(nose, 0.3, 0.7, 0.05, 0.62, chrome, 0.02)
	for k in 3:
		s.pane(nose, 0.33, 0.67, 0.1 + k * 0.17, 0.2 + k * 0.17, dark, 0.03)
	s.box(Vector3(0.0, 0.47, -4.0), Vector3(1.75, 0.15, 0.16), chrome, true)
	s.box(Vector3(0.0, 0.47, 4.0), Vector3(1.7, 0.15, 0.16), chrome, true)
	s.pane(_end_face(false, BELT), 0.08, 0.92, 0.2, 0.9, lit)
	for sgn: float in [-1.0, 1.0]:
		_disc(s, Vector3(sgn * 0.68, 0.93, -4.0), 0.2, -1.0, _fin(LAMP_RIM))
		_disc(heads, Vector3(sgn * 0.68, 0.93, -4.02), 0.155, -1.0, _fin(Color.WHITE))
		tails.box(Vector3(sgn * 0.68, 0.95, 4.0), Vector3(0.14, 0.26, 0.06), _fin(Color.WHITE))
		# Mirrors on stalks: a coach's ears.
		s.box(Vector3(sgn * 1.2, 1.95, -3.62), Vector3(0.22, 0.05, 0.05), dark, true)
		s.box(Vector3(sgn * 1.32, 1.8, -3.62), Vector3(0.08, 0.38, 0.2), dark, true)
	# The roof: a hatch at each end, and the word along it, read from the left.
	for z: float in [-2.55, 2.55]:
		s.box(Vector3(0.0, 2.95, z), Vector3(0.8, 0.1, 0.5), _fin(CREAM.darkened(0.12), HERO, 0.3))
	var green_word := _fin(GREEN, HERO, 0.9)
	for r: Rect2i in word:
		var z0 := (width * 0.5 - r.position.x) * WORD_PX
		var z1 := z0 - r.size.x * WORD_PX
		var x0 := (r.position.y - 4.0) * WORD_PX
		var x1 := x0 + r.size.y * WORD_PX
		s.quad(Vector3(x0, WORD_Y, z0), Vector3(x0, WORD_Y, z1), Vector3(x1, WORD_Y, z1), Vector3(x1, WORD_Y, z0), green_word, Vector3.UP)


static func _disc(s: RefCounted, at: Vector3, r: float, way: float, f: Array) -> void:
	for k in range(1, 9):
		var a := TAU * k / 10.0
		var b := TAU * (k + 1) / 10.0
		s.tri(at + Vector3(r, 0, 0), at + Vector3(cos(a) * r, sin(a) * r, 0), at + Vector3(cos(b) * r, sin(b) * r, 0), f, Vector3(0, 0, way))
