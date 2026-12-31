extends RefCounted
## Mirek's room from the gift-view mock. The stage owns the camera. The room's lamps are baked into
## the vertex colours, so all fittings and the street beyond the shutter are one unshaded surface.

const Models := preload("res://scripts/models.gd")
const RoofLoads := preload("res://scripts/roof_loads.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const UiKit := preload("res://scripts/ui_kit.gd")

const Z := -4.2
const CAR_AT := Vector3(0.45, 0.05, 1.25)
const DOOR := Vector3(-3.63, 2.63, Z + 0.2)
const TOOLS := Vector3(0.15, 2.42, Z + 0.25)
const PAINT := Vector3(3.25, 2.55, Z + 0.6)
const STAND := Vector3(6.1, 2.65, -3.4)
const RIGHT := 9.6
const PAD_Y := 0.045
const PAD_IN := 2.55
const PAD_OUT := 2.8
const FLOOR_HOLE := 3.2
const PAD_COLOUR := Color("#5d6069")


class Lamps:
	## The shade between the lamps, the evening outside the door, and the lamps: place, colour (both linear), energy, reach in metres.
	static var shade := Color("#8d86b8").srgb_to_linear() * 0.62
	static var street := Color("#c9c4f2").srgb_to_linear() * 1.25
	static var all: Array[Array] = [
		[Vector3(1.6, 5.4, 3.6), Color("#ffdcae").srgb_to_linear(), 1.55, 11.0],  # over the car
		[Vector3(0.15, 3.4, -3.0), Color("#ff4fd8").srgb_to_linear(), 1.0, 4.6],  # the neon
		[Vector3(3.2, 2.7, -2.0), Color("#ffd9a8").srgb_to_linear(), 0.75, 4.4],  # the paint shelf
		[Vector3(0.1, 2.3, -2.3), Color("#ffd9a8").srgb_to_linear(), 0.5, 3.6],  # the workbench
		[Vector3(6.4, 3.0, -0.8), Color("#ffd9a8").srgb_to_linear(), 0.7, 4.6],  # the stand
		[Vector3(-3.6, 1.8, -3.2), Color("#8f86ff").srgb_to_linear(), 0.6, 4.2],  # dusk from the door
	]

	## The colour `k` of a surface at `p` facing `n` under the room's lamps.
	static func on(p: Vector3, n: Vector3, k: Color) -> Color:
		var sum := shade if p.z > Z - 0.3 else street
		for l: Array in all:
			var to: Vector3 = l[0] - p
			var d := to.length()
			var near: float = 1.0 - (d * d) / (l[3] * l[3])
			if near > 0.0:
				sum += l[1] * (l[2] * near * sqrt(near) * maxf(0.0, n.dot(to) / d * 0.8 + 0.2))
		var c := k.srgb_to_linear() * sum
		return Color(minf(c.r, 1.0), minf(c.g, 1.0), minf(c.b, 1.0)).linear_to_srgb()


class Batch:
	var st := SurfaceTool.new()
	var xf := Transform3D.IDENTITY
	## The lamps are baked into the colours, so the room is drawn unshaded and costs no light.
	var baked := false
	func _init() -> void:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
	func tri(a: Vector3, b: Vector3, c: Vector3, k: Color) -> void:
		a = xf * a
		b = xf * b
		c = xf * c
		var n := -(b - a).cross(c - a).normalized()
		for p: Vector3 in [a, b, c]:
			st.set_normal(n)
			st.set_color(Lamps.on(p, n, k) if baked else k)
			st.add_vertex(p)
	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, k: Color) -> void:
		tri(a, b, c, k)
		tri(a, c, d, k)
	func box(c: Vector3, s: Vector3, k: Color, bas := Basis()) -> void:
		var h := s * 0.5
		var p := []
		for i in 8:
			p.append(c + bas * Vector3(h.x if i & 1 else -h.x, h.y if i & 2 else -h.y, h.z if i & 4 else -h.z))
		for f: Array in [[4,6,7,5],[1,3,2,0],[5,7,3,1],[0,2,6,4],[6,2,3,7],[0,4,5,1]]:
			quad(p[f[0]], p[f[1]], p[f[2]], p[f[3]], k)
	## rings: [centre, rx, rz, colour of the band above]
	func loft(rings: Array, n: int, bas := Basis(), at := Vector3.ZERO, sq := 1.0, turn := 0.0) -> void:
		var pts := []
		for r: Array in rings:
			var row := []
			for i in n:
				var a := TAU * (i + 0.5) / n + turn
				var x := cos(a)
				var z := sin(a)
				if sq != 1.0:
					x = signf(x) * pow(absf(x), sq)
					z = signf(z) * pow(absf(z), sq)
				row.append(at + bas * ((r[0] as Vector3) + Vector3(x * r[1], 0, z * r[2])))
			pts.append(row)
		for j in rings.size() - 1:
			for i in n:
				var k: Color = rings[j][3]
				quad(pts[j][i], pts[j][(i + 1) % n], pts[j + 1][(i + 1) % n], pts[j + 1][i], k)
		for i in range(1, n - 1):
			tri(pts[0][0], pts[0][i + 1], pts[0][i], rings[0][3])
			var e: Array = pts[-1]
			tri(e[0], e[i], e[i + 1], rings[rings.size() - 2][3])
	func limb(a: Vector3, b: Vector3, r1: float, r2: float, n: int, k: Color, flat := 1.0) -> void:
		var y := (b - a).normalized()
		var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.UP).normalized()
		var bas := Basis(x, y, x.cross(y))
		loft([[Vector3.ZERO, r1, r1 * flat, k], [Vector3(0, a.distance_to(b), 0), r2, r2 * flat, k]], n, bas, a)
	func ball(c: Vector3, r: Vector3, k: Color, n := 8) -> void:
		var rs := []
		for j in 6:
			var t := PI * j / 5.0
			rs.append([Vector3(0, -cos(t) * r.y, 0), maxf(0.001, sin(t)) * r.x, maxf(0.001, sin(t)) * r.z, k])
		loft(rs, n, Basis(), c)
	func done() -> ArrayMesh:
		return st.commit()

	func append(mesh: Mesh, transform: Transform3D) -> void:
		var arrays := mesh.surface_get_arrays(0)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var count := points.size() if indices.is_empty() else indices.size()
		for i in count:
			var j := i if indices.is_empty() else indices[i]
			var n := (transform.basis * normals[j]).normalized()
			var k := colours[j] if not colours.is_empty() else Color.WHITE
			st.set_normal(n)
			st.set_color(Lamps.on(transform * points[j], n, k) if baked else k)
			st.add_vertex(transform * points[j])


