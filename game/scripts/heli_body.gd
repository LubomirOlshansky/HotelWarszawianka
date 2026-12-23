extends RefCounted
## The helicopter's rich body, drawn on High and above (heli.gd `dress`; F, 2026-12-23: a more
## interesting helicopter for the stronger phones, as the cars have). Low and Medium keep heli.gd's
## boxes. A light twin-engine rescue machine: a glass bubble nose, a high tail boom, a shrouded tail
## fan and end plates on the stabiliser, a hoist over the right door, a hook under the belly.
## Low-poly on purpose: flat faces, a few real-looking colours, no part that only a close-up shows
## except the registration.
##
## Three meshes (hull, blades, tail fan) in one material, so it costs three draw calls where the
## boxes cost thirty. The material is a plain StandardMaterial3D: UV.x picks a column of three small
## strips (colour, night glow, roughness), and heli.gd raises the glow with the city's lights.
##
## Heights are above the skids' underside, as in heli.gd; the front is -Z. The skids stand where the
## boxes' stand, and nothing but the hook hangs between them: the sling's rope starts there.

const Models := preload("res://scripts/models.gd")

## The pivot of heli.gd's body node above the skids.
const PIVOT := 1.6
const ROTOR_AT := Vector3(0.0, 3.62, -0.2)
const BLADE_REACH := 5.1
const FAN_AT := Vector3(0.0, 2.92, 6.62)
const FAN_RADIUS := 0.66
const BEACON_AT := Vector3(0.0, 4.52, 7.22)
const STROBE_AT := Vector3(0.0, 0.7, 0.9)
const NAME := "SP-WAWA"

## Every colour: [colour, night glow, roughness]. The glow is what heli.gd's `lights` brings up.
const PALETTE := {
	"red": ["#bb3026", "#300a07", 0.45],
	"red_dark": ["#86231e", "#1c0504", 0.5],
	"ivory": ["#ece5d6", "#1a1815", 0.5],
	"line": ["#b9975a", "#120e07", 0.4],
	"coal": ["#26282c", "#000000", 0.6],
	"grip": ["#3b3d41", "#000000", 0.95],
	"metal": ["#7d8187", "#000000", 0.45],
	"pipe": ["#4b4c50", "#000000", 0.5],
	"duct": ["#17181b", "#000000", 0.9],
	"blade": ["#2d2f33", "#000000", 0.7],
	"tip": ["#e8dcc0", "#2a2720", 0.6],
	"glass_low": ["#1f2c3a", "#0b1016", 0.4],
	"glass": ["#2f4357", "#121b26", 0.4],
	"glass_top": ["#4d6a82", "#16202c", 0.4],
	"cabin": ["#2a3a4b", "#b08a55", 0.4],
	"cabin_sill": ["#1f2c3a", "#5a452a", 0.4],
	"letters": ["#cf9a8c", "#1a0d0a", 0.5],
	"port": ["#8a1f1a", "#ff2a1c", 0.4],
	"starboard": ["#1c6a3c", "#22e066", 0.4],
	"tail_lamp": ["#d8d8d4", "#e8ecff", 0.4],
	"lamp": ["#e6e2d2", "#fff0cc", 0.3],
}

