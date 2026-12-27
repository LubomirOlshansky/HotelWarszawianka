extends "res://scripts/place.gd"
## The skatepark in the corner of Park Świętokrzyski by Marszałkowska (the route pass of F's first quests,
## 2026-12-25), as it stood in August 2026: a deck of weathered boards with a concrete slab and two quarter pipes,
## three round pits, four concrete domes on dark pads, a long painted wall with its steel frame, painted ledges,
## and behind the wall the theatre site's white cabins, stacked in two. In Lato people skate and sit on the ledges.
## By it: the white utility hut with its painted sides, the big black board behind it, and the grey granite cubes of
## the metro at the Świętokrzyska corner. The words and pictures on the walls are our own, never copied from a photo.
## Everything is poured. The frame: u along the wall (east), v away from it (south; the deck lies at v < 0).

const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")
const Kit := preload("res://scripts/place_kit.gd")

const ANCHOR := Vector2(-1100.0, -10.0)
## The west end of the wall and the way it runs.
const ORIGIN := Vector2(-1136.0, 7.8)
const ALONG := Vector2(0.9481, -0.3180)
const LENGTH := 78.5
const DEPTH := 18.0
## How far the boards lie over the ground (the map's lawn there is a grass drape of its own).
const DECK := 0.16
const PAD := 0.26

const BOARDS: Array[Color] = [Color("#8d8176"), Color("#877b70"), Color("#92867b"), Color("#8a7e74")]
const CONCRETE := Color("#b9b6ae")
const CONCRETE_LIGHT := Color("#d6d2c8")
const CONCRETE_DARK := Color("#8f8d88")
const PAD_GREY := Color("#5c6066")
const PIT_WALL := Color("#3f4247")
const STEEL := Color("#8d9498")
const INK := Color("#16171b")
const WHITE := Color("#f2f1ec")
const GRANITE := Color("#85878a")
const GRANITE_JOINT := Color("#75777b")
## The fills behind the words, one after another along the wall.
const PAINT: Array[Color] = [Color("#d8432f"), Color("#4fb6d8"), Color("#f2c230"), Color("#8f6fd0"), Color("#ef8fc0"), Color("#58b368"), Color("#e8762c"), Color("#d9d6cd")]

const WALL_H := 2.7
const WALL_T := 0.56
## The painted wall from west to east: [length, ground, letters, word]. Our own words: food, birds, the city.
const PANELS: Array[Array] = [
	[9.0, "#8d8f92", "#f2f1ec", "ZIMNY"], [9.0, "#2b2c45", "#f7a8c8", "PYZA"], [9.5, "#1f5a45", "#e8452c", "KAWKA"],
	[8.0, "#e58a2b", "#16171b", "DZIK"], [10.0, "#5a2f6e", "#5fc6d8", "SYRENA"], [8.5, "#d9d6cd", "#2f62b8", "LODY"],
	[9.5, "#17181c", "#f2c230", "KEBAB"], [8.0, "#2f7f8c", "#f2f1ec", "WWA"],
]
## The back of each panel, the site's corrugated steel: [ground, letters, word].
const BACKS: Array[Array] = [
	["#c7c4bb", "#d8432f", "CZE!"], ["#1f5a45", "#f0c23a", "PYZY"], ["#30366b", "#f7a8c8", "WISŁA"], ["#1f5a45", "", ""],
	["#d9803a", "#f2f1ec", "TRAM"], ["#256650", "", ""], ["#1f5a45", "", ""], ["#2f7f8c", "#f2d13a", "WAWA"],
]
## [u, v, radius of the pad, radius of the dome]
const DOMES: Array[Array] = [[50.0, -4.6, 2.6, 1.0], [56.5, -12.6, 4.0, 1.9], [63.5, -6.0, 4.0, 1.9], [70.5, -13.0, 3.7, 1.6]]
## [u, v, radius]
const PITS: Array[Array] = [[27.5, -5.4, 3.6], [32.5, -13.2, 4.0], [42.0, -9.6, 3.8]]