## The room, Mirek and his neon sign, apart so that one room serves both screens: MOJE AUTO has
## neither, and Mirek steps aside while the cards are open. The lit details share the room's surface.
static func build(mirror: bool) -> Array[ArrayMesh]:
	var solid := Batch.new()
	solid.baked = true
	var lit := Batch.new()
	lit.st = solid.st
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	_floor(solid, rng)
	_walls(solid, rng)
	_fittings(solid)
	_outside(solid, lit, rng)
	_stand(solid)
	_cat(solid)
	_pad(solid, mirror)
	for x: float in [-2.6, 2.6]:
		lit.box(Vector3(x, 4.15, -0.4), Vector3(0.18, 0.06, 2.6), Color("#fff1d8"))
	var man := Batch.new()
	man.baked = true
	_mirek(man)
	var neon := Batch.new()
	var sign_at := Vector3(-0.93, 3.68, Z + 0.21)
	var px := 0.064
	PixelFont.each_pixel("U MIRKA", 0, func(x: int, y: int) -> void:
		var p := sign_at + Vector3(x, -y, 0) * px
		neon.quad(p, p + Vector3.RIGHT * px, p + Vector3(1, -1, 0) * px,
				p + Vector3.DOWN * px, UiKit.NEON_PINK.lightened(0.7))
		var halo := p + Vector3(-0.35 * px, 0.35 * px, -0.02)
		neon.quad(halo, halo + Vector3.RIGHT * px * 1.7, halo + Vector3(1.7, -1.7, 0) * px,
				halo + Vector3.DOWN * px * 1.7, UiKit.NEON_PINK))
	neon.box(Vector3(0.15, 3.08, Z + 0.16), Vector3(3.5, 0.035, 0.035), UiKit.NEON_PINK)
	return [solid.done(), man.done(), neon.done()]


static func _floor(b: Batch, rng: RandomNumberGenerator) -> void:
	b.box(Vector3(CAR_AT.x, -2.2, CAR_AT.z), Vector3(7.0, 0.1, 7.0), Color("#1d1b24"))
	# A square hole receives the circular pad and the concrete around its rim.
	for x in range(-9, 10):
		for z in range(-6, 7):
			if x >= -3 and x < 3 and z >= -3 and z < 3:
				continue
			var slab := FLOOR_HOLE / 3.0
			var p := Vector3(CAR_AT.x + x * slab, 0, CAR_AT.z + z * slab)
			var k := Color("#4b4a52").lightened(rng.randf_range(-0.035, 0.035))
			b.quad(p, p + Vector3.RIGHT * slab, p + Vector3(slab, 0, slab), p + Vector3.BACK * slab, k)
			b.quad(p + Vector3.UP * 0.001, p + Vector3(slab, 0.001, 0.0), p + Vector3(slab, 0.001, 0.012), p + Vector3(0, 0.001, 0.012), k.darkened(0.24))
			b.quad(p + Vector3.UP * 0.001, p + Vector3(0.012, 0.001, 0), p + Vector3(0.012, 0.001, slab), p + Vector3(0, 0.001, slab), k.darkened(0.24))