## The hull's cross-sections from nose to tail: [z, bottom, top, half width].
const HULL := [
	[-3.42, 1.16, 1.52, 0.22],
	[-3.22, 0.98, 1.78, 0.56],
	[-2.78, 0.84, 2.14, 0.84],
	[-2.1, 0.76, 2.52, 1.02],
	[-1.3, 0.72, 2.74, 1.1],
	[-0.2, 0.72, 2.78, 1.1],
	[0.95, 0.78, 2.76, 1.08],
	[1.7, 0.98, 2.72, 0.96],
	[2.3, 1.42, 2.68, 0.7],
	[2.95, 1.86, 2.64, 0.43],
	[4.4, 2.06, 2.6, 0.31],
	[6.1, 2.2, 2.58, 0.22],
]
## A section's half ring from the keel to the roof's middle: [share of the half width, of the height].
const RING := [[0.0, 0.0], [0.62, 0.03], [0.96, 0.25], [1.0, 0.33], [0.99, 0.46], [0.84, 0.82], [0.56, 0.96], [0.0, 1.0]]
## The colour of each band between two ring points, for each stretch between two sections.
const BANDS := [
	["ivory", "ivory", "glass_low", "glass_low", "glass", "glass_top", "glass_top"],
	["ivory", "ivory", "glass_low", "glass_low", "glass", "glass_top", "glass_top"],
	["ivory", "ivory", "line", "glass_low", "glass", "glass_top", "glass_top"],
	["ivory", "ivory", "line", "red", "glass", "glass_top", "glass_top"],
	["ivory", "ivory", "line", "red", "cabin", "red", "red"],
	["ivory", "ivory", "line", "red", "cabin", "red", "red"],
	["ivory", "ivory", "line", "red", "red", "red", "red"],
	["ivory", "ivory", "line", "red", "red", "red", "red"],
	["ivory", "ivory", "line", "red", "red", "red", "red"],
	["ivory", "ivory", "line", "red", "red", "red", "red"],
	["ivory", "ivory", "line", "red", "red", "red", "red"],
]
## The engine cowling on the roof, the same way: [z, bottom, top, half width].
const COWL := [
	[-1.28, 2.62, 2.78, 0.4],
	[-0.95, 2.62, 3.04, 0.6],
	[-0.3, 2.62, 3.24, 0.7],
	[0.9, 2.62, 3.22, 0.7],
	[1.7, 2.6, 3.04, 0.58],
	[2.6, 2.56, 2.76, 0.34],
]
const COWL_RING := [[1.0, 0.0], [1.0, 0.55], [0.78, 0.92], [0.0, 1.0]]
## The fin seen from the side, (z, y) round its outline; the fan's duct is cut through it.
const FIN := [
	[5.5, 2.5], [5.72, 3.2], [6.1, 3.72], [6.6, 3.95], [6.86, 4.46], [7.5, 4.46], [7.42, 3.7], [7.52, 3.1],
	[7.42, 2.5], [7.1, 2.06], [6.5, 1.92], [5.9, 2.1],
]
const DUCT_SIDES := 18

static var _meshes: Array[ArrayMesh] = []
static var _material: StandardMaterial3D
static var _disc: ArrayMesh


## A finish for Shape's faces: the palette's column, and its colour (Shape keeps edges by colour).
static func _f(id: String) -> Array:
	return [Color(str(PALETTE[id][0])), Vector2((PALETTE.keys().find(id) + 0.5) / PALETTE.size(), 0.5)]


## [hull, blades, fan], built once. The hull is placed on heli.gd's pivot, the others on their axles.
static func meshes() -> Array[ArrayMesh]:
	if _meshes.is_empty():
		_meshes = [_hull_mesh(), _rotor_mesh(), _fan_mesh()]
	return _meshes


## The one material of all three. Every helicopter has the same city lights, so it is shared.
static func material() -> StandardMaterial3D:
	if _material != null:
		return _material
	var n := PALETTE.size()
	var colour := Image.create(n, 1, false, Image.FORMAT_RGB8)
	var glow := Image.create(n, 1, false, Image.FORMAT_RGB8)
	var rough := Image.create(n, 1, false, Image.FORMAT_R8)
	var i := 0
	for id: String in PALETTE:
		colour.set_pixel(i, 0, Color(str(PALETTE[id][0])))
		glow.set_pixel(i, 0, Color(str(PALETTE[id][1])))
		rough.set_pixel(i, 0, Color(float(PALETTE[id][2]), 0.0, 0.0))
		i += 1
	_material = StandardMaterial3D.new()
	_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_material.albedo_texture = ImageTexture.create_from_image(colour)
	_material.metallic_specular = 0.25  # or one pane of the bubble flares white under the moon
	_material.roughness = 1.0
	_material.roughness_texture = ImageTexture.create_from_image(rough)
	_material.emission_enabled = true
	_material.emission = Color.BLACK
	_material.emission_operator = BaseMaterial3D.EMISSION_OP_ADD
	_material.emission_texture = ImageTexture.create_from_image(glow)
	_material.emission_energy_multiplier = 0.0
	return _material