## The yard's fence, from the wall round to the wall; the gate is in the piece YARD_GATE.
const YARD: Array[Vector2] = [Vector2(-1123.4, 4.6), Vector2(-1119.2, 16.6), Vector2(-1109.8, 13.0), Vector2(-1099.0, 10.4), Vector2(-1092.0, 30.4),
	Vector2(-1071.2, 22.8), Vector2(-1080.0, -9.6)]
const YARD_GATE := 4

var _xf: Transform3D


func build() -> void:
	_xf = _frame(ORIGIN, ALONG)
	var flat := Kit.tool()
	var st := Kit.tool()
	var summer := Kit.tool()
	_deck(flat)
	_slab(flat, st)
	for p in PITS:
		_pit(flat, p[0], p[1], p[2])
	for d in DOMES:
		_disc(flat, d[0], d[1], d[2], PAD, PAD_GREY)
		_dome(st, d[0], d[1], d[3])
	_wall(st)
	_ledge(st, 5.0, 13.0, -1.5)
	_ledge(st, 36.5, 46.5, -1.5)
	_cabins(st)
	_yard(st)
	_hut(st)
	_board(st)
	_granite(st, Vector2(-1072.5, -103.85), Vector2(0.947, -0.323), Vector2(5.2, 8.6), 6.7)
	_granite(st, Vector2(-1088.2, -102.4), Vector2(0.951, -0.31), Vector2(4.4, 4.9), 5.2)
	_people(summer)
	pour(flat, false, "SkateparkGround", ANCHOR)
	pour(st, true, "Skatepark", ANCHOR)
	pour_summer(summer, true, "SkateparkPeople", ANCHOR)


# --- the kit ------------------------------------------------------------------------------------

## The frame at `at` on the ground: x along `a`, z to its right (south for an `a` that runs east).
func _frame(at: Vector2, a: Vector2) -> Transform3D:
	return Transform3D(Basis(Vector3(a.x, 0, a.y), Vector3.UP, Vector3(-a.y, 0, a.x)), Vector3(at.x, map.terrain_height(at.x, at.y), at.y))


## The point (u, v) of the skatepark, `y` over the ground there.
func _at(u: float, v: float, y := 0.0) -> Vector3:
	var p := _xf * Vector3(u, 0, v)
	return Vector3(p.x, map.terrain_height(p.x, p.z) + y, p.z)


func _obox(st: SurfaceTool, u: float, v: float, y: float, size: Vector3, colour: Color) -> void:
	Props.obox(st, _at(u, v, y), _xf.basis, size, colour)


## A flat patch that follows the ground.
func _patch(st: SurfaceTool, u0: float, u1: float, v0: float, v1: float, y: float, colour: Color) -> void:
	Kit.face(st, [_at(u0, v0, y), _at(u1, v0, y), _at(u1, v1, y), _at(u0, v1, y)], Vector3.UP, colour)


func _disc(st: SurfaceTool, u: float, v: float, r: float, y: float, colour: Color) -> void:
	const N := 18
	var mid := _at(u, v, y)
	st.set_color(colour)
	st.set_uv(Vector2(Models.FIXED, 0.0))
	st.set_normal(Vector3.UP)
	for k in N:
		var a := TAU * k / N
		var b := TAU * (k + 1) / N
		st.add_vertex(mid)
		st.add_vertex(_at(u + cos(a) * r, v + sin(a) * r, y))
		st.add_vertex(_at(u + cos(b) * r, v + sin(b) * r, y))


## A body a car stops at.
func _block(at: Vector3, basis: Basis, size: Vector3) -> void:
	part(Kit.solid("SkateparkCollider%d" % get_child_count(), at, basis, size))


# --- the deck -----------------------------------------------------------------------------------