static func _walls(b: Batch, rng: RandomNumberGenerator) -> void:
	var plaster := Color("#57515f")
	var low := Color("#2c4c56")
	# back wall, with the door opening x -5.6..-1.7, y 0..3.1
	for y in 14:
		var x := -1.6 - (0.0 if y % 2 else 0.3)
		while x < RIGHT:
			var v := rng.randf_range(-0.02, 0.02)
			var c := (low if y < 4 else plaster)
			c = Color(c.r + v, c.g + v, c.b + v)
			var left := maxf(x, -1.6)
			var right := x + 0.595
			var p := Vector3(left, y * 0.32, Z + 0.105)
			b.quad(p, p + Vector3.UP * 0.315, Vector3(right, p.y + 0.315, p.z), Vector3(right, p.y, p.z), c)
			x += 0.6
	b.box(Vector3(4.2, 1.3, Z + 0.11), Vector3(11.6, 0.05, 0.03), Color("#d8d2c4"))
	b.box(Vector3(-3.65, 3.95, Z), Vector3(4.6, 1.7, 0.22), plaster)
	b.box(Vector3(-6.2, 2.4, Z), Vector3(1.2, 4.8, 0.22), plaster)
	b.box(Vector3(4.3, 2.4, Z - 0.12), Vector3(11.9, 4.9, 0.08), Color("#2a2730"))
	b.box(Vector3(-3.65, 4.0, Z - 0.12), Vector3(4.8, 1.75, 0.08), Color("#2a2730"))
	b.box(Vector3(-6.86, 2.4, 0), Vector3(0.08, 4.9, 11), Color("#2a2730"))
	b.box(Vector3(RIGHT + 0.2, 2.4, 0), Vector3(0.08, 4.9, 11), Color("#2a2730"))
	# door frame and hazard posts, half-raised roller door
	for x: float in [-5.58, -1.68]:
		for y in 10:
			b.box(Vector3(x, 0.155 + y * 0.31, Z + 0.12), Vector3(0.17, 0.3, 0.2), Color("#e8b21e") if y % 2 else Color("#24232a"))
	b.box(Vector3(-3.63, 3.2, Z + 0.16), Vector3(4.1, 0.34, 0.36), Color("#8b8f98"))
	for i in 3:
		b.box(Vector3(-3.63, 3.0 - i * 0.15, Z + 0.06), Vector3(3.76, 0.135, 0.07), Color("#9da2ab") if i % 2 else Color("#8a8f99"))
		b.box(Vector3(-3.63, 2.56, Z + 0.06), Vector3(3.76, 0.08, 0.1), Color("#d8432f"))
	# side walls
	for y in 14:
		for z in 10:
			var v := rng.randf_range(-0.02, 0.02)
			var c := (low if y < 4 else plaster)
			c = Color(c.r + v, c.g + v, c.b + v)
			var p := Vector3(-6.595, y * 0.32, Z + z)
			b.quad(p + Vector3.BACK * 0.99, p + Vector3(0, 0.315, 0.99), p + Vector3.UP * 0.315, p, c)
			p.x = RIGHT
			b.quad(p, p + Vector3.UP * 0.315, p + Vector3(0, 0.315, 0.99), p + Vector3.BACK * 0.99, c)
	# ceiling beams + duct
	for x: float in [-4.5, -0.5, 3.5, 7.5]:
		b.box(Vector3(x, 4.45, 0), Vector3(0.2, 0.3, 9), Color("#3a3842"))
	b.loft([[Vector3(0, 0, 0), 0.2, 0.2, Color("#8f949d")], [Vector3(0, 14, 0), 0.2, 0.2, Color("#8f949d")]], 10, Basis(Vector3.BACK, -PI * 0.5), Vector3(-6, 4.05, Z + 0.7))


