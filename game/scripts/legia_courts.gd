extends "res://scripts/place.gd"
## The club's grounds west of Stadion Leguminy (F, 2026-12-24, the Legia and Torwar reel): the tennis courts
## and the two training pitches. Ten courts: the centre one and the lower row are hard, the upper row is
## clay. In Lato they lie open with their nets, benches and green windscreens; in Zima each of the three
## groups stands under a white air dome, as the club puts them up from October to April (its own page, read
## 2026-12-24). The pitches have their lines, goals, dugouts and four tall floodlight masts all year.
## The stands and houses are the site `legia_tennis` (landmarks/lazienkowska.gd).
## Everything is poured. The frame of a group: u along the row (east), v towards the canal (south).

const Models := preload("res://scripts/models.gd")

const ANCHOR := Vector2(965.0, 1540.0)

const CLAY := Color("#b8623d")
const CLAY_IN := Color("#c26c45")
const HARD := Color("#3f7d6a")
const HARD_IN := Color("#3a6c9c")
const LINE := Color("#f3f3ec")
const NET := Color("#33403c")
const SCREEN := Color("#1f6e53")
const DOME: Array[Color] = [Color("#f1ede4"), Color("#e6e1d6")]
const LIFT := 0.09
## The cell of a drape, metres.
const CELL := 5.0

## The three groups: middle, u direction, half size (the ground a dome covers), [court middles along u], colours,
## the dome's height. A court is 10.97 x 23.77 m.
const GROUPS: Array[Dictionary] = [
	{"at": Vector2(916.6, 1548.6), "a": Vector2(0.99851, 0.05457), "half": Vector2(15.0, 20.4), "courts": [0.0], "hard": true, "h": 9.0},
	{"at": Vector2(990.3, 1538.2), "a": Vector2(0.99851, 0.05457), "half": Vector2(33.0, 18.4), "courts": [-24.6, -8.2, 8.2, 24.6], "hard": false, "h": 9.5},
	{"at": Vector2(987.6, 1578.6), "a": Vector2(0.99851, 0.05457), "half": Vector2(32.6, 19.0), "courts": [-24.2, -8.1, 8.1, 24.2], "hard": true, "h": 10.5},
]
## The training pitches: middle, the long axis, half size.
const PITCHES: Array[Array] = [
	[Vector2(993.1, 1450.9), Vector2(-0.0872, 0.9962), Vector2(33.5, 52.0)],
	[Vector2(914.3, 1445.2), Vector2(-0.0872, 0.9962), Vector2(33.0, 50.0)],
]
const MASTS: Array[Vector2] = [Vector2(951.0, 1507.6), Vector2(959.6, 1391.0), Vector2(875.4, 1500.8), Vector2(1030.2, 1512.0)]
const MAST_H := 31.0


func build() -> void:
	var flat := _tool()
	var st := _tool()
	var summer := _tool()
	var winter := _tool()
	for g: Dictionary in GROUPS:
		_courts(flat, st, summer, g)
		_dome(winter, g)
	for p: Array in PITCHES:
		_pitch(summer, st, p[0], p[1], p[2])
	for m in MASTS:
		_mast(st, m)
	pour(flat, false, "LegiaCourts", ANCHOR)
	pour(st, true, "LegiaCourtsThings", ANCHOR)
	pour_summer(summer, false, "LegiaCourtsSummer", ANCHOR)
	pour_winter(winter, true, "LegiaDomes", ANCHOR)


func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _ground(p: Vector2) -> float:
	return map.terrain_height(p.x, p.y)


## The frame at `at` on the ground: x along `a`, z to its right (south for an a that runs east).
func _frame(at: Vector2, a: Vector2) -> Transform3D:
	return Transform3D(Basis(Vector3(a.x, 0, a.y), Vector3.UP, Vector3(-a.y, 0, a.x)), Vector3(at.x, _ground(at), at.y))


## The frame of a group of courts: level, on the highest ground under it, because a court is flat and the
## meadow under it is not (the grass came through the clay).
func _level(at: Vector2, a: Vector2, half: Vector2) -> Transform3D:
	var xf := _frame(at, a)
	var top := -INF
	for i in 9:
		for j in 9:
			var p := xf * Vector3((i / 4.0 - 1.0) * (half.x + 1.0), 0, (j / 4.0 - 1.0) * (half.y + 1.0))
			top = maxf(top, _ground(Vector2(p.x, p.z)))
	xf.origin.y = top
	return xf


