extends "res://scripts/landmarks/shared.gd"
## The PEPEO ŻUBR bank tower at Grzybowska 53/57 (site `pepeo_tower`), built whole from photos
## (docs/landmarks/specs/pepeo_tower.md): a pale stone shaft with green ribbon windows that steps
## in at the top, a green glass grid down its east side, and a low terraced stone base.
##
## Plan coordinates (u, v) are metres from the outline's north-west corner: u east along Grzybowska,
## v south into the block. Heights are over the ground at the foot.

const PZ_ORIGIN := Vector2(-2450.1, -9.6)
const PZ_ANGLE := 0.2497  # the block's turn: Grzybowska runs a little north of east here

const PZ_STONE := Color("#cdd2d5")
const PZ_PANEL := Color("#c3c7c8")  # the roof block and the panel bands
const PZ_DARK := Color("#4b4a45")  # polished dark stone: the street corners, the strip up the west face
## The pane material keeps only a seventh of a pane's own colour under its sky, so these are far
## brighter than the green the glass reads as (#2f7067, paler where the blinds are down).
const PZ_GLASS := Color("#12d69c")
const PZ_GLASS_PALE := Color("#8dffe0")
const PZ_BOX := Color("#55988b")  # the court's glass box
const PZ_FRAME := Color("#a9b8b0")
const PZ_FIN := Color("#3f9a80")
const PZ_FIN_LINE := Color("#b4d6c8")
const PZ_ROOF := Color("#8b8578")
const PZ_COPING := Color("#b7c9c4")
const PZ_METAL := Color("#a9b3ba")
const PZ_CANOPY := Color("#878f94")
const PZ_LOUVRE := Color("#3a3d3f")
const PZ_TURQUOISE := Color("#7cc6bf")
const PZ_NAME := Color("#2c3f86")
const PZ_PLANT := Color("#7f8485")
const PZ_LEAF := Color("#4f6b3a")

const PZ_FLOOR := 3.44
const PZ_ROW_0 := 12.2  # sill of the lowest ribbon of the shaft; the next is a floor up
const PZ_ROWS := 14
const PZ_ROW_H := 1.8
const PZ_BASE := 11.4  # the low wings' roofs
const PZ_WING := 18.3  # the two wings that run west from the shaft
const PZ_FIN_TOP := 58.0
const PZ_SHAFT := 67.5
const PZ_UPPER := 75.5
const PZ_CROWN := 82.2


## Local (u, v) as world plan metres; the fronts move the kit's own frame, this one stays.
func _pz(u: float, v: float) -> Vector2:
	return PZ_ORIGIN + Vector2(cos(PZ_ANGLE), -sin(PZ_ANGLE)) * u + Vector2(sin(PZ_ANGLE), cos(PZ_ANGLE)) * v


func _pz_ring(pts: Array) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for p: Vector2 in pts:
		ring.append(_pz(p.x, p.y))
	return kit_ccw(ring)


func _pz_rect(u0: float, u1: float, v0: float, v1: float) -> PackedVector2Array:
	return _pz_ring([Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)])


## Turns the kit to one wall: `side` n/s (the wall's v is `at`) or w/e (its u is `at`), from `c0`
## to `c1` along it. Every part on it then counts from the wall's left end, seen from outside.
func _pz_side(side: String, at: float, c0: float, c1: float) -> float:
	var w := 0.0
	match side:
		"n": w = kit_front(_pz(c1, at), _pz(c0, at))
		"s": w = kit_front(_pz(c0, at), _pz(c1, at))
		"w": w = kit_front(_pz(at, c0), _pz(at, c1))
		"e": w = kit_front(_pz(at, c1), _pz(at, c0))
	kit_night("office_rows")
	return w


## A block of stone with its flat roof and a pale coping line along the edge.
func _pz_block(ring: PackedVector2Array, y0: float, y1: float, col := PZ_STONE, roof := PZ_ROOF) -> void:
	_prism(ring, y0, y1, col, roof, M_STONE, M_STONE)
	_ring_slab(ring, y1 - 0.3, y1 + 0.12, 0.06, PZ_COPING)