static func _fittings(b: Batch) -> void:
	# tool board (TUNING): x -1.2..1.5
	b.box(Vector3(0.15, 2.15, Z + 0.13), Vector3(2.5, 1.35, 0.06), Color("#b98a56"))
	b.box(Vector3(0.15, 2.15, Z + 0.12), Vector3(2.62, 1.47, 0.05), Color("#5a3d28"))
	var mt := Color("#cfd4da")
	var rd := Color("#c93a2c")
	for i in 6:
		var x := -0.9 + i * 0.22
		var length := 0.5 - i * 0.05
		b.box(Vector3(x, 2.62 - length * 0.5, Z + 0.19), Vector3(0.045, length, 0.03), mt)
		b.box(Vector3(x, 2.65, Z + 0.19), Vector3(0.1, 0.08, 0.035), mt)
		b.box(Vector3(x, 2.6 - length, Z + 0.19), Vector3(0.085, 0.07, 0.035), mt)
	for i in 4:
		b.box(Vector3(0.55 + i * 0.2, 2.62, Z + 0.2), Vector3(0.05, 0.2, 0.05), rd if i % 2 else Color("#e8b21e"))
		b.box(Vector3(0.55 + i * 0.2, 2.4, Z + 0.19), Vector3(0.022, 0.26, 0.022), mt)
	b.box(Vector3(0.75, 1.95, Z + 0.2), Vector3(0.05, 0.42, 0.04), Color("#7a5030"))
	b.box(Vector3(0.75, 2.15, Z + 0.2), Vector3(0.22, 0.1, 0.08), Color("#565a62"))
	b.box(Vector3(1.1, 1.9, Z + 0.2), Vector3(0.42, 0.13, 0.03), mt, Basis(Vector3.BACK, 0.5))
	# workbench and engine on it
	b.box(Vector3(0.15, 0.93, Z + 0.5), Vector3(2.7, 0.1, 0.75), Color("#7a5534"))
	b.box(Vector3(0.15, 0.45, Z + 0.5), Vector3(2.5, 0.86, 0.6), Color("#b3352a"))
	for i in 3:
		for j in 3:
			b.box(Vector3(-0.68 + i * 0.83, 0.2 + j * 0.26, Z + 0.81), Vector3(0.77, 0.22, 0.03), Color("#c9443a"))
			b.box(Vector3(-0.68 + i * 0.83, 0.26 + j * 0.26, Z + 0.84), Vector3(0.3, 0.03, 0.03), mt)
	var eg := Vector3(-0.35, 0.98, Z + 0.5)
	b.box(eg + Vector3(0, 0.19, 0), Vector3(0.62, 0.34, 0.42), Color("#7e848d"))
	b.box(eg + Vector3(0, 0.41, 0), Vector3(0.56, 0.12, 0.3), rd)
	for i in 4:
		b.box(eg + Vector3(-0.2 + i * 0.135, 0.49, 0), Vector3(0.06, 0.07, 0.1), Color("#24232a"))
		b.limb(eg + Vector3(-0.2 + i * 0.135, 0.28, 0.2), eg + Vector3(-0.2 + i * 0.135, 0.1, 0.32), 0.035, 0.035, 6, mt)
	b.loft([[Vector3.ZERO, 0.11, 0.11, Color("#3a3c44")], [Vector3(0, 0.05, 0), 0.11, 0.11, Color("#3a3c44")]], 10, Basis(Vector3.BACK, PI * 0.5), eg + Vector3(0.36, 0.2, 0.05))
	b.box(Vector3(0.75, 1.07, Z + 0.5), Vector3(0.5, 0.2, 0.28), Color("#2f72c8"))
	b.box(Vector3(0.75, 1.19, Z + 0.5), Vector3(0.2, 0.03, 0.04), mt)
	# paint shelf (LAKIER) x 2.0..4.4
	for y: float in [0.55, 1.2, 1.85, 2.5]:
		b.box(Vector3(3.25, y, Z + 0.4), Vector3(2.4, 0.05, 0.45), Color("#8b8f98"))
	for x: float in [2.06, 4.44]:
		for z: float in [0.2, 0.6]:
			b.box(Vector3(x, 1.3, Z + z), Vector3(0.05, 2.6, 0.05), Color("#6a6e77"))
	var paints := ["#d8432f", "#e9dfc6", "#5aa83a", "#2f72c8", "#ecc02a", "#1d1e24", "#e3a2c8", "#c9ccd1", "#e0a92e", "#7a2f8f"]
	for i in 10:
		_tin(b, Vector3(2.33 + (i % 5) * 0.46, 1.87 if i < 5 else 1.22, Z + 0.4), Color(paints[i]), 1.7)
	for i in 5:
		_tin(b, Vector3(2.4 + i * 0.43, 0.57, Z + 0.4), Color(paints[(i * 3 + 1) % 10]), 1.35)
	for i in 4:
		_tyre(b, Vector3(2.45 + i * 0.55, 2.53 + 0.3, Z + 0.4), Basis(Vector3.RIGHT, PI * 0.5), 0.29, i % 2 == 0)
	# open tins on the floor
	_tin(b, Vector3(3.0, 0, -1.9), Color("#2f72c8"), 1.25)
	_tin(b, Vector3(3.4, 0, -2.15), Color("#ecc02a"), 1.25)
	b.box(Vector3(3.15, 0.31, -1.9), Vector3(0.05, 0.03, 0.3), Color("#b98a56"), Basis(Vector3.UP, 0.6))
	# style platform (STYL) at the right
	b.box(Vector3(6.1, 0.12, -2.4), Vector3(2.6, 0.24, 2.6), Color("#35323d"))

	for i in 9:
		b.box(Vector3(4.95 + i * 0.29, 0.12, -1.08), Vector3(0.145, 0.24, 0.03), Color("#e8b21e"))
	for x: float in [5.1, 7.2]:
		b.box(Vector3(x, 1.5, -3.5), Vector3(0.08, 3.0, 0.08), Color("#6a6e77"))
	b.box(Vector3(6.15, 1.45, -3.3), Vector3(2.2, 0.06, 0.8), Color("#8b8f98"))
	# tyre stack by the bench, floor paint
	for i in 4:
		_tyre(b, Vector3(-1.15 - 0.02 * (i % 2), 0.11 + i * 0.2, Z + 1.0), Basis(Vector3.UP, i * 0.5), 0.33)
	# parking bay lines
	for x: float in [-2.05, 2.05]:
		b.box(Vector3(x, 0.003, 0.2), Vector3(0.09, 0.01, 6.2), Color("#d9c25a"))
	b.box(Vector3(0, 0.003, -2.86), Vector3(4.2, 0.01, 0.09), Color("#d9c25a"))