## A rectangle that follows the ground, for the big pitches.
func _drape(st: SurfaceTool, xf: Transform3D, x0: float, x1: float, z0: float, z1: float, y: float, col: Color) -> void:
	var nx := maxi(1, ceili((x1 - x0) / CELL))
	var nz := maxi(1, ceili((z1 - z0) / CELL))
	st.set_color(col)
	st.set_uv(Vector2(Models.FIXED, 0.0))
	st.set_normal(Vector3.UP)
	for i in nx:
		for j in nz:
			var q: Array[Vector3] = []
			for c: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
				var p := xf * Vector3(lerpf(x0, x1, float(c[0]) / nx), 0, lerpf(z0, z1, float(c[1]) / nz))
				q.append(Vector3(p.x, _ground(Vector2(p.x, p.z)) + y, p.z))
			for k: int in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(q[k])


## A rectangle on the ground of a frame, seen from above.
func _rect(st: SurfaceTool, xf: Transform3D, x0: float, x1: float, z0: float, z1: float, y: float, col: Color) -> void:
	st.set_color(col)
	st.set_uv(Vector2(Models.FIXED, 0.0))
	Models.box_face(st, xf * Vector3((x0 + x1) * 0.5, y, (z0 + z1) * 0.5), xf.basis.x * absf(x1 - x0) * 0.5, xf.basis.z * absf(z1 - z0) * 0.5, Vector3.UP)


func _box(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector3, col: Color, part_id := Models.FIXED) -> void:
	st.set_color(col)
	st.set_uv(Vector2(part_id, 0.0))
	var h := size * 0.5
	for axis in 3:
		for s: float in [-1.0, 1.0]:
			var n: Vector3 = xf.basis[axis] * s
			Models.box_face(st, xf * centre + n * h[axis], xf.basis[(axis + 1) % 3] * h[(axis + 1) % 3], xf.basis[(axis + 2) % 3] * h[(axis + 2) % 3], n)


## A group's floor, courts and lines, and between October and April nothing over them but the dome: the nets,
## benches, umpires' chairs and lamps belong to the summer set.
func _courts(flat: SurfaceTool, st: SurfaceTool, summer: SurfaceTool, g: Dictionary) -> void:
	var half: Vector2 = g["half"]
	var xf := _level(g["at"], g["a"], half)
	var outer := HARD if g["hard"] else CLAY
	var inner := HARD_IN if g["hard"] else CLAY_IN
	_rect(flat, xf, -half.x, half.x, -half.y, half.y, LIFT, outer)
	for cx: float in g["courts"]:
		_rect(flat, xf, cx - 5.485, cx + 5.485, -11.885, 11.885, LIFT + 0.03, inner)
		const W := 0.13
		for x: float in [-5.485, -4.115, 4.115, 5.485]:
			_rect(summer, xf, cx + x - W, cx + x + W, -11.885, 11.885, LIFT + 0.06, LINE)
		for z: float in [-11.885, -6.4, 6.4, 11.885]:
			var w := 5.485 if absf(z) > 7.0 else 4.115
			_rect(summer, xf, cx - w, cx + w, z - W, z + W, LIFT + 0.09, LINE)
		_rect(summer, xf, cx - W, cx + W, -6.4, 6.4, LIFT + 0.06, LINE)
		_box(summer, xf, Vector3(cx, 0.55, 0), Vector3(12.8, 0.8, 0.06), NET)
		_box(summer, xf, Vector3(cx, 1.0, 0), Vector3(12.8, 0.12, 0.09), LINE)
		for x: float in [-6.4, 6.4]:
			_box(summer, xf, Vector3(cx + x, 0.6, 0), Vector3(0.14, 1.2, 0.14), Color("#24473a"))
		# the umpire's chair and a bench each side
		_box(summer, xf, Vector3(cx + 7.2, 1.0, 0), Vector3(0.7, 0.12, 0.7), Color("#e8e4da"))
		_box(summer, xf, Vector3(cx + 7.45, 1.4, 0), Vector3(0.1, 0.8, 0.7), Color("#e8e4da"))
		_box(summer, xf, Vector3(cx + 7.2, 0.5, 0), Vector3(0.5, 0.9, 0.5), Color("#3b4a44"))
		for z: float in [-2.6, 2.6]:
			_box(summer, xf, Vector3(cx + 7.2, 0.45, z), Vector3(0.5, 0.1, 1.7), Color("#8a6a45"))
	# green windscreens at both ends, waist-high boards that stay under the domes' feet
	for s: float in [-1.0, 1.0]:
		_box(summer, xf, Vector3(0, 1.3, s * (half.y - 0.25)), Vector3(half.x * 2.0, 2.0, 0.1), SCREEN)
		_box(st, xf, Vector3(0, -0.35, s * (half.y + 0.15)), Vector3(half.x * 2.0 + 0.4, 1.4, 0.25), Color("#cfd2cc"))
		_box(st, xf, Vector3(s * (half.x + 0.15), -0.35, 0), Vector3(0.25, 1.4, half.y * 2.0), Color("#cfd2cc"))
	if (g["courts"] as Array).size() > 1:
		for k in 3:
			var x := lerpf(-16.4, 16.4, k / 2.0)
			for z: float in [-1.0, 1.0]:
				_box(summer, xf, Vector3(x, 4.0, z * (half.y - 1.2)), Vector3(0.16, 8.0, 0.16), Color("#7d8683"))
				_box(summer, xf, Vector3(x, 8.0, z * (half.y - 1.5)), Vector3(1.6, 0.25, 0.7), Color("#dfe3e0"))