## A row of slim upright windows centred on `at` (metres along the wall).
func _pz_slits(at: Array, y: float, h: float, hw := 0.24) -> void:
	for c: float in at:
		_kquad(c - hw, c + hw, y, y + h, _face + 0.04, PZ_GLASS, _lit(c, y))


func _build_pepeo_tower(s: Dictionary) -> void:
	var zone: PackedVector2Array = s["zone"][0]
	_g = _ground_under(zone)
	var g := _g
	_collide(zone)
	_pz_base(g)
	_pz_wings(g)
	_pz_shaft(g)
	_pz_fin(g)
	_pz_crown(g)


## The base: the dark street corners, the recessed entrance front under a stone band on Grzybowska,
## the two-storey stone wing to the west and south, and the garage side.
func _pz_base(g: float) -> void:
	var foot := g - 1.0
	var top := g + PZ_BASE
	# North-west corner: dark polished stone with five tall slits under a band of pale panels.
	_prism(_pz_rect(0.0, 8.5, 0.0, 8.5), foot, g + 9.8, PZ_DARK, Color(0, 0, 0, 0), M_STONE)
	_pz_block(_pz_rect(0.0, 8.5, 0.0, 8.5), g + 9.8, g + 14.9, PZ_PANEL)
	_pz_side("w", 0.0, 0.0, 8.5)
	_pz_slits([1.9, 3.1, 4.3, 5.5, 6.7], g + 3.0, 4.2, 0.28)
	for k in 5:
		_kquad(0.0, 8.5, g + 10.6 + k * 0.75, g + 10.68 + k * 0.75, 0.03, PZ_PANEL.darkened(0.18))
	_kquad(0.0, 8.5, g + 13.7, g + 14.6, 0.05, PZ_DARK)
	_pz_side("n", 0.0, 0.0, 8.5)
	_kquad(0.0, 8.5, g + 6.0, g + 9.8, 0.03, PZ_STONE)  # on Grzybowska the pale stone comes down to the canopy
	kit_ribbon(0.3, 8.2, g + PZ_ROW_0, PZ_ROW_H, 1.6, PZ_FRAME, PZ_GLASS)
	# The street front: glass set back under a long stone band, on a row of slim piers.
	_prism(_pz_rect(8.5, 49.5, 3.0, 8.5), foot, g + 8.0, PZ_DARK, Color(0, 0, 0, 0), M_STONE)
	_prism(_pz_rect(8.5, 52.7, 0.0, 3.0), g + 8.0, top, PZ_STONE, PZ_ROOF, M_STONE, M_STONE)
	_soffit(_pz_rect(8.5, 49.5, 0.0, 3.0), g + 8.0, PZ_STONE.darkened(0.3))
	_prism(_pz_rect(49.5, 52.7, 0.0, 3.0), foot, g + 8.0, PZ_STONE, Color(0, 0, 0, 0), M_STONE)
	for k in 6:
		_prism(_pz_rect(14.0 + k * 6.0, 14.7 + k * 6.0, 0.3, 1.0), foot, g + 8.0, PZ_STONE, Color(0, 0, 0, 0), M_STONE)
	_pz_side("n", 3.0, 8.5, 49.5)
	for k in 7:
		var lit_bays: Array[int] = []
		if k == 1:
			lit_bays.assign([0, 1])  # the entrance hall
		kit_curtain(0.8 + k * 5.7, 5.6 + k * 5.7, g + 0.5, g + 7.6, 2.4, 3.5, PZ_GLASS if k != 1 else PZ_BOX, PZ_DARK, PZ_FRAME, lit_bays)
	# The entrance canopy: one pale sheet that swells out over the pavement.
	var sheet := _pz_ring([Vector2(8.0, 0.2), Vector2(6.8, -1.6), Vector2(10.5, -3.0), Vector2(16.0, -3.3),
			Vector2(21.5, -2.6), Vector2(25.5, -0.8), Vector2(26.0, 0.2)])
	_prism(sheet, g + 5.4, g + 6.0, PZ_CANOPY, PZ_CANOPY, M_STONE, M_STONE)
	_soffit(sheet, g + 5.4, PZ_CANOPY.darkened(0.45))
	# The stone body behind and to the south.
	var body := _pz_ring([Vector2(0.0, 8.5), Vector2(52.7, 8.5), Vector2(52.7, 27.0), Vector2(31.0, 27.0),
			Vector2(31.0, 33.0), Vector2(0.0, 33.0)])
	_pz_block(body, foot, top)
	var east := _pz_ring([Vector2(56.1, 0.0), Vector2(61.0, 0.0), Vector2(61.0, 27.0), Vector2(52.7, 27.0),
			Vector2(52.7, 26.5), Vector2(56.1, 26.5)])
	_pz_block(east, foot, top)
	_pz_side("n", 0.0, 56.1, 61.0)
	_kquad(0.0, 4.9, foot, top - 0.4, 0.03, PZ_DARK)
	_pz_side("e", 61.0, 0.0, 27.0)
	kit_ribbon(3.5, 23.0, g + 6.4, 1.9, 1.7, PZ_FRAME, PZ_GLASS)
	_kquad(0.0, 27.0, foot, g + 1.6, 0.03, PZ_DARK)
	# West front of the low wing: two rows of windows with three slits between them.
	_pz_side("w", 0.0, 8.5, 33.0)
	for y: float in [2.6, 6.6]:
		kit_ribbon(0.6, 7.6, g + y, 1.9, 1.2, PZ_FRAME, PZ_GLASS)
		_pz_slits([9.4, 10.6, 11.8], g + y - 0.3, 2.4)
		kit_ribbon(14.0, 23.2, g + y, 1.9, 1.2, PZ_FRAME, PZ_GLASS)
	_pz_side("s", 33.0, 0.0, 31.0)
	for y: float in [2.6, 6.6]:
		kit_ribbon(4.6, 11.0, g + y, 1.9, 1.2, PZ_FRAME, PZ_GLASS)
		_pz_slits([12.6, 13.8, 15.0, 16.2], g + y - 0.3, 2.4)
		kit_ribbon(17.8, 29.0, g + y, 1.9, 1.2, PZ_FRAME, PZ_GLASS)
	_pz_side("e", 31.0, 27.0, 33.0)
	for y: float in [2.3, 6.3]:
		_pz_slits([1.6, 3.0, 4.4], g + y, 2.6)
	# South side under the shaft: two rows, the garage door, a dark plinth.
	_pz_side("s", 27.0, 31.0, 61.0)
	for y: float in [3.4, 7.2]:
		kit_ribbon(1.0, 3.8, g + y, 1.9, 1.3, PZ_FRAME, PZ_GLASS)
		kit_ribbon(6.4, 14.2, g + y, 1.9, 1.3, PZ_FRAME, PZ_GLASS)
		kit_ribbon(15.0, 21.6, g + y, 1.9, 1.3, PZ_FRAME, PZ_GLASS)
	kit_ribbon(25.4, 26.6, g + 7.0, 2.2, 1.2, PZ_FRAME, PZ_GLASS_PALE)
	_pz_slits([24.0, 26.0], g + 3.2, 2.0, 0.4)
	_kquad(6.4, 14.2, g, g + 2.7, 0.04, PZ_METAL)
	_kquad(15.0, 30.0, foot, g + 2.0, 0.03, PZ_DARK)