## Boards across the deck, a metre to a strip, in four weathered browns; the slab's place stays open.
func _deck(st: SurfaceTool) -> void:
	var n := roundi(LENGTH)
	for i in n:
		var u0 := i * LENGTH / n
		var u1 := (i + 1) * LENGTH / n
		for k in 6:
			var v0 := -DEPTH + k * DEPTH / 6.0
			_patch(st, u0, u1, v0, v0 + DEPTH / 6.0, DECK, BOARDS[(i * 5 + (k / 2) * 3 + i / 3) % 4])
	# the deck's edge beam
	for i in 8:
		var u := (i + 0.5) * LENGTH / 8.0
		_patch(st, u - LENGTH / 16.0, u + LENGTH / 16.0, -DEPTH - 0.45, -DEPTH, DECK, CONCRETE_DARK)


## The concrete slab at the west end with a quarter pipe at each side and two ledges between them.
func _slab(flat: SurfaceTool, st: SurfaceTool) -> void:
	for i in 4:
		_patch(flat, 2.5 + i * 4.75, 2.5 + (i + 1) * 4.75, -16.0, -3.4, PAD, CONCRETE if i % 2 == 0 else Color("#b2afa7"))
	_quarter(st, 3.0, 1.0, -15.5, -4.0)
	_quarter(st, 21.0, -1.0, -15.5, -4.0)
	_obox(st, 12.0, -12.4, 0.4, Vector3(4.2, 0.9, 0.9), CONCRETE_LIGHT)
	_obox(st, 12.4, -7.0, 0.4, Vector3(5.2, 0.9, 0.8), Color("#c9584a"))


## A quarter pipe with its back at `u`, its curve facing `s` (1 east, -1 west), from v0 to v1.
func _quarter(st: SurfaceTool, u: float, s: float, v0: float, v1: float) -> void:
	const H := 1.45
	const RUN := 2.6
	const TOP := 0.7
	const N := 5
	var x := _xf.basis.x * s
	var a := _at(u, v0, 0.0)
	var b := _at(u, v1, 0.0)
	var prev := Vector2(TOP, H)
	Kit.face(st, [a + Vector3.UP * H, b + Vector3.UP * H, b + x * TOP + Vector3.UP * H, a + x * TOP + Vector3.UP * H], Vector3.UP, CONCRETE_LIGHT)
	Kit.face(st, [a - Vector3.UP * 0.3, b - Vector3.UP * 0.3, b + Vector3.UP * H, a + Vector3.UP * H], -x, CONCRETE_DARK)
	for k in N:
		var t := float(k + 1) / N * PI * 0.5
		var next := Vector2(TOP + sin(t) * RUN * 0.5 + RUN * 0.5 * float(k + 1) / N, 0.24 + (H - 0.24) * (1.0 - sin(t)))
		var n := (x * (prev.y - next.y) + Vector3.UP * (next.x - prev.x)).normalized()
		Kit.face(st, [a + x * prev.x + Vector3.UP * prev.y, b + x * prev.x + Vector3.UP * prev.y,
				b + x * next.x + Vector3.UP * next.y, a + x * next.x + Vector3.UP * next.y], n, CONCRETE.lerp(CONCRETE_LIGHT, float(k) / N))
		for side: Array in [[a, -1.0], [b, 1.0]]:
			var o: Vector3 = side[0]
			Kit.face(st, [o + x * prev.x - Vector3.UP * 0.2, o + x * next.x - Vector3.UP * 0.2, o + x * next.x + Vector3.UP * next.y,
					o + x * prev.x + Vector3.UP * prev.y], _xf.basis.z * float(side[1]), Color("#a5a29a"))
		prev = next
	for side: Array in [[a, -1.0], [b, 1.0]]:
		var o: Vector3 = side[0]
		Kit.face(st, [o - Vector3.UP * 0.2, o + x * TOP - Vector3.UP * 0.2, o + x * TOP + Vector3.UP * H, o + Vector3.UP * H],
				_xf.basis.z * float(side[1]), Color("#a5a29a"))
	# the coping and one tag on the back
	Props.obox(st, a.lerp(b, 0.5) + x * TOP + Vector3.UP * (H + 0.02), _xf.basis, Vector3(0.12, 0.12, v1 - v0), STEEL)
	_block(a.lerp(b, 0.5) + x * 0.6 + Vector3.UP * 0.65, _xf.basis, Vector3(1.2, 1.3, v1 - v0))


