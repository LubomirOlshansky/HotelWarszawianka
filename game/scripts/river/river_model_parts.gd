extends "res://scripts/models.gd".Shape
## One fixed-colour surface. Local frames let the same fittings go on a boat or a quay.
const Models := preload("res://scripts/models.gd")
const Letters := preload("res://scripts/pixel_font.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const WHITE := Color("#fff9e6")
const INK := Color("#202634")
const METAL := Color("#b8c9cc")
const STEEL := Color("#546174")
const RED := Color("#ef4326")
const GOLD := Color("#ffb830")
const WOOD := Color("#b47b47")
const ROPE := Color("#dec594")
const SEA := Color("#146379")
const GLASS := Color("#446579")


func finish() -> ArrayMesh:
	var m := mesh(true)
	m.surface_set_material(0, Models.material())
	return m


func node(label: String, at := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = label
	n.position = at
	n.mesh = finish()
	return n


func b(p: Vector3, size: Vector3, ink: Color, rot := Basis.IDENTITY) -> void:
	var before := xform
	xform *= Transform3D(rot, p)
	box(Vector3.ZERO, size, Models.fin(ink), true)
	xform = before


func q(a: Vector3, v: Vector3, c: Vector3, d: Vector3, ink: Color, facing: Vector3) -> void:
	quad_flat(a, v, c, d, Models.fin(ink), facing)


func panel(p: Vector3, u: Vector3, v: Vector3, ink: Color, facing: Vector3) -> void:
	q(p - u - v, p + u - v, p + u + v, p - u + v, ink, facing)


func t(a: Vector3, v: Vector3, c: Vector3, ink: Color, facing: Vector3) -> void:
	tri(a, v, c, Models.fin(ink), facing)


func axes(n: Vector3) -> Basis:
	var u := (Y if absf(n.y) < 0.95 else Z).cross(n).normalized()
	return Basis(u, n.cross(u), n)


func beam(a: Vector3, end: Vector3, width: float, ink: Color, depth := 0.0) -> void:
	b((a + end) * 0.5, Vector3(width, width if depth == 0.0 else depth, a.distance_to(end)), ink, axes(a.direction_to(end)))


func rope(a: Vector3, end: Vector3, sag: float, width := 0.055, ink := ROPE, steps := 5) -> void:
	var last := a
	for i in range(1, steps + 1):
		var f := float(i) / steps
		var p := a.lerp(end, f) - Y * (4.0 * f * (1.0 - f) * sag)
		beam(last, p, width, ink)
		last = p


func radial(frame: Basis, i: int, sides: int) -> Vector3:
	var angle := TAU * i / sides
	return frame.x * cos(angle) + frame.y * sin(angle)


func disk(p: Vector3, n: Vector3, r: float, ink: Color, sides := 8) -> void:
	var frame := axes(n)
	for i in sides:
		t(p, p + radial(frame, i, sides) * r, p + radial(frame, i + 1, sides) * r, ink, n)


func pipe(a: Vector3, end: Vector3, r: float, ink: Color, sides := 8, tip := -1.0, caps := true) -> void:
	var n := a.direction_to(end)
	var frame := axes(n)
	if tip < 0:
		tip = r
	for i in sides:
		var u := radial(frame, i, sides)
		var v := radial(frame, i + 1, sides)
		q(a + u * r, a + v * r, end + v * tip, end + u * tip, ink, u + v)
	if caps:
		disk(a, -n, r, ink, sides)
		disk(end, n, tip, ink, sides)


## Annulus with a cut bevel, or just the front face for distant rings.
func ring(p: Vector3, n: Vector3, outer: float, inner: float, ink: Color, sides := 12, thick := 0.0, rescue := false) -> void:
	var frame := axes(n)
	for i in sides:
		var u := radial(frame, i, sides)
		var v := radial(frame, i + 1, sides)
		var col := WHITE if rescue and i % (sides / 4) == 0 else ink
		if thick <= 0:
			q(p + u * outer, p + v * outer, p + v * inner, p + u * inner, col, n)
			continue
		var r := (outer + inner) * 0.5
		for side: float in [-1, 1]:
			var top := p + n * side * thick
			q(p + u * outer, p + v * outer, top + v * r, top + u * r, col, n * side + u)
			q(p + u * inner, p + v * inner, top + v * r, top + u * r, col, n * side - u)


## Octagonal sections in horizontal planes. Rows are [y, half width, half depth, z offset].
func stack(at: Vector3, rows: Array, inks: Array) -> void:
	var prev: Array[Vector3] = []
	var mid := at
	for k in rows.size():
		var row: Array = rows[k]
		var center: Vector3 = at + Y * row[0] + Z * row[3]
		var edge: Array[Vector3] = []
		for i in 8:
			var angle := (i + 0.5) * PI / 4.0
			edge.append(center + X * clampf(cos(angle) * 1.6, -1, 1) * row[1] + Z * clampf(sin(angle) * 1.6, -1, 1) * row[2])
		var col: Color = inks[maxi(k - 1, 0) % inks.size()]
		for i in 8:
			if k == 0 or k == rows.size() - 1:
				t(center, edge[i - 1], edge[i], col, -Y if k == 0 else Y)
			if k > 0:
				q(prev[i - 1], prev[i], edge[i], edge[i - 1], col, prev[i] - mid)
		prev = edge
		mid = center


func lettering(word: String, at: Vector3, right: Vector3, up: Vector3, unit: float, ink: Color) -> void:
	var start := at - right * unit * Letters.width(word) * 0.5 + up * unit * 5.5
	Letters.each_pixel(word, 0, func(x: int, y: int):
		panel(start + (right * (x + 0.5) - up * (y + 0.5)) * unit, right * unit * 0.5, up * unit * 0.5, ink, right.cross(up))
	)