## What stands on the base west of the shaft: two wings with a turquoise court between them, the
## metal-roofed hood that leans out over the west front, and the round-cornered room to the south.
func _pz_wings(g: float) -> void:
	var low := g + PZ_BASE
	var top := g + PZ_WING
	# North wing, along Grzybowska: two rows run on from the shaft's.
	_pz_block(_pz_rect(8.5, 28.0, 0.5, 8.5), g + 8.0, top)
	_pz_side("w", 8.5, 0.5, 8.5)
	kit_ribbon(0.5, 7.5, top - 2.6, PZ_ROW_H, 1.4, PZ_FRAME, PZ_GLASS)
	# South wing.
	_pz_block(_pz_rect(9.5, 28.0, 18.5, 26.5), low, top)
	_pz_side("s", 26.5, 9.5, 28.0)
	kit_ribbon(1.0, 2.0, g + PZ_ROW_0 + PZ_FLOOR, PZ_ROW_H, 1.0, PZ_FRAME, PZ_GLASS)
	kit_ribbon(2.9, 3.9, g + PZ_ROW_0 + PZ_FLOOR, PZ_ROW_H, 1.0, PZ_FRAME, PZ_GLASS)
	kit_ribbon(5.4, 18.4, g + PZ_ROW_0 + PZ_FLOOR, PZ_ROW_H, 1.6, PZ_FRAME, PZ_GLASS_PALE)
	_pz_side("n", 18.5, 12.0, 28.0)
	kit_ribbon(4.5, 14.0, low + 1.6, 2.4, 1.6, PZ_FRAME, PZ_GLASS)
	# The court: a turquoise gallery along the north wing and a glass box against the shaft.
	_prism(_pz_rect(12.0, 28.0, 8.5, 11.3), low, g + 16.4, PZ_TURQUOISE, PZ_TURQUOISE, M_STONE, M_STONE)
	_pz_side("s", 11.3, 12.0, 28.0)
	kit_ribbon(3.0, 5.0, low + 1.4, 1.6, 1.0, PZ_FRAME, PZ_GLASS)
	kit_ribbon(7.0, 11.0, low + 1.4, 1.6, 1.0, PZ_FRAME, PZ_GLASS)
	_prism(_pz_rect(24.4, 28.0, 13.0, 17.0), low, g + 15.6, PZ_BOX, PZ_TURQUOISE, M_STONE, M_STONE)
	_pz_hood(low, g + 20.0, top)
	# The room with the quarter-round window, and the planter in its corner.
	var room := [Vector2(19.5, 26.5), Vector2(19.5, 32.9), Vector2(25.5, 32.9)]
	for k in range(1, 6):
		var a := PI * 0.5 * (1.0 - k / 5.0)
		room.append(Vector2(25.5 + 5.0 * cos(a), 27.0 + 5.9 * sin(a)))
	room.append(Vector2(30.5, 26.5))
	_pz_block(_pz_ring(room), low, g + 15.2)
	for k in 5:
		var a: Vector2 = room[2 + k]
		var b: Vector2 = room[3 + k]
		var w := kit_front(_pz(a.x, a.y), _pz(b.x, b.y))
		kit_night("office_rows")
		kit_curtain(0.0, w, low + 0.7, g + 14.8, 0.9, 2.0, PZ_GLASS_PALE, PZ_FIN, PZ_FRAME)
	_prism(_pz_rect(28.4, 30.8, 30.6, 32.8), low, low + 0.7, PZ_LEAF, PZ_LEAF, M_STONE, M_STONE)
	_pz_side("s", 32.9, 19.5, 25.5)
	_kquad(0.9, 5.1, low + 1.0, low + 2.0, 0.04, PZ_LOUVRE)