## A round pit sunk into the boards. The ground can't be cut, so its far inner wall is painted as a dark crescent
## on the side away from the player's camera (which looks north-west).
func _pit(st: SurfaceTool, u: float, v: float, r: float) -> void:
	_disc(st, u, v, r + 0.25, PAD, CONCRETE_DARK)
	_disc(st, u, v, r, PAD + 0.03, PIT_WALL)
	_disc(st, u + 0.28, v + 0.42, r - 0.5, PAD + 0.06, Color("#74787c"))
	for k in 5:  # paint on the inner wall
		var a := PI * (0.95 + k * 0.17)
		var c: Color = [Color("#3fa04a"), Color("#e8e6df"), Color("#d2453a"), Color("#3f7fd0"), Color("#e8b93a")][k]
		var p := Vector2(u, v) + Vector2.from_angle(a) * (r - 0.36)
		var t := Vector2.from_angle(a + PI * 0.5) * 0.55
		var o := Vector2.from_angle(a) * 0.17
		Kit.face(st, [_at(p.x - t.x - o.x, p.y - t.y - o.y, PAD + 0.09), _at(p.x + t.x - o.x, p.y + t.y - o.y, PAD + 0.09),
				_at(p.x + t.x + o.x, p.y + t.y + o.y, PAD + 0.09), _at(p.x - t.x + o.x, p.y - t.y + o.y, PAD + 0.09)], Vector3.UP, c)


func _dome(st: SurfaceTool, u: float, v: float, r: float) -> void:
	const N := 10
	const M := 3
	var o := _at(u, v, 0.1)
	var point := func(i: int, j: int) -> Vector3:
		var a := TAU * i / N
		var e := PI * 0.5 * j / M
		return Vector3(cos(a) * cos(e) * r, sin(e) * r * 0.72, sin(a) * cos(e) * r)
	for i in N:
		for j in M:
			var q: Array[Vector3] = [point.call(i, j), point.call(i + 1, j), point.call(i + 1, j + 1), point.call(i, j + 1)]
			var n := (q[0] + q[1] + q[2] + q[3]).normalized()
			for k in 4:
				q[k] += o
			Kit.face(st, q, n, CONCRETE_LIGHT if (i + j) % 3 else Color("#cbc7bc"))
	# a small tag on its south side
	Props.obox(st, o + Vector3(0.25, r * 0.36, r * 0.86), Basis.IDENTITY, Vector3(r * 0.5, 0.16, 0.12), INK)
	if r > 1.2:
		_block(o + Vector3.UP * r * 0.3, Basis.IDENTITY, Vector3(r * 1.2, r * 0.7, r * 1.2))


# --- the wall -----------------------------------------------------------------------------------