## An air dome over a group: a soft cushion with seams, a door box at one end.
func _dome(st: SurfaceTool, g: Dictionary) -> void:
	var half: Vector2 = g["half"]
	var xf := _level(g["at"], g["a"], half)
	var h: float = g["h"]
	var nu := 12 if half.x > 20.0 else 8
	const NV := 8
	var point := func(i: int, j: int) -> Vector3:
		var a := sin((float(i) / nu - 0.5) * PI)
		var b := sin((float(j) / NV - 0.5) * PI)
		return Vector3(a * half.x, 0.2 + h * pow(maxf(1.0 - pow(absf(a), 3.2), 0.0), 0.55) * pow(maxf(1.0 - pow(absf(b), 2.6), 0.0), 0.55), b * half.y)
	for i in nu:
		for j in NV:
			var q: Array[Vector3] = [point.call(i, j), point.call(i + 1, j), point.call(i + 1, j + 1), point.call(i, j + 1)]
			var n := (q[2] - q[0]).cross(q[1] - q[3])
			n = (n if n.y > 0.0 else -n).normalized()
			st.set_color(DOME[(i + (1 if j == 3 or j == 4 else 0)) % 2])
			st.set_uv(Vector2(Models.FIXED, 0.0))
			st.set_normal(xf.basis * n)
			for t: Array in [[0, 1, 2], [0, 2, 3]]:
				var a := q[t[0]]
				var b := q[t[1]]
				var c := q[t[2]]
				if (b - a).cross(c - a).dot(n) > 0.0:
					var s := b
					b = c
					c = s
				for v in [a, b, c]:
					st.add_vertex(xf * v)
	# a car stops at it; its foot is steep, so a box a little inside the skin will do
	var body := StaticBody3D.new()
	body.name = "LegiaDomeCollider%d" % GROUPS.find(g)
	body.set_meta(&"solid", &"landmark")
	var box := BoxShape3D.new()
	box.size = Vector3(half.x * 2.0 - 1.0, h * 0.6, half.y * 2.0 - 1.0)
	var shape := CollisionShape3D.new()
	shape.shape = box
	body.add_child(shape)
	body.transform = xf * Transform3D(Basis.IDENTITY, Vector3(0, h * 0.3, 0))
	part_winter(body)
	_box(st, xf, Vector3(half.x - 6.0, 1.4, -half.y + 0.3), Vector3(3.2, 2.8, 3.0), SCREEN)
	_box(st, xf, Vector3(-half.x + 5.0, 0.9, half.y - 0.2), Vector3(2.6, 1.8, 1.8), Color("#aab2b0"))