static func _outside(b: Batch, lit: Batch, rng: RandomNumberGenerator) -> void:
	b.box(Vector3(-5, -0.055, Z - 6), Vector3(16, 0.1, 12), Color("#7b88ac"))
	b.box(Vector3(-5, -0.02, Z - 6.5), Vector3(16, 0.1, 3.2), Color("#5b6580"))
	var sky := lit
	sky.xf = Transform3D(Basis.from_scale(Vector3(1.0, 0.6, 1.0)), Vector3.UP * 0.1)
	var cs := [Color("#f0a27a"), Color("#c77f9a"), Color("#6f68a8"), Color("#3b4480")]
	for i in 4:
		sky.box(Vector3(-9, 0.7 + i * 1.4, Z - 24), Vector3(60, 1.42, 0.1), cs[i])
	var pk := Color("#4a4470")
	var pz := Z - 21.0
	var px := -8.6
	for s: Array in [[2.9, 1.7, 0.0], [1.9, 1.0, 1.7], [1.25, 2.0, 2.6], [0.85, 0.5, 4.6], [0.5, 0.5, 5.1]]:
		sky.box(Vector3(px, s[2] + s[1] * 0.5, pz), Vector3(s[0] * 0.7, s[1] * 0.92, 0.5), pk)
	sky.limb(Vector3(px, 5.5, pz), Vector3(px, 6.9, pz), 0.12, 0.01, 6, pk)
	for s: float in [-1, 1]:
		sky.box(Vector3(px + s * 2.3, 1.0, pz), Vector3(1.3, 2.0, 0.5), pk)
	for i in 40:
		sky.box(Vector3(px + (i % 3 - 1.0) * 0.2, 0.5 + (i / 4) * 0.42, pz + 0.3), Vector3(0.09, 0.16, 0.05), Color("#ffd98a") if rng.randf() > 0.35 else pk)
	for s: Array in [[-14.4, 2.4], [-12.6, 1.8], [-4.9, 2.0], [-3.0, 2.8]]:
		sky.box(Vector3(s[0], s[1] * 0.5, pz + 1), Vector3(1.6, s[1], 0.5), Color("#3c3a5e"))
		for i in 12:
			sky.box(Vector3(s[0] - 0.5 + (i % 3) * 0.5, 0.4 + (i / 3) * 0.5, pz + 1.3), Vector3(0.2, 0.2, 0.05), Color("#ffcf7a") if rng.randf() > 0.5 else Color("#4a4872"))

	lit.xf = Transform3D.IDENTITY
	var turn := Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.45), Vector3(-4.5, 0.03, Z - 3.6))
	var car := Models.player_meshes(Models.fin(Color("#8ea6c8")), Models.fin(Color("#c9ccd1")),
			"player_kadilak", false, false)
	b.append(car[0], turn)
	for i in range(1, 3):
		lit.append(car[i], turn)


static func _stand(b: Batch) -> void:
	for part: Array in [["roof_kebab", Vector3(6.15, 1.5, -3.2), 1.25],
			["roof_sofa", Vector3(6.05, 0.25, -2.2), -0.25], ["roof_taxi", Vector3(5.3, 0.25, -1.45), 0.3]]:
		var shape := Models.Shape.new()
		RoofLoads.add(shape, part[0], "player", false)
		# The load comes placed on the hatchback's roof: take that height and offset off first.
		var roof: Dictionary = RoofLoads.AT["player"]
		b.append(shape.mesh(true), Transform3D(Basis(Vector3.UP, part[2]), part[1])
				* Transform3D(Basis(), -Vector3(0.0, roof["y"], roof["rack"])))
	b.append(_wing(), Transform3D(Basis(Vector3.UP, -0.1), Vector3(6.1, 2.35, -3.4)))


static func _wing() -> ArrayMesh:
	var b := Batch.new()
	var k := Color("#24252c")
	b.box(Vector3(0, 0.34, 0), Vector3(1.5, 0.045, 0.32), k, Basis(Vector3.RIGHT, 0.12))
	b.box(Vector3(0, 0.42, -0.13), Vector3(1.5, 0.03, 0.1), Color("#d8432f"), Basis(Vector3.RIGHT, 0.3))
	for s: float in [-1, 1]:
		b.box(Vector3(s * 0.75, 0.33, 0), Vector3(0.03, 0.22, 0.4), Color("#d8432f"))
		b.box(Vector3(s * 0.4, 0.16, 0.02), Vector3(0.04, 0.34, 0.14), Color("#8b8f98"))
		b.box(Vector3(s * 0.4, 0.01, 0.02), Vector3(0.12, 0.03, 0.2), Color("#8b8f98"))
	return b.done()