func _wall(st: SurfaceTool) -> void:
	var u := 1.5
	var north := -_xf.basis.z
	var south := _xf.basis.z
	for k in PANELS.size():
		var row: Array = PANELS[k]
		var w: float = row[0]
		var ground := Color(row[1])
		_obox(st, u + w * 0.5, 0.0, WALL_H * 0.5 - 0.15, Vector3(w, WALL_H + 0.3, WALL_T), ground)
		# the back is the green corrugated steel of the site's fence, ribs every couple of metres
		_obox(st, u + w * 0.5, WALL_T * 0.5 + 0.06, WALL_H * 0.5 - 0.1, Vector3(w, WALL_H, 0.12), Color(BACKS[k][0]))
		var ribs := int(w / 1.6)
		for i in ribs:
			_obox(st, u + (i + 0.5) * w / ribs, WALL_T * 0.5 + 0.16, WALL_H * 0.5 - 0.1, Vector3(0.12, WALL_H - 0.1, 0.12), Color("#184a38"))
		var skin := WALL_T * 0.5 + 0.25
		if BACKS[k][2] != "":
			var back := Kit.word_width(BACKS[k][2], 0.29)
			_spray(st, u + w * 0.5, skin, 1.0, mini(int((w - 1.3) / 0.3), int((back + 1.8) / 0.3)), PAINT[(k + 3) % 8], k)
			Kit.word(st, BACKS[k][2], _at(u + (w - back) * 0.5, skin + 0.07, 0.3), _xf.basis.x, south, 0.29, Color(BACKS[k][1]))
		else:
			_spray(st, u + w * 0.3, skin, 1.0, 10, PAINT[(k + 4) % 8], k)
			_spray(st, u + w * 0.74, skin, 1.0, 9, PAINT[(k + 1) % 8], k + 1)
		_obox(st, u + w * 0.5, 0.0, WALL_H + 0.06, Vector3(w, 0.12, WALL_T + 0.2), STEEL)
		var px := 0.27
		var wide := Kit.word_width(row[3], px)
		if wide > w - 0.8:
			px *= (w - 0.8) / wide
			wide = w - 0.8
		# read from the north, so the word starts at its east end
		_spray(st, u + w * 0.5, -WALL_T * 0.5, -1.0, mini(int((w - 1.3) / 0.3), int((wide + 1.8) / 0.3)), PAINT[k], k + 2)
		var start := _at(u + w * 0.5 + wide * 0.5, -WALL_T * 0.5 - 0.07, 0.35)
		Kit.word(st, row[3], start, -_xf.basis.x, north, px, Color(row[2]), INK if ground.get_luminance() > 0.12 else WHITE)
		# the steel frame before the wall
		_obox(st, u, -WALL_T * 0.5 - 0.75, 1.5, Vector3(0.1, 3.1, 0.1), STEEL)
		u += w
	_obox(st, u, -WALL_T * 0.5 - 0.75, 1.5, Vector3(0.1, 3.1, 0.1), STEEL)
	_obox(st, 1.5 + (u - 1.5) * 0.5, -WALL_T * 0.5 - 0.75, 3.0, Vector3(u - 1.5, 0.1, 0.1), STEEL)
	for i in 3:
		var part_len := (u - 1.5) / 3.0
		_block(_at(1.5 + (i + 0.5) * part_len, 0.05, WALL_H * 0.5), _xf.basis, Vector3(part_len, WALL_H, WALL_T + 0.3))


## A sprayed fill 2.4 m high round `u` on the wall's south (`side` 1) or north (-1) face.
func _spray(st: SurfaceTool, u: float, v: float, side: float, wide: int, colour: Color, seed: int) -> void:
	Kit.blob(st, _at(u - side * wide * 0.15, v, 0.2), _xf.basis.x * side, _xf.basis.z * side, Vector2i(wide, 8), 0.3, colour, seed)


## A long low box to grind on, painted in patches.
func _ledge(st: SurfaceTool, u0: float, u1: float, v: float) -> void:
	const COLOURS: Array[String] = ["#c74f86", "#3b8f6a", "#d9d5cb", "#4a63b8", "#d2703a"]
	var n := roundi((u1 - u0) / 1.6)
	for i in n:
		_obox(st, lerpf(u0, u1, (i + 0.5) / n), v, 0.35, Vector3((u1 - u0) / n, 0.8, 0.8), Color(COLOURS[i % 5]))
	_obox(st, (u0 + u1) * 0.5, v, 0.79, Vector3(u1 - u0 + 0.1, 0.09, 0.9), CONCRETE)


# --- round it -----------------------------------------------------------------------------------