## The hood over the west front: its face leans back, its metal roof falls towards the court, dark
## louvres in the face.
func _pz_hood(y0: float, y_front: float, y_back: float) -> void:
	var foot_n := _pz(2.2, 7.9)
	var foot_s := _pz(2.2, 19.4)
	var head_n := _pz(3.8, 8.9)
	var head_s := _pz(3.8, 18.4)
	var back_n := _pz(12.0, 8.9)
	var back_s := _pz(12.0, 18.4)
	var west := _pz(0.0, 0.0) - _pz(1.0, 0.0)
	var south := _pz(0.0, 1.0) - _pz(0.0, 0.0)
	var up := func(p: Vector2, y: float) -> Vector3: return Vector3(p.x, y, p.y)
	var keep := _mode
	_mode = M_STONE
	var out := Vector3(west.x, 0.19, west.y).normalized()
	_quad(up.call(foot_n, y0), up.call(foot_s, y0), up.call(head_s, y_front), up.call(head_n, y_front), out, PZ_PANEL)
	_quad(up.call(foot_s, y0), up.call(back_s, y0), up.call(back_s, y_back), up.call(head_s, y_front),
			Vector3(south.x, 0.0, south.y), PZ_PANEL.darkened(0.12))
	_quad(up.call(back_n, y0), up.call(foot_n, y0), up.call(head_n, y_front), up.call(back_n, y_back),
			Vector3(-south.x, 0.0, -south.y), PZ_PANEL.darkened(0.12))
	_quad(up.call(back_s, y0), up.call(back_n, y0), up.call(back_n, y_back), up.call(back_s, y_back),
			Vector3(-west.x, 0.0, -west.y), PZ_PANEL)
	var tilt := Vector3(-west.x * (y_front - y_back), 8.2, -west.y * (y_front - y_back)).normalized()
	_quad(up.call(head_n, y_front), up.call(head_s, y_front), up.call(back_s, y_back), up.call(back_n, y_back), tilt, PZ_METAL)
	# Seams up the roof, then the louvres on the leaning face: [from, to] along it, foot, top (0..1).
	for k in range(1, 6):
		var t := k / 6.0
		var side := south * 0.05
		var a := head_n.lerp(head_s, t)
		var b := back_n.lerp(back_s, t)
		_quad(up.call(a - side, y_front + 0.04), up.call(a + side, y_front + 0.04), up.call(b + side, y_back + 0.04),
				up.call(b - side, y_back + 0.04), tilt, PZ_METAL.darkened(0.25))
	for bar: Vector4 in [Vector4(0.2, 0.8, 0.02, 0.24), Vector4(0.2, 0.8, 0.6, 0.67), Vector4(0.2, 0.8, 0.73, 0.8),
			Vector4(0.2, 0.8, 0.86, 0.93)]:
		var pts: Array[Vector3] = []
		for q: Vector2 in [Vector2(bar.x, bar.z), Vector2(bar.y, bar.z), Vector2(bar.y, bar.w), Vector2(bar.x, bar.w)]:
			var p: Vector2 = foot_n.lerp(foot_s, q.x).lerp(head_n.lerp(head_s, q.x), q.y)
			pts.append(up.call(p, lerpf(y0, y_front, q.y)) + out * 0.05)
		_quad(pts[0], pts[1], pts[2], pts[3], out, PZ_LOUVRE)
	_mode = keep