## The blades' sweep: a faint disc with a paler rim where their tips are.
static func disc_mesh() -> ArrayMesh:
	if _disc != null:
		return _disc
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var smoke := Color(0.16, 0.17, 0.19, 0.12)
	var rim := Color(0.86, 0.82, 0.72, 0.07)
	var bands := [[0.0, 4.85, smoke], [4.85, BLADE_REACH, rim]]
	var n := 32
	for band: Array in bands:
		for k in n:
			var a := Vector3(cos(TAU * k / n), 0.0, sin(TAU * k / n))
			var b := Vector3(cos(TAU * (k + 1) / n), 0.0, sin(TAU * (k + 1) / n))
			st.set_color(band[2])
			st.set_normal(Vector3.UP)
			for v: Vector3 in [a * band[0], a * band[1], b * band[1], a * band[0], b * band[1], b * band[0]]:
				st.add_vertex(v)
	_disc = st.commit()
	return _disc


static func _hull_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	s.xform = Transform3D(Basis.IDENTITY, Vector3(0.0, -PIVOT, 0.0))
	_shell(s, HULL, RING, BANDS)
	_nose_cap(s)
	_trim(s)
	_cowling(s)
	_tail(s)
	_gear(s)
	return s.mesh(true)


## A skin over cross-sections, both sides.
static func _shell(s: Models.Shape, rows: Array, ring: Array, bands: Array) -> void:
	for i in rows.size() - 1:
		for k in ring.size() - 1:
			for sgn: float in [-1.0, 1.0]:
				var a := _on(rows[i], ring[k], sgn)
				var b := _on(rows[i], ring[k + 1], sgn)
				var c := _on(rows[i + 1], ring[k + 1], sgn)
				var d := _on(rows[i + 1], ring[k], sgn)
				var mid := (a + b + c + d) * 0.25
				var axis := (float(rows[i][1]) + float(rows[i][2]) + float(rows[i + 1][1]) + float(rows[i + 1][2])) * 0.25
				s.quad_flat(a, b, c, d, _f(bands[i][k]), Vector3(mid.x, mid.y - axis, 0.0))


## A ring point of a section.
static func _on(row: Array, at: Array, sgn: float) -> Vector3:
	return Vector3(sgn * float(row[3]) * float(at[0]), lerpf(row[1], row[2], at[1]), row[0])


## The point on the hull's side at length `z` and ring place `r` (2.5: halfway from point 2 to 3).
static func _skin(z: float, r: float, sgn: float, lift := 0.015) -> Vector3:
	var i := 0
	while i < HULL.size() - 2 and z > float(HULL[i + 1][0]):
		i += 1
	var t := (z - float(HULL[i][0])) / (float(HULL[i + 1][0]) - float(HULL[i][0]))
	var k := mini(int(r), RING.size() - 2)
	var a := _on(HULL[i], RING[k], sgn).lerp(_on(HULL[i], RING[k + 1], sgn), r - k)
	var b := _on(HULL[i + 1], RING[k], sgn).lerp(_on(HULL[i + 1], RING[k + 1], sgn), r - k)
	var p := a.lerp(b, t)
	var edge := _on(HULL[i], RING[k + 1], sgn) - _on(HULL[i], RING[k], sgn)
	var n := Vector3(edge.y, -edge.x, 0.0) * sgn
	return p + n.normalized() * lift


## A strip laid on the hull between two lengths and two ring places.
static func _strip(s: Models.Shape, z0: float, z1: float, r0: float, r1: float, sgn: float, f: Array, lift := 0.015) -> void:
	var a := _skin(z0, r0, sgn, lift)
	var b := _skin(z1, r0, sgn, lift)
	var c := _skin(z1, r1, sgn, lift)
	var d := _skin(z0, r1, sgn, lift)
	s.quad_flat(a, b, c, d, f, Vector3(sgn, 0.4 if r0 >= 4.0 else 0.0, 0.0))


static func _nose_cap(s: Models.Shape) -> void:
	var row: Array = HULL[0]
	var tip := Vector3(0.0, (float(row[1]) + float(row[2])) * 0.5, float(row[0]) - 0.04)
	for k in RING.size() - 1:
		for sgn: float in [-1.0, 1.0]:
			s.tri(tip, _on(row, RING[k], sgn), _on(row, RING[k + 1], sgn), _f(BANDS[0][k]), Vector3(0.0, 0.0, -1.0))