## The theatre site's cabins behind the wall: white boxes, two storeys, a stair at the west end of the gallery, a flag
## at the east end; behind the pits, as in the photo.
func _cabins(st: SurfaceTool) -> void:
	const L := 6.05
	const W := 2.45
	const H := 2.7
	for row in 2:
		for i in 6:
			for s in 2:
				var u := 30.0 + i * (W + 0.06)
				var v := 5.0 + row * (L + 0.1)
				var y := 0.1 + s * (H + 0.05)
				_obox(st, u, v, y + H * 0.5, Vector3(W, H, L), Color("#eef0ef") if (i + s) % 2 else Color("#e2e6e6"))
				_obox(st, u, v, y + H, Vector3(W + 0.06, 0.14, L + 0.06), Color("#b9c1c4"))
				if row == 1:  # a window or a door to the yard
					var door := s == 0 and i % 3 == 1
					_obox(st, u, v + L * 0.5 + 0.02, y + (1.1 if door else 1.55), Vector3(0.95 if door else 1.4, 2.1 if door else 1.05, 0.1),
							Color("#8fa3ad") if door else Color("#43586a"))
	# the gallery and the stair on the yard side
	_obox(st, 36.3, 15.0, 2.86, Vector3(15.0, 0.14, 1.3), Color("#9aa2a6"))
	for k in 6:
		_obox(st, 29.4 + k * 2.75, 15.55, 3.4, Vector3(0.08, 1.1, 0.08), STEEL)
		_obox(st, 29.4 + k * 2.75, 15.55, 1.4, Vector3(0.1, 2.8, 0.1), STEEL)
	_obox(st, 36.3, 15.55, 3.95, Vector3(15.0, 0.08, 0.08), STEEL)
	for k in 8:
		_obox(st, 28.5 - k * 0.42, 15.0, 2.7 - k * 0.34, Vector3(0.44, 0.1, 1.2), Color("#9aa2a6"))
	_obox(st, 46.0, 3.0, 4.6, Vector3(0.12, 9.4, 0.12), WHITE)
	_obox(st, 46.6, 3.0, 7.6, Vector3(1.1, 3.0, 0.06), Color("#3a4a9c"))
	_block(_at(36.2, 8.1, 2.7), _xf.basis, Vector3(15.0, 5.4, 12.3))


## The theatre site's yard behind the wall: a steel fence with a gate on the lane side, sand, pallets and a skip.
func _yard(st: SurfaceTool) -> void:
	for k in YARD.size() - 1:
		var a := YARD[k]
		var b := YARD[k + 1]
		var length := a.distance_to(b)
		var n := maxi(1, roundi(length / 3.4))
		for i in n:
			if k == YARD_GATE and (i == 2 or i == 3):
				continue
			var mid := a.lerp(b, (i + 0.5) / n)
			var xf := _frame(mid, (b - a) / length)
			Props.obox(st, xf * Vector3(0, 1.05, 0), xf.basis, Vector3(length / n - 0.08, 2.0, 0.08), Color("#c9ced0") if (i + k) % 3 else Color("#b4bbbe"))
			Props.obox(st, xf * Vector3(length / n * 0.5, 1.1, 0), xf.basis, Vector3(0.1, 2.3, 0.14), STEEL)
			_block(xf * Vector3(0, 1.0, 0), xf.basis, Vector3(length / n, 2.0, 0.3))
	for p: Array in [[-1082.0, 21.5, 2.6, 1.7, "#c8a873"], [-1078.6, 22.6, 1.9, 1.2, "#8d8780"]]:
		Kit.bush(st, _ground(p[0], p[1]), p[2], p[3], Color(p[4]))
	for p: Array in [[-1111.0, 3.0, 3], [-1109.2, 2.4, 2], [-1113.4, 5.2, 4]]:
		var xf := _frame(Vector2(p[0], p[1]), ALONG)
		for j in int(p[2]):
			Props.obox(st, xf * Vector3(0, 0.22 + j * 0.36, 0), xf.basis, Vector3(1.3, 0.24, 1.0), Color("#b98f5c") if j % 2 == 0 else Color("#cfd2d0"))
	var skip := _frame(Vector2(-1095.0, 14.6), ALONG)
	Props.obox(st, skip * Vector3(0, 0.75, 0), skip.basis, Vector3(4.2, 1.3, 2.0), Color("#d98a2b"))
	Props.obox(st, skip * Vector3(0, 1.42, 0), skip.basis, Vector3(3.8, 0.12, 1.6), Color("#6d655c"))
	_block(skip * Vector3(0, 0.8, 0), skip.basis, Vector3(4.2, 1.5, 2.0))