## The shaft: one stone body, green ribbons on every floor, three thin window lines above them. It
## steps in twice on the east side only; the west face is one plane to the top.
func _pz_shaft(g: float) -> void:
	_pz_block(_pz_rect(28.0, 52.7, 0.5, 26.5), g + 8.0, g + PZ_SHAFT)
	_pz_block(_pz_rect(28.0, 49.6, 0.5, 26.5), g + PZ_SHAFT, g + PZ_UPPER)
	var slit := PZ_GLASS
	var low := g + 61.9
	var mid := g + 66.0
	var high := g + 71.2
	_pz_side("s", 26.5, 28.0, 52.7)
	for k in PZ_ROWS:
		kit_ribbon(0.3, 24.5, g + PZ_ROW_0 + PZ_FLOOR * k, PZ_ROW_H, 2.25, PZ_FRAME, _pz_tone(k))
	kit_ribbon(0.3, 24.4, low, 0.8, 6.2, PZ_FRAME, slit)
	kit_ribbon(0.3, 24.4, mid, 0.8, 6.2, PZ_FRAME, slit)
	kit_ribbon(0.3, 18.8, high, 0.8, 6.2, PZ_FRAME, slit)
	# North: the lowest two rows run on along the wing to the street corner.
	_pz_side("n", 0.5, 8.5, 52.7)
	for k in PZ_ROWS:
		kit_ribbon(0.2, 43.6 if k < 2 else 24.4, g + PZ_ROW_0 + PZ_FLOOR * k, PZ_ROW_H, 2.7, PZ_FRAME, _pz_tone(k + 3))
	kit_ribbon(0.3, 24.4, low, 0.8, 6.2, PZ_FRAME, slit)
	kit_ribbon(0.3, 24.4, mid, 0.8, 6.2, PZ_FRAME, slit)
	# West: the dark stone strip parts the rows in two.
	_pz_side("w", 28.0, 0.5, 26.5)
	_kquad(11.5, 14.0, g + PZ_BASE, g + 60.6, 0.12, PZ_DARK)
	for k in range(2, PZ_ROWS):
		kit_ribbon(0.3, 11.3, g + PZ_ROW_0 + PZ_FLOOR * k, PZ_ROW_H, 2.25, PZ_FRAME, _pz_tone(k + 1))
		kit_ribbon(14.2, 25.7, g + PZ_ROW_0 + PZ_FLOOR * k, PZ_ROW_H, 2.25, PZ_FRAME, _pz_tone(k + 2))
	kit_ribbon(0.3, 25.7, low, 0.8, 6.2, PZ_FRAME, slit)
	kit_ribbon(0.3, 25.7, mid, 0.8, 6.2, PZ_FRAME, slit)
	kit_ribbon(14.2, 25.7, high, 0.8, 6.2, PZ_FRAME, slit)
	# East, over the glass and on the step above.
	_pz_side("e", 52.7, 0.5, 26.5)
	kit_ribbon(0.3, 25.7, g + PZ_FIN_TOP + 0.5, 1.5, 1.75, PZ_FRAME, PZ_GLASS)
	kit_ribbon(0.5, 9.5, low + 0.6, 0.8, 6.2, PZ_FRAME, slit)
	kit_ribbon(17.0, 25.5, low + 0.6, 0.8, 6.2, PZ_FRAME, slit)
	_pz_side("e", 49.6, 0.5, 26.5)
	kit_ribbon(3.6, 23.0, high, 0.8, 6.2, PZ_FRAME, slit)


