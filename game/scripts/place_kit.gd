extends RefCounted
## Small building helpers for place scripts that pour their own shapes (skatepark.gd, music_garden.gd,
## palace_forecourt.gd, museum_strip.gd): a face turned the right way, a painted word, a body a car stops at. Boxes, beams and people
## come from props.gd. Everything lies in `Models.material()`.

const Models := preload("res://scripts/models.gd")
const Pixel := preload("res://scripts/pixel_font.gd")

const INK := Color("#16171b")


static func tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func face(st: SurfaceTool, points: Array[Vector3], normal: Vector3, colour: Color) -> void:
	st.set_color(colour)
	st.set_uv(Vector2(Models.FIXED, 0.0))
	st.set_normal(normal)
	for t: Array in [[0, 1, 2], [0, 2, 3]]:
		var a := points[t[0]]
		var b := points[t[1]]
		var c := points[t[2]]
		var turn := (b - a).cross(c - a)
		if turn.length_squared() < 0.0000001:
			continue  # a corner given twice: a triangle
		if turn.dot(normal) > 0.0:
			var s := b
			b = c
			c = s
		for p: Vector3 in [a, b, c]:
			st.add_vertex(p)


## A painted word on a wall face: `at` its bottom left, `right` along it. The letters stand on a dark edge a third of
## a pixel wider. Lit cells that touch are one quad, and no two quads of a layer overlap.
static func word(st: SurfaceTool, text: String, at: Vector3, right: Vector3, normal: Vector3, px: float, colour: Color, edge := INK) -> void:
	var lit := {}
	var grown := {}
	Pixel.each_pixel(text, 0, func(x: int, row: int) -> void:
		lit[Vector2i(x, row)] = true
		for i in 5:
			for j in 5:
				grown[Vector2i(x * 3 + i - 1, row * 3 + j - 1)] = true)
	var up := Vector3.UP
	for r in _runs(grown):
		_cells(st, r, at + up * 7.0 * px + normal * 0.04, right, normal, px / 3.0, edge)
	for r in _runs(lit):
		_cells(st, r, at + up * 7.0 * px + normal * 0.08, right, normal, px, colour)


## A filled shape with a thick outline, as sprayed letters look from far off: lumps side by side, `cells` pixels of
## `px` big, `at` its bottom left. `seed` changes the lumps. A word can stand on it 0.06 m further out.
static func blob(st: SurfaceTool, at: Vector3, right: Vector3, normal: Vector3, cells: Vector2i, px: float, colour: Color, seed: int, edge := INK) -> void:
	var fill := {}
	var lumps := maxi(2, roundi(cells.x / (cells.y * 0.62)))
	for k in lumps:
		var r := cells.y * (0.4 + 0.1 * float((k * 7 + seed * 3) % 3) / 2.0)
		var mid := Vector2(lerpf(r, cells.x - r, float(k) / (lumps - 1)), cells.y * 0.5 + (cells.y * 0.5 - r) * (1.0 if (k + seed) % 2 else -1.0))
		for x in cells.x:
			for y in cells.y:
				if Vector2(x + 0.5, y + 0.5).distance_to(mid) < r:
					fill[Vector2i(x, y)] = true
	var line := {}
	for c: Vector2i in fill:
		for d: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			line[c + d] = true
	var top := at + Vector3.UP * cells.y * px
	for r in _runs(line):
		_cells(st, r, top + normal * 0.035, right, normal, px, edge)
	for r in _runs(fill):
		_cells(st, r, top + normal * 0.065, right, normal, px, colour)


static func _cells(st: SurfaceTool, r: Rect2i, top_left: Vector3, right: Vector3, normal: Vector3, px: float, colour: Color) -> void:
	var a := top_left + right * (r.position.x * px) - Vector3.UP * (r.position.y * px)
	var w := right * (r.size.x * px)
	var h := Vector3.DOWN * (r.size.y * px)
	face(st, [a, a + w, a + w + h, a + h], normal, colour)


## Rectangles that cover a set of cells once each: runs along a row, then the same run on the rows below.
static func _runs(cells: Dictionary) -> Array[Rect2i]:
	var out: Array[Rect2i] = []
	var left := cells.duplicate()
	var keys := cells.keys()
	keys.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or a.y == b.y and a.x < b.x)
	for c: Vector2i in keys:
		if not left.has(c):
			continue
		var w := 1
		while left.has(c + Vector2i(w, 0)):
			w += 1
		var h := 1
		while range(w).all(func(i: int) -> bool: return left.has(c + Vector2i(i, h))):
			h += 1
		for i in w:
			for j in h:
				left.erase(c + Vector2i(i, j))
		out.append(Rect2i(c, Vector2i(w, h)))
	return out


static func word_width(text: String, px: float) -> float:
	var last := [0]
	Pixel.each_pixel(text, 0, func(x: int, _row: int) -> void: last[0] = maxi(last[0], x + 1))
	return last[0] * px


## A low bush: a six-sided dome on the ground point `o`.
static func bush(st: SurfaceTool, o: Vector3, r: float, h: float, colour: Color) -> void:
	var top := o + Vector3.UP * h
	for k in 6:
		var a := TAU * (k + o.x * 0.37) / 6.0
		var b := a + TAU / 6.0
		var low0 := o + Vector3(cos(a), 0, sin(a)) * r
		var low1 := o + Vector3(cos(b), 0, sin(b)) * r
		var up0 := o + Vector3(cos(a) * 0.72, 0, sin(a) * 0.72) * r + Vector3.UP * h * 0.75
		var up1 := o + Vector3(cos(b) * 0.72, 0, sin(b) * 0.72) * r + Vector3.UP * h * 0.75
		var out := Vector3(cos((a + b) * 0.5), 0.35, sin((a + b) * 0.5)).normalized()
		face(st, [low0, low1, up1, up0], out, colour)
		face(st, [up0, up1, top, top], (Vector3.UP * 2.0 + out).normalized(), colour.lightened(0.08))


## A body a car stops at.
static func solid(label: String, at: Vector3, basis: Basis, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = label
	body.set_meta(&"solid", &"landmark")
	var box := BoxShape3D.new()
	box.size = size
	var shape := CollisionShape3D.new()
	shape.shape = box
	body.add_child(shape)
	body.transform = Transform3D(basis, at)
	return body