func _ground(x: float, z: float) -> Vector3:
	return Vector3(x, map.terrain_height(x, z), z)


## The white utility hut north-east of the deck (the map draws it as a small grey house): new panels with our own
## paint, a louvre and a flat roof slab.
func _hut(st: SurfaceTool) -> void:
	var xf := _frame(Vector2(-1075.95, -38.0), Vector2(0.9717, -0.2362))
	const W := 6.5
	const D := 6.1
	const H := 2.9
	Props.obox(st, xf * Vector3(0, H * 0.5 - 0.1, 0), xf.basis, Vector3(W, H, D), Color("#e6e3da"))
	Props.obox(st, xf * Vector3(0, H + 0.1, 0), xf.basis, Vector3(W + 0.4, 0.26, D + 0.4), Color("#c9c6bd"))
	var s := xf.basis.z
	var e := xf.basis.x
	Kit.blob(st, xf * Vector3(-2.85, 0.3, D * 0.5), e, s, Vector2i(19, 8), 0.3, Color("#f3a9cf"), 1)
	var w := Kit.word_width("PTAK", 0.24)
	Kit.word(st, "PTAK", xf * Vector3(-w * 0.5, 0.65, D * 0.5 + 0.07), e, s, 0.24, Color("#d9569b"))
	w = Kit.word_width("PĄK", 0.29)
	Kit.word(st, "PĄK", xf * Vector3(W * 0.5, 0.35, w * 0.5), -s, e, 0.29, INK, Color("#9ed0e8"))
	w = Kit.word_width("PRAGA", 0.2)
	Kit.word(st, "PRAGA", xf * Vector3(w * 0.5, 0.6, -D * 0.5), -e, -s, 0.2, INK, Color("#9ed0e8"))
	Kit.word(st, "OK", xf * Vector3(-W * 0.5, 0.7, -1.6), s, -e, 0.24, Color("#3fa04a"))


## The big empty board behind the hut, black, with four lamps on its top.
func _board(st: SurfaceTool) -> void:
	var xf := _frame(Vector2(-1086.0, -65.0), Vector2(0.951, -0.31))
	Props.obox(st, xf * Vector3(0, 3.7, 0), xf.basis, Vector3(12.0, 5.4, 1.4), Color("#23262b"))
	for s: float in [-1.0, 1.0]:
		Props.obox(st, xf * Vector3(s * 6.05, 3.7, 0), xf.basis, Vector3(0.18, 5.6, 1.6), Color("#d8d9d6"))
		Props.obox(st, xf * Vector3(s * 4.0, 0.5, 0), xf.basis, Vector3(0.5, 1.4, 1.2), Color("#4a4d50"))
	Props.obox(st, xf * Vector3(0, 6.51, 0), xf.basis, Vector3(12.2, 0.16, 1.6), Color("#d8d9d6"))
	Kit.word(st, "HEJ", xf * Vector3(2.6, 4.4, 0.7), xf.basis.x, xf.basis.z, 0.16, WHITE)
	for k in 4:
		var x := -4.5 + k * 3.0
		Props.beam(st, xf * Vector3(x, 6.5, 0.6), xf * Vector3(x, 7.2, 1.7), 0.09, 0.09, STEEL)
		Props.obox(st, xf * Vector3(x, 7.2, 1.8), xf.basis, Vector3(0.45, 0.2, 0.3), Color("#3a3d40"))
	_block(xf * Vector3(0, 3.2, 0), xf.basis, Vector3(12.0, 6.4, 1.4))