## Window posts, door lines, the landing lamp and the registration.
static func _trim(s: Models.Shape) -> void:
	var red := _f("red")
	var coal := _f("coal")
	for sgn: float in [-1.0, 1.0]:
		# The posts: the windscreen's edge, the doors' and the last window's.
		for z: Array in [[-1.44, -1.24], [-0.32, -0.14], [0.8, 0.96]]:
			_strip(s, z[0], z[1], 4.0, 5.0, sgn, red)
		_strip(s, -1.42, -1.3, 5.0, 6.0, sgn, red)
		# The doors' windows are darker low down, so the lit cabin has some depth at night.
		for z: Array in [[-1.24, -0.32], [-0.14, 0.8]]:
			_strip(s, z[0], z[1], 4.0, 4.32, sgn, _f("cabin_sill"), 0.012)
		_strip(s, -1.42, -1.3, 6.0, 7.0, sgn, red)
		# The sliding door's rail and handle.
		_strip(s, -0.1, 1.6, 3.86, 4.0, sgn, coal, 0.03)
		_strip(s, -0.02, 0.22, 3.4, 3.55, sgn, coal, 0.03)
		# The windscreen's middle post, over the bubble.
		for i in 4:
			var a := _on(HULL[i], RING[7], 1.0) + Vector3(0.0, 0.02, 0.0)
			var b := _on(HULL[i + 1], RING[7], 1.0) + Vector3(0.0, 0.02, 0.0)
			var w := Vector3(0.055 * sgn, -0.01, 0.0)
			s.quad(a, b, b + w, a + w, red, Vector3(0.0, 1.0, -0.4))
	# The searchlight under the chin (heli.gd's beam leaves here).
	s.box(Vector3(0.0, 0.66, -1.75), Vector3(0.34, 0.26, 0.34), coal, true)
	s.quad(Vector3(-0.13, 0.55, -1.93), Vector3(0.13, 0.55, -1.93), Vector3(0.13, 0.76, -1.93), Vector3(-0.13, 0.76, -1.93), _f("lamp"), Vector3(0.0, 0.0, -1.0))
	_registration(s)


## The registration on both sides of the boom, in the game's pixel letters.
static func _registration(s: Models.Shape) -> void:
	var rects: Array[Rect2i] = Models._text_rects(NAME)
	var wide: int = Models.PixelFont.width(NAME)
	var px := 0.041
	var f := _f("letters")
	for sgn: float in [-1.0, 1.0]:
		for r: Rect2i in rects:
			var u0 := (r.position.x - wide * 0.5) * px * -sgn
			var u1 := (r.end.x - wide * 0.5) * px * -sgn
			var p := func(u: float, y: float) -> Vector3:
				var z := 3.4 + u
				var at := y + u * 0.07  # the letters climb with the boom
				return Vector3(sgn * (_boom_x(z, at) + 0.02), at, z)
			# A row at a time, so the letters follow the boom's bend instead of cutting into it.
			for row in range(r.position.y, r.end.y):
				var top := 2.52 - row * px
				s.quad(p.call(u0, top - px), p.call(u1, top - px), p.call(u1, top), p.call(u0, top), f, Vector3(sgn, 0.0, 0.0))


## The boom's half width at a length and a height.
static func _boom_x(z: float, y: float) -> float:
	var i := 0
	while i < HULL.size() - 2 and z > float(HULL[i + 1][0]):
		i += 1
	var t := (z - float(HULL[i][0])) / (float(HULL[i + 1][0]) - float(HULL[i][0]))
	var share := (y - lerpf(HULL[i][1], HULL[i + 1][1], t)) / (lerpf(HULL[i][2], HULL[i + 1][2], t) - lerpf(HULL[i][1], HULL[i + 1][1], t))
	for k in RING.size() - 1:
		if share <= float(RING[k + 1][1]):
			return lerpf(HULL[i][3], HULL[i + 1][3], t) * lerpf(RING[k][0], RING[k + 1][0], inverse_lerp(RING[k][1], RING[k + 1][1], share))
	return 0.0