## A training pitch: a real pitch's lines (summer: the snow covers them), two goals, two dugouts.
func _pitch(lines: SurfaceTool, st: SurfaceTool, at: Vector2, along: Vector2, half: Vector2) -> void:
	var a := Vector2(along.y, -along.x)
	var xf := _frame(at, a)
	const W := 0.2
	const Y := 0.1
	for b in 10:  # the mowing
		if b % 2 == 0:
			var z := -half.y + b * half.y / 5.0
			_drape(lines, xf, -half.x, half.x, z, z + half.y / 5.0, Y - 0.03, Color("#6fb04c"))
	for s: float in [-1.0, 1.0]:
		_drape(lines, xf, s * half.x - W, s * half.x + W, -half.y, half.y, Y, LINE)
		_drape(lines, xf, -half.x, half.x, s * half.y - W, s * half.y + W, Y, LINE)
		for area: Vector2 in [Vector2(20.16, 16.5), Vector2(9.16, 5.5)]:
			var inner := s * (half.y - area.y)
			_drape(lines, xf, -area.x, area.x, inner - W, inner + W, Y, LINE)
			for x: float in [-area.x, area.x]:
				_drape(lines, xf, x - W, x + W, minf(inner, s * half.y), maxf(inner, s * half.y), Y, LINE)
		# the goal, 7.3 x 2.4 m with a raked net
		var z := s * half.y
		for x: float in [-3.7, 3.7]:
			_box(st, xf, Vector3(x, 1.25, z), Vector3(0.2, 2.5, 0.2), Color.WHITE)
			_box(st, xf, Vector3(x, 0.1, z + s), Vector3(0.1, 0.1, 2.0), Color("#c9d2cd"))
			_box(st, xf, Vector3(x, 1.2, z + s * 1.9), Vector3(0.08, 2.4, 0.08), Color("#c9d2cd"))
		_box(st, xf, Vector3(0, 2.5, z), Vector3(7.6, 0.2, 0.2), Color.WHITE)
		_box(st, xf, Vector3(0, 2.4, z + s * 1.9), Vector3(7.4, 0.08, 0.08), Color("#c9d2cd"))
		_box(st, xf, Vector3(half.x + 2.2, 1.0, s * 9.0), Vector3(1.4, 2.0, 6.0), Color("#dfe6e4"))
		_box(st, xf, Vector3(half.x + 1.4, 0.45, s * 9.0), Vector3(0.6, 0.5, 5.4), SCREEN)
	_drape(lines, xf, -half.x, half.x, -W, W, Y, LINE)
	for k in 24:
		var p := Vector2.from_angle(TAU * k / 24.0) * 9.15
		var q := Vector2.from_angle(TAU * (k + 1) / 24.0) * 9.15
		var m := (p + q) * 0.5
		var u := (q - p) * 0.5
		var v := u.orthogonal().normalized() * W
		lines.set_color(LINE)
		lines.set_uv(Vector2(Models.FIXED, 0.0))
		var on := xf * Vector3(m.x, 0, m.y)
		on.y = _ground(Vector2(on.x, on.z)) + Y
		Models.box_face(lines, on, xf.basis * Vector3(u.x, 0, u.y), xf.basis * Vector3(v.x, 0, v.y), Vector3.UP)


## A floodlight mast: a tapering steel pole, a ladder cage and a head of two rows of lamps, turned to the pitches.
func _mast(st: SurfaceTool, at: Vector2) -> void:
	var to := (Vector2(955.0, 1448.0) - at).normalized()
	var xf := _frame(at, Vector2(-to.y, to.x))
	_box(st, xf, Vector3(0, 0.6, 0), Vector3(1.6, 1.8, 1.6), Color("#b7b9b4"))
	for k in 3:
		_box(st, xf, Vector3(0, 1.0 + (k + 0.5) * MAST_H / 3.0, 0), Vector3.ONE * (0.95 - k * 0.2) + Vector3(0, MAST_H / 3.0 - 0.95 + k * 0.2, 0), Color("#a9afb0"))
	var y := MAST_H + 1.0
	_box(st, xf, Vector3(0, y + 1.1, -0.2), Vector3(0.3, 3.6, 0.2), Color("#7a8285"))
	for r in 3:
		_box(st, xf, Vector3(0, y + r * 1.1, 0), Vector3(5.4, 0.16, 0.5), Color("#7a8285"))
		for k in 5:
			_box(st, xf, Vector3(-2.2 + k * 1.1, y + 0.45 + r * 1.1, 0.1), Vector3(0.75, 0.6, 0.5), Color("#e7ecec"))
	_box(st, xf, Vector3(0, y - 0.7, 0), Vector3(5.0, 0.12, 1.6), Color("#6d7578"))