static func _pad(b: Batch, mirror: bool) -> void:
	var centre := Vector3(CAR_AT.x, PAD_Y, CAR_AT.z)
	for i in 48:
		var a := _radial(i)
		var c := _radial(i + 1)
		var ink := Color("#e8b21e") if i % 2 else Color("#24232a")
		b.quad(centre + a * PAD_IN, centre + a * PAD_OUT, centre + c * PAD_OUT, centre + c * PAD_IN, ink)
		b.quad(centre + a * PAD_OUT, centre + a * PAD_OUT + Vector3.DOWN * PAD_Y,
				centre + c * PAD_OUT + Vector3.DOWN * PAD_Y, centre + c * PAD_OUT, Color("#3a3842"))
		var floor_centre := centre + Vector3.DOWN * PAD_Y
		b.quad(floor_centre + a * PAD_OUT, floor_centre + a * _floor_radius(a),
				floor_centre + c * _floor_radius(c), floor_centre + c * PAD_OUT, Color("#4b4a52"))
		if not mirror:
			b.tri(centre, centre + a * PAD_IN, centre + c * PAD_IN, PAD_COLOUR)


static func _radial(i: int) -> Vector3:
	var angle := TAU * i / 48.0
	return Vector3(cos(angle), 0, sin(angle))


static func _floor_radius(v: Vector3) -> float:
	return FLOOR_HOLE / maxf(absf(v.x), absf(v.z))


## The same pad centre on High, tinted as the reflection passes through it.
static func mirror_cover() -> ArrayMesh:
	var b := Batch.new()
	var centre := Vector3(CAR_AT.x, PAD_Y, CAR_AT.z)
	for i in 48:
		b.tri(centre, centre + _radial(i) * PAD_IN, centre + _radial(i + 1) * PAD_IN, PAD_COLOUR)
	return b.done()


static func _cat(b: Batch) -> void:
	# asleep on the toolbox
	var o := Color("#d98a3c")
	var o2 := Color("#b86c28")
	var c := Vector3(1.0, 0.98, Z + 0.55)
	b.xf = Transform3D(Basis.from_scale(Vector3.ONE * 1.5), Vector3(3.75, 0.02, 1.0) - c * 1.5)
	b.ball(c + Vector3(0.1, 0.1, 0.08), Vector3(0.2, 0.11, 0.14), o)
	b.ball(c + Vector3(-0.1, 0.1, 0.14), Vector3(0.085, 0.075, 0.08), o)
	for s: float in [-1, 1]:
		b.loft([[Vector3.ZERO, 0.03, 0.02, o2], [Vector3(0, 0.06, 0), 0.002, 0.002, o2]], 4, Basis(), c + Vector3(-0.1 + s * 0.045, 0.155, 0.14))
	b.box(c + Vector3(0.1, 0.2, 0.08), Vector3(0.05, 0.02, 0.18), o2)
	b.box(c + Vector3(0.2, 0.18, 0.08), Vector3(0.05, 0.02, 0.16), o2)
	b.limb(c + Vector3(0.28, 0.04, 0.1), c + Vector3(0.05, 0.03, 0.24), 0.03, 0.025, 6, o2)
	b.xf = Transform3D.IDENTITY
	b.box(Vector3(3.8, 0.012, 1.15), Vector3(1.0, 0.024, 0.62), Color("#7a2f3a"), Basis(Vector3.UP, 0.2))


static func _tin(b: Batch, at: Vector3, k: Color, s := 1.0) -> void:
	b.loft([[Vector3.ZERO, 0.11 * s, 0.11 * s, Color("#b4b8bf")], [Vector3(0, 0.05 * s, 0), 0.112 * s, 0.112 * s, k], [Vector3(0, 0.19 * s, 0), 0.112 * s, 0.112 * s, Color("#b4b8bf")], [Vector3(0, 0.24 * s, 0), 0.115 * s, 0.115 * s, Color("#d5d8dd")], [Vector3(0, 0.242 * s, 0), 0.09 * s, 0.09 * s, k], [Vector3(0, 0.243 * s, 0), 0.05 * s, 0.05 * s, k]], 10, Basis(), at)
static func _tyre(b: Batch, at: Vector3, bas: Basis, r := 0.32, rim := false) -> void:
	var k := Color("#26262c")
	var k2 := Color("#303038")
	b.loft([[Vector3(0, -0.1, 0), r * 0.62, r * 0.62, k2], [Vector3(0, -0.1, 0), r * 0.9, r * 0.9, k2], [Vector3(0, -0.06, 0), r, r, k], [Vector3(0, 0.06, 0), r, r, k2], [Vector3(0, 0.1, 0), r * 0.9, r * 0.9, k2], [Vector3(0, 0.1, 0), r * 0.6, r * 0.6, Color("#c3c8cf") if rim else Color("#121215")], [Vector3(0, 0.06, 0), r * 0.5, r * 0.5, Color("#8c9199") if rim else Color("#121215")], [Vector3(0, 0.061, 0), r * 0.1, r * 0.1, k]], 12, bas, at)