## The engines: an ivory cowling with dark intakes, two exhausts and the mast's fairing.
static func _cowling(s: Models.Shape) -> void:
	var bands: Array = []
	for i in COWL.size() - 1:
		# The tail of the cowling is red, so the boom's colour runs up to the engines.
		var paint := "red" if i == COWL.size() - 2 else "ivory"
		bands.append([paint, paint, paint])
	_shell(s, COWL, COWL_RING, bands)
	var front: Array = COWL[0]
	s.quad(_on(front, COWL_RING[0], -1.0), _on(front, COWL_RING[0], 1.0), _on(front, COWL_RING[2], 1.0), _on(front, COWL_RING[2], -1.0), _f("duct"), Vector3(0.0, 0.0, -1.0))
	for sgn: float in [-1.0, 1.0]:
		# An intake on the shoulder, seen from above, and a side grille.
		s.quad(Vector3(sgn * 0.2, 3.1, -0.93), Vector3(sgn * 0.52, 3.02, -0.9), Vector3(sgn * 0.6, 3.21, -0.34), Vector3(sgn * 0.2, 3.27, -0.34), _f("duct"), Vector3(0.0, 1.0, -0.3))
		s.quad(Vector3(sgn * 0.715, 2.7, 0.0), Vector3(sgn * 0.715, 2.7, 0.8), Vector3(sgn * 0.715, 2.92, 0.8), Vector3(sgn * 0.715, 2.92, 0.0), _f("duct"), Vector3(sgn, 0.0, 0.0))
		# The exhaust, turned out and back.
		_tube(s, Vector3(sgn * 0.34, 2.98, 1.35), Vector3(sgn * 0.55, 3.14, 1.88), 0.17, 0.2, 7, _f("pipe"), _f("duct"))
	# The mast's fairing and the mast.
	_tube(s, Vector3(0.0, 3.1, -0.2), Vector3(0.0, 3.42, -0.2), 0.42, 0.24, 8, _f("ivory"), _f("coal"))
	_tube(s, Vector3(0.0, 3.4, -0.2), Vector3(0.0, 3.6, -0.2), 0.11, 0.11, 6, _f("metal"), _f("metal"))


## A tube from `a` to `b` with its far end closed.
static func _tube(s: Models.Shape, a: Vector3, b: Vector3, ra: float, rb: float, sides: int, f: Array, end: Array) -> void:
	var way := (b - a).normalized()
	var u := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := way.cross(u)
	for k in sides:
		var p := u * cos(TAU * (k + 0.5) / sides) + v * sin(TAU * (k + 0.5) / sides)
		var q := u * cos(TAU * (k + 1.5) / sides) + v * sin(TAU * (k + 1.5) / sides)
		s.quad(a + p * ra, a + q * ra, b + q * rb, b + p * rb, f, p + q)
		s.tri(b, b + p * rb, b + q * rb, end, way)