## A plain granite box of the metro (stairs and air shafts inside): smooth, nearly square slabs, no window.
func _granite(st: SurfaceTool, at: Vector2, along: Vector2, size: Vector2, h: float) -> void:
	var xf := _frame(at, along)
	var rows := roundi(h / 1.1)
	Props.obox(st, xf * Vector3(0, h * 0.5 - 0.1, 0), xf.basis, Vector3(size.x, h + 0.1, size.y), GRANITE)
	for r in rows - 1:
		Props.obox(st, xf * Vector3(0, h * (r + 1.0) / rows, 0), xf.basis, Vector3(size.x + 0.06, 0.05, size.y + 0.06), GRANITE_JOINT)
	var across := roundi(size.x / 1.45)
	for i in across - 1:
		Props.obox(st, xf * Vector3(size.x * ((i + 1.0) / across - 0.5), h * 0.5, 0), xf.basis, Vector3(0.05, h - 0.1, size.y + 0.1), GRANITE_JOINT)
	across = roundi(size.y / 1.45)
	for i in across - 1:
		Props.obox(st, xf * Vector3(0, h * 0.5, size.y * ((i + 1.0) / across - 0.5)), xf.basis, Vector3(size.x + 0.1, h - 0.1, 0.05), GRANITE_JOINT)
	Props.obox(st, xf * Vector3(0, h, 0), xf.basis, Vector3(size.x - 0.5, 0.2, size.y - 0.5), Color("#9b9da0"))


# --- people (Lato) --------------------------------------------------------------------------------

func _people(st: SurfaceTool) -> void:
	# skaters: [u, v, height, heading, shirt, trousers]
	for p: Array in [[8.0, -9.5, 0.24, 1.7, "#d8432f", "#2b3a55"], [19.4, -8.0, 1.0, -1.4, "#f2d13a", "#2b2c2f"],
			[15.5, -13.8, 0.24, 1.2, "#f2efe8", "#4a4f3a"], [37.0, -15.4, 0.18, 2.0, "#3b8f5a", "#2b2c2f"], [47.5, -13.0, 0.18, -1.1, "#7a4fa8", "#c9b38c"]]:
		var b := Basis(Vector3.UP, float(p[3]))
		var o := _at(p[0], p[1], p[2])
		Props.obox(st, o + Vector3.UP * 0.1, b, Vector3(0.24, 0.06, 0.85), INK)
		for z: float in [-0.27, 0.27]:
			Props.obox(st, o + b * Vector3(0, 0.03, z), b, Vector3(0.2, 0.08, 0.1), Color("#e8e2d0"))
		Props.add_person(st, Transform3D(b.rotated(Vector3.UP, PI * 0.45), o + Vector3.UP * 0.13), Color(p[4]), Color(p[5]))
	# the ones who watch, on the ledges and by the wall
	var spots := []
	for p: Array in [[24.5, -2.0, 0.3], [25.6, -2.3, -0.8], [49.0, -1.7, 0.2], [60.0, -13.6, 1.0], [61.0, -13.0, -2.2], [73.5, -4.0, 0.6]]:
		var o := _at(p[0], p[1], DECK)
		spots.append([o.x, o.z, p[2], o.y, false])
	Props.add_standers(st, spots, 87)
	for p: Array in [[7.5, 0], [8.4, 1], [40.0, 2], [43.6, 3]]:
		var c: Color = [Color("#e57aa0"), Color("#2f6fb5"), Color("#e0b23a"), Color("#d8432f")][p[1]]
		_sitting(st, p[0], -1.72, 0.84, c)


## A person sitting on a ledge, facing the deck.
func _sitting(st: SurfaceTool, u: float, v: float, y: float, shirt: Color) -> void:
	for x: float in [-0.11, 0.11]:
		_obox(st, u + x, v - 0.2, y + 0.09, Vector3(0.16, 0.17, 0.5), Color("#2b3a55"))
		_obox(st, u + x, v - 0.44, y - 0.25, Vector3(0.15, 0.62, 0.16), Color("#2b3a55"))
	_obox(st, u, v, y + 0.42, Vector3(0.42, 0.6, 0.26), shirt)
	_obox(st, u, v, y + 0.88, Vector3(0.24, 0.27, 0.24), Color("#e0b596"))
	_obox(st, u, v + 0.03, y + 1.04, Vector3(0.26, 0.12, 0.27), Color("#3a2a20"))