static func _mirek(b: Batch) -> void:
	var skin := Color("#d99b78")
	var skin2 := Color("#c78563")
	var grey := Color("#77787e")
	var grey2 := Color("#585a61")
	var tee := Color("#2a2a33")
	var blue := Color("#274a8f")
	var blue2 := Color("#1e3a74")
	var boot := Color("#3b2a22")
	var metal := Color("#b9bec6")
	b.xf = Transform3D(Basis(Vector3.UP, 0.55).scaled(Vector3.ONE * 1.04), Vector3(-2.75, 0, 1.2))
	# boots, legs
	for s: float in [-1.0, 1.0]:
		b.loft([[Vector3(0, 0, 0.05), 0.075, 0.15, boot], [Vector3(0, 0.07, 0.05), 0.07, 0.145, boot], [Vector3(0, 0.13, 0.0), 0.065, 0.075, boot], [Vector3(0, 0.2, 0), 0.066, 0.07, boot]], 8, Basis(Vector3.UP, s * 0.25), Vector3(s * 0.15, 0, 0))
		b.limb(Vector3(s * 0.15, 0.16, 0), Vector3(s * 0.135, 0.5, 0.01), 0.095, 0.1, 8, blue2)
		b.limb(Vector3(s * 0.135, 0.5, 0.01), Vector3(s * 0.11, 0.92, 0), 0.1, 0.135, 8, blue)
		b.box(Vector3(s * 0.138, 0.52, 0.1), Vector3(0.12, 0.14, 0.02), blue2)
	# belly and chest
	b.loft([[Vector3(0, 0.84, 0), 0.2, 0.15, blue], [Vector3(0, 0.95, 0.02), 0.235, 0.19, blue], [Vector3(0, 1.08, 0.035), 0.245, 0.215, blue], [Vector3(0, 1.17, 0.03), 0.24, 0.2, tee],
		[Vector3(0, 1.32, 0.0), 0.235, 0.165, tee], [Vector3(0, 1.43, -0.01), 0.215, 0.135, tee], [Vector3(0, 1.5, -0.015), 0.12, 0.09, tee], [Vector3(0, 1.52, -0.01), 0.08, 0.075, tee]], 10, Basis(), Vector3.ZERO, 0.85)
	# bib, pocket, straps, buckles, rag
	b.quad(Vector3(-0.15, 1.15, 0.232), Vector3(-0.12, 1.36, 0.172), Vector3(0.12, 1.36, 0.172), Vector3(0.15, 1.15, 0.232), blue)
	b.box(Vector3(0, 1.36, 0.165), Vector3(0.25, 0.02, 0.03), blue2)
	b.box(Vector3(0, 1.25, 0.215), Vector3(0.13, 0.1, 0.02), blue2, Basis(Vector3.RIGHT, -0.28))
	for s: float in [-1.0, 1.0]:
		b.box(Vector3(s * 0.115, 1.41, 0.135), Vector3(0.045, 0.15, 0.02), blue, Basis(Vector3.RIGHT, -0.35))
		b.box(Vector3(s * 0.115, 1.487, 0.02), Vector3(0.045, 0.02, 0.2), blue, Basis(Vector3.RIGHT, 0.08))
		b.box(Vector3(s * 0.115, 1.36, 0.185), Vector3(0.05, 0.04, 0.015), metal)
		b.box(Vector3(s * 0.235, 1.0, 0.06), Vector3(0.02, 0.15, 0.12), blue2)
	b.box(Vector3(0.05, 1.27, 0.235), Vector3(0.06, 0.1, 0.02), Color("#e8dcc0"), Basis(Vector3.BACK, 0.3))
	b.box(Vector3(0.085, 1.23, 0.235), Vector3(0.05, 0.09, 0.018), Color("#d8caa8"), Basis(Vector3.BACK, -0.25))
	# neck, head
	b.limb(Vector3(0, 1.48, 0), Vector3(0, 1.58, 0.015), 0.075, 0.07, 8, skin2)
	var h := Vector3(0, 1.545, 0.03)
	b.loft([[Vector3(0, 0, 0.02), 0.06, 0.06, skin2], [Vector3(0, 0.03, 0.025), 0.095, 0.095, skin], [Vector3(0, 0.1, 0.015), 0.118, 0.118, skin], [Vector3(0, 0.17, 0.008), 0.118, 0.12, skin], [Vector3(0, 0.22, 0.0), 0.112, 0.115, skin], [Vector3(0, 0.262, -0.005), 0.085, 0.09, skin], [Vector3(0, 0.28, -0.01), 0.03, 0.035, skin]], 10, Basis(), h, 0.9)
	# hair: back shell and tufts
	b.loft([[Vector3(0, 0.09, -0.035), 0.118, 0.095, grey2], [Vector3(0, 0.17, -0.03), 0.13, 0.11, grey], [Vector3(0, 0.235, -0.022), 0.125, 0.115, grey], [Vector3(0, 0.29, -0.015), 0.095, 0.1, grey], [Vector3(0, 0.315, -0.02), 0.04, 0.05, grey]], 9, Basis(), h, 0.9)
	for t: Array in [[-0.07, 0.285, 0.06, 0.3], [-0.02, 0.3, 0.065, 0.1], [0.035, 0.298, 0.06, -0.2], [0.08, 0.28, 0.05, -0.4]]:
		b.box(h + Vector3(t[0], t[1], t[2]), Vector3(0.055, 0.04, 0.07), grey, Basis(Vector3.BACK, t[3]))
	for s: float in [-1.0, 1.0]:
		b.box(h + Vector3(s * 0.124, 0.13, 0.0), Vector3(0.03, 0.065, 0.045), skin2)
		b.box(h + Vector3(s * 0.115, 0.15, 0.045), Vector3(0.02, 0.07, 0.04), grey2)
		# brows, eyes
		b.box(h + Vector3(s * 0.05, 0.193, 0.123), Vector3(0.062, 0.02, 0.025), grey2, Basis(Vector3.BACK, s * -0.05))
		b.box(h + Vector3(s * 0.047, 0.162, 0.121), Vector3(0.036, 0.02, 0.012), Color("#f4efe6"))
		b.box(h + Vector3(s * 0.047, 0.161, 0.126), Vector3(0.016, 0.02, 0.01), Color("#2a1c16"))
		b.box(h + Vector3(s * 0.047, 0.176, 0.124), Vector3(0.042, 0.012, 0.014), skin2)
		b.box(h + Vector3(s * 0.068, 0.115, 0.1), Vector3(0.045, 0.03, 0.03), Color("#e0a081"), Basis(Vector3.UP, s * 0.5))
		# moustache
		b.box(h + Vector3(s * 0.036, 0.079, 0.133), Vector3(0.075, 0.032, 0.035), grey, Basis(Vector3.BACK, s * -0.16))
		b.box(h + Vector3(s * 0.078, 0.074, 0.12), Vector3(0.035, 0.026, 0.03), grey, Basis(Vector3.BACK, s * 0.35))
	b.loft([[Vector3(0, 0.1, 0.13), 0.028, 0.026, skin2], [Vector3(0, 0.125, 0.135), 0.024, 0.026, Color("#e0a081")], [Vector3(0, 0.175, 0.115), 0.013, 0.012, skin]], 6, Basis(), h)
	b.box(h + Vector3(0, 0.036, 0.118), Vector3(0.05, 0.012, 0.012), Color("#8a4a3a"))
	for s: float in [-1.0, 1.0]:
		b.box(h + Vector3(s * 0.034, 0.043, 0.113), Vector3(0.028, 0.014, 0.012), Color("#8a4a3a"), Basis(Vector3.BACK, s * 0.6))
	# left arm (viewer's right): hand open towards the car
	var sh := Vector3(0.225, 1.42, 0.0)
	var el := Vector3(0.36, 1.2, 0.1)
	var ha := Vector3(0.58, 1.26, 0.24)
	b.ball(sh, Vector3(0.085, 0.08, 0.08), tee)
	b.limb(sh, sh.lerp(el, 0.62), 0.083, 0.078, 8, tee)
	b.limb(sh.lerp(el, 0.5), el, 0.056, 0.052, 8, skin)
	b.ball(el, Vector3(0.055, 0.055, 0.055), skin)
	b.limb(el, ha, 0.056, 0.04, 8, skin)
	var hb := Basis(Vector3.BACK, 0.25) * Basis(Vector3.UP, -0.5)
	b.box(ha + Vector3(0.05, 0.012, 0.02), Vector3(0.1, 0.035, 0.09), skin, hb)
	for f in 4:
		b.box(ha + Vector3(0.135, 0.035, -0.015 + f * 0.024), Vector3(0.085, 0.022, 0.019), skin, hb)
	b.box(ha + Vector3(0.05, 0.045, -0.03), Vector3(0.03, 0.06, 0.025), skin, hb)
	# right arm: wrench on the shoulder
	sh = Vector3(-0.225, 1.42, 0)
	el = Vector3(-0.36, 1.17, 0.07)
	ha = Vector3(-0.27, 1.33, 0.24)
	b.ball(sh, Vector3(0.085, 0.08, 0.08), tee)
	b.limb(sh, sh.lerp(el, 0.62), 0.083, 0.078, 8, tee)
	b.limb(sh.lerp(el, 0.5), el, 0.056, 0.054, 8, skin)
	b.ball(el, Vector3(0.056, 0.056, 0.056), skin)
	b.limb(el, ha, 0.056, 0.042, 8, skin)
	var wb := Basis(Vector3.BACK, 0.32) * Basis(Vector3.RIGHT, -0.1)
	b.box(ha + wb * Vector3(0, 0.14, 0), Vector3(0.035, 0.46, 0.018), metal, wb)
	b.box(ha + wb * Vector3(0, 0.37, 0), Vector3(0.1, 0.06, 0.024), metal, wb)
	b.box(ha + wb * Vector3(-0.036, 0.43, 0), Vector3(0.032, 0.08, 0.024), metal, wb)
	b.box(ha + wb * Vector3(0.036, 0.425, 0), Vector3(0.032, 0.07, 0.024), metal, wb)
	b.box(ha, Vector3(0.09, 0.1, 0.08), skin, wb)
	for f in 4:
		b.box(ha + wb * Vector3(0, -0.036 + f * 0.024, 0.045), Vector3(0.088, 0.02, 0.03), skin2, wb)
	b.xf = Transform3D.IDENTITY