## The fin with the fan's duct through it, the stabiliser with its end plates, and the tail's lamps.
static func _tail(s: Models.Shape) -> void:
	var half := 0.17
	var outer: Array[Vector2] = []
	var inner: Array[Vector2] = []
	var hub := Vector2(FAN_AT.z, FAN_AT.y)
	for k in DUCT_SIDES:
		var way := Vector2(cos(TAU * k / DUCT_SIDES), sin(TAU * k / DUCT_SIDES))
		inner.append(hub + way * FAN_RADIUS)
		outer.append(_ray_out(hub, way))
	# The corners a ray misses: the nearest one moves onto the corner, so the outline stays sharp.
	for c: Array in FIN:
		var corner := Vector2(c[0], c[1])
		var best := 0
		for k in DUCT_SIDES:
			if absf((outer[k] - hub).angle_to(corner - hub)) < absf((outer[best] - hub).angle_to(corner - hub)):
				best = k
		outer[best] = corner
	for k in DUCT_SIDES:
		var j := (k + 1) % DUCT_SIDES
		var mid_y := (outer[k].y + outer[j].y) * 0.5
		var paint := "ivory" if mid_y > 3.95 else "red"
		for sgn: float in [-1.0, 1.0]:
			var x := sgn * half
			# A pale lip round the duct, then the fin's side, thinner at its edge.
			var rim_k := inner[k].lerp(outer[k], 0.0) + (outer[k] - hub).normalized() * 0.1
			var rim_j := inner[j].lerp(outer[j], 0.0) + (outer[j] - hub).normalized() * 0.1
			s.quad(_v(x, inner[k]), _v(x, inner[j]), _v(x, rim_j), _v(x, rim_k), _f("ivory"), Vector3(sgn, 0.0, 0.0))
			s.quad_flat(_v(x, rim_k), _v(x, rim_j), _v(x * 0.55, outer[j]), _v(x * 0.55, outer[k]), _f(paint), Vector3(sgn, 0.0, 0.0))
		var out := (outer[k] + outer[j]) * 0.5 - hub
		s.quad(_v(-half * 0.55, outer[k]), _v(half * 0.55, outer[k]), _v(half * 0.55, outer[j]), _v(-half * 0.55, outer[j]), _f(paint), _v(0.0, out))
		s.quad(_v(-half, inner[k]), _v(half, inner[k]), _v(half, inner[j]), _v(-half, inner[j]), _f("duct"), _v(0.0, -out))
	# Two stays that hold the fan's hub.
	for y: float in [-0.5, 0.5]:
		s.box(FAN_AT + Vector3(-0.1, y * FAN_RADIUS, 0.0), Vector3(0.06, FAN_RADIUS, 0.09), _f("metal"))
	# The stabiliser and its end plates.
	s.box(Vector3(0.0, 2.36, 5.2), Vector3(2.9, 0.09, 0.62), _f("ivory"), true)
	for sgn: float in [-1.0, 1.0]:
		var x := sgn * 1.47
		var plate := [Vector2(4.78, 2.2), Vector2(5.06, 2.86), Vector2(5.72, 3.02), Vector2(5.76, 2.3), Vector2(5.5, 1.96)]
		for face: float in [-1.0, 1.0]:
			for k in range(1, plate.size() - 1):
				s.tri(_v(x + face * 0.045, plate[0]), _v(x + face * 0.045, plate[k]), _v(x + face * 0.045, plate[k + 1]), _f("red"), Vector3(face, 0.0, 0.0))
		for k in plate.size():
			var p: Vector2 = plate[k]
			var q: Vector2 = plate[(k + 1) % plate.size()]
			s.quad(_v(x - 0.045, p), _v(x + 0.045, p), _v(x + 0.045, q), _v(x - 0.045, q), _f("red_dark"), _v(0.0, (p + q) * 0.5 - Vector2(5.3, 2.5)))
		# Position lamps: red to port, green to starboard.
		s.box(Vector3(x + sgn * 0.08, 2.4, 5.3), Vector3(0.12, 0.14, 0.26), _f("port" if sgn < 0.0 else "starboard"))
	s.box(Vector3(0.0, 2.62, 7.42), Vector3(0.14, 0.18, 0.16), _f("tail_lamp"))


static func _v(x: float, zy: Vector2) -> Vector3:
	return Vector3(x, zy.y, zy.x)


## Where a ray from inside the fin meets its outline.
static func _ray_out(from: Vector2, way: Vector2) -> Vector2:
	for i in FIN.size():
		var a := Vector2(FIN[i][0], FIN[i][1])
		var b := Vector2(FIN[(i + 1) % FIN.size()][0], FIN[(i + 1) % FIN.size()][1])
		var hit: Variant = Geometry2D.segment_intersects_segment(from, from + way * 6.0, a, b)
		if hit != null:
			return hit
	return from + way


