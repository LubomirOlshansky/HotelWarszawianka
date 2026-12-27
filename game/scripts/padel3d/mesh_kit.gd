## Collects many small shapes into one mesh, so a venue's furniture costs a draw call or two instead
## of hundreds. Colours go into the vertices (sRGB; alpha is how much the part glows); normals are flat.
##   var k := MeshKit.new(); k.box(from, to, color); add_child(k.done())
extends RefCounted

const PAINT := preload("res://shaders/padel3d_paint.gdshader")

## Applied to every shape added from now on.
var place := Transform3D.IDENTITY
var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()


static func paint(c: Color, glow := 0.0) -> Color:
	return Color(c.r, c.g, c.b, minf(glow, 0.99))


func triangles() -> int:
	return _v.size() / 3


## A plain opaque colour (alpha 1) does not glow: only paint() makes light.
func tri(a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var dull := Color(col, 0.0) if col.a > 0.995 else col
	a = place * a
	b = place * b
	c = place * c
	var n := (c - a).cross(b - a).normalized()
	for p: Vector3 in [a, b, c] as Array[Vector3]:
		_v.append(p)
		_n.append(n)
		_c.append(dull)


## Corners clockwise seen from the front.
func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	tri(a, b, c, col)
	tri(a, c, d, col)


func box(a: Vector3, b: Vector3, col: Color, top := Color(0, 0, 0, -1)) -> void:
	var lo := a.min(b)
	var hi := a.max(b)
	var t := col if top.a < 0.0 else top
	var p: Array[Vector3] = []
	for i in 8:
		p.append(Vector3(hi.x if i & 1 else lo.x, hi.y if i & 2 else lo.y, hi.z if i & 4 else lo.z))
	quad(p[6], p[7], p[5], p[4], col)
	quad(p[3], p[2], p[0], p[1], col)
	quad(p[7], p[3], p[1], p[5], col)
	quad(p[2], p[6], p[4], p[0], col)
	quad(p[2], p[3], p[7], p[6], t)
	quad(p[4], p[5], p[1], p[0], col)


## A round post, tube or cone from `a` to `b`.
func tube(a: Vector3, b: Vector3, r0: float, r1: float, sides: int, col: Color, caps := true) -> void:
	var axis := (b - a).normalized()
	var u := axis.cross(Vector3.RIGHT if absf(axis.x) < 0.9 else Vector3.FORWARD).normalized()
	var w := axis.cross(u)
	for i in sides:
		var p := TAU * i / sides
		var q := TAU * (i + 1) / sides
		var e := u * cos(p) + w * sin(p)
		var f := u * cos(q) + w * sin(q)
		quad(a + e * r0, b + e * r1, b + f * r1, a + f * r0, col)
		if caps:
			tri(b, b + f * r1, b + e * r1, col)
			tri(a, a + e * r0, a + f * r0, col)


## A lumpy ball: leaf clumps, heads. `rough` 0 is round; `seed_value` keeps it the same every run.
func blob(at: Vector3, size: Vector3, rings: int, sides: int, col: Color, rough := 0.0, seed_value := 1) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	var grid: Array[PackedVector3Array] = []
	for i in rings + 1:
		var row := PackedVector3Array()
		var phi := PI * i / rings
		for j in sides:
			var th := TAU * j / sides
			var k := 1.0 + (r.randf() * 2.0 - 1.0) * rough
			row.append(at + Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th)) * size * k)
		grid.append(row)
	for i in rings:
		for j in sides:
			var j2 := (j + 1) % sides
			var shade := lerpf(1.12, 0.72, (i + 0.5) / rings)
			var c := Color(col.r * shade, col.g * shade, col.b * shade, col.a)
			quad(grid[i][j], grid[i][j2], grid[i + 1][j2], grid[i + 1][j], c)


func mesh() -> ArrayMesh:
	var m := ArrayMesh.new()
	if _v.is_empty():
		return m
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = _v
	a[Mesh.ARRAY_NORMAL] = _n
	a[Mesh.ARRAY_COLOR] = _c
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


func done(shadows := true, rough := 0.8, label := "") -> MeshInstance3D:
	var node := MeshInstance3D.new()
	if not label.is_empty():
		node.name = label
	node.mesh = mesh()
	var mat := ShaderMaterial.new()
	mat.shader = PAINT
	mat.set_shader_parameter("rough", rough)
	node.material_override = mat
	if not shadows:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node