## A floor's glass: now and then the blinds are down and it reads paler.
func _pz_tone(k: int) -> Color:
	return PZ_GLASS_PALE if k % 5 == 2 else PZ_GLASS


## The green glass down the east side: a real grid of pale bars over dark panes.
func _pz_fin(g: float) -> void:
	var y0 := g + PZ_BASE
	var y1 := g + PZ_FIN_TOP
	var skin := M_SKIN + float(S_DARK) / 16.0
	_prism(_pz_rect(52.7, 56.1, 0.5, 26.5), g - 1.0, y1, PZ_FIN, PZ_ROOF, skin, M_STONE)
	_ring_slab(_pz_rect(52.7, 56.1, 0.5, 26.5), y1 - 0.3, y1 + 0.12, 0.1, PZ_COPING)
	for wall: Array in [["e", 56.1, 0.5, 26.5, 12, y0], ["s", 26.5, 52.7, 56.1, 2, y0], ["n", 0.5, 52.7, 56.1, 2, g]]:
		var w := _pz_side(wall[0], wall[1], wall[2], wall[3])
		var n: int = wall[4]
		var foot: float = wall[5]
		for k in n + 1:
			var c := clampf(w * k / n, 0.1, w - 0.1)
			_kquad(c - 0.1, c + 0.1, foot, y1, 0.06, PZ_FIN_LINE)
		var rows := roundi((y1 - foot) / 2.29)
		for k in range(1, rows):
			var y := lerpf(foot, y1, float(k) / rows)
			_kquad(0.0, w, y - 0.1, y + 0.1, 0.035, PZ_FIN_LINE)