## Skids on arched legs with steps, the cargo hook, and the rescue hoist over the right door.
static func _gear(s: Models.Shape) -> void:
	var metal := _f("metal")
	var coal := _f("coal")
	for sgn: float in [-1.0, 1.0]:
		var x := sgn * 1.2
		_tube(s, Vector3(x, 0.08, 1.75), Vector3(x, 0.08, -2.05), 0.085, 0.085, 6, coal, coal)
		_tube(s, Vector3(x, 0.08, -2.05), Vector3(x, 0.2, -2.5), 0.085, 0.08, 6, coal, coal)
		_tube(s, Vector3(x, 0.2, -2.5), Vector3(x, 0.44, -2.78), 0.08, 0.07, 6, coal, coal)
		for z: float in [-1.25, 0.95]:
			_tube(s, Vector3(sgn * 0.5, 0.78, z), Vector3(sgn * 1.0, 0.62, z), 0.075, 0.075, 6, metal, metal)
			_tube(s, Vector3(sgn * 1.0, 0.62, z), Vector3(x, 0.1, z), 0.075, 0.065, 6, metal, metal)
		s.box(Vector3(sgn * 1.28, 0.42, -0.15), Vector3(0.3, 0.06, 1.5), _f("grip"), true)
	# The hook: a frame under the belly, above where the sling's rope starts.
	_tube(s, Vector3(-0.26, 0.76, -0.2), Vector3(0.0, 0.46, 0.0), 0.04, 0.04, 5, metal, metal)
	_tube(s, Vector3(0.26, 0.76, -0.2), Vector3(0.0, 0.46, 0.0), 0.04, 0.04, 5, metal, metal)
	_tube(s, Vector3(0.0, 0.76, 0.3), Vector3(0.0, 0.46, 0.0), 0.04, 0.04, 5, metal, metal)
	s.box(Vector3(0.0, 0.36, 0.0), Vector3(0.16, 0.24, 0.16), _f("line"), true)
	# The hoist: an arm out of the roof's edge, a drum at its end.
	_tube(s, Vector3(0.7, 2.86, 0.1), Vector3(1.42, 2.92, 0.1), 0.08, 0.08, 6, metal, metal)
	_tube(s, Vector3(1.4, 2.88, -0.3), Vector3(1.4, 2.88, 0.36), 0.14, 0.14, 7, coal, metal)
	_tube(s, Vector3(1.4, 2.75, 0.1), Vector3(1.4, 2.45, 0.1), 0.03, 0.05, 5, coal, coal)


## The hub and four blades: narrow at the root, a kink and a pale tip.
static func _rotor_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	_tube(s, Vector3(0.0, -0.12, 0.0), Vector3(0.0, 0.13, 0.0), 0.3, 0.2, 8, _f("coal"), _f("metal"))
	for k in 4:
		s.xform = Transform3D(Basis(Vector3.UP, k * PI * 0.5), Vector3.ZERO)
		s.box(Vector3(0.0, 0.0, 0.55), Vector3(0.17, 0.12, 0.8), _f("metal"))
		var rows := [[0.9, 0.1, 0.13], [1.5, 0.16, 0.22], [4.3, 0.16, 0.22], [4.78, 0.16, 0.22], [BLADE_REACH, 0.02, 0.24]]
		for i in rows.size() - 1:
			var f := _f("tip") if i == 2 else _f("blade")
			var a: Array = rows[i]
			var b: Array = rows[i + 1]
			for side: float in [-1.0, 1.0]:
				var y := side * 0.025
				s.quad(Vector3(-a[1], y, a[0]), Vector3(a[2], y, a[0]), Vector3(b[2], y, b[0]), Vector3(-b[1], y, b[0]), f, Vector3(0.0, side, 0.0))
			s.quad(Vector3(-a[1], -0.025, a[0]), Vector3(-a[1], 0.025, a[0]), Vector3(-b[1], 0.025, b[0]), Vector3(-b[1], -0.025, b[0]), f, Vector3.LEFT)
			s.quad(Vector3(a[2], -0.025, a[0]), Vector3(a[2], 0.025, a[0]), Vector3(b[2], 0.025, b[0]), Vector3(b[2], -0.025, b[0]), f, Vector3.RIGHT)
	return s.mesh(true)


## The fan inside the duct: a hub and eight blades, turning about x.
static func _fan_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	_tube(s, Vector3(-0.1, 0.0, 0.0), Vector3(0.12, 0.0, 0.0), 0.17, 0.12, 8, _f("metal"), _f("ivory"))
	for k in 8:
		s.xform = Transform3D(Basis(Vector3.RIGHT, k * TAU / 8.0), Vector3.ZERO)
		for side: float in [-1.0, 1.0]:
			s.quad(Vector3(0.05, 0.12, -0.06), Vector3(-0.05, 0.12, 0.06), Vector3(-0.05, FAN_RADIUS - 0.04, 0.08), Vector3(0.05, FAN_RADIUS - 0.04, -0.08), _f("tip" if k % 4 == 0 else "metal"), Vector3(side, 0.0, side))
	return s.mesh(true)