## The crown: a stone box round the open plant deck, the bank's name on all four sides, and the
## bison's outline standing on the west edge.
func _pz_crown(g: float) -> void:
	var y0 := g + PZ_UPPER
	var y1 := g + PZ_CROWN
	var ring := _pz_rect(31.3, 46.4, 3.0, 23.0)
	var deck := _pz_rect(31.7, 46.0, 3.4, 22.6)
	_prism(ring, y0, y1, PZ_PANEL, Color(0, 0, 0, 0), M_STONE)
	_strip(deck, ring, y1, PZ_COPING)
	_cap(deck, y1 - 1.6, PZ_ROOF.darkened(0.25))
	for i in deck.size():
		var a := deck[i]
		var b := deck[(i + 1) % deck.size()]
		_wall(a, b, y1 - 1.6, y1, -_out(deck, a, b), PZ_PANEL.darkened(0.3))
	for r: Rect2 in [Rect2(33, 5, 5, 4), Rect2(40, 5, 4, 7), Rect2(33, 12, 4, 7), Rect2(39.5, 15, 5, 5)]:
		_prism(_pz_rect(r.position.x, r.end.x, r.position.y, r.end.y), y1 - 1.6, y1 - 0.2, PZ_PLANT, PZ_PLANT.lightened(0.15), M_STONE, M_STONE)
	for wall: Array in [["w", 31.3, 3.0, 23.0], ["s", 23.0, 31.3, 46.4], ["e", 46.4, 3.0, 23.0], ["n", 3.0, 31.3, 46.4]]:
		var mid := _pz_side(wall[0], wall[1], wall[2], wall[3]) * 0.5
		kit_letters("PEPEO", mid, y0 + 3.75, 2.2, PZ_NAME, M_LAMP)
		kit_letters("ŻUBR", mid, y0 + 0.6, 2.2, PZ_NAME, M_LAMP)
	# The west sign panel ends in a dark slot before the crown's south end.
	_pz_side("w", 31.3, 3.0, 23.0)
	_kquad(16.4, 17.3, y0, y1 - 0.1, 0.05, PZ_LOUVRE)
	# The bison, an open outline 7 m long, seen from both sides.
	for turn in 2:
		if turn == 0:
			_pz_side("w", 31.5, 3.6, 10.6)
		else:
			_pz_side("e", 31.5, 3.6, 10.6)
		for i in PZ_BISON.size():
			var a: Vector2 = PZ_BISON[i]
			var b: Vector2 = PZ_BISON[(i + 1) % PZ_BISON.size()]
			if turn == 1:
				a.x = 7.0 - a.x
				b.x = 7.0 - b.x
			_kdiag(a.x, y1 + a.y, b.x, y1 + b.y, 0.26, 0.08 + 0.04 * (i % 2), PZ_NAME)
	kit_aviation([Vector3(_pz(31.5, 22.8).x, y1 + 0.22, _pz(31.5, 22.8).y), Vector3(_pz(46.2, 3.2).x, y1 + 0.22, _pz(46.2, 3.2).y)])


## The bison's outline, head to the left: horn, hump, back, tail, legs, belly, beard (metres).
const PZ_BISON := [Vector2(0.3, 1.9), Vector2(0.9, 2.5), Vector2(1.9, 3.3), Vector2(3.0, 3.5), Vector2(4.4, 2.8), Vector2(6.0, 2.7),
		Vector2(6.7, 2.1), Vector2(6.7, 0.0), Vector2(5.9, 0.0), Vector2(5.6, 1.2), Vector2(3.2, 1.0), Vector2(2.8, 0.0),
		Vector2(2.1, 0.0), Vector2(1.8, 1.0), Vector2(0.9, 0.5), Vector2(0.4, 1.0)]
